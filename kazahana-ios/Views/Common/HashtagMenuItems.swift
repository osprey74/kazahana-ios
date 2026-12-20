// HashtagMenuItems.swift
// kazahana-ios
// 投稿・DM メッセージのメニューに足すハッシュタグの項目（このタグで投稿 / タグをコピー）
//
// 本文は SwiftUI の Text で描いておりタグ単位の長押しメニューを付けられないため、
// 既存のメニューの中に、本文に含まれるタグごとの項目を出す。

import SwiftUI

enum Hashtags {
    /// メニューに出すタグの上限
    static let maxTags = 10

    /// 本文に含まれるタグ（# なし）を出現順に返す。大文字小文字だけが違うタグは先頭を残す。
    /// facets にタグがあればそれを使い、無ければ本文から検出する（DM は facets が無いことがある）
    static func tags(facets: [Facet]?, text: String) -> [String] {
        var found = (facets ?? []).flatMap(\.features).compactMap(\.tag).filter { !$0.isEmpty }
        if found.isEmpty {
            found = RichTextParser.detectFacets(in: text).compactMap { facet in
                if case .tag(let tag) = facet.kind { return tag }
                return nil
            }
        }
        var seen = Set<String>()
        return Array(found.filter { seen.insert($0.lowercased()).inserted }.prefix(maxTags))
    }

    /// タグを入れた状態で投稿作成欄を開くディープリンク（kazahana://compose?text=#tag ）
    static func composeURL(tag: String) -> URL? {
        var components = URLComponents()
        components.scheme = "kazahana"
        components.host = "compose"
        components.queryItems = [URLQueryItem(name: "text", value: "#\(tag) ")]
        return components.url
    }
}

/// メニューの中に置く。タグが無ければ何も出さない
struct HashtagMenuItems: View {
    let tags: [String]

    var body: some View {
        if !tags.isEmpty {
            Divider()
            ForEach(tags, id: \.self) { tag in
                Menu {
                    Button {
                        guard let url = Hashtags.composeURL(tag: tag) else { return }
                        NotificationCenter.default.post(name: .kazahanaDeepLink, object: nil, userInfo: ["url": url])
                    } label: {
                        Label(String(localized: "post.postWithTag"), systemImage: "square.and.pencil")
                    }
                    Button {
                        UIPasteboard.general.string = "#\(tag)"
                    } label: {
                        Label(String(localized: "post.copyTag"), systemImage: "doc.on.doc")
                    }
                } label: {
                    Label("#\(tag)", systemImage: "number")
                }
            }
        }
    }
}
