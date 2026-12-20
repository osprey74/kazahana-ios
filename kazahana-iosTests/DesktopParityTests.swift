//
//  DesktopParityTests.swift
//  kazahana-iosTests
//
//  Desktop v3.6.3 / v3.6.4 parity 対応（kazahana#38）の判定ロジック
//

import Foundation
import Testing
@testable import kazahana

@MainActor
struct QuoteSortTests {

    @Test func APIに渡す値はtopとlatest() {
        #expect(QuoteSort.top.rawValue == "top")
        #expect(QuoteSort.latest.rawValue == "latest")
    }

    @Test func ページをまたいだ重複は先頭を残して除く() throws {
        let a = try decode(PostView.self, postViewJSON(uri: "at://did:plc:a/app.bsky.feed.post/1", text: "first"))
        let b = try decode(PostView.self, postViewJSON(uri: "at://did:plc:a/app.bsky.feed.post/2"))
        let aAgain = try decode(PostView.self, postViewJSON(uri: "at://did:plc:a/app.bsky.feed.post/1", text: "second"))
        let result = PostQuoteListView.deduplicated([a, b, aAgain])
        #expect(result.map(\.uri) == [a.uri, b.uri])
        #expect(result.first?.record.text == "first")
    }
}

@MainActor
struct VideoDurationTests {

    @Test func 十分ちょうどまでは通す() {
        #expect(ComposeView.exceedsMaxDuration(599.9) == false)
        #expect(ComposeView.exceedsMaxDuration(600) == false)
    }

    @Test func 十分を超えたら弾く() {
        #expect(ComposeView.exceedsMaxDuration(600.1) == true)
    }

    @Test func 長さを読めないときはサーバーに任せる() {
        #expect(ComposeView.exceedsMaxDuration(nil) == false)
        #expect(ComposeView.exceedsMaxDuration(.nan) == false)
        #expect(ComposeView.exceedsMaxDuration(.infinity) == false)
    }
}

@MainActor
struct WebProfileURLTests {

    @Test func ハンドルからURLを作る() {
        let url = ProfileHeaderView.webProfileURL(handle: "alice.bsky.social", did: "did:plc:alice")
        #expect(url?.absoluteString == "https://bsky.app/profile/alice.bsky.social")
    }

    @Test func 無効なハンドルのときはDIDを使う() {
        let url = ProfileHeaderView.webProfileURL(handle: "handle.invalid", did: "did:plc:alice")
        #expect(url?.absoluteString == "https://bsky.app/profile/did:plc:alice")
    }
}

@MainActor
struct PronounsTests {

    @Test func 前後の空白を除いて表示する() {
        #expect(Pronouns.display("  she/her ") == "she/her")
    }

    @Test func 未設定や空白のみは表示しない() {
        #expect(Pronouns.display(nil) == nil)
        #expect(Pronouns.display("   ") == nil)
    }

    @Test func どちらかがブロックしていれば表示しない() {
        let blocking = ActorViewerState(muted: nil, blockedBy: nil, blocking: "at://x", following: nil, followedBy: nil)
        let blockedBy = ActorViewerState(muted: nil, blockedBy: true, blocking: nil, following: nil, followedBy: nil)
        let normal = ActorViewerState(muted: nil, blockedBy: false, blocking: nil, following: nil, followedBy: nil)
        #expect(Pronouns.display("they/them", viewer: blocking) == nil)
        #expect(Pronouns.display("they/them", viewer: blockedBy) == nil)
        #expect(Pronouns.display("they/them", viewer: normal) == "they/them")
        #expect(Pronouns.display("they/them", viewer: nil) == "they/them")
    }

    @Test func プロフィールのJSONから代名詞とリンクを読む() throws {
        let profile = try decode(ProfileView.self, """
        {
          "did": "did:plc:alice", "handle": "alice.bsky.social", "pronouns": "she/her",
          "links": [{ "uri": "at://did:plc:alice/app.bsky.actor.link/1", "cid": "bafy", "url": "https://example.com/", "title": "Site" }]
        }
        """)
        #expect(profile.pronouns == "she/her")
        #expect(profile.links?.first?.title == "Site")
    }

    @Test func 代名詞とリンクが無いプロフィールも読める() throws {
        let profile = try decode(ProfileView.self, #"{ "did": "did:plc:alice", "handle": "alice.bsky.social" }"#)
        #expect(profile.pronouns == nil)
        #expect(profile.links == nil)
    }
}

@MainActor
struct ProfileLinksTests {

    private func view(_ n: Int, url: String, title: String? = nil, labels: [ContentLabel]? = nil) -> ProfileLinkView {
        ProfileLinkView(uri: "at://did:plc:alice/app.bsky.actor.link/\(n)", cid: nil, url: url, title: title, icon: nil, labels: labels)
    }

    private func visible(_ views: [ProfileLinkView], hidden: @escaping ([ContentLabel]) -> Bool = { _ in false }) -> [ProfileLink] {
        ProfileLinks.visibleLinks(from: views, isHiddenByLabels: hidden)
    }

    @Test func タイトルが無ければwwwを除いたホスト名を使う() {
        let links = visible([view(1, url: "https://www.example.com/me"), view(2, url: "https://github.com/alice", title: " GitHub ")])
        #expect(links.map(\.label) == ["example.com", "GitHub"])
    }

    @Test func httpsでないリンクと壊れたURLは表示しない() {
        let links = visible([view(1, url: "http://example.com/"), view(2, url: "not a url"), view(3, url: "https://example.org/")])
        #expect(links.map(\.label) == ["example.org"])
    }

    @Test func 短縮URLはサブドメインも含めて表示しない() {
        let links = visible([view(1, url: "https://bit.ly/abc"), view(2, url: "https://go.tinyurl.com/x"), view(3, url: "https://rabbit.ly/ok")])
        #expect(links.map(\.url.host) == ["rabbit.ly"])
    }

    @Test func 同じURLは先頭だけ表示する() {
        let links = visible([view(1, url: "https://example.com/a", title: "A"), view(2, url: "https://example.com/a", title: "B")])
        #expect(links.map(\.label) == ["A"])
    }

    @Test func 最大10件まで() {
        let links = visible((1...12).map { view($0, url: "https://example.com/\($0)") })
        #expect(links.count == 10)
    }

    @Test func タイトルは30文字で切る() {
        let links = visible([view(1, url: "https://example.com/", title: String(repeating: "あ", count: 40))])
        #expect(links.first?.label.count == 30)
    }

    @Test func ラベルで隠れるリンクは表示しない() {
        let label = ContentLabel(src: nil, uri: nil, val: "porn", cts: nil, neg: nil, cid: nil)
        let views = [view(1, url: "https://example.com/a", labels: [label]), view(2, url: "https://example.com/b")]
        #expect(visible(views, hidden: { _ in true }).map(\.uri) == [views[1].uri])
        #expect(visible(views, hidden: { _ in false }).count == 2)
    }
}

@MainActor
struct ConversationSearchTests {

    private let myDID = "did:plc:me"

    private func direct() throws -> ConvoView {
        try decode(ConvoView.self, """
        { "id": "c1", "rev": "1", "unreadCount": 0, "members": [
          { "did": "did:plc:me", "handle": "me.bsky.social", "displayName": "Me" },
          { "did": "did:plc:alice", "handle": "alice.bsky.social", "displayName": "Alice Liddell" } ] }
        """)
    }

    @Test func 相手の表示名とハンドルに大文字小文字を区別せず一致する() throws {
        let convo = try direct()
        #expect(convo.matches(query: "liddell", myDID: myDID))
        #expect(convo.matches(query: "ALICE.bsky", myDID: myDID))
        #expect(convo.matches(query: "bob", myDID: myDID) == false)
    }

    @Test func 自分の名前には一致しない() throws {
        #expect(try direct().matches(query: "me.bsky", myDID: myDID) == false)
    }

    @Test func 空の検索語はすべてに一致する() throws {
        #expect(try direct().matches(query: "  ", myDID: myDID))
    }
}
