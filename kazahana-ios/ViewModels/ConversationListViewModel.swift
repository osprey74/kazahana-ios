// ConversationListViewModel.swift
// kazahana-ios
// 会話一覧の状態管理（30秒ポーリング）

import Foundation
import Observation

@Observable
final class ConversationListViewModel {
    var conversations: [ConvoView] = []
    var isLoading = false
    var isRefreshing = false
    var errorMessage: String?
    var unreadCount = 0
    var unreadJoinRequestCount = 0

    private var cursor: String?
    private var hasMore = true
    private let chatService: ChatService
    private var pollingTask: Task<Void, Never>?
    private var refreshObserver: Any?

    init(chatService: ChatService) {
        self.chatService = chatService
        refreshObserver = NotificationCenter.default.addObserver(
            forName: .conversationListNeedsRefresh,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.silentRefresh()
            }
        }
    }

    deinit {
        if let observer = refreshObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    // MARK: - 読み込み

    @MainActor
    func loadInitial() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        cursor = nil
        hasMore = true

        do {
            let response = try await chatService.listConvos(limit: 30)
            conversations = response.convos
            cursor = response.cursor
            hasMore = response.cursor != nil
            await refreshUnreadCount()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    @MainActor
    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        errorMessage = nil
        cursor = nil
        hasMore = true

        do {
            let response = try await chatService.listConvos(limit: 30)
            conversations = response.convos
            cursor = response.cursor
            hasMore = response.cursor != nil
            await refreshUnreadCount()
        } catch {
            errorMessage = error.localizedDescription
        }
        isRefreshing = false
    }

    @MainActor
    func loadMore() async {
        guard hasMore, !isLoading, !isRefreshing, let cursor else { return }
        isLoading = true

        do {
            let response = try await chatService.listConvos(cursor: cursor, limit: 30)
            conversations.append(contentsOf: response.convos)
            self.cursor = response.cursor
            hasMore = response.cursor != nil
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// 検索中に続きのページを自動で読み込む上限
    static let searchAutoLoadPageLimit = 10
    /// いまの検索語で自動読み込みしたページ数
    private var searchAutoLoadedPages = 0

    /// 検索語が変わったときに呼ぶ
    @MainActor
    func resetSearchAutoLoad() {
        searchAutoLoadedPages = 0
    }

    /// 検索中、読み込み済みの会話だけでは足りないことがあるため、続きのページを上限まで読み込む
    @MainActor
    func loadMoreForSearch() async {
        while hasMore, searchAutoLoadedPages < Self.searchAutoLoadPageLimit, !Task.isCancelled {
            guard !isLoading, !isRefreshing else { return }
            searchAutoLoadedPages += 1
            await loadMore()
        }
    }

    // MARK: - 未読数

    @MainActor
    func refreshUnreadCount() async {
        do {
            unreadCount = try await chatService.getUnreadCount()
        } catch {
            // 未読数取得失敗は無視
        }
        aggregateJoinRequestCount()
    }

    /// 全グループの未読参加申請件数を集計する
    private func aggregateJoinRequestCount() {
        unreadJoinRequestCount = conversations.reduce(0) { sum, convo in
            sum + (convo.groupConvo?.unreadJoinRequestCount ?? 0)
        }
    }

    // MARK: - ミュート・退出

    @MainActor
    func muteConvo(_ convoId: String) async {
        do {
            let updated = try await chatService.muteConvo(convoId: convoId)
            updateConvo(updated)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    func unmuteConvo(_ convoId: String) async {
        do {
            let updated = try await chatService.unmuteConvo(convoId: convoId)
            updateConvo(updated)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    func leaveConvo(_ convoId: String) async {
        do {
            try await chatService.leaveConvo(convoId: convoId)
            conversations.removeAll { $0.id == convoId }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - ポーリング

    func startPolling() {
        stopPolling()
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 30_000_000_000)
                guard !Task.isCancelled else { break }
                await self?.silentRefresh()
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    @MainActor
    private func silentRefresh() async {
        guard !isLoading, !isRefreshing else { return }
        do {
            let response = try await chatService.listConvos(limit: 30)
            conversations = response.convos
            cursor = response.cursor
            hasMore = response.cursor != nil
            unreadCount = try await chatService.getUnreadCount()
            aggregateJoinRequestCount()
        } catch {
            // バックグラウンドポーリングエラーは無視
        }
    }

    // MARK: - Helpers

    private func updateConvo(_ updated: ConvoView) {
        if let idx = conversations.firstIndex(where: { $0.id == updated.id }) {
            conversations[idx] = updated
        }
    }
}
