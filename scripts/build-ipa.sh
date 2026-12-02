#!/usr/bin/env bash
# 在任意 macOS 上一键出未签名 IPA。
# 用法：  bash scripts/build-ipa.sh
# 依赖：  Xcode 15+、xcodegen（brew install xcodegen）
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> 检查环境"
xcodebuild -version
command -v xcodegen >/dev/null || { echo "缺少 xcodegen，执行：brew install xcodegen"; exit 1; }

echo "==> 生成工程"
xcodegen generate

echo "==> 生成图标"
swift tools/GenIcon.swift WorkBuddy/Resources/Assets.xcassets/AppIcon.appiconset || \
  echo "(图标生成跳过，可后续在 CI 生成)"

echo "==> 编译（不签名）"
xcodebuild \
  -project WorkBuddy.xcodeproj \
  -scheme WorkBuddy \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  ENABLE_BITCODE=NO \
  ONLY_ACTIVE_ARCH=NO \
  ARCHS=arm64 \
  build

APP="build/Build/Products/Release-iphoneos/WorkBuddy.app"
test -d "$APP" || { echo "构建产物不存在"; exit 1; }

echo "==> 打包 IPA"
rm -rf out && mkdir -p out/Payload
cp -R "$APP" out/Payload/
chmod -R 755 out/Payload
( cd out && zip -qry WorkBuddy-unsigned.ipa Payload )

echo "==> 结果"
ls -lh out/WorkBuddy-unsigned.ipa
lipo -info "$APP/WorkBuddy"

cat <<'EOF'

完成。安装方式：
  TrollStore  ：把 out/WorkBuddy-unsigned.ipa 传到设备，用 TrollStore 打开安装
  Sideloadly  ：拖入 IPA -> Apple ID -> Start
  AltStore    ：AltServer 侧载
  Esign       ：导入 IPA -> 选证书签名 -> 安装
EOF
