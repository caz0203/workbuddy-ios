#!/bin/bash
# 用 Contents API 逐文件上传（适配空仓库，只走 api.github.com）
set -uo pipefail

TOKEN="${GITHUB_TOKEN:?}"
OWNER="${GITHUB_OWNER:-212790175}"
REPO="${GITHUB_REPO:-workbuddy-ios}"
BRANCH="${GITHUB_BRANCH:-main}"
API="https://api.github.com"
AUTH=(-H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28")

cd "${1:-.}"

OK=0; FAIL=0
while IFS= read -r f; do
  f="${f#./}"
  case "$f" in .git/*|*.ipa) continue;; esac

  B64=$(base64 -w0 < "$f")
  PAYLOAD=$(jq -nc --arg m "chore: $f" --arg c "$B64" --arg b "$BRANCH" \
            '{message:$m, content:$c, branch:$b}')

  RESP=$(printf '%s' "$PAYLOAD" | curl -s --max-time 90 -X PUT "${AUTH[@]}" \
           -d @- "$API/repos/$OWNER/$REPO/contents/$f")
  SHA=$(printf '%s' "$RESP" | jq -r '.content.sha // empty')
  if [ -n "$SHA" ]; then
    echo "  OK   $f  ($SHA)"
    OK=$((OK+1))
  else
    echo "  FAIL $f"
    printf '%s' "$RESP" | jq -r '.message // .' 2>/dev/null | head -3
    FAIL=$((FAIL+1))
  fi
done < <(find . -type f | sed 's|^\./||' | sort)

echo "--------"
echo "成功 $OK / 失败 $FAIL"
echo "https://github.com/$OWNER/$REPO"
