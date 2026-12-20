// Profile.swift
// kazahana-ios
// プロフィール関連モデル

import Foundation

// MARK: - 認証ステータス

struct VerificationState: Codable {
    let verifiedStatus: String?
    let trustedVerifierStatus: String?
}

// MARK: - 基本プロフィール（投稿カード等で使用）

struct ProfileViewBasic: Codable {
    let did: String
    let handle: String
    let displayName: String?
    let avatar: String?
    let viewer: ActorViewerState?
    let labels: [ContentLabel]?
    let createdAt: String?
    let verification: VerificationState?
    /// 代名詞（app.bsky.actor.profile の pronouns、自由記述）
    var pronouns: String? = nil

    /// 表示名（displayName があればそちら、なければ handle）
    var displayNameOrHandle: String {
        let name = displayName ?? ""
        return name.isEmpty ? handle : name
    }
}

// MARK: - 詳細プロフィール（プロフィール画面で使用）

struct ProfileView: Codable {
    let did: String
    let handle: String
    let displayName: String?
    let description: String?
    let avatar: String?
    let banner: String?
    let followersCount: Int?
    let followsCount: Int?
    let postsCount: Int?
    let viewer: ActorViewerState?
    let labels: [ContentLabel]?
    let createdAt: String?
    let pinnedPost: PinnedPost?
    let verification: VerificationState?
    /// 代名詞（app.bsky.actor.profile の pronouns、自由記述）
    var pronouns: String? = nil
    /// プロフィールリンク（app.bsky.actor.link、表示順）
    var links: [ProfileLinkView]? = nil

    var displayNameOrHandle: String {
        let name = displayName ?? ""
        return name.isEmpty ? handle : name
    }
}

/// プロフィールリンク（app.bsky.actor.defs#profileLinkView）
struct ProfileLinkView: Codable {
    let uri: String
    let cid: String?
    let url: String
    let title: String?
    let icon: String?
    let labels: [ContentLabel]?
}

/// ピン留め投稿への参照
struct PinnedPost: Codable {
    let uri: String
}

// MARK: - アクター間の関係

struct ActorViewerState: Codable {
    let muted: Bool?
    let blockedBy: Bool?
    let blocking: String?
    let following: String?
    let followedBy: String?
}
