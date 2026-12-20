// ChatThreadView.swift
// kazahana-ios
// DM メッセージスレッド画面（1:1 + グループチャット対応）

import SwiftUI

struct ChatThreadView: View {
    @Environment(AuthViewModel.self) private var authVM
    @Environment(EvacuationViewModel.self) private var evacuationVM: EvacuationViewModel?
    let convo: ConvoView
    let chatService: ChatService

    @State private var viewModel: ChatThreadViewModel?
    @State private var messageText = ""
    @State private var scrollProxy: ScrollViewProxy?
    @State private var selectedAuthorDID: IdentifiableString? = nil
    @State private var showGroupSettings = false
    @State private var replyTarget: ReplyTargetSelection? = nil
    @State private var flashingMessageId: String? = nil
    /// 1:1 DM の相手の代名詞（チャットのメンバー情報には含まれないため、プロフィールから読む）
    @State private var otherPronouns: String? = nil
    @FocusState private var isInputFocused: Bool

    private var myDID: String { authVM.client.currentSession?.did ?? "" }
    private var isGroup: Bool { convo.isGroup }
    private var members: [ChatMember] { viewModel?.members ?? convo.members }

    var body: some View {
        VStack(spacing: 0) {
            Divider()
            // メッセージリスト
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 6) {
                        if viewModel?.isLoading == true && viewModel?.messages.isEmpty == true {
                            ProgressView()
                                .padding()
                        }

                        // 「もっと読む」ボタン
                        if let vm = viewModel, vm.messages.count >= 50 {
                            Button {
                                Task { await vm.loadMore() }
                            } label: {
                                if vm.isLoading {
                                    ProgressView()
                                } else {
                                    Text(String(localized: "dm.loadMore"))
                                        .font(.caption)
                                        .foregroundStyle(.blue)
                                }
                            }
                            .padding(.vertical, 8)
                        }

                        let messages = viewModel?.messages ?? []
                        ForEach(Array(messages.enumerated()), id: \.offset) { index, msg in
                            switch msg {
                            case .system(let sysMsg):
                                SystemMessageBubbleView(message: sysMsg, members: members)
                                    .id(sysMsg.id)
                            case .message, .deleted:
                                MessageBubbleView(
                                    message: msg,
                                    myDID: myDID,
                                    isGroup: isGroup,
                                    members: members,
                                    showsSenderName: isFirstOfSenderRun(messages, at: index),
                                    onTapSender: { did in
                                        selectedAuthorDID = IdentifiableString(did)
                                    },
                                    onDelete: { msgId in
                                        Task { await viewModel?.deleteMessage(messageId: msgId) }
                                    },
                                    onReaction: { msgId, emoji in
                                        Task { await viewModel?.toggleReaction(messageId: msgId, emoji: emoji, myDID: myDID) }
                                    },
                                    onReply: { target in
                                        replyTarget = target
                                    },
                                    onTapReplyTarget: { msgId in
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            scrollProxy?.scrollTo(msgId, anchor: .center)
                                        }
                                        // スクロール完了後にフラッシュ
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                            flashingMessageId = msgId
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                                                flashingMessageId = nil
                                            }
                                        }
                                    }
                                )
                                .id(messageID(msg))
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.blue.opacity(flashingMessageId == messageID(msg) ? 0.18 : 0))
                                        .animation(.easeInOut(duration: 0.45), value: flashingMessageId)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .onAppear {
                    scrollProxy = proxy
                }
                .onChange(of: viewModel?.messages.count) { _, _ in
                    scrollToBottom(proxy: proxy)
                }
            }

            Divider()

            // 送信ボックス or ロック通知
            if convo.isLocked {
                lockedNotice
            } else {
                inputBar
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                if isGroup {
                    groupHeaderButton
                } else {
                    directHeaderButton
                }
            }
        }
        .navigationDestination(item: $selectedAuthorDID) { item in
            ProfileScreenView(actor: item.value)
                .environment(authVM)
        }
        .navigationDestination(isPresented: $showGroupSettings) {
            GroupSettingsView(chatService: chatService, convo: convo)
                .environment(authVM)
        }
        .task {
            let vm = ChatThreadViewModel(chatService: chatService, convoId: convo.id, members: convo.members)
            viewModel = vm
            if isGroup {
                Task { await vm.loadMembers() }
            } else {
                Task { await loadOtherPronouns() }
            }
            await vm.loadInitial()
            vm.startPolling()
        }
        .onDisappear {
            viewModel?.stopPolling()
        }
    }

    // MARK: - Header

    @ViewBuilder
    private var directHeaderButton: some View {
        let otherMember = convo.otherMember(myDID: myDID)
        Button {
            if let did = otherMember?.did {
                selectedAuthorDID = IdentifiableString(did)
            }
        } label: {
            VStack(spacing: 0) {
                Text(otherMember?.displayNameOrHandle ?? "")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if let otherPronouns {
                    Text(otherPronouns)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .buttonStyle(.plain)
    }

    /// 1:1 DM の相手の代名詞をプロフィールから読む（失敗しても表示しないだけ）
    private func loadOtherPronouns() async {
        guard let did = convo.otherMember(myDID: myDID)?.did,
              let profile = try? await GraphService(client: authVM.client).getProfile(actor: did) else { return }
        otherPronouns = Pronouns.display(profile.pronouns, viewer: profile.viewer)
    }

    @ViewBuilder
    private var groupHeaderButton: some View {
        Button { showGroupSettings = true } label: {
        VStack(spacing: 1) {
            HStack(spacing: 4) {
                if convo.isLocked {
                    Image(systemName: convo.groupConvo?.lockStatus == "locked-permanently" ? "lock.fill" : "lock")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(convo.groupConvo?.name ?? "")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
            }
            if let group = convo.groupConvo {
                Text(String(localized: "dm.group.memberCount \(group.memberCount)"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        VStack(spacing: 0) {
            // 返信プレビュー
            if let reply = replyTarget {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.blue)
                        .frame(width: 3)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(String(localized: "dm.reply.replyingTo"))
                                .fontWeight(.semibold)
                            if isGroup, let did = reply.senderDID {
                                Text(members.resolveName(did: did))
                                    .lineLimit(1)
                            }
                        }
                        .font(.caption2)
                        .foregroundStyle(.blue)
                        Text(reply.preview)
                            .font(.caption)
                            .lineLimit(2)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        replyTarget = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
            }

            HStack(alignment: .bottom, spacing: 8) {
                #if targetEnvironment(macCatalyst)
                CatalystChatTextEditor(text: $messageText, onSubmit: { performSend() })
                    .frame(minHeight: 32, maxHeight: 120)
                    .padding(.vertical, 4)
                #else
                TextField(String(localized: "dm.messageInputPlaceholder"), text: $messageText, axis: .vertical)
                    .font(AppSettings.shared.fontSize.bodyFont)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...5)
                    .focused($isInputFocused)
                    .padding(.vertical, 8)
                #endif

                Button {
                    performSend()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.secondary : Color.blue)
                        .font(.title3)
                }
                .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel?.isSending == true)
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 12)
        }
        .padding(.bottom, evacuationVM?.bannerVisible == true ? 56 : 0)
        .animation(.easeInOut(duration: 0.3), value: evacuationVM?.bannerVisible)
        .background(.bar)
    }

    // MARK: - Send

    private func performSend() {
        let text = messageText
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let replyMessageId = replyTarget?.messageId
        isInputFocused = false
        messageText = ""
        replyTarget = nil
        Task {
            await viewModel?.sendMessage(text: text, replyToMessageId: replyMessageId)
            isInputFocused = true
        }
    }

    // MARK: - Locked Notice

    private var lockedNotice: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.fill")
                .font(.caption)
            Text(convo.groupConvo?.lockStatus == "locked-permanently"
                 ? String(localized: "dm.group.lockedPermanently")
                 : String(localized: "dm.group.locked"))
                .font(.caption)
                .italic()
        }
        .foregroundStyle(.secondary)
        .padding(.vertical, 12)
        .padding(.bottom, evacuationVM?.bannerVisible == true ? 56 : 0)
        .animation(.easeInOut(duration: 0.3), value: evacuationVM?.bannerVisible)
        .frame(maxWidth: .infinity)
        .background(.bar)
    }

    // MARK: - Helpers

    /// 同一送信者の連続メッセージのうち先頭かどうか（送信者名は先頭のみ表示）
    private func isFirstOfSenderRun(_ messages: [ChatMessageViewOrDeleted], at index: Int) -> Bool {
        guard index > 0, let current = senderDID(messages[index]) else { return true }
        return senderDID(messages[index - 1]) != current
    }

    private func senderDID(_ msg: ChatMessageViewOrDeleted) -> String? {
        switch msg {
        case .message(let m): return m.sender.did
        case .deleted(let d): return d.sender.did
        case .system: return nil
        }
    }

    private func messageID(_ msg: ChatMessageViewOrDeleted) -> String {
        switch msg {
        case .message(let m): return m.id
        case .deleted(let d): return d.id
        case .system(let s): return s.id
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        guard let last = viewModel?.messages.last else { return }
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(messageID(last), anchor: .bottom)
        }
    }
}

// MARK: - ReplyTargetSelection（返信先選択の中間データ）

struct ReplyTargetSelection {
    let messageId: String
    let preview: String
    let isDeleted: Bool
    var senderDID: String? = nil
}

// MARK: - SystemMessageBubbleView（システムメッセージ表示）

struct SystemMessageBubbleView: View {
    let message: SystemMessageView
    let members: [ChatMember]

    var body: some View {
        Text(message.data.displayText(members: members))
            .font(.caption)
            .foregroundStyle(.secondary)
            .italic()
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - MessageBubbleView

/// リアクション絵文字のプリセット（デスクトップ版と同じ6種）
private let reactionPresets = ["❤️", "👍", "😂", "😮", "😭", "🎉"]

struct MessageBubbleView: View {
    let message: ChatMessageViewOrDeleted
    let myDID: String
    let isGroup: Bool
    let members: [ChatMember]
    var showsSenderName: Bool = true
    var onTapSender: ((String) -> Void)? = nil
    let onDelete: (String) -> Void
    let onReaction: (String, String) -> Void  // (messageId, emoji)
    var onReply: ((ReplyTargetSelection) -> Void)? = nil
    var onTapReplyTarget: ((String) -> Void)? = nil  // scroll to messageId

    @State private var showEmojiPicker = false

    private var isMine: Bool {
        switch message {
        case .message(let m): return m.sender.did == myDID
        case .deleted(let d): return d.sender.did == myDID
        case .system: return false
        }
    }

    /// グループ内の送信者 DID（自分以外・連続投稿の先頭のみ）
    private var senderDID: String? {
        guard isGroup, !isMine, showsSenderName else { return nil }
        switch message {
        case .message(let m): return m.sender.did
        case .deleted(let d): return d.sender.did
        case .system: return nil
        }
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            if isMine { Spacer(minLength: 40) }
            VStack(alignment: isMine ? .trailing : .leading, spacing: 2) {
                // グループ会話では送信者名を表示（自分以外）。タップでプロフィールへ
                if let did = senderDID {
                    Button {
                        onTapSender?(did)
                    } label: {
                        Text(members.resolveName(did: did))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 4)
                }
                bubbleContent
                    .contextMenu {
                        if case .message(let m) = message {
                            // リアクション追加
                            Button {
                                showEmojiPicker = true
                            } label: {
                                Label(String(localized: "dm.addReaction"), systemImage: "face.smiling")
                            }
                            // 返信
                            if let onReply {
                                Button {
                                    onReply(ReplyTargetSelection(
                                        messageId: m.id,
                                        preview: m.text,
                                        isDeleted: false,
                                        senderDID: m.sender.did
                                    ))
                                } label: {
                                    Label(String(localized: "dm.reply.action"), systemImage: "arrowshape.turn.up.left")
                                }
                            }
                            // ハッシュタグ（このタグで投稿 / タグをコピー）
                            HashtagMenuItems(tags: Hashtags.tags(facets: m.facets, text: m.text))
                            Divider()
                            if isMine {
                                Button(role: .destructive) {
                                    onDelete(m.id)
                                } label: {
                                    Label(String(localized: "dm.deleteMessage"), systemImage: "trash")
                                }
                            }
                        }
                    }
                    .popover(isPresented: $showEmojiPicker) {
                        if case .message(let m) = message {
                            EmojiPickerView(
                                messageId: m.id,
                                myDID: myDID,
                                reactions: m.reactions ?? [],
                                onSelect: { emoji in
                                    showEmojiPicker = false
                                    onReaction(m.id, emoji)
                                }
                            )
                            .presentationCompactAdaptation(.popover)
                        }
                    }
            }
            if !isMine { Spacer(minLength: 40) }
        }
    }

    @ViewBuilder
    private var bubbleContent: some View {
        switch message {
        case .message(let m):
            VStack(alignment: isMine ? .trailing : .leading, spacing: 4) {
                VStack(alignment: .leading, spacing: 4) {
                    // 返信先チップ
                    if let replyTo = m.replyTo {
                        Button {
                            onTapReplyTarget?(replyTo.messageId)
                        } label: {
                            HStack(spacing: 4) {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(isMine ? Color.white.opacity(0.5) : Color.secondary.opacity(0.4))
                                    .frame(width: 2)
                                VStack(alignment: .leading, spacing: 1) {
                                    HStack(spacing: 4) {
                                        Text(String(localized: "dm.reply.replyingTo"))
                                            .fontWeight(.medium)
                                        if isGroup {
                                            Text(members.resolveName(did: replyTo.senderDID))
                                                .lineLimit(1)
                                        }
                                    }
                                    .font(.caption2)
                                    if replyTo.isDeleted {
                                        Text(String(localized: "dm.deletedMessage"))
                                            .font(.caption2)
                                            .italic()
                                    } else if let preview = replyTo.preview, !preview.isEmpty {
                                        Text(preview)
                                            .font(.caption2)
                                            .lineLimit(2)
                                    }
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .foregroundStyle(isMine ? .white.opacity(0.8) : .secondary)
                        }
                        .buttonStyle(.plain)
                    }

                    RichTextView(text: richText(for: m), textColor: isMine ? .white : .label)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)

                    // JoinLink embed 表示
                    if case .joinLink(let embedData) = m.embed {
                        JoinLinkEmbedView(embed: embedData)
                            .padding(.horizontal, 8)
                            .padding(.bottom, 8)
                    }
                }
                .background(isMine ? Color.blue : Color(.systemGray5))
                .foregroundStyle(isMine ? .white : .primary)
                .tint(isMine ? .white : .accentColor)
                .environment(\.openURL, OpenURLAction { url in
                    if url.scheme == "kazahana" {
                        NotificationCenter.default.post(
                            name: .kazahanaDeepLink,
                            object: nil,
                            userInfo: ["url": url]
                        )
                        return .handled
                    }
                    // bsky.app/chat/{code} を kazahana://chat/{code} に変換
                    if url.host == "bsky.app",
                       url.pathComponents.count >= 3,
                       url.pathComponents[1] == "chat" {
                        let code = url.pathComponents[2]
                        if let deepURL = URL(string: "kazahana://chat/\(code)") {
                            NotificationCenter.default.post(
                                name: .kazahanaDeepLink,
                                object: nil,
                                userInfo: ["url": deepURL]
                            )
                            return .handled
                        }
                    }
                    return .systemAction
                })
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // リアクション表示
                if let reactions = m.reactions, !reactions.isEmpty {
                    ReactionSummaryView(
                        reactions: reactions,
                        myDID: myDID,
                        isMine: isMine,
                        onTap: { emoji in onReaction(m.id, emoji) }
                    )
                }

                if let date = m.sentDate {
                    Text(date, style: .time)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }
            }

        case .deleted:
            Text(String(localized: "dm.deletedMessage"))
                .font(.subheadline)
                .italic()
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 16))

        case .system:
            EmptyView() // SystemMessageBubbleView で別途描画
        }
    }

    /// facets がある場合はリッチテキスト、なければ URL/ハッシュタグを自動検出してリッチテキスト化
    private func richText(for m: ChatMessageView) -> AttributedString {
        var result: AttributedString
        if let facets = m.facets, !facets.isEmpty {
            result = RichTextParser.attributedString(text: m.text, facets: facets)
        } else {
            // サーバーが facets を返さない場合はクライアント側で自動検出
            let detected = RichTextParser.detectFacets(in: m.text)
            if detected.isEmpty { return AttributedString(m.text) }
            let builtFacets = RichTextParser.buildFacets(from: detected.filter {
                if case .mention = $0.kind { return false } // DID 未解決メンションは除外
                return true
            })
            result = RichTextParser.attributedString(text: m.text, facets: builtFacets.isEmpty ? nil : builtFacets)
        }
        // 自分の吹き出し（青背景）ではリンクが埋もれるため白＋下線に変更
        if isMine {
            for run in result.runs where run.link != nil {
                let range = run.range
                result[range].foregroundColor = .white
                result[range].underlineStyle = .single
            }
        }
        return result
    }
}

// MARK: - ReactionSummaryView（リアクション一覧）

struct ReactionSummaryView: View {
    let reactions: [ChatReaction]
    let myDID: String
    let isMine: Bool
    let onTap: (String) -> Void

    /// 絵文字ごとに集計 → [(emoji, count, isMine)]
    private var grouped: [(emoji: String, count: Int, mine: Bool)] {
        var map: [String: (count: Int, mine: Bool)] = [:]
        for r in reactions {
            let existing = map[r.value]
            let isMyReaction = r.sender.did == myDID
            map[r.value] = (
                count: (existing?.count ?? 0) + 1,
                mine: (existing?.mine ?? false) || isMyReaction
            )
        }
        // 出現順を維持するため reactions の順序を使用
        var seen = Set<String>()
        var result: [(emoji: String, count: Int, mine: Bool)] = []
        for r in reactions {
            if seen.insert(r.value).inserted, let entry = map[r.value] {
                result.append((emoji: r.value, count: entry.count, mine: entry.mine))
            }
        }
        return result
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(grouped, id: \.emoji) { item in
                Button {
                    onTap(item.emoji)
                } label: {
                    HStack(spacing: 2) {
                        Text(item.emoji)
                            .font(.caption)
                        if item.count > 1 {
                            Text("\(item.count)")
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundStyle(item.mine ? .white : .primary)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(item.mine ? Color.blue.opacity(0.8) : Color(.systemGray5))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - EmojiPickerView（絵文字選択ポップオーバー）

struct EmojiPickerView: View {
    let messageId: String
    let myDID: String
    let reactions: [ChatReaction]
    let onSelect: (String) -> Void

    /// 自分が既に付けているリアクション
    private var myReactions: Set<String> {
        Set(reactions.filter { $0.sender.did == myDID }.map(\.value))
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(reactionPresets, id: \.self) { emoji in
                let isSelected = myReactions.contains(emoji)
                Button {
                    onSelect(emoji)
                } label: {
                    Text(emoji)
                        .font(.title2)
                        .padding(8)
                        .background(isSelected ? Color.blue.opacity(0.2) : Color.clear)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
}

// MARK: - Catalyst 用チャット入力（Enter で送信 / Shift+Enter で改行）

#if targetEnvironment(macCatalyst)
import UIKit

struct CatalystChatTextEditor: UIViewRepresentable {
    @Binding var text: String
    var onSubmit: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> ChatSubmitTextView {
        let tv = ChatSubmitTextView()
        tv.delegate = context.coordinator
        tv.onSubmit = onSubmit
        tv.font = AppSettings.shared.fontSize.uiFont
        tv.backgroundColor = .secondarySystemBackground
        tv.layer.cornerRadius = 8
        tv.textContainerInset = UIEdgeInsets(top: 6, left: 4, bottom: 6, right: 4)
        tv.isScrollEnabled = true
        tv.text = text
        return tv
    }

    func updateUIView(_ uiView: ChatSubmitTextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        uiView.font = AppSettings.shared.fontSize.uiFont
    }

    class Coordinator: NSObject, UITextViewDelegate {
        var parent: CatalystChatTextEditor

        init(_ parent: CatalystChatTextEditor) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }
    }

    /// Enter で改行、Shift+Enter で送信する UITextView サブクラス
    class ChatSubmitTextView: UITextView {
        var onSubmit: (() -> Void)?

        private lazy var shiftReturnCommand: UIKeyCommand = {
            UIKeyCommand(
                input: "\r",
                modifierFlags: .shift,
                action: #selector(handleShiftReturn)
            )
        }()

        override var keyCommands: [UIKeyCommand]? {
            return [shiftReturnCommand] + (super.keyCommands ?? [])
        }

        @objc private func handleShiftReturn() {
            onSubmit?()
        }
    }
}
#endif
