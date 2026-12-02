#!/bin/bash
# 用 GitHub REST API 一次性推送整个目录（不依赖 git 协议）
set -euo pipefail

TOKEN="${GITHUB_TOKEN:?}"
OWNER="${GITHUB_OWNER:-212790175}"
REPO="${GITHUB_REPO:-workbuddy-ios}"
DIR="${1:-.}"
API="https://api.github.com"
AUTH=(-H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" -H "X-GitHub-Api-Version: 2022-11-28")

cd "$DIR"

echo "==> 1. 创建 blobs"
TREE_ITEMS="["
FIRST=1
while IFS= read -r f; do
  f="${f#./}"
  case "$f" in
    .git/*|*.ipa|out/*) continue ;;
  esac
  # 用 base64 内联内容，避免二次上传
  B64=$(base64 -w0 < "$f")
  MODE="100644"
  [[ "$f" == *.sh ]] && MODE="100755"
  ITEM="{\"path\":\"$f\",\"mode\":\"$MODE\",\"type\":\"blob\",\"content\":$(printf '%s' "$B64" | jq -Rs .)}"
  if [ $FIRST -eq 1 ]; then TREE_ITEMS="$TREE_ITEMS$ITEM"; FIRST=0
  else TREE_ITEMS="$TREE_ITEMS,$ITEM"; fi
  echo "   + $f"
done < <(find . -type f | sed 's|^\./||' | sort)
TREE_ITEMS="$TREE_ITEMS]"

echo "==> 2. 创建 tree"
TREE_SHA=$(printf '%s' "$TREE_ITEMS" | jq -c '{tree: .}' | \
  curl -s --max-time 120 -X POST "${AUTH[@]}" \
    -d @- "$API/repos/$OWNER/$REPO/git/trees" | jq -r '.sha // empty')

if [ -z "$TREE_SHA" ]; then
  echo "!! tree 创建失败"
  printf '%s' "$TREE_ITEMS" | jq -c '{tree: .}' | curl -s --max-time 120 -X POST "${AUTH[@]}" -d @- "$API/repos/$OWNER/$REPO/git/trees" | head -40
  exit 1
fi
echo "   tree: $TREE_SHA"

echo "==> 3. 创建 commit"
MSG='feat: WorkBuddy iOS 本地模型网关 (iOS 16+, TrollStore/自签)

- SwiftUI 五 Tab UI：首页/账号/模型/记录/我的，按设计稿还原
- 内置 HTTP/1.1 网关 (NWListener)，OpenAI 兼容 /v1/chat/completions、/v1/models、/v1/usage、/health
- 账号池轮询 + 冷却 + 熔断 + 重试 + 会话粘性
- 出站与限流：温度、思考档位、提示词注入
- 后台保活：静音音频会话 + UIBackgroundModes
- GitHub Actions 自动构建未签名 IPA (arm64)，适配 TrollStore 与自签工具'

COMMIT_SHA=$(jq -nc --arg m "$MSG" --arg t "$TREE_SHA" \
  '{message:$m, tree:$t, parents:[]}' | \
  curl -s --max-time 60 -X POST "${AUTH[@]}" \
    -d @- "$API/repos/$OWNER/$REPO/git/commits" | jq -r '.sha // empty')

if [ -z "$COMMIT_SHA" ]; then echo "!! commit 创建失败"; exit 1; fi
echo "   commit: $COMMIT_SHA"

echo "==> 4. 创建 ref refs/heads/main"
curl -s --max-time 60 -X POST "${AUTH[@]}" \
  -d "{\"ref\":\"refs/heads/main\",\"sha\":\"$COMMIT_SHA\"}" \
  "$API/repos/$OWNER/$REPO/git/refs" | jq -r '.ref // .message'

echo "==> 完成"
echo "   https://github.com/$OWNER/$REPO"
