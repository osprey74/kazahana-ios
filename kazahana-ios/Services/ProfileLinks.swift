// ProfileLinks.swift
// kazahana-ios
// プロフィールリンク（app.bsky.actor.link）と代名詞の表示用ロジック（表示のみ）
//
// リンクの除外規則は social-app `src/features/profileLinks/record.ts`
// （MIT, Copyright Bluesky Social PBC）と Desktop 版 `src/lib/profileLinks.ts` に合わせている。
// AppView も同じ規則を適用するが、リンクのレコードはどのクライアントからも書けるため、
// クライアント側でも確かめる。

import Foundation

/// 表示用に整えたプロフィールリンク
struct ProfileLink: Identifiable, Equatable {
    let uri: String
    let url: URL
    /// タイトル。無ければ遷移先のホスト名
    let label: String
    let iconURL: URL?

    var id: String { uri }
}

enum ProfileLinks {
    static let maxLinks = 10
    static let maxTitleLength = 30

    /// 遷移先を隠す汎用の短縮 URL サービス（social-app `providers.ts` より）
    static let shortenerDomains: Set<String> = [
        "aceimg.in", "acel.me", "adf.ly", "bit.ly", "bitly.com", "bl.ink", "buff.ly",
        "clck.ru", "cutt.ly", "fc-lc.xyz", "goo.gl", "goto.now", "is.gd", "link2.fm",
        "ln.run", "lnk.ua", "lnkd.in", "n9.cl", "onlylinks.cc", "ow.ly", "psee.io",
        "rb.gy", "rebrand.ly", "rg.by", "s.id", "short.do", "short.gy", "shorten.as",
        "shorten.ee", "shorten.is", "shorten.so", "shorten.tv", "shorten.world",
        "shorter.me", "shortn.icu", "shorturl.at", "shorturl.lt", "shorturl.ly",
        "slicedrve.in", "slnt.to", "smarturl.lt", "smarturl.my", "sprl.me", "sw.run",
        "t.co", "t.ly", "tiny.cc", "tinyurl.com", "urlr.me", "v.gd", "vdey.in",
        "videy.at", "videy.lt", "videy.my", "x.gd", "zig.ht",
    ]

    static func isShortenerHost(_ host: String) -> Bool {
        shortenerDomains.contains { host == $0 || host.hasSuffix(".\($0)") }
    }

    /// 書記素単位で切り詰める（絵文字を途中で切らない）
    static func truncateTitle(_ title: String) -> String {
        guard title.count > maxTitleLength else { return title }
        return String(title.prefix(maxTitleLength)).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 表示するリンクを返す。
    /// - Parameter isHiddenByLabels: リンクのラベルで隠すべきかの判定。リンクのボタンには警告を出せないため、
    ///   ぼかし・非表示のどちらになるラベルでも表示しない
    static func visibleLinks(
        from views: [ProfileLinkView]?,
        isHiddenByLabels: ([ContentLabel]) -> Bool
    ) -> [ProfileLink] {
        guard let views else { return [] }
        var links: [ProfileLink] = []
        var seen = Set<String>()
        for view in views {
            if links.count >= maxLinks { break }
            // https のみ（http は途中で書き換えられる恐れがある）
            guard let url = URL(string: view.url),
                  url.scheme?.lowercased() == "https",
                  let host = url.host?.lowercased(), !host.isEmpty else { continue }
            let key = url.absoluteString
            if isShortenerHost(host) || seen.contains(key) { continue }
            if let labels = view.labels, !labels.isEmpty, isHiddenByLabels(labels) { continue }
            seen.insert(key)

            let title = truncateTitle((view.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
            let displayHost = host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
            links.append(ProfileLink(
                uri: view.uri,
                url: url,
                label: title.isEmpty ? displayHost : title,
                iconURL: view.icon.flatMap { URL(string: $0) }
            ))
        }
        return links
    }
}

enum Pronouns {
    /// 代名詞の表示文字列。空白のみ・未設定は nil
    static func display(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed
    }

    /// プロフィール画面・DM ヘッダー用。互いのどちらかがブロックしている場合は表示しない
    static func display(_ raw: String?, viewer: ActorViewerState?) -> String? {
        if viewer?.blocking != nil || viewer?.blockedBy == true { return nil }
        return display(raw)
    }
}
