import SwiftUI

// MARK: - 账号
struct AccountsView: View {
    @EnvironmentObject var store: AppStore
    @State private var editing: WbAccount?

    var body: some View {
        VStack(spacing: 0) {
            WBNavBar(title: "账号", subtitle: "账号池管理") {
                AnyView(StatusPill(running: store.isRunning))
            }
            List {
                Section {
                    ForEach($store.accounts) { $acc in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(acc.alias).font(.system(size: 15, weight: .medium))
                                Spacer()
                                Text(acc.state.rawValue)
                                    .font(.system(size: 11))
                                    .foregroundColor(stateColor(acc.state))
                            }
                            Text("\(acc.phone) · \(acc.region.rawValue) · 积分 \(acc.credits)")
                                .font(.system(size: 12)).foregroundColor(.secondary)
                            if let t = acc.lastSign {
                                Text("上次签到 \(HomeView.fmt(t))").font(.system(size: 11)).foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                        .swipeActions {
                            Button(role: .destructive) {
                                store.accounts.removeAll { $0.id == acc.id }
                            } label: { Label("删除", systemImage: "trash") }
                            Button {
                                acc.enabled.toggle()
                            } label: { Label(acc.enabled ? "禁用" : "启用", systemImage: "power") }
                            .tint(.orange)
                        }
                    }
                } header: { Text("共 \(store.accounts.count) 个") }

                Section {
                    Button {
                        store.accounts.append(WbAccount(alias: "新账号-\(store.accounts.count + 1)",
                                                        phone: "138****0000",
                                                        token: "tk_new"))
                    } label: { Label("添加账号", systemImage: "plus.circle.fill") }

                    Button {
                        store.signAllAccounts()
                    } label: { Label("全部一键签到", systemImage: "checkmark.seal.fill") }

                    Button {
                        store.refreshCredentials()
                    } label: { Label("刷新全部凭证", systemImage: "arrow.triangle.2.circlepath") }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.wbPageBg)
        }
        .background(Color.wbPageBg)
    }

    private func stateColor(_ s: WbAccount.AccountState) -> Color {
        switch s {
        case .ready: return .wbGreen
        case .signing: return .wbBlue
        case .expired: return .red
        case .unknown: return .secondary
        }
    }
}

// MARK: - 模型
struct ModelsView: View {
    @EnvironmentObject var store: AppStore
    @State private var newModel = ""

    var body: some View {
        VStack(spacing: 0) {
            WBNavBar(title: "模型", subtitle: "本地模型目录") {
                AnyView(StatusPill(running: store.isRunning))
            }
            List {
                Section {
                    ForEach(store.models) { m in
                        HStack {
                            Image(systemName: "cpu").foregroundColor(.wbBlue)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(m.id).font(.system(size: 14, design: .monospaced))
                                Text(m.owner).font(.system(size: 11)).foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete { idx in
                        store.models.remove(atOffsets: idx)
                    }
                } header: { Text("\(store.models.count) 个模型") }

                Section("添加模型名") {
                    HStack {
                        TextField("deepseek-v4.1-flash", text: $newModel)
                            .font(.system(size: 14, design: .monospaced))
                            .autocapitalization(.none)
                        Button("添加") {
                            let n = newModel.trimmingCharacters(in: .whitespaces)
                            guard !n.isEmpty, !store.models.contains(where: { $0.id == n }) else { return }
                            store.models.append(WbModel(id: n))
                            newModel = ""
                        }
                    }
                    Button("从上游同步 /v1/models") {
                        // 真实实现：拉取上游模型列表并合并
                        store.appendLog("已触发模型目录同步", level: .auto)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.wbPageBg)
        }
        .background(Color.wbPageBg)
    }
}

// MARK: - 记录
struct LogsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(spacing: 0) {
            WBNavBar(title: "记录", subtitle: "操作日志") {
                AnyView(
                    Button {
                        store.logs.removeAll()
                    } label: {
                        Text("清空").font(.system(size: 13)).foregroundColor(.wbBlue)
                    }
                )
            }
            List {
                ForEach(store.logs) { log in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(HomeView.fmt(log.time))
                            .font(.system(size: 11)).foregroundColor(.secondary)
                        Text(log.level.tag + log.text)
                            .font(.system(size: 13))
                    }
                    .padding(.vertical, 2)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.wbPageBg)
        }
        .background(Color.wbPageBg)
    }
}
