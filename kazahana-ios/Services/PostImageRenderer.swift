// PostImageRenderer.swift
// kazahana-ios
// 投稿を 1 枚の画像（カード）として描画し、写真に保存またはクリップボードへコピーする
//
// 公式 social-app の「Share a post as an image」、Desktop 版 `src/lib/postImage.ts` に相当。
// ImageRenderer は AsyncImage を描画できないため、画像は先に読み込んでから描画する。

import Photos
import SwiftUI
import UIKit

// MARK: - 描画する内容

/// 投稿の埋め込みから、カードに描く要素を取り出したもの（画像の読み込み前）
struct PostImageSources: Equatable {
    /// 描画する画像の URL（最大 4 枚。動画はサムネイル 1 枚）
    var imageURLs: [String] = []
    /// 4 枚を超えた分の枚数（「+N」で示す）
    var extraImageCount = 0
    var isVideo = false
    var linkTitle: String? = nil
    var linkHost: String? = nil
    var linkThumbURL: String? = nil
    var quoteAuthorName: String? = nil
    var quoteHandle: String? = nil
    var quoteText: String? = nil

    static let maxImages = 4

    /// - Parameter hideMedia: モデレーションでぼかされるメディア（画像・動画・リンクのサムネイル）を描かない
    init(embed: PostEmbed?, hideMedia: Bool) {
        guard let embed else { return }
        switch embed {
        case .images, .gallery, .video, .external:
            applyMedia(embed, hideMedia: hideMedia)
        case .record(let record):
            applyQuote(record)
        case .recordWithMedia(let rwm):
            if let media = rwm.media { applyMedia(media, hideMedia: hideMedia) }
            applyQuote(rwm.record)
        case .unknown:
            break
        }
    }

    private mutating func applyMedia(_ media: PostEmbed, hideMedia: Bool) {
        switch media {
        case .images(let imgs):
            setImages(imgs.images, hideMedia: hideMedia)
        case .gallery(let gallery):
            setImages(gallery.items, hideMedia: hideMedia)
        case .video(let video):
            guard !hideMedia else { return }
            isVideo = true
            if let thumbnail = video.thumbnail { imageURLs = [thumbnail] }
        case .external(let ext):
            let title = ext.external.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let host = URL(string: ext.external.uri)?.host
            linkHost = host
            linkTitle = title.isEmpty ? host : title
            if !hideMedia { linkThumbURL = ext.external.thumb }
        default:
            break
        }
    }

    private mutating func setImages(_ images: [EmbedImageView], hideMedia: Bool) {
        guard !hideMedia else { return }
        imageURLs = images.prefix(Self.maxImages).map(\.thumb)
        extraImageCount = max(0, images.count - Self.maxImages)
    }

    private mutating func applyQuote(_ record: EmbedRecord) {
        guard let view = record.record, let author = view.author else { return }
        quoteAuthorName = author.displayNameOrHandle
        quoteHandle = author.handle
        quoteText = view.value?.text ?? ""
    }
}

/// 画像を読み込み終えた、カードの描画内容
struct PostImageContent {
    let authorName: String
    let handle: String
    let avatar: UIImage?
    let text: String
    let dateText: String
    let sources: PostImageSources
    let images: [UIImage]
    let linkThumb: UIImage?
}

// MARK: - 描画・保存・コピー

enum PostImageRenderer {

    static let cardWidth: CGFloat = 390

    /// 投稿の日時（端末の地域設定の日付 + 時刻）
    static func dateText(from iso: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: iso) ?? ISO8601DateFormatter().date(from: iso) else { return "" }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    private static func loadImage(_ urlString: String?) async -> UIImage? {
        guard let urlString, let url = URL(string: urlString),
              let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return UIImage(data: data)
    }

    /// 描画に使う画像を読み込む（読めなかった画像は描かない）
    static func loadContent(post: PostView, hideMedia: Bool) async -> PostImageContent {
        let sources = PostImageSources(embed: post.embed, hideMedia: hideMedia)
        async let avatar = loadImage(post.author.avatar)
        async let linkThumb = loadImage(sources.linkThumbURL)
        let images = await withTaskGroup(of: (Int, UIImage?).self) { group -> [UIImage] in
            for (index, url) in sources.imageURLs.enumerated() {
                group.addTask { (index, await loadImage(url)) }
            }
            var loaded: [(Int, UIImage)] = []
            for await (index, image) in group {
                if let image { loaded.append((index, image)) }
            }
            return loaded.sorted { $0.0 < $1.0 }.map(\.1)
        }
        return PostImageContent(
            authorName: post.author.displayNameOrHandle,
            handle: post.author.handle,
            avatar: await avatar,
            text: post.record.text,
            dateText: dateText(from: post.indexedAt),
            sources: sources,
            images: images,
            linkThumb: await linkThumb
        )
    }

    @MainActor
    static func render(content: PostImageContent, colorScheme: ColorScheme) -> UIImage? {
        let renderer = ImageRenderer(
            content: PostImageCardView(content: content, isDark: colorScheme == .dark)
                .environment(\.colorScheme, colorScheme)
        )
        renderer.scale = 3
        renderer.proposedSize = ProposedViewSize(width: cardWidth, height: nil)
        return renderer.uiImage
    }

    @MainActor
    static func makeImage(post: PostView, hideMedia: Bool, colorScheme: ColorScheme) async -> UIImage? {
        let content = await loadContent(post: post, hideMedia: hideMedia)
        return render(content: content, colorScheme: colorScheme)
    }

    /// 投稿カードの画像を写真に保存する
    @MainActor
    static func saveToPhotos(post: PostView, hideMedia: Bool, colorScheme: ColorScheme) async -> Bool {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return false }
        guard let image = await makeImage(post: post, hideMedia: hideMedia, colorScheme: colorScheme),
              let data = image.pngData() else { return false }
        return await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: data, options: nil)
            }, completionHandler: { success, _ in
                continuation.resume(returning: success)
            })
        }
    }

    /// 投稿カードの画像をクリップボードへコピーする
    @MainActor
    static func copyToPasteboard(post: PostView, hideMedia: Bool, colorScheme: ColorScheme) async -> Bool {
        guard let image = await makeImage(post: post, hideMedia: hideMedia, colorScheme: colorScheme) else { return false }
        UIPasteboard.general.image = image
        return true
    }
}

// MARK: - カードの見た目

struct PostImageCardView: View {
    let content: PostImageContent
    let isDark: Bool

    private var background: Color { isDark ? Color(red: 0.09, green: 0.10, blue: 0.12) : .white }
    private var primary: Color { isDark ? .white : Color(red: 0.07, green: 0.09, blue: 0.11) }
    private var secondary: Color { isDark ? Color(white: 0.65) : Color(white: 0.42) }
    private var border: Color { isDark ? Color(white: 0.28) : Color(white: 0.85) }
    private var placeholder: Color { isDark ? Color(white: 0.22) : Color(white: 0.90) }

    private let contentWidth = PostImageRenderer.cardWidth - 32

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header

            if !content.text.isEmpty {
                Text(content.text)
                    .font(.system(size: 16))
                    .foregroundStyle(primary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !content.images.isEmpty {
                imageGrid
            }

            if let title = content.sources.linkTitle {
                linkCard(title: title)
            }

            if let quoteName = content.sources.quoteAuthorName {
                quoteCard(name: quoteName)
            }

            Text(content.dateText)
                .font(.system(size: 12))
                .foregroundStyle(secondary)
        }
        .padding(16)
        .frame(width: PostImageRenderer.cardWidth, alignment: .leading)
        .background(background)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Group {
                if let avatar = content.avatar {
                    Image(uiImage: avatar).resizable().scaledToFill()
                } else {
                    placeholder
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 1) {
                Text(content.authorName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(primary)
                    .lineLimit(1)
                Text("@\(content.handle)")
                    .font(.system(size: 13))
                    .foregroundStyle(secondary)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private var imageGrid: some View {
        let images = content.images
        let gap: CGFloat = 4
        Group {
            if images.count == 1 {
                let image = images[0]
                let ratio = image.size.width > 0 ? image.size.height / image.size.width : 1
                tile(image, width: contentWidth, height: min(contentWidth * ratio, contentWidth * 1.4))
            } else {
                let cell = (contentWidth - gap) / 2
                let rows = stride(from: 0, to: images.count, by: 2).map { Array(images[$0..<min($0 + 2, images.count)]) }
                VStack(spacing: gap) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                        HStack(spacing: gap) {
                            ForEach(Array(row.enumerated()), id: \.offset) { _, image in
                                tile(image, width: row.count == 1 ? contentWidth : cell, height: cell * 0.75)
                            }
                        }
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: .center) {
            if content.sources.isVideo {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.white, .black.opacity(0.55))
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if content.sources.extraImageCount > 0 {
                Text("+\(content.sources.extraImageCount)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.black.opacity(0.6), in: Capsule())
                    .padding(8)
            }
        }
    }

    private func tile(_ image: UIImage, width: CGFloat, height: CGFloat) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: height)
            .clipped()
    }

    private func linkCard(title: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let thumb = content.linkThumb {
                tile(thumb, width: contentWidth, height: contentWidth * 0.52)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(primary)
                    .lineLimit(2)
                if let host = content.sources.linkHost {
                    Text(host)
                        .font(.system(size: 12))
                        .foregroundStyle(secondary)
                        .lineLimit(1)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(border, lineWidth: 1))
    }

    private func quoteCard(name: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(primary)
                    .lineLimit(1)
                if let handle = content.sources.quoteHandle {
                    Text("@\(handle)")
                        .font(.system(size: 12))
                        .foregroundStyle(secondary)
                        .lineLimit(1)
                }
            }
            if let text = content.sources.quoteText, !text.isEmpty {
                Text(text)
                    .font(.system(size: 14))
                    .foregroundStyle(primary)
                    .lineLimit(6)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(border, lineWidth: 1))
    }
}
