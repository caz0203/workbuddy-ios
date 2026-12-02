# WorkBuddy iOS

WorkBuddy 本地模型网关的 iOS 客户端（SwiftUI），面向 **iOS 16+**，
产出 **未签名 IPA**，用于 **TrollStore（巨魔）** 直接安装，或用 Sideloadly / Esign / AltStore 自签安装。

参考实现：[walter-io/workbuddy-console](https://github.com/walter-io/workbuddy-console)
（多账号池 / 签到积分 / 本地目录 / 操作日志 / 出站限流 / 会话粘性 / 熔断重试 / 无痕登录 / 账号保活）

---

## 功能

| 模块 | 说明 |
| --- | --- |
| 网关服务 | 内置 HTTP/1.1 服务，监听 `127.0.0.1:8788`（可开局域网），提供 OpenAI 兼容端点 |
| `/v1/chat/completions` | 转发到上游，账号池轮询 + 冷却 + 熔断 + 重试 |
| `/v1/models` | 本地模型目录 |
| `/v1/usage` | 今日请求 / Tokens / 失败数 |
| `/health` | 健康检查 |
| 账号池 | 多账号、区域、积分、签到、凭证刷新、启用/禁用 |
| 出站与限流 | 温度、思考档位、冷却秒数、熔断阈值、最大重试、会话粘性、system 提示词注入 |
| 后台保活 | 静音音频会话 + `UIBackgroundModes`（巨魔环境不受后台限制） |

## UI

按设计稿还原的五个 Tab：**首页 / 账号 / 模型 / 记录 / 我的**

- 首页：蓝色渐变服务卡（本机 + 局域网地址、复制、启停）、6 格统计、账号池摘要、操作日志
- 我的：网关与密钥、任务中心、用量统计、自动化任务、无痕登录开关、账号保活、出站与限流、数据管理、版本与交流群

## 构建

### 方式一：GitHub Actions（推荐，不需要 Mac）

推送到 `main` 分支即自动构建：

```
Actions → Build IPA → WorkBuddy-unsigned-ipa
```

产物：`WorkBuddy-unsigned.ipa`（arm64，未签名），同时自动创建 Release。

### 方式二：本地 Mac

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project WorkBuddy.xcodeproj -scheme WorkBuddy \
  -configuration Release -sdk iphoneos -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  ENABLE_BITCODE=NO ARCHS=arm64 build

mkdir -p out/Payload
cp -R build/Build/Products/Release-iphoneos/WorkBuddy.app out/Payload/
cd out && zip -qry WorkBuddy-unsigned.ipa Payload
```

图标：`swift tools/GenIcon.swift`（需要 macOS/AppKit）

## 安装

### TrollStore（巨魔）

1. 把 `WorkBuddy-unsigned.ipa` 传到手机
2. 用 TrollStore 打开 → Install
3. 首次启动给「本地网络」权限，服务默认自动起

### 自签

- **Sideloadly**：拖入 IPA → 输入 Apple ID → Start
- **Esign**：导入 IPA → 用证书签名 → 安装（需信任企业证书）
- **AltStore**：`AltServer` 侧载，7 天续签

> 自签环境下后台保活受限，建议开启「引导式访问」或保持 App 前台。

## 使用

```bash
# 检查服务
curl http://127.0.0.1:8788/health

# 模型列表
curl http://127.0.0.1:8788/v1/models

# 对话（OpenAI 兼容）
curl http://127.0.0.1:8788/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer sk-workbuddy-local" \
  -d '{
    "model": "deepseek-v4.1-flash",
    "messages": [{"role":"user","content":"你好"}]
  }'
```

局域网设备把 `127.0.0.1` 换成 App 首页显示的局域网地址即可。

## 代码结构

```
WorkBuddy/
├── App/
│   ├── WorkBuddyApp.swift      # 入口 + TabView
│   └── PreviewContent.swift
├── Models/
│   └── Models.swift            # WbAccount / WbModel / WbLog / GatewayConfig / EgressConfig
├── Services/
│   ├── HTTPServer.swift        # NWListener 实现的极简 HTTP/1.1 服务
│   ├── UpstreamRouter.swift    # 账号轮询 / 冷却 / 熔断 / 转发
│   └── AppStore.swift          # 全局状态、持久化、路由分发、保活
├── Views/
│   ├── Theme.swift             # 配色 / WBCard / StatusPill / StatCell / SettingRow
│   ├── HomeView.swift          # 首页
│   ├── MineView.swift          # 我的 + 网关/出站 Sheet
│   └── OtherViews.swift        # 账号 / 模型 / 记录
└── Resources/
    ├── Info.plist
    └── Assets.xcassets/
```

## 接入真实上游

`Services/UpstreamRouter.swift` 中：

```swift
var upstreamTemplate: String = "https://[UPSTREAM_HOST]"
```

替换为实际上游域名；`WbAccount.token` 填网页端凭证。
签到 / 刷新凭证的真实接口在 `AppStore.signAllAccounts()` / `refreshCredentials()`，
按上游 `POST /api/auth/refresh`、`POST /api/task/sign` 的返回结构调整即可。

## 说明

- 部署目标 iOS 16.0，arm64，不含 Bitcode
- IPA 未签名，签名由 TrollStore 或自签工具完成
- `NSAllowsArbitraryLoads` 已开（本地反代必须），上架用途需自行调整
