import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var toast: String?

    var body: some View {
        VStack(spacing: 0) {
            WBNavBar(title: "首页", subtitle: "本地模型网关") {
                AnyView(StatusPill(running: store.isRunning))
            }

            ScrollView {
                VStack(spacing: 12) {
                    serviceCard

                    WBCard {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3), spacing: 18) {
                            StatCell(value: "\(store.accounts.reduce(0) { $0 + $1.credits })",
                                     unit: "", label: "剩余积分")
                            StatCell(value: "\(store.usage.todayRequests)",
                                     unit: "", label: "今日请求")
                            StatCell(value: "\(store.usage.todayTokens)",
                                     unit: "", label: "今日 Tokens")
                            StatCell(value: "\(store.accounts.filter { $0.enabled }.count)",
                                     unit: "", label: "可用账号",
                                     labelSub: "\(store.accounts.filter { $0.enabled }.count)/\(store.accounts.count) 启用")
                            StatCell(value: "\(store.models.count)",
                                     unit: "", label: "模型",
                                     labelSub: "本地目录")
                            StatCell(value: shortModel, unit: "", label: "最近模型",
                                     valueColor: .wbBlue)
                        }
                    }

                    accountPoolCard

                    logCard
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 24)
            }
            .background(Color.wbPageBg)
        }
        .background(Color.wbPageBg)
        .overlay(alignment: .bottom) {
            if let t = toast {
                Text(t)
                    .font(.system(size: 13))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16).padding(.vertical, 9)
                    .background(Capsule().fill(Color.black.opacity(0.78)))
                    .padding(.bottom, 30)
                    .transition(.opacity)
            }
        }
    }

    private var shortModel: String {
        store.usage.lastModel == "-" ? "deepseek-v4.1-flash" : store.usage.lastModel
    }

    // MARK: 服务卡片
    private var serviceCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                HStack(spacing: 7) {
                    Circle().fill(.white).frame(width: 9, height: 9)
                    Text(store.isRunning ? "服务运行中" : "服务未运行")
                        .font(.system(size: 16.5, weight: .semibold)).foregroundColor(.white)
                }
                Spacer()
                Text(store.isRunning ? (store.gateway.allowLAN ? "局域网可连" : "本机可连") : "已停止")
                    .font(.system(size: 12)).foregroundColor(.white)
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(Capsule().fill(Color.white.opacity(0.22)))
            }
            .padding(.horizontal, 16).padding(.top, 15).padding(.bottom, 12)

            addrRow(label: "本机", value: store.localBase)
            addrRow(label: "局域网", value: store.lanBase)

            HStack(spacing: 10) {
                Button(action: { store.toggleGateway() }) {
                    Text(store.isRunning ? "停止服务" : "启动服务")
                }.buttonStyle(WBPrimaryButtonStyle(filled: true))

                Button(action: {
                    UIPasteboard.general.string = store.localBase
                    showToast("已复制 \(store.localBase)")
                }) {
                    Text("复制地址")
                }.buttonStyle(WBPrimaryButtonStyle(filled: false))
            }
            .padding(.horizontal, 14).padding(.top, 14).padding(.bottom, 15)
        }
        .background(
            LinearGradient(colors: [Color.wbBlue, Color.wbBlueDark],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.top, 2)
    }

    private func addrRow(label: String, value: String) -> some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Text(label).font(.system(size: 12.5)).foregroundColor(.white.opacity(0.72))
                Text(value).font(.system(size: 13, design: .monospaced)).foregroundColor(.white)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 4)
            Button {
                UIPasteboard.general.string = value
                showToast("已复制 \(value)")
            } label: {
                Text("复制").font(.system(size: 12.5)).foregroundColor(.white.opacity(0.92))
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.13)))
        .padding(.horizontal, 14).padding(.bottom, 8)
    }

    // MARK: 账号池
    private var accountPoolCard: some View {
        WBCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("账号池").font(.system(size: 16, weight: .medium)).foregroundColor(.wbTextMain)
                    Spacer()
                    Text(allReady ? "全部就绪" : "部分异常")
                        .font(.system(size: 12))
                        .foregroundColor(allReady ? .wbGreen : .orange)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(Capsule().fill(allReady ? Color.wbGreenBg : Color.orange.opacity(0.12)))
                }
                Text("可用 \(available) · 国内 \(domestic) · 国际 \(overseas) · 在途 \(inFlight) · 会话 \(sessionCount)")
                    .font(.system(size: 12.5)).foregroundColor(.wbTextSub)
                HStack(spacing: 2) {
                    Text("点一下查看每个账号的状态与积分")
                        .font(.system(size: 12.5)).foregroundColor(.wbTextSub)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold)).foregroundColor(.wbTextSub)
                }
            }
        }
    }

    private var allReady: Bool { store.accounts.allSatisfy { $0.enabled && $0.state != .expired } }
    private var available: Int { store.accounts.filter { $0.enabled && $0.state != .expired }.count }
    private var domestic: Int { store.accounts.filter { $0.region == .domestic }.count }
    private var overseas: Int { store.accounts.filter { $0.region == .overseas }.count }
    private var inFlight: Int { store.accounts.filter { !$0.enabled }.count }
    private var sessionCount: Int { 0 }

    // MARK: 操作日志
    private var logCard: some View {
        WBCard {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("操作日志").font(.system(size: 16, weight: .medium)).foregroundColor(.wbTextMain)
                    Spacer()
                    Text("最近 \(min(5, store.logs.count)) / \(store.logs.count) 条")
                        .font(.system(size: 12)).foregroundColor(.wbTextSub)
                    Button {
                        store.refreshCredentials()
                    } label: {
                        Text("查看全部").font(.system(size: 12)).foregroundColor(.wbBlue)
                    }.padding(.leading, 8)
                }
                .padding(.bottom, 8)

                ForEach(Array(store.logs.prefix(5).enumerated()), id: \.element.id) { idx, log in
                    VStack(alignment: .leading, spacing: 5) {
                        if idx > 0 { WBDivider().padding(.vertical, 6) }
                        Text(Self.fmt(log.time))
                            .font(.system(size: 12)).foregroundColor(.wbTextSub)
                        Text(log.level.tag + log.text)
                            .font(.system(size: 13.5)).foregroundColor(.wbTextMain)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if store.logs.isEmpty {
                    Text("暂无日志").font(.system(size: 13)).foregroundColor(.wbTextSub).padding(.vertical, 10)
                }
            }
        }
    }

    static func fmt(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm:ss"
        return f.string(from: d)
    }

    private func showToast(_ t: String) {
        withAnimation { toast = t }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation { toast = nil }
        }
    }
}
