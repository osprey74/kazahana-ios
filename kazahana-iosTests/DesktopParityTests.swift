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
