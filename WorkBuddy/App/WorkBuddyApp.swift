import SwiftUI

@main
struct WorkBuddyApp: App {
    @StateObject private var store = AppStore.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .onAppear {
                    // 巨魔环境：无沙盒限制，直接按持久化配置决定是否自动起服务
                    if store.autoStartOnLaunch {
                        store.startGateway()
                    }
                }
        }
        .onChange(of: scenePhase) { phase in
            switch phase {
            case .background:
                store.enterBackground()
            case .active:
                store.enterForeground()
            default:
                break
            }
        }
    }
}

struct RootTabView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首页", systemImage: "house.fill") }
            AccountsView()
                .tabItem { Label("账号", systemImage: "person.fill") }
            ModelsView()
                .tabItem { Label("模型", systemImage: "cylinder.split.1x2.fill") }
            LogsView()
                .tabItem { Label("记录", systemImage: "clock.arrow.circlepath") }
            MineView()
                .tabItem { Label("我的", systemImage: "gearshape.fill") }
        }
        .tint(Color.wbBlue)
    }
}
