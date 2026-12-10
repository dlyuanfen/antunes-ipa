import SwiftUI

// AntunesTopNav — imusic IPA 专属的顶部导航 / 悬浮小房子定义。
//
// 来源：Gnoix 插件 1.1.0 的 AntunesPluginBridge.swift（顶部导航一节）+
// HousePlayer.patch 的小房子胶囊定义，原样搬过来，只改注释里的“插件”说法。
// 刻意没搬的东西：
//   * AntunesPluginBridge 本体（configureStorage / makeSettingsView /
//     checkpointPlayback / pausePlayback）——那是 Gnoix 宿主用的，独立 App
//     有自己的沙盒和入口，用不上；KumonePaths.patch 也不需要打。
//   * AlbumDetailView / QQAlbumDetailView 的 init 补丁——工作流里
//     “Add missing album detail initializers”那一步已经内联写了同一份，
//     这里再写一份会重复定义编不过。
//
// 本文件由工作流在打补丁之前拷进 Antunes/Sources/Kumone/，它是 KumoneCore
// target 的一部分（SwiftPM 自动收录，不用改工程文件）。TopNav / MiniPlayer /
// PillUp / HousePlayer 四个补丁只引用这里的名字，不改本文件。

// MARK: - 顶部导航共享状态（v1.0.2）
//
//   * 顶部胶囊一直展开，不自动收起；
//   * 主页 / 我的 从顶部胶囊拿掉，恢复成账号、搜索、设置 3 个图标
//     （私信不放回来）；
//   * 主页 / 我的 二合一成一个按钮，放到播放条最右端；按一下去主页，
//     再按一下回我的（v1.0.8 起挪到右下角悬浮小房子胶囊里）；
//   * 图标 22pt。
//
// 实现：
//   * AntunesTopNavState —— 共享状态：当前 tab、快速切换账号弹窗。
//     IOSMainWindow 的 selectedTab 与它双向同步（见 TopNav.patch）。
//     toggleHomeLibrary() 在主页/我的之间切换。
//   * AntunesTopNavPill —— 顶部导航本身：3 个图标的玻璃胶囊。
//     挂在 IOSMainWindow.customTabContent 的顶部 overlay 里，
//     只在 home/library 显示。

@MainActor
final class AntunesTopNavState: ObservableObject {

    static let shared = AntunesTopNavState()

    /// 打开顶部导航。本文件只在 imusic IPA 构建里存在，
    /// 所以这里恒为 true；补丁里用它当开关，读起来比硬编码清楚。
    static let topNavEnabled = true

    @Published var selectedTab: IOSTab = .library

    @Published var showAccountSwitcher = false

    func select(_ tab: IOSTab) {
        if selectedTab != tab { selectedTab = tab }
    }

    /// 主页 / 我的 二合一切换：按一下换过去，再按一下换回来。
    func toggleHomeLibrary() {
        select(selectedTab == .home ? .library : .home)
    }
}

struct AntunesTopNavPill: View {

    @Environment(\.openSearch) private var openSearch

    @Environment(\.presentSettingsSheet) private var presentSettingsSheet

    @ObservedObject private var topNav = AntunesTopNavState.shared

    init() {}

    var body: some View {
        HStack(spacing: 8) {
            navButton(icon: "person.2", label: "快速切换账号") {
                topNav.showAccountSwitcher = true
            }
            .popover(isPresented: $topNav.showAccountSwitcher, attachmentAnchor: .rect(.bounds), arrowEdge: .top) {
                AntunesQuickAccountPopover()
            }

            navButton(icon: "magnifyingglass", label: "搜索音乐") {
                openSearch()
            }

            navButton(icon: "gearshape", label: "设置") {
                presentSettingsSheet()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .topNavGlassCapsule()
        .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 2)
    }

    private func navButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private extension View {
    @ViewBuilder
    func topNavGlassCapsule() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular, in: Capsule())
        } else {
            self
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.25), lineWidth: 0.5))
        }
    }
}

// MARK: - 悬浮小房子胶囊（v1.0.8）
//
// 只有小房子一个图标的悬浮胶囊：点一下在「主页」/「我的」之间切换——
// 1.0.2 的二合一行为，从播放条里挪到这里。不弹菜单；账号切换
// 仍在顶部胶囊的人形按钮上（1.0.2 的做法）。
// 顶部胶囊上移 60pt，贴到状态栏下面；播放条缩短（MiniPlayer.patch）。

struct AntunesFloatingHomeCapsule: View {

    @ObservedObject private var topNav = AntunesTopNavState.shared

    init() {}

    var body: some View {
        Button(action: { topNav.toggleHomeLibrary() }) {
            Image(systemName: "house.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 68, height: 48)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(topNav.selectedTab == .home ? "我的" : "主页")
        .floatingHomeGlassCapsule()
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
    }
}

private extension View {
    @ViewBuilder
    func floatingHomeGlassCapsule() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular, in: Capsule())
        } else {
            self
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 0.5))
        }
    }
}

// MARK: - 快速切换账号弹窗（从 IOSLibraryView 原样搬过来）

private struct AntunesQuickAccountItem: Identifiable {
    let id: String
    let nickname: String
    let platformLabel: String
    let avatarURL: URL?
    let isActive: Bool
    let onSelect: () -> Void
}

struct AntunesQuickAccountPopover: View {

    init() {}

    var body: some View {
        let content = VStack(spacing: 2) {
            if quickAccountItems.isEmpty {
                Text("暂无已登录账号")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            } else {
                ForEach(quickAccountItems) { item in
                    Button(action: item.onSelect) {
                        HStack(spacing: 10) {
                            if let avatarURL = item.avatarURL {
                                CachedAsyncImage(url: avatarURL, animated: false)
                                    .frame(width: 30, height: 30)
                                    .clipShape(Circle())
                            } else {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 30, height: 30)
                                    .foregroundStyle(.secondary)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.nickname)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                Text(item.platformLabel)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }

                            Spacer(minLength: 4)

                            if item.isActive {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(6)
        .frame(width: 244)

        if #available(iOS 16.4, *) {
            content.presentationCompactAdaptation(.popover)
        } else {
            content
        }
    }

    private var quickAccountItems: [AntunesQuickAccountItem] {
        let account = AccountStore.shared
        let qqAuth = QQMusicAuth.shared
        let extraAuth = ExtraPlatformAuthStore.shared

        var items: [AntunesQuickAccountItem] = []

        for saved in account.savedAccounts {
            let isActive = account.hasAuthCookie && account.authenticatedAccountID == saved.id
            items.append(AntunesQuickAccountItem(
                id: "ne:\(saved.id)",
                nickname: saved.nickname.isEmpty ? "网易云账号" : saved.nickname,
                platformLabel: "网易云",
                avatarURL: saved.avatarUrl?.resizedImageURL(80),
                isActive: isActive,
                onSelect: {
                    AntunesTopNavState.shared.showAccountSwitcher = false
                    guard !isActive else { return }
                    Task {
                        do {
                            try await account.switchSavedAccount(saved.id)
                        } catch {
                            ToastCenter.shared.show("切换失败：\(error.localizedDescription)")
                        }
                    }
                }
            ))
        }

        for saved in qqAuth.savedAccounts {
            let isActive = !account.hasAuthCookie && qqAuth.isLoggedIn && qqAuth.uin == saved.id
            items.append(AntunesQuickAccountItem(
                id: "qq:\(saved.id)",
                nickname: saved.nickname.isEmpty ? "QQ音乐用户" : saved.nickname,
                platformLabel: "QQ 音乐",
                avatarURL: URL(string: saved.avatarURL),
                isActive: isActive,
                onSelect: {
                    AntunesTopNavState.shared.showAccountSwitcher = false
                    guard !isActive else { return }
                    Task {
                        do {
                            try await qqAuth.switchAccount(saved.id)
                            await qqAuth.refreshLibrary()
                            ToastCenter.shared.show("已切换至 QQ 音乐")
                        } catch {
                            ToastCenter.shared.show("切换失败：\(error.localizedDescription)")
                        }
                    }
                }
            ))
        }

        for saved in extraAuth.savedAccounts {
            let isActive = !account.hasAuthCookie && !qqAuth.isLoggedIn && extraAuth.isLoggedIn && extraAuth.activeAccountID == saved.id
            items.append(AntunesQuickAccountItem(
                id: "ex:\(saved.id)",
                nickname: saved.nickname.isEmpty ? "\(saved.platform.displayName)用户" : saved.nickname,
                platformLabel: saved.platform.displayName,
                avatarURL: URL(string: saved.avatarURL),
                isActive: isActive,
                onSelect: {
                    AntunesTopNavState.shared.showAccountSwitcher = false
                    guard !isActive else { return }
                    Task {
                        do {
                            try await extraAuth.switchAccount(saved.id)
                            ToastCenter.shared.show("已切换至 \(saved.platform.displayName)")
                        } catch {
                            ToastCenter.shared.show("切换失败：\(error.localizedDescription)")
                        }
                    }
                }
            ))
        }

        return items.sorted { lhs, rhs in
            if lhs.isActive != rhs.isActive { return lhs.isActive }
            return false
        }
    }
}
