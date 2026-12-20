// ConversationListView.swift
// kazahana-ios
// DM 会話一覧画面（1:1 + グループチャット対応）

import SwiftUI

struct ConversationListView: View {
    @Environment(AuthViewModel.self) private var authVM
    var onUnreadCountChanged: ((Int) -> Void)? = nil
    var onJoinRequestCountChanged: ((Int) -> Void)? = nil
    @State private var viewModel: ConversationListViewModel?
    @State private var chatService: ChatService?
    @State private var selectedConvo: ConvoView?
    @State private var selectedAuthorDID: IdentifiableString? = nil
    @State private var showNewConversation = false
    @State private var showCreateGroup = false
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    listContent(vm: vm, myDID: authVM.client.currentSession?.did ?? "")
                } else {
                    ProgressView()
                }
            }
            .navigationTitle(String(localized: "tab.messages"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showNewConversation = true
                        } label: {
                            Label(String(localized: "dm.newConversation"), systemImage: "bubble.left")
                        }
                        Button {
                            showCreateGroup = true
                        } label: {
                            Label(String(localized: "dm.createGroup.title"), systemImage: "person.3")
                        }
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .navigationDestination(item: $selectedConvo) { convo in
                if let svc = chatService {
                    ChatThreadView(convo: convo, chatService: svc)
                        .environment(authVM)
                }
            }
            .navigationDestination(item: $selectedAuthorDID) { item in
                ProfileScreenView(actor: item.value)
                    .environment(authVM)
            }
            .sheet(isPresented: $showNewConversation) {
                if let svc = chatService {
                    NewConversationView(chatService: svc) { convo in
                        showNewConversation = false
                        selectedConvo = convo
                    }
                    .environment(authVM)
                }
            }
            .sheet(isPresented: $showCreateGroup) {
                if let svc = chatService {
                    CreateGroupView(chatService: svc) { convo in
                        showCreateGroup = false
                        selectedConvo = convo
                    }
                    .environment(authVM)
                }
            }
        }
        .task {
            setupServices()
            await viewModel?.loadInitial()
            viewModel?.startPolling()
        }
        .onDisappear {
            viewModel?.stopPolling()
        }
        .onChange(of: viewModel?.unreadCount) { _, newCount in
            onUnreadCountChanged?(newCount ?? 0)
        }
        .onChange(of: viewModel?.unreadJoinRequestCount) { _, newCount in
            onJoinRequestCountChanged?(newCount ?? 0)
        }
    }

    // MARK: - List Content

    @ViewBuilder
    private func listContent(vm: ConversationListViewModel, myDID: String) -> some View {
        let isSearching = !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let conversations = vm.conversations.filter { $0.matches(query: searchText, myDID: myDID) }
        List {
            ForEach(conversations) { convo in
                ConversationRowView(
                    convo: convo,
                    myDID: myDID,
                    onTapAvatar: { did in selectedAuthorDID = IdentifiableString(did) },
                    onMute: {
                        Task {
                            if convo.muted == true {
                                await vm.unmuteConvo(convo.id)
                            } else {
                                await vm.muteConvo(convo.id)
                            }
                        }
                    },
                    onLeave: {
                        Task { await vm.leaveConvo(convo.id) }
                    }
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedConvo = convo
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        Task { await vm.leaveConvo(convo.id) }
                    } label: {
                        Label(String(localized: "dm.leave"), systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    if convo.muted == true {
                        Button {
                            Task { await vm.unmuteConvo(convo.id) }
                        } label: {
                            Label(String(localized: "dm.unmute"), systemImage: "bell")
                        }
                        .tint(.blue)
                    } else {
                        Button {
                            Task { await vm.muteConvo(convo.id) }
                        } label: {
                            Label(String(localized: "dm.mute"), systemImage: "bell.slash")
                        }
                        .tint(.orange)
                    }
                }
                .onAppear {
                    if convo.id == vm.conversations.last?.id {
                        Task { await vm.loadMore() }
                    }
                }
                .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                .listRowSeparator(.hidden)
            }

            if vm.isLoading && !vm.conversations.isEmpty {
                HStack { Spacer(); ProgressView(); Spacer() }
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .searchable(text: $searchText, prompt: String(localized: "dm.searchConversations"))
        .task(id: searchText) {
            // 検索中は、読み込み済みの会話に無い相手も探せるよう続きのページを読み込む
            vm.resetSearchAutoLoad()
            guard isSearching else { return }
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await vm.loadMoreForSearch()
        }
        .refreshable {
            await vm.refresh()
        }
        .overlay {
            if isSearching && conversations.isEmpty && !vm.isLoading {
                ContentUnavailableView.search(text: searchText)
            }
        }
        .overlay {
            if vm.conversations.isEmpty && !vm.isLoading {
                ContentUnavailableView(
                    String(localized: "dm.noConversations"),
                    systemImage: "bubble.left.and.bubble.right",
                    description: Text(String(localized: "dm.noConversationsDescription"))
                )
            }
        }
        .overlay {
            if vm.isLoading && vm.conversations.isEmpty {
                ProgressView()
            }
        }
    }

    // MARK: - Setup

    private func setupServices() {
        guard viewModel == nil else { return }
        let svc = ChatService(client: authVM.client)
        chatService = svc
        let vm = ConversationListViewModel(chatService: svc)
        viewModel = vm
    }
}

// MARK: - ConversationRowView

struct ConversationRowView: View {
    let convo: ConvoView
    let myDID: String
    var onTapAvatar: ((String) -> Void)? = nil
    var onMute: (() -> Void)? = nil
    var onLeave: (() -> Void)? = nil

    private var isGroup: Bool { convo.isGroup }
    private var member: ChatMember? { convo.otherMember(myDID: myDID) }

    var body: some View {
        HStack(spacing: 12) {
            // アバター（グループ / 1:1）
            if isGroup {
                groupAvatar
            } else {
                Button {
                    if let did = member?.did { onTapAvatar?(did) }
                } label: {
                    AvatarView(url: member?.avatar, size: 44)
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 2) {
                // 1行目: 名前 + ミュート + ロック + 時刻
                HStack {
                    if isGroup {
                        Text(convo.groupConvo?.name ?? "")
                            .font(.callout)
                            .fontWeight(.semibold)
                            .lineLimit(1)
                    } else {
                        Text(member?.displayNameOrHandle ?? "")
                            .font(.callout)
                            .fontWeight(.semibold)
                            .lineLimit(1)
                    }

                    if convo.muted == true {
                        Image(systemName: "bell.slash.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if convo.isLocked {
                        Image(systemName: convo.groupConvo?.lockStatus == "locked-permanently" ? "lock.fill" : "lock")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if let sentAt = convo.lastMessage?.sentAt {
                        Text(relativeTimeString(from: sentAt))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // 2行目: 参加申請 + メンバー数 + プレビュー + バッジ
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        // 未読参加申請（owner のみ・青文字テキスト）
                        if let unreadRequests = convo.groupConvo?.unreadJoinRequestCount, unreadRequests > 0 {
                            Text(String(localized: "dm.group.joinRequestsBadge \(unreadRequests)"))
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.blue)
                        }

                        if isGroup, let group = convo.groupConvo {
                            Text(String(localized: "dm.group.memberCount \(group.memberCount)"))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        if let preview = convo.lastMessage?.previewText(members: convo.members) {
                            Text(preview)
                                .font(AppSettings.shared.fontSize.bodyFont)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        } else if convo.lastMessage != nil {
                            Text(String(localized: "dm.deletedMessage"))
                                .font(AppSettings.shared.fontSize.bodyFont)
                                .foregroundStyle(.secondary)
                                .italic()
                        }
                    }

                    Spacer()

                    if convo.unreadCount > 0 {
                        Text("\(min(convo.unreadCount, 99))")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.blue, in: Capsule())
                    }

                    // macOS Catalyst: スワイプが使えないため三点メニューを表示
                    #if targetEnvironment(macCatalyst)
                    catalystMenu
                    #endif
                }
            }
        }
        .padding(.vertical, 10)
    }

    // MARK: - Group Avatar

    @ViewBuilder
    private var groupAvatar: some View {
        ZStack {
            Circle()
                .fill(Color(.systemGray5))
                .frame(width: 44, height: 44)
            Image(systemName: "person.3.fill")
                .font(.system(size: 16))
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Catalyst Menu

    #if targetEnvironment(macCatalyst)
    @ViewBuilder
    private var catalystMenu: some View {
        Menu {
            Button {
                onMute?()
            } label: {
                if convo.muted == true {
                    Label(String(localized: "dm.unmute"), systemImage: "bell")
                } else {
                    Label(String(localized: "dm.mute"), systemImage: "bell.slash")
                }
            }
            Divider()
            Button(role: .destructive) {
                onLeave?()
            } label: {
                Label(String(localized: "dm.leave"), systemImage: "rectangle.portrait.and.arrow.right")
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    #endif

    // MARK: - Helpers

    private func relativeTimeString(from isoString: String) -> String {
        guard let date = ISO8601DateFormatter().date(from: isoString) else { return "" }
        let diff = Date().timeIntervalSince(date)
        if diff < 60 { return String(localized: "time.justNow") }
        if diff < 3600 {
            let mins = Int(diff / 60)
            return String.localizedStringWithFormat(String(localized: "time.minutesAgo %lld"), mins)
        }
        if diff < 86400 {
            let hours = Int(diff / 3600)
            return String.localizedStringWithFormat(String(localized: "time.hoursAgo %lld"), hours)
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}
