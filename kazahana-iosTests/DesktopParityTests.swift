//
//  DesktopParityTests.swift
//  kazahana-iosTests
//
//  Desktop v3.6.3 / v3.6.4 parity 対応（kazahana#38）の判定ロジック
//

import Foundation
import SwiftUI
import Testing
import UIKit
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

@MainActor
struct PostImageSourcesTests {

    private func embed(_ json: String) throws -> PostEmbed {
        try decode(PostEmbed.self, json)
    }

    private let sixImages = """
    { "$type": "app.bsky.embed.gallery#view", "items": [
      \((1...6).map { #"{ "thumbnail": "https://cdn.example/t\#($0)", "fullsize": "https://cdn.example/f\#($0)", "alt": "" }"# }.joined(separator: ","))
    ] }
    """

    @Test func 画像は4枚までで残りは枚数で示す() throws {
        let sources = PostImageSources(embed: try embed(sixImages), hideMedia: false)
        #expect(sources.imageURLs == (1...4).map { "https://cdn.example/t\($0)" })
        #expect(sources.extraImageCount == 2)
        #expect(sources.isVideo == false)
    }

    @Test func ぼかされるメディアは描かない() throws {
        let sources = PostImageSources(embed: try embed(sixImages), hideMedia: true)
        #expect(sources.imageURLs.isEmpty)
        #expect(sources.extraImageCount == 0)
    }

    @Test func 動画はサムネイル1枚() throws {
        let json = #"{ "$type": "app.bsky.embed.video#view", "playlist": "https://video.example/p.m3u8", "thumbnail": "https://video.example/t.jpg" }"#
        let sources = PostImageSources(embed: try embed(json), hideMedia: false)
        #expect(sources.isVideo)
        #expect(sources.imageURLs == ["https://video.example/t.jpg"])
        #expect(PostImageSources(embed: try embed(json), hideMedia: true).isVideo == false)
    }

    @Test func リンクカードはタイトルとホスト名を使いぼかし時はサムネイルを省く() throws {
        let json = #"{ "$type": "app.bsky.embed.external#view", "external": { "uri": "https://example.com/a", "title": "Title", "thumb": "https://cdn.example/x" } }"#
        let shown = PostImageSources(embed: try embed(json), hideMedia: false)
        #expect(shown.linkTitle == "Title")
        #expect(shown.linkHost == "example.com")
        #expect(shown.linkThumbURL == "https://cdn.example/x")
        #expect(PostImageSources(embed: try embed(json), hideMedia: true).linkThumbURL == nil)
    }

    @Test func 引用は著者と本文を取り出す() throws {
        let json = """
        { "$type": "app.bsky.embed.record#view", "record": {
          "$type": "app.bsky.embed.record#viewRecord", "uri": "at://did:plc:bob/app.bsky.feed.post/1", "cid": "bafy",
          "author": { "did": "did:plc:bob", "handle": "bob.bsky.social", "displayName": "Bob" },
          "value": { "text": "quoted text" }, "indexedAt": "2026-12-20T00:00:00.000Z" } }
        """
        let sources = PostImageSources(embed: try embed(json), hideMedia: false)
        #expect(sources.quoteAuthorName == "Bob")
        #expect(sources.quoteHandle == "bob.bsky.social")
        #expect(sources.quoteText == "quoted text")
    }

    @Test func 埋め込みが無ければ何も描かない() {
        #expect(PostImageSources(embed: nil, hideMedia: false) == PostImageSources(embed: nil, hideMedia: true))
    }
}

@MainActor
struct PostImageRenderTests {

    private func solid(_ color: UIColor, _ size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { ctx in
            color.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// カードを実際に描画し、幅が固定で高さが内容に応じて伸びることを確かめる。
    /// 環境変数 POST_IMAGE_DUMP_DIR があれば PNG を書き出す（目視確認用）
    @Test(arguments: [ColorScheme.light, ColorScheme.dark])
    func カードを描画する(scheme: ColorScheme) throws {
        var sources = PostImageSources(embed: nil, hideMedia: false)
        sources.extraImageCount = 2
        sources.linkTitle = "リンクカードのタイトル"
        sources.linkHost = "example.com"
        sources.quoteAuthorName = "Bob"
        sources.quoteHandle = "bob.bsky.social"
        sources.quoteText = "引用された投稿の本文です。"
        let content = PostImageContent(
            authorName: "Alice Liddell",
            handle: "alice.bsky.social",
            avatar: solid(.systemTeal, CGSize(width: 80, height: 80)),
            text: "投稿を画像として保存するテストです。\n2 行目 #kazahana https://example.com",
            dateText: PostImageRenderer.dateText(from: "2026-12-20T03:04:05.000Z"),
            sources: sources,
            images: [.systemRed, .systemGreen, .systemBlue, .systemOrange].map { solid($0, CGSize(width: 400, height: 300)) },
            linkThumb: solid(.systemPurple, CGSize(width: 600, height: 315))
        )
        let image = try #require(PostImageRenderer.render(content: content, colorScheme: scheme))
        #expect(image.size.width == PostImageRenderer.cardWidth)
        #expect(image.size.height > 400)

        let textOnly = PostImageContent(
            authorName: "Alice", handle: "alice.bsky.social", avatar: nil, text: "短い投稿",
            dateText: "", sources: PostImageSources(embed: nil, hideMedia: false), images: [], linkThumb: nil
        )
        let small = try #require(PostImageRenderer.render(content: textOnly, colorScheme: scheme))
        #expect(small.size.height < image.size.height)

        if let dir = ProcessInfo.processInfo.environment["POST_IMAGE_DUMP_DIR"] {
            let name = scheme == .dark ? "card-dark.png" : "card-light.png"
            try image.pngData()?.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name))
        }
    }
}

@MainActor
struct HashtagsTests {

    private func tagFacet(_ tag: String) -> Facet {
        Facet(index: ByteSlice(byteStart: 0, byteEnd: 1),
              features: [FacetFeature(type: "app.bsky.richtext.facet#tag", did: nil, uri: nil, tag: tag)])
    }

    @Test func facetsのタグを出現順に返す() {
        #expect(Hashtags.tags(facets: [tagFacet("kazahana"), tagFacet("Bluesky")], text: "") == ["kazahana", "Bluesky"])
    }

    @Test func 大文字小文字だけが違うタグは先頭を残す() {
        #expect(Hashtags.tags(facets: [tagFacet("Swift"), tagFacet("swift"), tagFacet("iOS")], text: "") == ["Swift", "iOS"])
    }

    @Test func facetsが無ければ本文から検出する() {
        #expect(Hashtags.tags(facets: nil, text: "こんにちは #風花 と #kazahana") == ["風花", "kazahana"])
        #expect(Hashtags.tags(facets: nil, text: "タグなし").isEmpty)
    }

    @Test func メニューに出すのは10件まで() {
        let facets = (1...15).map { tagFacet("tag\($0)") }
        #expect(Hashtags.tags(facets: facets, text: "").count == 10)
    }

    @Test func 投稿作成のディープリンクは既存の処理で読める形になる() throws {
        let url = try #require(Hashtags.composeURL(tag: "風花"))
        #expect(url.scheme == "kazahana")
        #expect(url.host == "compose")
        let text = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "text" }?.value
        #expect(text == "#風花 ")
    }
}
