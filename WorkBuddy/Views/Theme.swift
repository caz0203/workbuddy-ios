import SwiftUI
import Foundation

// MARK: - 主题
extension Color {
    static let wbBlue      = Color(red: 0.09, green: 0.36, blue: 0.72)
    static let wbBlueDark  = Color(red: 0.06, green: 0.29, blue: 0.62)
    static let wbBlueLight = Color(red: 0.90, green: 0.94, blue: 0.99)
    static let wbGreen     = Color(red: 0.00, green: 0.62, blue: 0.36)
    static let wbGreenBg   = Color(red: 0.87, green: 0.96, blue: 0.91)
    static let wbPageBg    = Color(red: 0.955, green: 0.965, blue: 0.975)
    static let wbCardBg    = Color.white
    static let wbTextMain  = Color(red: 0.11, green: 0.13, blue: 0.17)
    static let wbTextSub   = Color(red: 0.42, green: 0.45, blue: 0.50)
    static let wbDivider   = Color(red: 0.90, green: 0.91, blue: 0.93)
}

// MARK: - 通用卡片
struct WBCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.wbCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - 顶部标题栏（居中标题 + 左右操作）
struct WBNavBar: View {
    let title: String
    var subtitle: String?
    @ViewBuilder var trailing: () -> AnyView

    init(title: String, subtitle: String? = nil, @ViewBuilder trailing: @escaping () -> AnyView = { AnyView(EmptyView()) }) {
        self.title = title; self.subtitle = subtitle; self.trailing = trailing
    }

    var body: some View {
        ZStack {
            VStack(spacing: 2) {
                Text(title).font(.system(size: 19, weight: .semibold)).foregroundColor(.wbTextMain)
                if let s = subtitle {
                    Text(s).font(.system(size: 12)).foregroundColor(.wbTextSub)
                }
            }
            HStack {
                Spacer()
                trailing()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(Color.wbPageBg)
    }
}

// MARK: - 运行状态胶囊
struct StatusPill: View {
    let running: Bool
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(running ? Color.wbGreen : Color.gray)
                .frame(width: 6, height: 6)
            Text(running ? "运行中" : "已停止")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(running ? Color.wbGreen : .gray)
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(running ? Color.wbGreenBg : Color(white: 0.93))
        .clipShape(Capsule())
    }
}

// MARK: - 统计小格
struct StatCell: View {
    let value: String
    let unit: String
    let label: String
    var labelSub: String?
    var valueColor: Color = .wbBlue

    var body: some View {
        VStack(spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(value)
                    .font(.system(size: 21, weight: .medium, design: .rounded))
                    .foregroundColor(valueColor)
                    .lineLimit(1).minimumScaleFactor(0.7)
                if !unit.isEmpty {
                    Text(unit).font(.system(size: 11)).foregroundColor(.wbTextSub)
                }
            }
            Text(label).font(.system(size: 12)).foregroundColor(.wbTextSub)
            if let s = labelSub {
                Text(s).font(.system(size: 10)).foregroundColor(.wbTextSub.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 分隔线
struct WBDivider: View {
    var body: some View {
        Rectangle().fill(Color.wbDivider).frame(height: 0.6)
    }
}

// MARK: - 我的列表行
struct SettingRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    var showToggle: Bool? = nil
    @Binding var toggleOn: Bool
    var action: (() -> Void)? = nil

    init(icon: String, iconColor: Color = .wbBlue, title: String, subtitle: String,
         showToggle: Bool? = nil, toggleOn: Binding<Bool> = .constant(false),
         action: (() -> Void)? = nil) {
        self.icon = icon; self.iconColor = iconColor; self.title = title
        self.subtitle = subtitle; self.showToggle = showToggle; self._toggleOn = toggleOn
        self.action = action
    }

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.wbBlueLight)
                .frame(width: 30, height: 30)
                .overlay(Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(iconColor))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 15.5, weight: .medium)).foregroundColor(.wbTextMain)
                Text(subtitle).font(.system(size: 12)).foregroundColor(.wbTextSub)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 6)
            if showToggle == true {
                Toggle("", isOn: $toggleOn).labelsHidden().tint(.wbBlue)
            } else if showToggle == nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(white: 0.75))
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .contentShape(Rectangle())
        .onTapGesture { action?() }
    }
}

// MARK: - Section 标题
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text).font(.system(size: 12.5)).foregroundColor(.wbTextSub)
            .padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - 主按钮
struct WBPrimaryButtonStyle: ButtonStyle {
    var filled: Bool = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundColor(filled ? .wbBlueDark : .white)
            .frame(maxWidth: .infinity, minHeight: 42)
            .background(filled ? Color.white : Color.white.opacity(0.18))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.white.opacity(filled ? 0 : 0.55), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
