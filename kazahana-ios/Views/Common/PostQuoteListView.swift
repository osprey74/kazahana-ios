// PostQuoteListView.swift
// kazahana-ios
// 引用投稿一覧画面

import SwiftUI

/// 引用一覧の並び順（app.bsky.feed.getQuotes の sort）
enum QuoteSort: String, CaseIterable, Identifiable {
    case top
    case latest

    var id: String { rawValue }

    var label: String {
        switch self {
        case .top: return String(localized: "postList.sortTop")
        case .latest: return String(localized: "postList.sortLatest")
        }
    }
}

struct PostQuoteListView: View {
    @Environment(AuthViewModel.self) private var authVM
    let postURI: String

    @State private var sort: QuoteSort = .top
    @State private var posts: [PostView] = []
    @State private var cursor: String? = nil
    @State private var hasMore = true
    @State private var isLoading = false
    @State private var errorMessage: String? = nil
    @State private var selectedPost: FeedViewPost? = nil
    @State private var selectedAuthorDID: IdentifiableString? = nil
    @State private var replyToPost: PostView? = nil
    @State private var quotePost: PostView? = nil
    @State private var postActorListType: PostActorListType? = nil

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $sort) {
                ForEach(QuoteSort.allCases) { s in
                    Text(s.label).tag(s)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            content
        }
        .navigationTitle(String(localized: "postList.quotedBy"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(item: $selectedPost) { feedPost in
            ThreadView(uri: feedPost.post.uri, postService: PostService(client: authVM.client))
                .environment(authVM)
        }
        .navigationDestination(item: $selectedAuthorDID) { item in
            ProfileScreenView(actor: item.value)
                .environment(authVM)
        }
        .navigationDestination(item: $postActorListType) { listType in
            PostActorListView(listType: listType)
                .environment(authVM)
        }
        .sheet(item: $replyToPost) { replyTo in
            ComposeView(postService: PostService(client: authVM.client), replyTo: replyTo)
                .environment(AppSettings.shared)
        }
        .sheet(item: $quotePost) { quoted in
            ComposeView(postService: PostService(client: authVM.client), quotedPost: quoted)
                .environment(AppSettings.shared)
        }
        .task(id: sort) { await loadInitial() }
    }

    @ViewBuilder
    private var content: some View {
        Group {
            if isLoading && posts.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, posts.isEmpty {
                VStack(spacing: 12) {
                    Text(error).foregroundStyle(.secondary)
                    Button(String(localized: "postList.retry")) {
                        Task { await loadInitial() }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if posts.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "quote.bubble")
                        .font(.largeTitle).foregroundStyle(.secondary)
                    Text(String(localized: "postList.noQuotes")).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let postService = PostService(client: authVM.client)
                List {
                    ForEach(posts) { post in
                        let feedPost = FeedViewPost(post: post, reply: nil, reason: nil, opThreadPostIndex: nil, opThreadPostCount: nil)
                        PostCardView(
                            feedPost: feedPost,
                            postService: postService,
                            onTapPost: { fp in selectedPost = fp },
                            onTapAuthor: { did in selectedAuthorDID = IdentifiableString(did) },
                            onTapReply: { p in replyToPost = p },
                            onTapLikeCount: { p in postActorListType = .likes(postURI: p.uri) },
                            onTapRepostCount: { p in postActorListType = .reposts(postURI: p.uri) },
                            onTapQuote: { p in quotePost = p },
                            onDelete: { p in posts.removeAll { $0.uri == p.uri } },
                            currentUserDID: authVM.client.currentSession?.did
                        )
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .onAppear {
                            if post.id == posts.last?.id {
                                Task { await loadMore() }
                            }
                        }
                    }
                    if isLoading {
                        HStack { Spacer(); ProgressView(); Spacer() }
                            .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    // MARK: - Data Loading

    /// 並び順が切り替わるたびに先頭から読み直す。読み込み中に切り替えられた場合、
    /// 古い並び順の結果は捨てる（requested と現在の sort を比べる）。
    private func loadInitial() async {
        let requested = sort
        isLoading = true
        errorMessage = nil
        posts = []
        cursor = nil
        hasMore = true
        let postService = PostService(client: authVM.client)
        do {
            let res = try await postService.getQuotes(uri: postURI, sort: requested.rawValue, cursor: nil)
            guard requested == sort else { return }
            posts = Self.deduplicated(res.posts)
            cursor = res.cursor
            hasMore = res.cursor != nil
        } catch {
            guard requested == sort else { return }
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func loadMore() async {
        guard !isLoading, hasMore else { return }
        let requested = sort
        isLoading = true
        let postService = PostService(client: authVM.client)
        do {
            let res = try await postService.getQuotes(uri: postURI, sort: requested.rawValue, cursor: cursor)
            guard requested == sort else { return }
            posts = Self.deduplicated(posts + res.posts)
            cursor = res.cursor
            hasMore = res.cursor != nil
        } catch {
            guard requested == sort else { return }
        }
        isLoading = false
    }

    /// 人気順はページの境目で同じ投稿が重なることがあるため、先頭を残して重複を除く
    static func deduplicated(_ posts: [PostView]) -> [PostView] {
        var seen = Set<String>()
        return posts.filter { seen.insert($0.uri).inserted }
    }
}
