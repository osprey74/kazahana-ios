# kazahana-ios 開発タスク・進捗記録

最終更新: 2026-12-22 (Desktop v3.6.4 との乖離確認、parity 対応 8 機能 + クイックリアクション変更を実装、画面確認済み。3.10.0 (build 35) は iOS / macOS とも公開済み（2026-12-22 確認）。v3.9.5 (build 34) は 2026-11-17 に iOS / macOS とも公開済み)

---

## 進捗サマリー

- Phase 1 (基盤構築): 5/5 ✅ 完了
- Phase 2 (コア機能): 8/8 ✅ 完了
- Phase 3 (通知・プロフィール・検索): 6/6 ✅ 完了
- Phase 3.5 (UX改善・バグ修正): 12/12 ✅ 完了
- Phase 4 (DM・モデレーション・設定): 28/28 ✅ 完了
- Phase 5 (BSAF・高度な機能): 5-A 完了（BSAF対応）、5-B 完了（スレッド投稿ペンディング）、5-C 完了（送受信共有）、5-F/Bot Badge 完了、5-D 一部削除（フィード/リストタブを削除）、5-E 完了（IAP登録・実装・審査通過）
- Phase 6 (UX補完・モデレーション強化): 自動メンション・DM リンク化・ハッシュタグ検索・ミュート/ブロック/リスト管理 完了
- Phase 7 (マルチアカウント): 7/7 ✅ 完了（v1.1.0）
- Phase 8 (standard.site 連携): 6/6 ✅ 完了（v2.3.0）
- Phase 9 (避難誘導補助): 全5フェーズ ✅ 完了（v3.2.0）
- Phase 10 (Bluesky v1.123 対応): 14/14 ✅ 完了（v3.3.0）
- Phase 11 (ウォーターマーク): 全機能 ✅ 完了（v2.0.2〜）
- Phase 12 (Standard Site 拡張リンクカード): 全機能 ✅ 完了（v3.0.0）
- Phase 13 (グループチャット・QR コード): 全機能 ✅ 完了（v3.4.0）
- Phase 14 (v3.5.0 機能): OGP charset 修正・チャット返信・引用タップ・返信先表示 ✅ 完了（v3.5.0）
- Phase 15 (v3.7.0 機能): v3.6.0 テスターフィードバック15件対応 ✅ 完了（v3.7.0）
- Phase 15 追加対応 (v3.7.1〜v3.7.3): テスターフィードバック追加対応 ✅ 完了（v3.7.3）
- Phase 16 (v3.8.0 機能): 動画ALTテキスト表示・OPスレッドバッジ・メンション通知修正 ✅ 完了（v3.8.0）
- Phase 17 (v3.8.1 機能): 被フォロー表示・グループチャット送信者表示（Desktop parity）✅ 完了（v3.8.1 公開済み 2026-10-11）
- Phase 18 (iPhone Duo 対応): 表示検証・フィードタブ帯／プロフィールタブ帯の修正 ✅ 完了（v3.9.0 iOS 版 公開済み 2026-10-13）
- リポジトリ整理 (2026-10-10): ShareExtension フォルダ整理・単体テストのビルド修正 ✅ 完了
- 単体テスト (2026-10-10): モデル・サービス層 91 件、テストで見つかった不具合 2 件を修正 ✅ 完了
- iPadOS 27 ウィンドウリサイズ対応 (2026-10-14 登録): 必須改修なし、任意対応 1 件・動作確認 3 件 ⬜ 未着手
- v3.9.1 バグ修正 (2026-10-17): 返信の root 修正・ディープリンク修正 ✅ 完了（3.9.1 (build 30) iOS / macOS とも公開済み）、新規作成リストの表示修正は v3.9.2 (build 31) で 2026-10-26 iOS / macOS とも公開済み、macOS スクロール時クラッシュは v3.9.4 で回避（リンク付き Text が原因の OS 不具合）
- v3.9.3 バグ修正 (2026-10-26): macOS 版のフィード並べ替え不具合を修正 ✅ 完了（3.9.3 (build 32) iOS / macOS とも公開済み）
- v3.9.4 バグ修正 (2026-10-26): macOS スクロール時クラッシュの回避・ハッシュタグ検索・返信シートの修正 ✅ 完了（3.9.4 (build 33) iOS / macOS とも 2026-10-28 公開済み）
- v3.9.5 メンテナンス (2026-11-15): プッシュ通知の接続設定をビルド設定ファイルから読む構成に変更 ✅ 完了、3.9.5 (build 34) iOS / macOS とも 2026-11-17 公開済み
- Desktop v3.6.3 / v3.6.4 parity (2026-12-20 登録): 8 機能 + クイックリアクション変更 ✅ 実装完了（9/9）、2026-12-20 iOS / macOS とも画面確認済み・main にマージ済み、3.10.0 (build 35) iOS / macOS とも公開済み（2026-12-22 確認、kazahana#38）
- App Store 準備: バージョン 1.1.0・Bundle ID 統一（Keychain/IAP/BGTask/CFBundleURLName）・プライバシーポリシー公開・審査用アカウント作成・v1.0 リリース完了 ✅

---

## Phase 1: 基盤構築（MVP）— 完了 ✅

- [x] プロジェクトディレクトリ構造を仕様書通りに整備
- [x] AT Protocol HTTP クライアント (URLSession + async/await)
  - ATProtoClient: 認証ヘッダー自動付与・401自動リフレッシュ・429バックオフ
  - SessionStore: Keychain 永続化
  - AuthService: createSession / deleteSession / PDS 解決
  - TimelineService: getTimeline (cursor ページネーション)
- [x] 認証機能 (ログイン / セッション永続化 / トークンリフレッシュ / ログアウト)
  - AuthViewModel (@Observable), LoginView
- [x] ホームタイムライン表示 (getTimeline + 投稿カード)
  - TimelineViewModel, TimelineView, PostCardView
  - AvatarView, ImageGridView, LinkCardView, QuoteEmbedView
- [x] Pull-to-Refresh + 無限スクロール (cursor ベース)

---

## Phase 2: コア機能 — 完了 ✅

- [x] いいね / リポスト (createRecord / deleteRecord)
  - PostService: like / unlike / repost / unrepost
  - PostCardView: 楽観的 UI 更新（タップ即時反映、失敗時ロールバック）
- [x] 投稿作成画面（ComposeView, ComposeViewModel）
  - テキスト入力、文字数カウント（300 grapheme 単位・円形インジケーター）
  - リプライ対応（返信先プレビュー表示）
  - FAB から起動（TimelineView の右下ボタン）
- [x] リッチテキスト表示（RichTextParser: Facet → AttributedString）
  - メンション・URL・ハッシュタグを自動検出してリンク化
  - UTF-8 バイトオフセット ↔ String.Index 変換実装
- [x] リプライ（返信先投稿の表示、ReplyTarget による PostService.createPost 連携）
- [x] スレッド表示（ThreadView, ThreadViewModel, PostService.getThread）
  - 親投稿チェーン（再帰表示）・フォーカス投稿（大きく表示）・返信一覧
- [x] 画像フルスクリーン表示（ImageViewer: TabView ページング・ピンチズーム・ダブルタップズーム）
- [x] 動画再生（VideoPlayerView: AVPlayer + HLS、フルスクリーンシート）
- [x] スレッド遷移（PostCardView タップ → NavigationStack push → ThreadView）

---

## Phase 3: 通知・プロフィール・検索 — 完了 ✅

- [x] 通知一覧 + 未読バッジ
  - NotificationService: listNotifications / getUnreadCount / updateSeen
  - NotificationViewModel (@Observable, cursor ページネーション)
  - NotificationListView + NotificationItemView (reason アイコン・色・テキスト)
  - String+DateFormatting.swift: `relativeFormatted` 拡張（相対時刻表示）
- [x] プロフィール表示 + フォロー / フォロー解除
  - GraphService: follow / unfollow / getProfile / getAuthorFeed
  - ProfileViewModel (@Observable, フォロー楽観的 UI)
  - ProfileScreenView + ProfileHeaderView（バナー・アバター・統計・フォローボタン）
- [x] 検索（アクター検索 + ポスト検索）
  - SearchService: searchActors / searchPosts
  - SearchViewModel (@Observable, タブ切り替え, Task キャンセルによるデバウンス)
  - SearchView (Picker タブ・searchable・ActorRowView・SearchPostRowView)
- [x] カスタムフィード / フォロータイムライン切り替え
  - FeedService: getSavedFeeds / getFeed / getTimeline
  - FeedSource enum: .following / .custom(GeneratorView)
  - TimelineViewModel: FeedSource 対応に更新
  - FeedSelectorView: 保存済みフィード一覧シート
  - TimelineView: ナビバー左ボタン → FeedSelectorView シート表示
- [x] MainTabView 更新
  - 検索タブ → SearchView
  - 通知タブ → NotificationListView
  - プロフィールタブ → ProfileScreenView (self DID)
  - メッセージタブは Phase 4 プレースホルダーのまま

---

## Phase 3.5: UX改善・バグ修正 — 完了 ✅

- [x] 「リポストへのいいね / リポストをリポスト」通知の対応
  - `like-via-repost` / `repost-via-repost` reason を正しく処理
  - `com.atproto.repo.getRecord` で repost レコードを取得 → 元投稿 URI を解決
  - NotificationViewModel に `resolvedRepostURIs` キャッシュを追加
- [x] 画像2枚横幅はみ出しバグ修正
  - ImageGridView: `Color.clear.overlay { AsyncImage }.clipped()` パターンに変更
- [x] PostCardView 返信ボタン → ComposeView を直接開く（スレッド遷移ではなく）
  - `onTapReply: ((PostView) -> Void)?` コールバックを追加
- [x] ComposeView 真っ白バグ修正
  - `sheet(isPresented:) { if let }` → `sheet(item:) { item in }` に変更（ThreadView, NotificationListView）
- [x] 検索結果の投稿タップ → スレッド遷移
  - SearchView に `selectedPostURI: IdentifiableString?` state + navigationDestination 追加
- [x] プロフィール画面: 自分のプロフィールでフォローボタンを非表示
  - ProfileHeaderView に `isSelf: Bool` を追加
- [x] プロフィール画面: フォロワー数・フォロー数タップでユーザーリスト表示
  - UserListView 新規作成（`UserListType` enum: `.followers` / `.following`）
  - GraphService: `getFollowers` / `getFollows` 追加
- [x] UserListView: フォロー/フォロー解除ボタン追加
  - フォロワー一覧でフォロー状態を表示、タップでトグル
  - フォロー中一覧でフォロー解除ボタンを表示
  - `followOverrides` による楽観的 UI 更新
- [x] アクションボタンの数字タップでユーザーリスト表示（PostActorListView）
  - PostActorListView 新規作成（`PostActorListType` enum: `.likes` / `.reposts`）
  - PostService: `getLikes` / `getRepostedBy` 追加
  - PostCardView: いいね数・リポスト数の数字部分を独立したボタンに分離
  - TimelineView: `postActorListType` state + navigationDestination 追加
- [x] ThreadView: 統計行（リポスト数・いいね数）タップで PostActorListView を表示
  - ThreadView に `postActorListType: PostActorListType?` state + navigationDestination 追加
- [x] 引用投稿ボタンの追加
  - PostCardView・ThreadView に `quote.bubble` アイコンボタンを追加
  - ComposeView: `quotedPost: PostView?` パラメータ追加、引用プレビュー表示
  - PostRecordCreate に `embed: QuoteEmbedRecord?` フィールド追加
  - PostService.createPost に `quotePost: PostView?` パラメータ追加
- [x] フィード選択ボタンのアイコン変更（`list.bullet`）
  - TimelineView ナビバー左ボタンアイコンを `list.bullet` に変更

---

## Phase 4: DM・モデレーション・設定 — 完了 ✅

### 4-A: 投稿アクション補完（優先度：高）
- [x] **投稿削除** — 自分の投稿の三点メニューから削除（PostCardView + ThreadView）
- [x] **投稿の三点メニュー** — 翻訳（Google翻訳を外部ブラウザで開く）、リンクコピー
  - PostCardView `authorRow` に三点メニュー（`ellipsis`）ボタンを追加
  - 自分の投稿の場合のみ「削除」を表示（`currentUserDID` 比較）
  - TimelineViewModel に `removePost(uri:)` を追加（削除後のローカル除去）
- [x] **メンションオートコンプリート** — ComposeView で `@` 入力時に `searchActorsTypeahead` で候補表示、DID 解決も同時対応

### 4-B: 画像・動画添付（優先度：高）
- [x] **画像添付** — ComposeView: PhotosPicker + `uploadBlob` + プレビュー表示（最大4枚）
  - `ATProtoClient.uploadBlob(data:mimeType:)` 追加
  - `PostService.uploadImage(data:mimeType:)` 追加
  - `PostEmbedCreate` enum: `.images` / `.record` / `.recordWithMedia` で embed を統一
  - `PostRecordCreate.embed` の型を `QuoteEmbedRecord?` → `PostEmbedCreate?` に変更
  - `ImageEmbedCreate`, `ImageEmbedItem`, `BlobRef`, `UploadBlobResponse` モデル追加
  - ComposeView: `PhotosPicker` ボタン、画像プレビュー行（削除・Alt入力対応）
- [x] **画像 Alt テキスト入力** — 各画像サムネイルタップで Alert ダイアログ入力
- [x] **画像クロップ** — ComposeView: サムネイル右下の crop ボタンから `ImageCropView`（フルスクリーン）を開いてクロップ
  - `ImageCropView.swift` 新規作成（`Views/Compose/`）
  - 3モード: オリジナル比率維持 / 正方形 / 自由変形
  - 4隅 L 字ハンドル + 矩形内ドラッグで移動、三分割グリッド表示
  - `CGImage.cropping(to:)` で即時適用、ALT テキストは保持
  - `SelectedImage.image` を `var` に変更（クロップ後の置き換えを可能に）
- [x] **動画添付** — ComposeView: フォトライブラリ選択 + `app.bsky.video.uploadVideo`（MP4/MOV）
  - `Post.swift`: `VideoEmbedCreate` struct 追加（`app.bsky.embed.video` 書き込み用）
  - `PostEmbedCreate` enum に `.video(VideoEmbedCreate)` ケース追加
  - `PostService`: `uploadVideo(data:mimeType:)` + `createPost` に `video:` パラメータ追加
  - `ComposeView`: `SelectedVideo` struct / `PhotosPicker(.videos)` ボタン / サムネイルプレビュー / AVAssetImageGenerator でサムネイル生成 / アスペクト比自動取得
  - 画像と動画は排他（画像選択中は動画ボタン無効、動画選択中は画像ボタン無効）
  - `AVAssetExportSession` を廃止 → `loadTransferable(Data)` の生データを直接アップロード（バックグラウンド遷移による中断問題を解消）
  - `ATProtoClient`: `getServiceAuth` / `uploadVideoToService` / `getVideoJobStatus` 追加
  - `PostService.uploadVideo`: `video.bsky.app` 経由アップロード → ジョブポーリング → `BlobRef` 返却（サーバー側トランスコード）
  - `Post.swift`: `VideoUploadJobStatus` / `VideoJobStatusWrapper` struct 追加
  - MIME タイプ自動判定（`com.apple.quicktime-movie` → `video/quicktime`、それ以外 → `video/mp4`）
  - `PostRecord` / `PostRecordCreate` の `$via` CodingKey 修正（`via` → `"$via"`）

### 4-C: コンテンツモデレーション（優先度：高）— 完了 ✅
- [x] **ラベル判定** — `ModerationService.moderatePost` 実装（none/inform/mediaBlur/blur/filter の5段階判定）
- [x] **投稿フィルタ** — `filter` 判定で投稿をタイムライン・検索から除外（TimelineViewModel / SearchViewModel）
- [x] **投稿ブラー** — `blur` 判定で `PostBlurOverlay` 表示、「表示する」ボタンで一時解除
- [x] **メディアブラー** — 画像のみ `MediaBlurOverlay`（本文は表示）、「表示する」で一時解除
- [x] **ContentWarningView** — `PostBlurOverlay` / `MediaBlurOverlay`（`.ultraThinMaterial` 使用）
- [x] **通報機能** — `PostService.reportPost` / `reportAccount`（`com.atproto.moderation.createReport`）、`ReportView`（理由選択 + コメント + 送信）、PostCardView / ThreadView 三点メニューに統合

### 4-D: 設定画面（優先度：中）
- [x] **設定画面** — SettingsView + AppSettings（@Observable singleton、UserDefaults永続化）
  - `AppSettings.swift`: theme / showVia を UserDefaults で永続化
  - `SettingsView.swift`: Form UI（テーマ Picker・via Toggle・アカウント情報・バージョン）
  - プロフィール画面ツールバーに設定ボタン（`gearshape`）追加、ログアウトを設定画面内に移動
  - `kazahana_iosApp`: `preferredColorScheme` でテーマをウィンドウ全体に適用
- [x] **テーマ切り替え** — ライト / ダーク / システム連動
- [x] **投稿元表示（via）** — `PostRecordCreate` に `via: String?` フィールド追加
  - ComposeView で AppSettings.showVia に基づき "Kazahana for iOS" を渡す
- [x] **モデレーション設定** — 成人向けコンテンツ表示 ON/OFF、ラベル別設定（hide/warn/ignore）
- [x] **Claude API キー登録解除** — 登録済みキーがある場合のみ「APIキーを削除」ボタン表示、確認アラート付き
- [x] **検索履歴** — 検索履歴の永続化（UserDefaults・最大20件）、個別削除・一括削除
  - `SearchViewModel`: `searchHistory` / `addToHistory` / `deleteHistory(at:)` / `clearAllHistory()`
  - `SearchView`: クエリ空時に履歴一覧表示（タップで再検索・スワイプ削除・一括削除ボタン）
- [x] **ポーリング間隔設定** — タイムライン自動更新の間隔（30〜120秒）
  - `AppSettings.PollingInterval` enum (30/60/90/120秒、デフォルト60秒) + `UserDefaults` 永続化
  - `TimelineViewModel`: `startPolling(intervalSeconds:)` / `stopPolling()` 追加（Task ベース）
  - `TimelineView`: `.task` でポーリング開始、`.onChange` で設定変更時に即時反映
  - `SettingsView`: 表示設定セクションに「自動更新の間隔」Picker 追加
- [x] **DM 新規会話作成 — 検索履歴** — `NewConversationView` にユーザー検索履歴機能追加
  - `UserDefaults` 永続化（最大20件）、個別削除（スワイプ）、一括削除
  - 未入力時に履歴一覧表示（タップで再検索）
- [x] **タイムライン再読み込みボタン除去** — 自動ポーリングで代替のため右上ボタンを削除

### 4-E: プロフィール機能補完（優先度：中）
- [x] **プロフィール追加タブ** — 返信一覧 / いいね一覧 / メディア一覧
  - `getAuthorFeed(filter: posts_with_replies)` / `getActorLikes` / `getAuthorFeed(filter: posts_with_media)`
  - `ProfileTab` enum (.posts/.replies/.media/.likes) + タブ別フィードキャッシュ
  - LazyVStack pinnedViews でプロフィールヘッダー＋タブバーを固定表示
- [x] **プロフィール画面 UX 改善** — ナビバー除去・設定ボタン配置変更・コンパクトヘッダー
  - `.toolbar(.hidden, for: .navigationBar)` でナビバー全体非表示
  - 設定ボタンをバナー右上にオーバーレイ（半透明黒円形）
  - スクロールアップ時にコンパクトヘッダー（アバター小＋名前＋設定ボタン）＋タブバーを固定表示
  - `onScrollGeometryChange(for:of:action:)` (iOS 17+) で `contentOffset.y` を直接監視
    - `GeometryReader` + `DispatchQueue.main.async` 方式を廃止（タブ切替・画面遷移での誤検知を解消）
    - タブ切替後も ScrollView の実際の offset を正確に反映、`ignoreNextGeometryUpdate` フラグ不要
- [x] **ピン留め投稿表示** — プロフィール先頭にピン留め投稿を表示
  - `Profile.swift`: `ProfileView` に `pinnedPost: PinnedPost?` フィールド追加
  - `ProfileViewModel`: `loadPinnedPost(postService:)` で `getPosts(uris:)` を呼び出して取得
  - `ProfileView`: フィード先頭に📌バッジ付き PostCardView を表示
- [x] **プロフィール内検索** — `searchPosts(author: actor, q: query)` でタブ内絞り込み
  - `SearchService`: `searchPostsByAuthor(query:author:limit:cursor:)` 追加（`author` パラメータ）
  - `ProfileViewModel`: `searchInProfile(query:)` / `loadMoreSearchResults()`（Task キャンセル対応）
  - `ProfileView`: 検索バー（×クリアボタン付き）→ クエリあり時は検索結果リスト（無限スクロール）

### 4-F: ダイレクトメッセージ（優先度：中）— 完了 ✅
- [x] **会話一覧** — `chat.bsky.convo.listConvos`、未読バッジ（タブアイコンに表示）
  - `ConversationListView.swift` / `ConversationRowView`（アバター・名前・プレビュー・未読バッジ・ミュート表示）
  - スワイプアクション: ミュート/ミュート解除・退出
- [x] **メッセージ送受信** — `chat.bsky.convo.getMessages` / `sendMessage`
  - `ChatThreadView.swift` / `MessageBubbleView`（自分=右青/相手=左グレー）
  - 送信ボックス（テキスト・送信ボタン）
- [x] **メッセージ削除** — `chat.bsky.convo.deleteMessageForSelf`（コンテキストメニューから削除）
- [x] **新規会話作成** — `chat.bsky.convo.getConvoForMembers`（ユーザー検索から開始）
  - `NewConversationView.swift`: `searchActorsTypeahead` → `getConvoForMembers` → スレッドへ遷移
- [x] **既読処理** — `chat.bsky.convo.updateRead`（メッセージ一覧表示時に自動既読）
- [x] **会話ミュート/退出** — `muteConvo` / `unmuteConvo` / `leaveConvo`
- [x] **メッセージリクエスト承認** — `acceptConvo`（ChatService に実装）
- [x] **自動更新** — 15秒ポーリング（メッセージ）、30秒ポーリング（未読数・会話一覧）
- 実装ファイル:
  - `ATProtoClient.swift`: `getWithProxy` / `postWithProxy` / `getWithProxyArrayParams` 追加
  - `Models/Conversation.swift`: ConvoView / ChatMember / ChatMessageView / ChatMessageViewOrDeleted など
  - `Services/ChatService.swift`: chat.bsky.convo.* 全API ラッパー
  - `ViewModels/ConversationListViewModel.swift` / `ViewModels/ChatThreadViewModel.swift`
  - `Views/Messages/ConversationListView.swift` / `ChatThreadView.swift` / `NewConversationView.swift`

### 4-G: 多言語対応（優先度：低）
- [x] **投稿言語設定** — 設定画面から投稿に付与する言語（`langs` フィールド）を選択
  - `AppSettings.PostLanguage` enum（system + 11言語）、`resolvedPostLangs` 計算プロパティ
  - 優先順: ユーザー設定 → Bluesky アカウントプリファレンス → 端末ロケール
  - ALT テキスト自動生成にも同じ言語設定を使用
- [x] **アプリ表示言語の多言語化** — Localizable.xcstrings（11言語: ja, en, pt, de, zh-TW, zh-CN, fr, ko, es, ru, id）
  - デスクトップ版 `src/i18n/locales/*.json` を `.xcstrings` 形式に変換して流用
  - 設定画面の「言語」Picker をアプリ表示言語の切り替えにも連動（`UserDefaults["AppleLanguages"]` + 再起動方式）

---

## Phase 5: BSAF・高度な機能

### 5-A: BSAF対応（優先度：中）— 完了 ✅
- [x] **BSAF マスタートグル** — 設定画面でオン/オフ
- [x] **Bot 定義 JSON パーサー & バリデーター** — デスクトップ版 `bsaf.ts` のロジックを移植
- [x] **Bot 登録** — URL 入力で Bot 定義を fetch・登録
- [x] **Bot 登録解除** — 登録解除 + 自動アンフォロー
- [x] **動的フィルタ UI** — Bot 定義に基づくフィルタ選択肢の自動生成
- [x] **タイムライン BSAF フィルタリング** — AND 条件フィルタ
- [x] **重複投稿検出 & 折りたたみ** — 同一イベントの折りたたみ
- [x] **深刻度カラーボーダー表示** — BSAF 投稿の左ボーダー色
- [x] **BSAF タグ表示** — 投稿本文下にタグバッジ表示
- [x] **Bot Definition 自動更新チェック** — アプリ起動時に更新確認
  - `Models/Bsaf.swift`: `BsafBotDefinition`, `BsafRegisteredBot`, `BsafParsedTags`, `BsafDuplicateInfo`, `BsafError`
  - `Views/Common/WrappingHStack.swift`: `Layout` プロトコル準拠の折り返し水平レイアウト
  - `Models/Post.swift`: `PostRecord` + `PostRecordCreate` に `tags: [String]?` 追加
  - `Services/BsafService.swift`: `parseBsafTags`, `shouldShowBsafPost`, `duplicateKey`, `severityBorderColor`, `fetchBotDefinition`, `checkBotUpdates`
  - `Services/AppSettings.swift`: `bsafEnabled` / `bsafRegisteredBots` プロパティ・Bot管理メソッド追加
  - `ViewModels/TimelineViewModel.swift`: `filterAndProcessPosts` + 重複検出・BSAFフィルタリング
  - `Views/Timeline/PostCardView.swift`: 左ボーダー・タグバッジ・重複インジケーター追加
  - `Views/Timeline/TimelineView.swift`: `bsafDuplicateInfo` パラメータ追加
  - `Views/Settings/SettingsView.swift`: BSAF セクション追加
  - `Views/Settings/BsafBotsView.swift`: Bot管理画面（新規）
  - `ContentView.swift`: 起動時 `.task` で Bot定義自動更新チェック
  - `Localizable.xcstrings`: `bsaf.*` 23キー × 11言語追加

### 5-B: 投稿作成補完（優先度：中）
- [x] **スレッドゲート** — 返信制限設定（全員/メンション/フォロワー/フォロー中/不可）
  - `ThreadgateSetting` enum (7種) + `ThreadgateRule` + `ThreadgateCreate` モデル追加（`Post.swift`）
  - `PostService.createThreadgate(postURI:setting:)` — 投稿と同 rkey で `app.bsky.feed.threadgate` レコード作成
  - `ComposeView`: ボトムバーに返信制限ボタン追加（confirmationDialog で選択・現在値に ✓ 表示・制限中はアクセントカラー）
- [x] **ポストゲート** — 引用制限設定（引用を許可しない）
  - `PostgateCreate` + `PostgateEmbeddingRule` モデル追加（`Post.swift`）
  - `PostService.createPostgate(postURI:disableEmbedding:)` — `app.bsky.feed.postgate` レコード作成
  - `ComposeView`: ボトムバーに引用制限ボタン追加（confirmationDialog で「引用を許可する / 引用を制限する」選択・現在値に ✓ 表示・制限中はアクセントカラー）
- [x] **下書き機能** — キャンセル時に「下書きに保存する」ダイアログ表示、最大20件保存、下書き一覧から復元
  - `Models/PostDraft.swift`: `PostDraft: Codable, Identifiable`（テキスト・画像/動画メタデータ・スレッドゲート設定）
  - `Services/DraftService.swift`: 保存/読込/削除（画像・動画は `Documents/drafts/` にファイル保存、メタデータは UserDefaults JSON）
  - `Views/Compose/DraftListView.swift`: 下書き一覧シート（スワイプ削除・一括削除・日時/プレビュー表示）
  - `ComposeView`: キャンセルボタン → confirmationDialog（保存/破棄/戻る）、bottomBar に「下書き」ボタン追加、`saveDraft()` / `restoreDraft()` 実装
- [ ] **スレッド投稿** — 複数ポストを繋いで一括投稿（※デスクトップ版でも見送り。ペンディング）

### 5-C: モバイル固有機能（優先度：低）
- [x] **共有シート連携（受信）** — Share Extension: 他アプリからテキスト/URL/画像を受け取り Extension 内で投稿
  - `ShareExtension/` ターゲット追加（Bundle ID: `com.osprey74.kazahana-ios.ShareExtension`）
  - `ShareViewController.swift`: `@objc(ShareViewController)` + `UIHostingController` で SwiftUI をホスト
  - `ShareComposeView.swift`: テキスト入力・URL プレビュー（OGP）・画像プレビュー（最大4枚）・投稿送信
  - `ShareATProtoClient.swift`: Share Extension 専用軽量 AT Protocol クライアント（投稿・画像アップロード・OGP取得・Facet自動検出）
  - `ShareModels.swift`: Session・SessionStore（Keychain accessGroup 共有）・ShareSettings・BlobRef・Facet・PostRecordCreate
  - Keychain accessGroup `9L6A9KDH5P.com.osprey74.kazahana-ios` でメインアプリとセッション共有
  - App Groups `group.com.osprey74.kazahana-ios` で UserDefaults（via/langs 設定）を共有
- [x] **共有シート連携（送信）** — `UIActivityViewController` で投稿URLを共有
  - PostCardView / ThreadView の三点メニューに「共有」ボタン追加（`sharePost(urlString:)` ヘルパー）
  - ThreadView フォーカス投稿のアクションバー `square.and.arrow.up` ボタンも有効化
- [x] **ディープリンク** — カスタムURLスキーム（`kazahana://`）
  - `kazahana://profile/{actor}` → プロフィールシート表示
  - `kazahana://post/{at_uri}` → スレッドシート表示
  - `kazahana://hashtag/{tag}` → 検索タブへ切り替え
  - `MainTabView.handleDeepLink(_:)` + `.onOpenURL` + `NotificationCenter` (PostCardView 内リンクからの転送)
- [x] **バックグラウンドポーリング** — `BGAppRefreshTask` による通知未読数チェック + ローカル通知
  - `Services/BackgroundRefreshService.swift`: `registerTasks()` / `scheduleNotificationRefresh()` / `handleNotificationRefresh(task:)` / `sendLocalNotification(unreadCount:)`
  - `kazahana_iosApp.swift`: アプリ起動時にタスク登録、バックグラウンド移行時にスケジュール
  - ローカル通知（`UNUserNotificationCenter`）で未読件数をユーザーに通知

### 5-F: ホームフィード・リスト管理（優先度：中）

**設計方針（確定）**
デスクトップ版と同等の挙動を実装する。

- **ホームタブ横スクロールタブバー**: `TimelineView` ナビバー直下に固定タブバーを追加。選択中フィード/リストを切り替えるだけで既存の `TimelineViewModel` 構造を維持できる
- **設定画面でのフィード/リスト選択管理**: Bluesky preferences の `savedFeedsPrefV2` から `type == "feed"` / `type == "list"` を両方取得し、ホームタブに表示するものをON/OFFで管理
- **「すべてのフィードを表示」設定**: 有効時は `FeedSelectorView`（メニュー）に全フィード/リストを表示、無効時は設定で選択したもののみ表示
- 選択状態（ピン止めフィードURIリスト、全表示フラグ）は `AppSettings`（UserDefaults）に保存

**実装タスク**
- [x] `FeedService.swift` 拡張
  - `GraphListView` モデル追加、`getListFeed()` / `getMyLists()` / `getAllSavedFeedItems()` 追加
- [x] `FeedSource` enum 拡張
  - `.list(GraphListView)` ケース追加、`uri` 計算プロパティ追加
- [x] `AppSettings.swift` 拡張
  - `pinnedFeedURIs`, `hiddenFeedURIs`, `showAllFeedsInSelector` 追加（UserDefaults永続化）
- [x] `TimelineView.swift` 変更
  - ナビバー直下に横スクロールタブバー追加（フィード2件以上で表示）
- [x] `TimelineViewModel.swift` 変更
  - `savedLists`, `visibleFeedSources`, `allFeedSources` 追加、`fetchFeed()` に `.list` ケース追加
- [x] `FeedSelectorView.swift` 変更
  - リストセクション追加、`showAllFeedsInSelector` 対応
- [x] `SettingsView.swift` 変更 + `FeedManagementView.swift` 新規作成
  - 「ホームフィード管理」セクション → `FeedManagementView`（表示/非表示トグル・ドラッグ並び替え）
- [x] `Localizable.xcstrings` に i18n キー追加（11言語）

### 5-E: サポーターバッジ IAP（優先度：低）

**設計方針（確定）**
- IAP 種別: **Non-renewing subscription**（自動更新なし）
- 価格帯: 500円程度
- 効果: プロフィール画面のアバター右上に勲章アイコンを **30日間** 表示
- リストア: `Transaction.all` を走査して最新購入日 + 30日を有効期限として計算（サーバー・iCloud 不要）
- 複数回購入時は最新 `purchaseDate + 30日` を有効期限に採用（自動延長対応）
- 返金済みトランザクション（`revocationDate != nil`）は除外
- 小規模デベロッパープログラムへの登録を忘れずに。


**実装タスク**
- [x] App Store Connect で Non-renewing subscription 商品を登録（product ID: `com.osprey74.kazahana-ios.supporter_badge_30d`）※ユーザー作業
- [x] `Services/IAPService.swift` 新規作成
  - `StoreKit` import、`Product.products(for:)` で商品フェッチ
  - `purchase()` — `product.purchase()` 呼び出し・トランザクション完了処理
  - `restorePurchases()` — `Transaction.all` 走査・最新有効期限計算・返金除外
  - `listenForTransactions()` リスナー（アプリ起動中の購入完了を即時反映）
- [x] `AppSettings.swift` に `supporterBadgeExpiryDate: Date?` 追加（`UserDefaults` 永続化）
  - `isSupporterBadgeActive: Bool` 計算プロパティ
- [x] `AvatarView.swift` に勲章オーバーレイ追加
  - `showSupporterBadge: Bool` パラメータ（デフォルト `false`）
  - `isSupporterBadgeActive` が `true` かつ自分のプロフィール時のみ表示（ProfileView 側で制御）
  - SF Symbol `medal.fill` をアバター右上に `.overlay` で配置
- [x] `SettingsView.swift` に「サポーターバッジ」セクション追加
  - 有効期限表示（期限切れ時は「バッジは現在有効ではありません」）
  - 「購入する」ボタン（価格付き）
  - 「リストア」ボタン
- [x] `Localizable.xcstrings` に i18n キー追加（8キー × 11言語）

### Bot自動化ラベルバッジ — 完了 ✅

- [x] **BotBadge ビュー** — `Views/Common/BotBadge.swift` 新規作成
  - Material Symbols Rounded `smart_toy`（U+F06C）グリフを使用（サブセットフォント `SmartToy.ttf` 6.2KB）
  - `Info.plist` に `UIAppFonts` キーで登録
  - `isBotAccount(did:labels:)` ユーティリティ関数（`label.val == "bot"` かつ `label.src == did` の2条件）
- [x] **PostCardView** — 著者名横に BotBadge 追加（14pt）
- [x] **ThreadView** — フォーカス投稿著者名横に BotBadge 追加（14pt）
- [x] **QuoteEmbedView** — 引用埋め込みヘッダーに BotBadge 追加（12pt）
- [x] **ProfileView** — コンパクト・フルヘッダー両方に BotBadge 追加（18pt）
- [x] **NotificationItemView** — 通知著者名横に BotBadge 追加（13pt）
- [x] **ActorRowView（SearchView / UserListView）** — 表示名横に BotBadge 追加（14pt）
- [x] **Localizable.xcstrings** — `bot.label` キーを11言語で追加

### 5-D: プロフィール追加機能（優先度：低）— 一部削除あり ⚠️
- ~~[x] **カスタムフィード一覧** — `app.bsky.feed.getActorFeeds`（プロフィール「フィード」タブ）~~ **→ 削除済み（2026-03-26）**
  - ~~`FeedService.getActorFeeds()` / `GetActorFeedsResponse` 追加~~
  - ~~`ProfileTab` に `.feeds` ケース追加~~
  - ~~`ProfileViewModel` に `actorFeeds: [GeneratorView]` / `loadActorFeeds()` 追加~~
  - ~~`ProfileView` に `profileFeedsTab()` ビュー追加~~
- ~~[x] **リスト一覧** — `app.bsky.graph.getLists`（プロフィール「リスト」タブ）~~ **→ 削除済み（2026-03-26）**
  - ~~`FeedService.getLists()` 追加~~
  - ~~`ProfileTab` に `.lists` ケース追加~~
  - ~~`ProfileViewModel` に `actorLists: [GraphListView]` / `loadActorLists()` 追加~~
  - ~~`ProfileView` に `profileListsTab()` ビュー追加~~
  - **理由**: プロフィール画面のフィード/リストタブを削除。`ListFeedView.swift` / `FeedGeneratorFeedView.swift` はホームフィード管理（5-F）経由でのみ使用。
- [x] **タブバー横スクロール対応** — `ScrollView(.horizontal)` ラップでタブが多くてもはみ出さない
- [x] **設定ボタン移動** — バナー右上 → アバターと同じ高さの行の右端（`HStack(alignment: .bottom)` 右側）
- [x] **Localizable.xcstrings** — `profile.feeds` / `profile.lists` / `profile.noFeeds` / `profile.noLists` を11言語追加
- [x] **スターターパック閲覧** — `app.bsky.graph.getActorStarterPacks` / `getStarterPack`
  - `FeedService` に `StarterPackView` / `StarterPackViewBasic` / `GetActorStarterPacksResponse` モデル追加
  - `FeedService.getActorStarterPacks()` / `getStarterPack()` メソッド追加
  - `ProfileTab` に `.starterPacks` ケース追加
  - `StarterPackView.swift` 新規作成（`StarterPackListTabView` + `StarterPackDetailView`）
  - `ProfileView` にスターターパックタブ追加
- [x] **リストフィード閲覧** — リストタップで `app.bsky.feed.getListFeed` を表示する遷移
  - `ListFeedView.swift` 新規作成（無限スクロール・プルリフレッシュ対応）
  - `ProfileView` のリスト行をタップ可能に変更（chevron 表示）
  - `navigationDestination` で `ListFeedView` へ遷移
- [x] **Localizable.xcstrings** — `profile.starterPacks` / `profile.noStarterPacks` / `list.noPosts` / `starterPack.joinedAllTime` / `starterPack.members` を11言語追加

---

## 技術的決定事項・方針

### アーキテクチャ
- 状態管理: `@Observable` (Observation framework, iOS 17+)
- DI: `@Environment` 経由で ViewModel を伝播
- HTTP: `URLSession` + `async/await`（Combine 不使用）
- 永続化: Keychain（セッション情報）、SwiftData は将来のキャッシュ用に検討

### AT Protocol
- PDS解決: `/.well-known/atproto-did` → `plc.directory/{did}` の順で解決、フォールバックは `bsky.social`
- トークンリフレッシュ: 401 時に `ATProtoClient` が自動リトライ（1回のみ、無限ループ防止）
- レート制限: 429 時に `retry-after` ヘッダーを参照して指数バックオフ（最大3回）
- `refreshSession` は `refreshJwt` を Bearer トークンとして使用（`accessJwt` ではない）

### 命名規則・解決済み問題
- SwiftUI の `Label` と AT Protocol の `Label` 型名が衝突 → `ContentLabel` に改名
- `PostEmbed` enum の循環参照 → `indirect enum PostEmbed` + `PostRecordSimple` で解決
- `ThreadViewPost` の再帰的な struct → `final class` に変更
- `@ViewBuilder` の opaque return type が自己参照 → `AnyView` でラップして解決
- `FeedViewPost` を `Hashable` 対応（navigationDestination(item:) に必要）
- `PostView` を `Identifiable` 対応（ForEach での使用に必要）
- `ProfileView` (SwiftUI) と AT Protocol モデル `ProfileView` の衝突 → `ProfileScreenView` に改名
- `foregroundStyle(.white)` の HierarchicalShapeStyle コンテキストエラー → `Color.white` に変更
- `sheet(isPresented:) { if let }` による ComposeView 真っ白バグ → `sheet(item:)` に変更
- `StrongRef` の重複定義（Post.swift と PostService.swift）→ PostService.swift の定義を使用
- trailing closure 後のラベル付き引数構文エラー → 全引数を括弧内に記述する形式に変更

---

## UX改善・バグ修正（2026-03-21）

- [x] **スターターパック詳細デコードエラー修正** — `StarterPackView.list` の型を `GraphListView` → `GraphListViewBasic` に変更（AT Protocol の `listViewBasic` は `creator` フィールドを持たないため）
- [x] **ImageViewer ALTテキスト表示改善** — 長文ALTが画面外にはみ出す問題を修正。`ScrollView` + `maxHeight: 100pt` でスクロール可能に
- [x] **ImageViewer 閉じるボタン視認性改善** — 白 + 黒シャドウにより明/暗両方の画像背景で常に視認できるように
- [x] **ImageViewer ALTテキスト背景改善** — `ultraThinMaterial` → `Color.black.opacity(0.6)` で白い画像上でも読みやすく
- [x] **画像1枚のアスペクト比表示** — `aspectRatio` が既知の場合は `scaledToFit`（最大400pt）で実際の比率表示。不明時は従来通り固定220ptにフォールバック
- [x] **検索結果投稿からプロフィール遷移** — `SearchPostRowView` にアバター/ユーザー名タップ → `ProfileScreenView` 遷移を追加
- [x] **プロフィール画面最下部余白** — 各タブ末尾に50%高余白を追加し最終行タップを容易に
- [x] **フィード/スターターパックタブのタップ問題** — `NavigationLink` → `@State + navigationDestination` パターンに統一して遷移を修正
- [x] **スレッド表示からプロフィール遷移** — `PostCardView` の表示名・ハンドルを `Button` でラップし `onTapAuthor` コールバックを接続。`ThreadView` に `selectedAuthorDID` state + `navigationDestination` を追加。フォーカス投稿のアバター・名前もタップ可能に
- [x] **戻るボタンデザイン統一** — `ThreadView` も `.toolbar(.hidden, for: .navigationBar)` + カスタム戻るボタン（`chevron.left`・36×36pt・`ultraThinMaterial` 円形背景）に変更し `ProfileScreenView` と統一
- [x] **スワイプバック対応** — `Extensions/View+InteractivePop.swift` 追加。`UIViewControllerRepresentable` で `interactivePopGestureRecognizer.isEnabled = true` を設定し、ナビバー非表示時でも画面左端スワイプで戻れるようにした。`ThreadView` / `ProfileScreenView` に適用
- [x] **通知画面メディア表示** — `NotificationItemView.postContentView()` に embed 表示を追加。`ImageGridView` に `maxWidth` パラメータを追加し左50ptインデント分を考慮した幅で画像グリッドを表示（2×2タイル対応）。`VideoPlayerView` に `thumbnailOnly` パラメータを追加し通知画面ではサムネイルのみ表示（再生はスレッド遷移後）。リンクカード・引用投稿も表示対応
- [x] **全画面タップ挙動統一** — アバタータップ→プロフィール遷移、表示名/ハンドルタップ→スレッド遷移に統一。`PostCardView.authorRow`・`ProfileView`（3箇所）・`ConversationListView`・`ChatThreadView`（ナビタイトルタップ）に対応
- [x] **ホームタブ再タップでスクロール先頭＋再読み込み** — `UITabBarControllerDelegate` を `TabBarDelegateInjector`（`UIViewControllerRepresentable`）で注入し、ホームタブ再タップを検出。`NotificationCenter` 経由で `TimelineView` に通知し、`refresh()` + `ScrollViewProxy` でリスト先頭にスクロール。フィードタブバーの再タップ時も同様に対応
- [x] **投稿エリアへのURL入力でリンクカード生成** — ペースト時は自動生成、手打ち時はインラインボタン表示（アイコン＋「リンクカード生成」テキスト）。`LinkPreviewService`（OGP取得・サムネイル取得）/ `PostEmbedCreate.external` / `fetchLinkCard` do/catch 修正・`.bordered` ボタンスタイルでタップ確実受信

---

## UX改善・メニュー整理（2026-03-28）— 完了 ✅

- [x] **引用ボタンのメニュー化** — PostCardView / ThreadView の引用ボタンを「引用して投稿」「引用一覧を見る」の2択メニューに変更
  - `PostCardView.swift`: `onTapViewQuotes: ((PostView) -> Void)?` コールバック追加、引用ボタンを `Menu` に変更（quoteCount 表示も追加）
  - `TimelineView.swift`: `quotesPostURI: IdentifiableString?` state + `navigationDestination` 追加
  - `ThreadView.swift`: 2箇所の PostCardView に `onTapViewQuotes` 追加
  - `Localizable.xcstrings`: `post.quotePost` / `post.viewQuotes` キーを11言語で追加
- [x] **ポスト三点メニューの並び順・テキスト変更** — 共有→リンクをコピー→翻訳→[区切り]→非表示→通報→スレッドミュート→[区切り]→ユーザーミュート→ブロック→通報 の順に変更
  - `Localizable.xcstrings`: `post.muteUser` / `post.unmuteUser` / `post.blockUser` / `post.unblockUser` / `post.reportUser` キーを11言語で追加
- [x] **プロフィール三点メニューの並び順変更** — リストに追加/削除→[区切り]→ミュート→ブロック→通報 の順に変更
  - `Localizable.xcstrings`: `profile.muteUser` / `profile.unmuteUser` / `profile.blockUser` / `profile.unblockUser` キーを11言語で追加
- [x] **スレッドナビバーの「← スレッド」除去** — ナビバーに「← スレッド」テキスト表示を削除し、標準の戻るボタンのみに統一

---

## App Store 準備（2026-03-28）— 完了 ✅

- [x] **バージョン番号を 1.0.0 に変更** — `MARKETING_VERSION` を `1.0` → `1.0.0` に変更
- [x] **Bundle ID 統一** — Keychain service / IAP Product ID / BGTask ID / CFBundleURLName をすべて `com.osprey74.kazahana-ios` ベースに統一
  - `SessionStore.swift` / `ShareModels.swift`: Keychain service を `com.osprey74.kazahana-ios` に変更
  - `IAPService.swift`: productID を `com.osprey74.kazahana-ios.supporter_badge_30d` に変更
  - `BackgroundRefreshService.swift` / `Info.plist`: BGTask ID を `com.osprey74.kazahana-ios.notificationRefresh` に変更
  - `Info.plist`: CFBundleURLName を `com.osprey74.kazahana-ios` に変更
- [x] **プライバシーポリシー公開** — `https://osprey74.github.io/kazahana/privacy.html`（日英バイリンガル）
- [x] **審査用アカウント作成** — `@test-app-kazahana.bsky.social`（アプリパスワードで審査対応）

---

## Phase 6: UX補完・モデレーション強化（2026-03-26）— 完了 ✅

### 6-A: 投稿・プロフィールの UX 補完
- [x] **他人プロフィールからの自動メンション挿入** — 他人のプロフィール画面で FAB タップ時に `@handle ` を初期テキストとして ComposeView を開く
  - `ProfileView.swift`: `mentionInitialText: IdentifiableString?` state 追加
  - FAB ボタン: `!isSelf` かつ handle 取得できる場合に `IdentifiableString("@handle ")` をセット
  - `.sheet(item: $mentionInitialText)` で `ComposeView(initialText:)` を表示
- [x] **DM URL・ハッシュタグのリンク化** — チャット画面のメッセージに含まれる URL・ハッシュタグをリッチテキスト化
  - `ChatThreadView.swift`: `Text(m.text)` → `Text(richText(for:))` に変更、`.tint()` + `.environment(\.openURL)` でリンク色・遷移ハンドリング
  - `MessageBubbleView.richText(for:)`: facets があればそれを使用、なければ URL/ハッシュタグを自動検出
  - `Conversation.swift`: `SendMessageBody.MessageInput` に `facets: [Facet]?` 追加
  - `ChatService.swift`: `sendMessage` に `facets` パラメータ追加
  - `ChatThreadViewModel.swift`: 送信前に `RichTextParser.detectFacets` で URL/ハッシュタグ facets を自動生成
- [x] **ハッシュタグタップ → 検索タブへ遷移＋結果表示** — ハッシュタグタップで検索タブを開くだけでなく、そのタグの投稿検索結果を即表示
  - `IdentifiableString.swift`: `Notification.Name.searchHashtag` を追加
  - `ContentView.swift`: `handleDeepLink` の `case "hashtag":` で `.searchHashtag` 通知を発火（`userInfo["tag"]`）
  - `SearchView.swift`: `.onReceive(.searchHashtag)` で `vm.query = "#tag"`・`vm.selectedTab = .posts`・`vm.search()` を実行、`pendingHashtag` State で viewModel nil 時の通知を保持

### 6-B: ユーザーミュート・ブロック・リスト管理
- [x] **ユーザーミュート / ミュート解除** — `app.bsky.graph.muteActor` / `unmuteActor`
  - `GraphService.swift`: `muteActor(did:)` / `unmuteActor(did:)` 追加
  - `ProfileViewModel.swift`: `toggleMute()` + `updateViewerMuted(to:)` 追加（楽観的 UI 更新）
  - `ProfileView.swift`: `...` メニューから「ミュート」/ 「ミュート解除」+ 確認ダイアログ
- [x] **ユーザーブロック / ブロック解除** — `com.atproto.repo.createRecord` (collection: `app.bsky.graph.block`) / `deleteRecord`
  - `GraphService.swift`: `blockActor(did:) -> String` / `unblockActor(blockUri:)` 追加
  - `ProfileViewModel.swift`: `toggleBlock()` + `updateViewerBlocking(to:)` 追加（楽観的 UI 更新）
  - `ProfileView.swift`: `...` メニューから「ブロック」/ 「ブロック解除」+ 確認ダイアログ
- [x] **リスト管理（追加/削除）** — `app.bsky.graph.listitem` レコードの作成/削除
  - `GraphService.swift`: `getMyLists()` / `getListMemberships(targetDid:) -> [String: String]` / `addToList(targetDid:listUri:)` / `removeFromList(listitemUri:)` 追加
  - `Views/Profile/AddToListView.swift`: 新規作成。自分のリスト一覧をチェックリスト表示し、タップで対象ユーザーのメンバーシップをトグル
  - `ProfileView.swift`: `...` メニューから「リストに追加/削除」→ `AddToListView` シート
- [x] **3点メニュー UI** — 他人プロフィールのフォローボタン横に `...` メニューを追加
  - `ProfileHeaderView`: `onTapMute` / `onTapBlock` / `onTapAddToList` コールバック追加
  - ミュート中は「ミュート解除」、ブロック中は「ブロック解除」にラベル変化
- [x] **Localizable.xcstrings**: 11キー × 11言語追加（mute/unmute/block/unblock/addToList/confirmTitles/listMemberCount）

---

## Phase 7: マルチアカウント対応（2026-04-03 設計確定）

> 設計仕様書: `Documentation/HANDOFF-multi-account.md`
> 他プラットフォームへの横展開も予定（設計は共通）

### 7-A: SessionStore 複数アカウント対応 - 完了 ✅
- [x] `SessionStore` を複数セッション対応に変更
  - `save(_ session:)` → `session:{did}` キーで保存（DID ごと）
  - `loadAll() -> [Session]` 追加（全アカウント一覧取得）
  - `load(forDID:) -> Session?` 追加（DID 指定で取得）
  - `delete(did:)` 追加（DID 指定で削除）
  - `load()` は `activeAccountDID` に基づくアクティブセッション取得に変更
  - 旧形式（`account = "session"`）からの一回限りのマイグレーション処理を追加
  - App Groups UserDefaults (`group.com.osprey74.kazahana`) で `activeAccountDID` / `savedAccountDIDs` を管理
- [x] `UserDefaults["activeAccountDID"]` の読み書きヘルパーを `SessionStore` に追加

### 7-B: AuthViewModel マルチアカウント対応 - 完了 ✅
- [x] `savedAccounts: [Session]` プロパティ追加（全保存アカウント一覧）
- [x] `activeAccountDID: String?` プロパティ追加
- [x] `switchAccount(to session: Session)` メソッド追加
- [x] `removeAccount(did: String)` メソッド追加（Keychain削除・サーバーサイドbesteffort・次アカウントへの切替）
- [x] `login(identifier:password:)` 成功後に `savedAccounts` を更新
- [x] 起動時ロジック: 0件→LoginView、1件→自動ログイン、2件以上→AccountPickerView

### 7-C: アカウント選択 UI（起動時・設定画面） — 完了 ✅
- [x] `AccountPickerView` 新規作成（`Views/Auth/AccountPickerView.swift`）
  - 保存済みアカウント一覧（アバタープレースホルダー + ハンドル + DID）
  - アカウント行タップ → `switchAccount()` → ホーム遷移
  - アカウント行スワイプ削除 → 削除確認ダイアログ → `removeAccount()`
  - 「別のアカウントを追加」ボタン → `LoginView` へシート表示
- [x] `ContentView` の分岐ロジック変更（isLoggedIn / savedAccounts の3ウェイ分岐）
- [x] `MainTabView` に `.id(authVM.activeAccountDID)` を付与してアカウント切替時に全 ViewModel を再生成
- [x] `LoginView` にシート dismiss 対応追加（`@Environment(\.dismiss)` + ログイン成功後に自動close）

### 7-D: 設定画面のアカウント管理 UI — 完了 ✅
- [x] `SettingsView` のアカウントセクションを刷新
  - 全保存アカウントをリスト表示（アクティブアカウントにチェックマーク）
  - アカウント行タップ → 即時切替
  - アカウント行スワイプ削除 → 削除確認ダイアログ → `removeAccount()`
  - 「アカウントを追加」ボタン → `LoginView` へのシート表示

### 7-E: Share Extension 対応 - 完了 ✅
- [x] `ShareModels.swift` の `SessionStore.load()` を新形式に対応
  - App Groups UserDefaults の `activeAccountDID` → `session:{did}` Keychain の順で取得
  - 旧形式 `"session"` キーへのフォールバックあり（移行期対応）

### 7-F: 多言語対応 — 完了 ✅
- [x] `Localizable.xcstrings` に `auth.accountPicker.*` 5キー + `settings.accounts` / `settings.addAccount` 追加（11言語）

### 7-G: バージョンアップ・リリース — 完了 ✅
- [x] バージョンを `1.1.0`、ビルド番号を `3` に更新（MARKETING_VERSION / CURRENT_PROJECT_VERSION）
- [x] ビルド確認・tasks.md 完了記録

---

## UX改善（2026-04-03）— 完了 ✅

- [x] **ホーム画面ナビバーにログイン中アカウント表示** — `TimelineView` ナビバー右上に `@handle` を表示（最大幅=画面幅/2・左寄せテキスト・省略表示）。タップで `AccountPickerView` シートを開きアカウント切替が可能
- [x] **パスワード表示切替ボタン** — `LoginView` のパスワード入力フィールド右端に eye/eye.slash アイコンボタンを追加。タップで `SecureField` ↔ `TextField` を切替（マスク解除時はアクセントカラー）

---

## Phase 8: standard.site 長文投稿サービス連携（2026-05-10）— 完了 ✅

> ハンドオフ文書: `../HANDOFF_kazahana-standard-site.md` §3-2

- [x] **[I-1] 設定永続化** — `AppSettings.longFormServiceUrl: String` 追加（UserDefaults、空=機能OFF）
- [x] **[I-2] 設定画面 UI** — `SettingsView` に「長文投稿サービス URL」セクション追加（TextField + バリデーション + standard.site リンク + 赤文字削除ボタン）
- [x] **[I-3] コンポーザボタン** — `ComposeView.bottomBar` に「長文を書く」ボタン追加（`doc.text` アイコン、`longFormServiceUrl` が `https://` で始まる場合のみ表示）
- [x] **[I-4] SafariView ラッパ** — `Views/Common/SafariView.swift` 新規作成（`SFSafariViewController` の `UIViewControllerRepresentable` ラッパ、`.sheet` で表示）
- [x] **[I-5] ローカライズ** — `Localizable.xcstrings` に4キー追加（`compose.longform.button` / `settings.longformServiceUrl` / `settings.longformServiceUrlDelete` / `settings.longformServiceUrlFooter`、JA/EN）
- [x] **バージョン更新** — v2.3.0 (build 11)

---

## Phase 9: 避難誘導補助（Evacuation Assist）（2026-06-04）— 完了 ✅

> ハンドオフ文書: `Documentation/HANDOFF-evacuation-assist.md`

### 9-1: データ基盤・設定（Phase 1）— 完了 ✅
- [x] **避難所データ変換** — 国土地理院 CSV → コンパクト JSON → zlib 圧縮（115,447件、2.1MB）
- [x] **設定トグル** — `AppSettings.evacuationEnabled` / `evacuationPrefectureOverride` / `evacuationOnboardingShown`
- [x] **bsaf-kikikuru-bot 自動登録** — 有効化時に確認ダイアログ → Bot 定義 fetch → BSAF 登録 + フォロー

### 9-2: 位置情報・最寄り避難所・OS ナビ委譲（Phase 2）— 完了 ✅
- [x] **LocationService** — CoreLocation ラッパ（位置・方位・認可ステータス）
- [x] **ShelterService** — Haversine 距離計算、最寄り検索、方位角計算、都道府県判定
- [x] **NearestSheltersView** — 災害種別フィルタ、位置情報要求、出典・免責表示
- [x] **ShelterDetailView** — 避難所情報、対応災害種別、Apple Maps 委譲

### 9-3: BSAF 連携・バナー（Phase 3）— 完了 ✅
- [x] **EvacuationAlertService** — BSAF タグから災害カテゴリ・レベル判定
- [x] **EvacuationViewModel** — バナー状態管理、アラート昇格・解除・タイムアウト
- [x] **EvacuationBannerView** — レベル別色分け、複数アラート表示、タップで避難所一覧

### 9-4: コンパスナビ・オフライン（Phase 4）— 完了 ✅
- [x] **CompassNavView** — 方位角矢印、直線距離リアルタイム更新、キャリブレーション警告
- [x] **macOS Catalyst 対応** — コンパス非対応時は Apple Maps 委譲のみ
- [x] **オフライン完全動作** — 避難所データ同梱、通信不要

### 9-5: 免責・審査・ローカライズ（Phase 5）— 完了 ✅
- [x] **免責文言表示** — バナー近傍・設定画面・避難所詳細・コンパスナビに免責・出典・注記
- [x] **ローカライズ** — `evacuation.*` 46キー × JA/EN
- [x] **オンボーディングダイアログ** — 初回起動時に機能案内
- [x] **専門家確認** — 弁護士・防災専門家による文言・免責・責任範囲の確認完了
- [x] **NSLocationWhenInUseUsageDescription** — Info.plist に日英で記載
- [x] **バージョン更新** — v3.2.0 (build 17)

---

## Phase 10: Bluesky v1.123 対応（2026-06-09）— 完了 ✅

> 設計書: `../../HANDOFF_kazahana-bsky-v1.123.md`
> 背景: 2026-06-06 リリースの Bluesky 公式 v1.123 で `app.bsky.embed.gallery`（写真 10 枚 / 5 枚以上カルーセル）が正式リリース、動画 300MB 化の feature gate も解除された
> 実装: commit `61d03db` (v3.3.0, build 19) — 2026-06-09

### Phase A: 受信側 embed.gallery viewer 対応 — 完了 ✅

- [x] **[I-G1] `app.bsky.embed.gallery#view` レンダラ追加** — `GalleryCarouselView.swift` を新設。PostCard 等の embed 振り分け箇所で `embed.gallery` ケースを追加
- [x] **[I-G2] ≤4 枚グリッド / ≥5 枚カルーセル分岐** — 4 枚以下は既存 1/2/3/4 枚レイアウト維持、5 枚以上はカルーセル + 枚数バッジ
- [x] **[I-G3] `recordWithMedia` 内 gallery 対応** — `recordWithMedia.media` の union を `embed.images` / `embed.gallery` / `embed.video` 3 通りで処理
- [x] **[I-G4] 未知 union ref のスキップ実装** — `items[]` の将来追加 ref（`#video` 等）を安全にスキップ

### Phase B: 送信側 composer 対応 + 動画 300MB — 完了 ✅

- [x] **[I-G5] `PHPicker.maxSelectionCount = 4` → `10` に拡張**
- [x] **[I-G6] 5 枚以上選択時に `embed.gallery` で送信** — ≤4 枚は `embed.images`、≥5 枚は `embed.gallery` で自動 promote/demote
- [x] **[I-G7] gallery `#image` に alt / aspectRatio 必須付与** — lexicon required を満たす（alt 空文字は許容）
- [x] **[I-G8] 動画上限ガード追加 300MB** — 300MB のクライアントガード追加
- [x] **[I-G9] `app.bsky.video.getUploadLimits` 応答尊重** — サーバ応答の `canUpload` / `remainingDailyBytes` をチェックし、超過時はユーザに通知
- [x] **[I-G10] alt 入力 UI を 10 枚スクロール対応に**

### Phase C: 品質改善 — 完了 ✅

- [x] **[I-G11] カルーセル枚数バッジ表示** — "3 / 7" 形式を右上に
- [x] **[I-G12] lightbox の 10 枚スクロール最適化**
- [x] **[I-G13] 画像上限値の正規化** — `1_900_000` / `950_000` を `2_000_000` / `1_000_000` に正規化
- [x] **[I-G14] gallery embed モデル定義の追加** — `AppBskyEmbedGallery` 相当の Codable モデルを手書きで追加。`thumbnail` → `thumb` マッピング付きデコーダ

### 追加実装（設計書スコープ外）

- [x] **アップロード進捗インジケーター** — 圧縮中 / アップロード中(n/m) / 動画送信中 / 変換処理中 / 投稿中 の 5 段階表示。`PostService.uploadVideo` を 2 段階分割（送信→変換処理）
- [x] **アカウント切り替え時ローディング** — `AccountPickerView` / `SettingsView` に ProgressView 追加
- [x] **MediaSaveHelper / ThreadView / NotificationItemView の gallery 対応**

---

## Phase 11: ウォーターマーク（2026-04-08）— 完了 ✅

> 実装: commit `e447a5e` — 2026-04-08

- [x] **WatermarkSettings モデル** — `Models/WatermarkSettings.swift`: `enabled` / `preset` / `customText` / `position` / `opacity` / `fontSize` / `textColor` / `skipVideo` / `confirmBeforePost`。UserDefaults 永続化
- [x] **WatermarkService** — `Services/WatermarkService.swift`: CoreGraphics による画像合成エンジン。8 方向配置（top/center/bottom × left/center/right + random + tile）、タイル配置は -30° 回転・~20% カバレッジ、スマート単行/複数行レイアウト
- [x] **プリセット文言（6種）** — 無断転載禁止 / AI学習禁止(JP) / No AI Training / AI+JP / 撮影・編集 / カスタム入力。11 言語対応
- [x] **位置・不透明度・サイズ・色設定** — 8 方向 / 不透明度 20〜100% / フォントサイズ 8〜20px / W3C 16 色パレット＋HEX 入力
- [x] **設定画面 UI** — `Views/Settings/WatermarkSettingsView.swift`: リアルタイムプレビュー付き設定画面。位置グリッド・スライダー・カラーパレット
- [x] **投稿前確認モーダル** — `ComposeView.swift` 内 `WatermarkConfirmData` struct。1 枚フル表示 / 2 枚以上グリッド。「ウォーターマーク付きで投稿」/「ウォーターマークなしで投稿」の 2 ボタン UX
- [x] **動画スキップ設定** — `skipVideo` 設定。Phase 1 は動画本体へは非適用
- [x] **ComposeView 統合** — `submitPost` ロジックにウォーターマーク合成を統合

---

## Phase 12: Standard Site 拡張リンクカード（2026-05-10）— 完了 ✅

> 実装: commit `0ef2c4a` (受信・送信) / `c2fb7ec` (v3.0.0 Mac Catalyst 同時対応) — 2026-05-10〜30

### 受信側
- [x] **Standard Site URI 抽出** — `LinkPreviewService.swift`: HTML から `<link rel="site.standard.*" href="at://...">` をパース
- [x] **XRPC プレビュー取得** — `fetchStandardSitePreview()`: `app.bsky.embed.getEmbedExternalView` で `ExternalView` 取得。失敗時は OGP フォールバック
- [x] **ExternalView モデル** — `Post.swift`: `ExternalView` / `ExternalSource` / テーマカラー（backgroundRGB / foregroundRGB / accentRGB / accentForegroundRGB）/ `associatedProfiles` / `associatedRefs`
- [x] **3 パターン描画** — `LinkCardView.swift`: document のみ / publication のみ / document + publication。著者情報・ソースブランディング・subscribe リンク対応

### 送信側
- [x] **コンポーザプレビュー** — `ComposeView.swift`: `associatedRefs` / `externalView` フィールドを `LinkPreview` に追加
- [x] **投稿送信** — `PostService` 経由で `associatedRefs` を投稿レコードに含める

---

## Phase 13: グループチャット・プロフィール QR コード（2026-06-13）— 完了 ✅

> 実装: commits `c097af9` → `89f9770` → `45b870e` → `f6016db` (Phase 1〜4) + `61401b0` (QR) — v3.4.0 (build 20)

### 13-A: グループチャット Phase 1 — 受信側対応 ✅
- [x] **GroupConvo モデル** — `Conversation.swift`: `ConvoKind` enum (`.direct` / `.group`)、`GroupConvo` struct（name / memberCount / memberLimit / lockStatus / joinLink / joinRequestCount）
- [x] **システムメッセージ表示** — `SystemMessageData` enum (14 種: addMember / removeMember / memberJoin / memberLeave / lockConvo / unlockConvo / lockConvoPermanently / editGroup / createJoinLink / editJoinLink / enableJoinLink / disableJoinLink ほか)。中央寄せ italic 表示
- [x] **招待リンク embed 受信表示** — `JoinLinkEmbedView.swift`: 有効 / 無効化 / 無効リンクの 3 状態カード
- [x] **グループロック中の入力抑止** — `lockStatus: locked` / `locked-permanently` 時は入力欄を非表示にロック通知を表示

### 13-B: グループチャット Phase 2 — 招待リンクから参加 ✅
- [x] **招待 URL in-app 解決** — `bsky.app/chat/<code>` ディープリンク対応
- [x] **参加プレビュー画面** — `JoinLinkView`: グループ名 / メンバー数 / オーナー / 参加 CTA / pending・joined・disabled・invalid 状態
- [x] **参加リクエスト送信** — `requestJoin`: `joined` で会話画面へ自動遷移、`pending` でバナー表示。エラー 6 種のローカライズ表示
- [x] **参加申請の取り下げ** — `withdrawJoinRequest`: `viewer.requestedAt` 存在時に取り下げボタン表示

### 13-C: グループチャット Phase 3 — グループ作成・owner 操作 ✅
- [x] **グループ作成** — `CreateGroupView.swift`: 名前 ≤50 文字 + メンバー ≤49 名選択。ユーザー検索タイプアヘッド
- [x] **メンバー管理（追加・削除）** — `GroupSettingsView.swift`: `addMembers` / `removeMembers`、`getConvoMembers` ページング
- [x] **グループ名編集** — owner のみ。設定画面の編集ダイアログ
- [x] **招待リンク生成・無効化** — `createJoinLink` / `editJoinLink` (joinRule + requireApproval) / `enableJoinLink` / `disableJoinLink`。コピー・URL 表示
- [x] **参加申請承認 / 拒否** — `listJoinRequests` ページング + `approveJoinRequest` / `rejectJoinRequest`
- [x] **グループロック操作** — `lockConvo` / `unlockConvo`。`locked-permanently` は解除 UI 非表示
- [x] **参加リクエスト一覧** — `GroupSettingsView` 内で表示

### 13-D: グループチャット Phase 4 — プライバシー設定・補助機能 ✅
- [x] **グループ招待プライバシー設定** — `allowGroupInvites`: 全員 / フォロー中 / 誰からも。`chat.bsky.actor.declaration/self` レコード更新
- [x] **未読参加申請バッジ** — DM タブに参加申請数バッジ表示
- [x] **macOS Catalyst 会話一覧三点メニュー** — スワイプ非対応のため代替 UI

### 13-E: プロフィール QR コード ✅
- [x] **QR コード生成** — `ProfileQRSheet.swift`: `CIFilter.qrCodeGenerator` で `bsky.app/profile/{handle}` を符号化
- [x] **共有・保存** — リンクのコピー / 共有シート / ギャラリー保存（iOS）/ ファイル保存（macOS Catalyst）
- [x] **macOS Catalyst 対応** — QR ボタン非表示（`#if !targetEnvironment(macCatalyst)`）、保存は `NSSavePanel` 経由

---

## Phase 14: v3.5.0 機能（2026-06-20）— 完了 ✅

> 実装: commit `d0596bc` — v3.5.0 (build 21)

- [x] **OGP 文字コード自動判定** — `LinkPreviewService.swift` / `ShareATProtoClient.swift`: Content-Type / `<meta charset>` を優先し `CFStringConvertIANACharSetNameToEncoding` で全 IANA charset 名に対応（Shift_JIS / EUC-JP 等の非 UTF-8 サイト文字化け解消）
- [x] **チャット内メッセージ返信（Bluesky v1.125 対応）** — コンテキストメニュー「返信」→ コンポーザー返信先チップ（キャンセル可）→ `sendMessage` で `replyTo: { messageId }` 付与。受信メッセージの返信先プレビュー表示・タップでスクロール＋フラッシュ。`ReplyTargetNotFound` ローカライズ表示
- [x] **引用元ポストのタップで ThreadView に遷移** — `QuoteEmbedView` に `onTap` コールバックを追加
- [x] **返信先 @handle 表示** — `ReplyRef` モデル拡張
- [x] **DM 送信後のフォームクリア修正**

---

## UX改善（2026-06-21）— 完了 ✅

> 実装: commit `a12f9b1`

### 共通
- [x] **フィードピン同期修正** — ピンを外したフィードがフィード一覧に残る問題を修正（`savedFeedsPrefV2` の `pinned` フラグを参照）

### macOS (Catalyst)
- [x] **返信・Cmd+N 時のテキストエリア自動フォーカス**
- [x] **文字サイズ変更機能** — 小 / 標準 / 大 / 特大の 4 段階（`AppSettings.fontSize`）
- [x] **リロードボタン** — ツールバーに追加
- [x] **macOS 通知** — フォアグラウンド 30 秒ポーリング + `UNUserNotificationCenter`
- [x] **プロフィール説明文のリンクをクリック可能に** — `detectFacets` で自動検出
- [x] **Cmd+Return で投稿送信** — `UIKeyCommand` 経由
- [x] **Edge/ブラウザ URL 共有** — `title` + `url` パラメータ対応
- [x] **プルダウンメニューのチェックマーク連動修正**
- [x] **フォロー/フォロワー並び順統一** — Following → Followers → Posts

### iOS
- [x] **タイムラインの左右スワイプでフィードタブ切替**
- [x] **画像拡大時のドラッグ（パン）操作対応**

---

## Bluesky 認証マーク対応（2026-05-20）— 完了 ✅

> 実装: commit `2c58cda` — v3.1.0

- [x] **認証バッジ表示** — `app.bsky.actor.defs#verificationState` を読み取り、認証済み / 信頼された認証機関を表示名横にバッジ表示
- [x] **認証通知対応** — `verified` / `unverified` reason の通知表示

---

## Phase 15: v3.7.0 機能 — v3.6.0 テスターフィードバック対応（2026-06-24）— 完了 ✅

> 実装: commit `1fcdf75` — v3.7.0 (build 23)

### iOS
- [x] **フリックジェスチャー改善** — `DragGesture(minimumDistance: 20)` に変更、`onEnded` で移動量チェック追加、角度制限を 2.0 に厳格化
- [x] **画像拡大後のスクロール改善** — ピンチ/ドラッグ分離、バウンド制限、プリフェッチ、ページインジケーター修正

### macOS (Catalyst)
- [x] **返信レースコンディション修正** — `replyToPost` 設定後に `DispatchQueue.main.async` で `showCompose = true` を遅延
- [x] **フォントサイズ設定の適用拡大** — 通知・DM・会話一覧・投稿フォームに `fontSize.bodyFont` 適用
- [x] **リンクカード OGP 改善** — `og:image`/`og:description` の正規表現バグ修正、`twitter:*` フォールバック追加、プロトコル相対URL対応
- [x] **ComposeView リンクカード自動生成** — `.task` で `initialText` 内 URL を検出して OGP フェッチ
- [x] **macOS メディアピッカー統合** — 写真/ビデオを統合ボタン1つに集約（`UIDocumentPickerViewController`）
- [x] **クリップボード画像ペースト** — `CatalystTextEditor` で `paste:` をオーバーライド
- [x] **entitlements 追加** — `com.apple.security.files.user-selected.read-only`

### Share Extension
- [x] **URL 取得修正（macOS Catalyst）** — `loadItem` が返す `NSData` を `String → URL` に変換
- [x] **ページタイトル自動補完** — OGP フェッチ後に `card.title + "\n" + URL` でテキスト補完
- [x] **表示名修正** — `CFBundleDisplayName = kazahana`

### データ
- [x] **タイムラインパースエラー解消** — `SafeDecodable<FeedViewPost>` ラッパー導入、`PostEmbed` に try/catch フォールバック追加

---

## Phase 15 追加対応: v3.7.1〜v3.7.3 テスターフィードバック対応（2026-06-29〜2026-08-23）— 完了 ✅

> 実装: commit `8347392` / `a909dec` / `25b62cf`（v3.7.1）、`4c55a29` / `4fb5f5d`（v3.7.2 build 25）、`ee4b475`（v3.7.3 build 26）

### v3.7.1（2026-06-29）
- [x] **フィード切替スワイプ改善（iOS）** — `DragGesture` から `TabView(.page)` に変更し、ネイティブのページングスワイプ（慣性・ライブフィードバック）を実現
- [x] **フィード非表示バグ修正** — `showAllFeedsInSelector = true` 時に `hiddenFeedURIs` が無視されていた問題を解消
- [x] **フィード管理刷新** — `savedFeedsPrefV2` を正本とし、Bluesky 側のフォロー/削除が管理画面に反映されるよう修正。↺ボタンは `.task(id:)` で確実に再取得
- [x] **フィード選択の表示修正** — `showAllFeedsInSelector` ON/OFF の表示ロジック修正、OFF 時にドロップダウンボタンが消える問題を修正、「閉じる」ボタンを左上に統一
- [x] **Share Extension** — クロップ・ALT テキスト設定に対応、画像プレビューを3列グリッド化・個別削除ボタン追加
- [x] **新規投稿の画像プレビュー** — 3列グリッドに変更
- [x] **ATProtoClient** — URL キャッシュを無効化し、リフレッシュ時に最新データを取得
- [x] **macOS D&D** — `.onDrop` による画像・動画のドラッグ＆ドロップ添付と PNG ドロップ失敗の修正（`loadFileRepresentation` 方式）を実装したが、ボタンクリックを奪うため v3.7.1 で削除（「将来タスク」参照）

### v3.7.2（2026-07-05）
- [x] **アニメーション GIF** — ImageIO でフレーム抽出・再生する `AnimatedImageView` を追加。アップロード時は GIF データを保持し JPEG 変換をスキップ
- [x] **macOS 二重起動** — `MacSceneDelegate` で既存シーンをチェックし重複シーンを破棄
- [x] **macOS 自動ログイン** — `SessionStore.load()` に App Group UserDefaults キャッシュのフォールバックを追加（Keychain ロック時対応）
- [x] **macOS チャットのキーアサイン** — Enter 改行／Shift+Enter 送信（`CatalystChatTextEditor`）

### v3.7.3（2026-08-23）
- [x] **macOS 二重起動防止の強化** — `flock` によるプロセスレベルの排他制御を追加（`LSMultipleInstancesProhibited` のフォールバック）

---

## Phase 16: v3.8.0 機能（2026-09-05）— 完了 ✅

> 実装: commit `4ea6808` — v3.8.0

- [x] **動画 ALT テキスト表示** — サムネイル左下に ALT バッジ + 動画下に ALT テキスト本文（タイムライン / スレッド / 通知 / 引用投稿内の全表示面）
- [x] **動画 ALT 入力 UI** — 投稿作成画面の動画プレビューに ALT ボタン + 編集シート
- [x] **引用投稿内メディア描画** — `QuoteEmbedView` に画像 / 動画 / リンクカードを表示（`EmbedRecordView` に embeds フィールド追加）
- [x] **OP スレッド番号付けバッジ** — `FeedViewPost` の `opThreadPostIndex` / `opThreadPostCount` を読み取り、著者行に「2/3」形式のバッジ（`OpThreadBadge`）
- [x] **メンション通知修正** — プロフィールからの自動メンション挿入で DID を `resolvedMentions` に渡し、正しいファセットを生成
- [x] **Catalyst 機能強化の実現性検討** — システムトレイ / D&D の検討結果を「将来タスク」に記録

---

## Phase 17: v3.8.1 機能 — Desktop parity（2026-10-10）— 完了 ✅

> 実装: commit `ccce8dc`（kazahana-ios#2）— v3.8.1 (build 28)、iOS / macOS とも 2026-10-10 審査提出、2026-10-11 審査通過・ストア公開

- [x] **被フォロー表示** — プロフィールのハンドル横に「あなたをフォローしています」バッジ（`viewer.followedBy`、自分のプロフィール・ブロック中は非表示）
- [x] **フォロー中一覧の被フォロー表示** — フォローボタンに代えて「あなたをフォローしています / あなたをフォローしていません」を表示（Desktop `FollowingList` 準拠）
- [x] **グループチャットの送信者表示** — `chat.bsky.convo.getConvoMembers` を `convo.members` にマージし、同一送信者の連続投稿の先頭のみ送信者名を表示、タップでプロフィールへ。名前解決は 表示名 → ハンドル → 短縮 DID
- [x] **システムメッセージのデコード修正** — `systemMessageReferredUser`（DID のみ）を `ChatMember` としてデコードしていたため、メンバー追加・退出等のシステムメッセージが破棄されていた不具合を修正
- [x] **i18n** — `profile.followsYou` / `profile.notFollowsYou` を 11 言語で追加
- 見送り: アバター表示・「5 分以内」ブロック化（Android と同じく要件緩和、kazahana#22）

---

## Phase 18: iPhone Duo 対応（2026-10-10）— 完了 ✅

> 実装: commit `3501214`（kazahana-ios#3）、`87923b3`（kazahana-ios#6）— v3.9.0 (build 29)、iOS 版のみ 2026-10-12 審査提出、2026-10-13 審査通過・ストア公開（macOS 版は見送り）。PLATFORM_MATRIX 更新: kazahana#24、#27

### 検証環境
- [x] **Xcode 27.1 RC を併設** — `/Applications/Xcode-27.1.app`（`xcode-select` は 27.0 正式版のまま）。iOS 27.1 シミュレータの iPhone Duo で検証
- [x] **ビルド確認** — Xcode 27.1 RC（iPhone Duo）・Xcode 27.0（iOS Simulator / Mac Catalyst）でビルド成功

### 表示検証
- [x] **外側ディスプレイ（縦・横）** — 全幅で正常表示。タブバー・ツールバーは側面に縦配置（システム標準 `TabView` / `toolbar` で自動対応）
- [x] **内側ディスプレイ（縦・横）** — 全幅で正常表示。横画面は iPad 版と同じく右端のバー領域を除き全幅（最大幅制限は Catalyst のみ）
- [x] **一部折りたたみ（縦の折り目）** — レイアウト変化なし。縦スクロールのタイムラインのため HIG 上許容と判断

### 修正
- [x] **フィードタブ帯のはみ出し修正** — 横スクロールのフィードタブ帯がセーフエリア外（側面のステータスバー下）まで描画されていたため `.clipped()` を追加（`TimelineView.swift`）
- [x] **プロフィールのタブ帯のはみ出し修正** — 外側ディスプレイでプロフィールのタブ帯（投稿／返信／メディア…）の右端がステータスバーの下まで描画されていたため、同じく `.clipped()` を追加（`ProfileView.swift`）。アプリ内の横スクロールの帯はこの 2 箇所のみ

### 将来検討
- [x] **外側ディスプレイでの主なシートの表示確認** — 投稿作成・設定・スレッドなど。文字だけのツールバーボタン（「投稿する」等）は縦配置に入らないため配置を確認 → 2026-10-10 内側・外側の全画面を目視確認、問題なし
- [x] **開閉時の状態保持の確認** — 外側 ↔ 内側の切り替えでスクロール位置・入力中の内容が保たれるか → 2026-10-10 確認、スクロール位置はほぼ同じ位置に保持される
- [ ] **折りたたみ領域（ReservedRegion）対応** — 一部折りたたみ時に画像・ボタン等を折り目から避ける個別レイアウト（必要性が出たら検討）

### v3.9.0 リリース（2026-10-12）
- [x] **バージョン** — 3.9.0 (build 29)（commit `5672e44`）。Duo 対応を前面に出すため 3.8.2 ではなく 3.9.0
- [x] **ビルド** — Xcode 27.1 RC でアーカイブ・アップロード
- [x] **iOS 版のみ審査提出** — macOS 版で利用者に見える変更はチャット「ロック解除」表示修正（`c065977`）のみのため見送り。次回 macOS リリースで同梱する（build 30 以降）
- [x] **iPhone Duo 用ストアスクリーンショット** — 外側（縦 1398×2034）2 枚、内側（横 2853×2007）3 枚（タイムライン・プロフィール・Safari との左右分割）。Apple Product Bezels と合成。他人のアカウントやほかのプラットフォーム名（ガイドライン 2.3.10）が映らないよう構成
- [x] **審査通過・公開** — 2026-10-13 (JST) App Store 公開（日本・米国ストアで 3.9.0 を確認）

---

## リポジトリ整理（2026-10-10）— 完了 ✅

> 実装: commit `ff6965a`（kazahana-ios#4）、`105a536`、`0979721`

### ShareExtension フォルダ整理
- [x] **ゼロ幅スペース（U+200B）入りのフォルダを解消** — ソースフォルダ `Share<ZWSP>Extension/` を `ShareExtension/` に改名し、`project.pbxproj` の同期フォルダ・`INFOPLIST_FILE`・`CODE_SIGN_ENTITLEMENTS` を更新
- [x] **エンタイトルメントの一本化** — 実際に使われていた `Share<ZWSP>Extension<ZWSP>/` 内のファイルを同内容の `ShareExtension/ShareExtension.entitlements` に統合。未使用の旧エンタイトルメント（旧 `ShareExtension/`、`kazahana<ZWSP>-ios<ZWSP>/`）を削除
- [x] **Swift ファイル先頭コメント・pbxproj のフォルダ参照コメント** のゼロ幅スペースを除去
- [x] **動作確認** — ビルド後のエンタイトルメント（App Group / keychain-access-groups）が整理前と同一。シミュレータで Safari → 共有シート → kazahana → 投稿画面（本文・リンクカード OGP 取得）→ キャンセルまで確認（投稿は未実行）

### 単体テスト
- [x] **ビルドエラー修正** — テンプレートのまま `@testable import kazahana_ios` になっていたのを、本体のモジュール名 `kazahana` に修正。`kazahana-iosTests` のビルド・実行が成功

### 残課題
- [ ] **ターゲット名・プロダクト名のゼロ幅スペース** — `Share<ZWSP>Extension` ターゲット / `.appex` / スキーム名に残存。変更すると `.appex` 名と Swift モジュール名が変わり Info.plist の `$(PRODUCT_MODULE_NAME).ShareViewController` にも影響するため、v3.8.1 審査完了後に別作業で対応

---

## 単体テスト（2026-10-10）— 完了 ✅

> Swift Testing。ネットワーク・Keychain に依存しない処理が対象。iOS 27.0 / 27.1（iPhone Duo）で 91 件成功

- [x] **RichTextParser** — Facet 検出の UTF-8 バイト位置（日本語・絵文字）、URL の全角句読点での終端、メンション・ハッシュタグ、`buildFacets`、AttributedString へのリンク付与
- [x] **投稿モデル** — `SafeDecodable` による壊れた投稿のスキップ、OP スレッド位置、`$via`、Facet、embed（画像・ギャラリー・外部リンク・動画・unknown）
- [x] **チャット** — 短縮 DID、名前解決、メッセージ種別、DID のみの参照ユーザー、システムメッセージ種別
- [x] **BSAF・避難誘導** — タグ解析、フィルタ、重複キー、GitHub URL 変換、Bot 定義、避難誘導判定
- [x] **避難所・都道府県** — 距離・方位角、最近傍検索、距離表示、都道府県検索
- [x] **モデレーション** — システムラベル、打ち消しラベル、成人向け・グラフィック設定（App Group の設定は各テストで復元）
- [x] **リンクプレビュー・セッション** — Standard Site URI 抽出、文字コード判定、DID ドキュメントからの PDS 解決
- [x] **UI 起動テストの無限ループ回避** — Xcode 27.0 で `runsForEachTargetApplicationUIConfiguration = true` が同一構成を繰り返し終了しないため `false` に変更

### テストで見つかった不具合の修正
- [x] **チャットの「ロック解除」が「ロック」と表示される** — `SystemMessageData` で `UnlockConvo` が `lockConvo` の末尾一致に先に掛かっていた。判定順を修正
  - 2026-10-10 シミュレータ（iPhone Duo / iOS 27.1）でテスト用グループを作成し、ロック → ロック解除を操作。チャットに「グループがロックされました」→「ロックが解除されました」と表示され、解除後に入力欄が戻ることを確認（kazahana-ios#5）
- [x] **`Prefecture.from(partialName: "")` が北海道に一致する** — 空文字を除外

---

## iPadOS 27 ウィンドウリサイズ対応（2026-10-14 登録）— 未着手

> 背景: iOS 27 / iPadOS 27 SDK 以降、`UIRequiresFullScreen = YES` を指定しても全画面固定にならず、ウィンドウはリサイズされる（ドラッグ終了時にまとめて変わる「段階的リサイズ」）。Apple の TN3192（2026-10-09 更新）による。kazahana-ios はこのキーを使っておらず iPadOS 26 から自由リサイズ対象のため、**必須改修はなし**（2026-10-14 調査）
> - 調査結果: `UIRequiresFullScreen` 未設定、起動画面あり（`UILaunchScreen_Generation`）、iPad は 4 方向対応、`UIScreen` 直参照なし、最小サイズ制限（400×600）は Catalyst のみ
> - 参考: [TN3192](https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key)、WWDC25 Session 282、WWDC26 Session 278

### 任意対応
- [ ] **iPhone の画面向きに PortraitUpsideDown を追加** — TN3192 は自由リサイズの条件に「全方向の画面向きに対応」を挙げている。iPhone は `INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone` に上下逆さまがない（`project.pbxproj` の 2 か所）。ホームボタンのない iPhone ではシステムが上下逆さまを除外するため、影響はホームボタンのある機種のみ。「4 方向のうち欠けがあると自由リサイズの対象外」とする第三者ブログ（beta 4 時点）の記述は未確認

### 動作確認（iPadOS 27 シミュレータ）
- [ ] **ウィンドウを最小まで縮めたときの表示** — タイムライン・スレッド・プロフィール・DM・設定。極端に縦が短い場合も確認
- [ ] **シート・全画面系の表示** — 投稿作成・画像ビューア・動画プレーヤー・プロフィール QR（240pt 固定）・避難誘導コンパス（220pt 固定）
- [ ] **リサイズ中・後の状態保持** — スクロール位置・入力中の内容がリサイズ後も保たれるか

---

## v3.9.1 バグ修正（2026-10-17 登録）— 完了 ✅

> 発端: macOS 版ユーザーからの報告（2026-10-15、v3.8.1 (28) / macOS 27.0.1）

### 返信のスレッドがつながらない
- [x] **返信レコードの `root` を修正** — 返信先が返信のときも、返信先の投稿を `root` にしていた（初回コミットから）。会話の 2 段目以降への返信が別スレッドへの返信として扱われ、kazahana では返信線が出ず、公式 Web では前後の会話が表示されなかった。返信先の `record.reply.root` があればそれを使うよう修正（`ComposeView.swift`、Desktop `PostActions.tsx` と同じ方式）
  - 2026-10-17 シミュレータ（iPhone 17 Pro Max）で @kazahana.app から @osprey74.com の投稿へ 2 段の返信を作成。3 段目のレコードの `reply.root` が元投稿、`reply.parent` が 2 段目を指すこと、`getPostThread` で 3 段がつながることを公開 API で確認
  - 修正前に投稿された返信のレコードは直らない
  - 2026-10-17 kazahana の画面で返信線が表示されることを目視確認

### スクロール時のクラッシュ（macOS）
- [x] **原因調査・回避** — `UIScrollEvent _adjustedDeltaForPanWithAcceleration:honoringScrollDirectionPreference:` で例外。アプリのフレームは `App.main` のみで、Mac Catalyst 内部の不具合と推定（未確定）。環境依存とみて v3.9.1 では対応せず、ユーザーからの情報（入力機器・スクロール補助アプリ・ナチュラルスクロール設定・画面・頻度）や同種のクラッシュ報告が集まったら再調査
  - 2026-10-17 ユーザーから回答: ロジクール製マウス＋ Logi Options+ 使用（スクロール速度 50%・方向 標準・スクロール力 50%・スムーズスクロール OFF・SmartShift OFF・ラチェットモード）。起動直後・数時間後とも何度も発生。レポートは 3.8.1 (28)、macOS 27.0.1 (26A434)、Mac15,3
  - Options+ が加工したスクロール入力を Catalyst が想定外の値として扱い、内部チェックで例外になったと推定（未確認）。アプリ側に `UIPanGestureRecognizer` などスクロールへ介入するコードはない
  - 「開いていた画面」は同時に起動していた他アプリの一覧として回答されたため、kazahana のどの画面で落ちるかは不明
  - 同じシンボルでの既知の報告は Web 検索では見つからなかった
  - [x] ロジクール製マウス＋ Options+ を同じ設定にして手元で再現を試す — 2026-10-26 App Store 版 3.9.2 で再現（macOS 27.0.1）。起動直後のホーム画面でホイールスクロールを続けると数十秒〜1分ほどで落ちる
    - 仕組み: スクロールのたびに `-[UIScrollEvent _adjustedDeltaForPanWithAcceleration:honoringScrollDirectionPreference:]` で `*** Assertion failure in <private>, UIScrollEvent.m:618`（`NSInternalInconsistencyException`、理由は `<redacted reason>`）が起き、AppKit が例外を握りつぶす。4 回たまると `-[UIApplication sendEvent:]: sendEvent: nesting level: 5; exceeded maximum: 4` となり `EXC_BREAKPOINT (SIGTRAP)` で終了する。呼び出し元は `-[UIGestureRecognizer _internalShouldReceiveEvent:]`（ジェスチャー認識の判定）。直前に `[com.apple.Gestures:Critical] [!] <private> has been in <private> phase for <private>` も出る
    - Options+ のエージェント（`com.logi.cp-dev-mgr`）を `launchctl bootout` で止めた状態でも同じアサーションで落ちた（Options+ 有効時より時間はかかった）ため、Options+ は原因ではない
    - タイムラインにアプリ独自のジェスチャーはない（`DragGesture` などは画像ビューア・切り抜きのみ）
  - [x] 入力機器の切り分け（2026-10-26）— Magic Mouse（連続スクロール）ではアサーション 0 件で落ちない。ノッチ付きホイール（Logicool Pebble Mouse 2 M350s、ラチェット）でのみ発生
  - [x] 最小構成の Catalyst アプリ（scratchpad の ScrollTest）で切り分け — `List` / `.refreshable` / 横スクロールのタブバー / `TabView` + `NavigationStack`（kazahana と同じ構成）/ `ScrollView` + `LazyVStack` / 行の `.onTapGesture`・`.contextMenu`・`.onHover` はいずれもアサーション 0 件。**`AttributedString` の `.link` を含む `Text` を並べただけで再現**（アサーション 4 回で落ちる）。同じ文字列を `UITextView`（編集不可・スクロール不可）で表示すると 0 件
  - [x] kazahana のデバッグビルドで切り分け — 投稿セルを本文テキストだけにすると 0 件、埋め込み・アクションバーを外しても落ち、本文をリンクなしの `Text` にすると 0 件。原因は本文のリンク付き `Text`（`RichTextParser.attributedString`）
  - [x] **回避（`92a6f25`）** — `RichTextView` を追加し、投稿セル本文・スレッドの中心投稿・プロフィールの自己紹介・チャットのメッセージを置き換え。Catalyst のみ `UITextView` で表示（リンク以外のクリックは背後の SwiftUI に素通し、リンクは SwiftUI の `openURL` に渡す）。iOS は従来どおり `Text`。修正後はスクロールイベント 2,000 件超でアサーション 0 件、リンク・投稿タップ・右クリックメニュー・いいね等の動作を確認
  - [x] Feedback Assistant に報告 — **FB25324141**（2026-10-26 送信。対象: デベロッパテクノロジーとSDK / Mac Catalyst / SwiftUI / 不正な/予期しない動作 / macOS 27.0.1（26A434）。最小再現プロジェクト CatalystLinkScrollCrash・クラッシュレポート・sysdiagnose を添付）
  - [ ] テスターに修正版（v3.9.4）を案内し、解消したか確認

### macOS 版で見つかった不具合（2026-10-26、クラッシュ修正の動作確認中に発見）
- [x] **ハッシュタグをクリックしても検索欄が空になる（`ff95622`）** — macOS 版はタブ切替時に `TabView` を作り直す（`166360d` 以来）ため、`SearchView` の State に保持したハッシュタグが消えていた。`SearchView.pendingHashtag`（static）に保持し、検索画面の表示時に取り出すようにした
- [x] **タイムラインの返信ボタンで新規投稿の画面になる（`9045de6`）** — `.sheet(isPresented:)` と別 State の `replyToPost` では返信先が反映されないことがあった。他画面と同じ `.sheet(item:)` に変更（引用も同様）
  - 2026-10-26 macOS 版で両方の修正を確認、iOS シミュレータでも動作を確認

### v3.9.1 リリース（2026-10-17）
- [x] **バージョン** — 3.9.1 (build 30)
- [x] **iOS / macOS 版の審査提出** — 2026-10-17 両方提出。macOS 版は v3.9.0 で見送ったチャット「ロック解除」表示修正（`c065977`）も同梱
- [x] **審査通過・公開** — iOS / macOS とも公開済み（2026-10-25 時点で確認）

### 見つかった不具合
- [x] **`kazahana://post/<AT-URI>` が開けない** — パーセントエンコードした AT-URI を渡すと `url.pathComponents` がデコード後に `/` で分割し、`at:` だけが残っていた（「Invalid at-url (got "at:")」）。生のパス（`percentEncodedPath`）から AT-URI を復元する `MainTabView.postURI(fromDeepLink:)` を追加。未エンコードの AT-URI も受け付ける
  - 単体テスト 3 件を追加（`DeepLinkTests.swift`、全 94 件成功）。2026-10-17 シミュレータで `kazahana://post/<エンコード済み AT-URI>` を開き、3 段のスレッドが返信線つきで表示されることを確認
- [x] **新規作成したリストがフィード選択に出ない** — v3.7.1（`25b62cf`）で preferences（`savedFeedsPrefV2`）を正本にした際、自分のキュレーションリストをマージする処理も削除していた。作成しただけのリストは preferences に入らないため、Desktop では選べるのに iOS / macOS では選べなかった。`FeedService.getAllSavedFeedItems` に `getMyLists(actor:)` のマージ（重複除去）を戻した（Desktop `useMyLists` と同じ方式）。自分のリストは削除すれば `getLists` から消えるため、フォロー解除したリストの自動消去とは衝突しない
  - 2026-10-17 @osprey74.com でブラウザから新規作成したリスト（preferences 未保存）がホームフィード管理・フィード選択に表示され、選択してタイムラインが表示されることを iOS シミュレータ（iPhone 17 Pro Max）と macOS 版で確認

### v3.9.2 リリース（2026-10-25）
> v3.9.1 (build 30) のアーカイブ（2026-10-17 11:47）後にコミットした「新規作成したリストがフィード選択に出ない」修正（`f1b969a`）を出すためのリリース
- [x] **バージョン** — 3.9.2 (build 31)
- [x] **iOS / macOS 版のアップロード** — 2026-10-25 Xcode 27.0 でアーカイブし、`xcodebuild -exportArchive` で両方アップロード成功
- [x] **Paid Applications Schedule への同意** — 2026-10-25 同意済み。 App Store Connect に「既存アプリの更新には Account Holder が Business で Paid Applications Schedule（Schedule 2）に同意する必要がある」と表示（2026-10-25）。審査提出の前に対応する
- [x] **iOS / macOS 版の審査提出** — 2026-10-25 両方提出
- [x] **審査通過・公開** — iOS / macOS とも公開済み（2026-10-26 確認）

### v3.9.3 バグ修正（2026-10-26）
- [x] **macOS 版でホームフィード管理の並べ替えができない** — ドラッグした行を離すと元の位置に戻る。コードは v3.7.1 から変わっておらず、Xcode のコンソールに `Cannot find representation conforming to type 'com.apple.uikit.private.drag-item'`（`NSItemProviderErrorDomain Code=-1000`）が出ていたため、macOS 27 の Catalyst 側でドラッグのデータ受け渡しが失敗していると判断（OS の不具合かは未確定）。編集モードを State で保持する方法、行ごとの `.draggable` / `.dropDestination` でもドロップが確定しなかったため、macOS 版のみ表示中の各行に ↑↓ ボタンを付けて並べ替える方式に変更。iOS 版は従来どおりドラッグ
  - ボタンの読み上げ用文言 `settings.moveUp` / `settings.moveDown` を 11 言語で追加
  - 2026-10-26 macOS 版で ↑↓ による並べ替えとフィード選択への反映を確認
- [x] **表示に切り替えた行に並べ替えハンドルが付かない** — 非表示セクションと表示セクションの行が同じ ID（URI）だったため、表示に切り替えた行が非表示セクションの行（並べ替えなし）として使い回されていた。非表示セクションの行 ID を `hidden:<URI>` に分けた
  - 2026-10-26 iOS シミュレータ（iPhone 17e）で、表示に切り替えた行にもハンドルが付きドラッグで並べ替えられることを確認
- PLATFORM_MATRIX は機能の有無が変わらないため更新なし

### v3.9.3 リリース（2026-10-26）
- [x] **バージョン** — 3.9.3 (build 32)
- [x] **iOS / macOS 版のアップロード** — 2026-10-26 Xcode 27.1 (27A9275) でアーカイブし、`xcodebuild -exportArchive` で両方アップロード成功
- [x] **iOS / macOS 版の審査提出** — 2026-10-26 両方提出
- [x] **審査通過・公開** — 2026-10-27 までに iOS / macOS とも公開

### v3.9.4 リリース（2026-10-26）
> v3.9.3 は審査中のためそのまま公開し、macOS スクロール時クラッシュの回避と上記 2 件の修正を v3.9.4 として続けて出す（総司さん判断）
- [x] **バージョン** — 3.9.4 (build 33)
- [x] **iOS / macOS 版のアップロード** — 2026-10-26 Xcode 27.1 (27A9275) でアーカイブし、`xcodebuild -exportArchive` で両方アップロード成功
- [x] **iOS / macOS 版の審査提出** — 2026-10-27 両方提出（v3.9.3 の公開後）
- [x] **審査通過・公開** — 2026-10-28 公開（総司さんより報告）

---

## v3.9.5 メンテナンスリリース（2026-11-15 登録）
> プッシュ通知の接続設定を、ソースではなくビルド設定ファイル（Git 管理外）から読む構成に変更する。

### ビルド設定の変更
- [x] **`Config/App.xcconfig`** — アプリ本体ターゲットの Debug / Release のベース構成。`#include? "Secrets.xcconfig"` で読み込むため、`Secrets.xcconfig` が無くてもビルドできる
- [x] **`Config/Secrets.example.xcconfig`** — 値なしのひな形。`Config/Secrets.xcconfig` は `.gitignore` に追加
- [x] **`Info.plist`** — `PushAPISecret` = `$(PUSH_API_SECRET)` を追加
- [x] **`PushNotificationService.swift`** — 接続設定を Info.plist から読む。空のときはバックエンド呼び出しをスキップ。登録・削除の成功ログは HTTP 2xx のときだけ出す
- [x] **README** — クローン後に `Secrets.example.xcconfig` をコピーする手順を追記（EN / JA）
- [x] シミュレータ向けビルド成功（設定ファイルなしの状態）

### 動作確認
- [x] iOS 実機でプッシュ通知の登録が成功すること（2026-11-15 確認）
- [x] Mac Catalyst — バックエンド呼び出しは `#if !targetEnvironment(macCatalyst)` で除外されており対象外。起動に問題がないことを確認（2026-11-15）

### v3.9.5 リリース
- [x] **バージョン** — 3.9.5 (build 34)
- [x] **iOS / macOS 版のアップロード** — 2026-11-16 Xcode 27.2 (27B52) でアーカイブし、`xcodebuild -exportArchive` で両方アップロード成功
- [x] **iOS / macOS 版の審査提出** — 2026-11-16 両方提出
- [x] **審査通過・公開** — 2026-11-17 公開（総司さんより報告）

### メモ
- 更新内容（App Store の「最新情報」・告知）は「内部処理の改善と安定性の向上」とする
- Mac Catalyst 版はプッシュ通知バックエンドを呼んでいない。macOS 版はバージョンを揃えるために提出

---

## Desktop v3.6.3 / v3.6.4 parity 対応（v3.10.0、2026-12-20 登録）— ✅ 完了・公開済み
> Desktop v3.6.3 / v3.6.4 で追加された機能のうち、iOS / macOS (Catalyst) に未実装のものを移植する。v3.9.5 のソースで未実装を確認（2026-12-20）。Issue: kazahana#38、PLATFORM_MATRIX の更新: kazahana#37（iOS / Catalyst 列を ❓ → ⬜）。

### 対応する機能
- [x] **代名詞表示**（`app.bsky.actor.profile` の `pronouns`） — プロフィールのハンドル横、返信作成欄の返信先、1:1 DM のヘッダー（相手のプロフィールを `getProfile` で読む）。プロフィールと DM では互いのどちらかがブロックしている場合は非表示。表示のみ
- [x] **プロフィールリンク**（`app.bsky.actor.link`） — `getProfile` の `links` を自己紹介の下にアイコン + タイトルのピルで表示（最大 10 件、タイトル 30 文字まで）。短縮 URL・非 HTTPS・重複・ラベルで隠れるリンクは非表示。表示のみ（`Services/ProfileLinks.swift`）
- [x] **Web 版プロフィールを開く** — `https://bsky.app/profile/{handle}` を外部ブラウザで開く（`handle.invalid` は DID）。自分のプロフィールはヘッダーのボタン、他人のプロフィールは「…」メニューの先頭
- [x] **ハッシュタグメニュー**（このタグで投稿 / タグをコピー） — 投稿の「…」メニューと長押しメニュー、スレッドのフォーカス投稿のメニュー、DM メッセージの長押しメニューに、本文内のタグごとの項目（最大 10 件）を追加（`Views/Common/HashtagMenuItems.swift`）。本文は SwiftUI の `Text` で描いておりタグ単位のメニューを付けられないため、既存メニューに足す形にした（2026-12-20 総司さん承認）。タグのタップで検索へ移る動作は従来どおり。プロフィールの自己紹介内のタグは対象外（Desktop との差）
- [x] **引用一覧の並び替え**（人気順 / 新着順） — `getQuotes` の `sort`（`top` / `latest`）。引用一覧の上部に切り替えを追加（既定は人気順）、ページをまたいだ重複は先頭を残して除去
- [x] **投稿を画像として保存・コピー** — 投稿メニュー（タイムライン・スレッド）の「画像として保存」「画像としてコピー」。投稿カード（著者・本文・画像 4 枚まで / 動画サムネイル・リンクカード・引用・日時）を PNG に描画（`Services/PostImageRenderer.swift`）。モデレーションでぼかされるメディアは描画しない
- [x] **動画の長さ 10 分の事前検査** — 動画を選んだ時点で長さを読み、10 分超はエラー表示。写真ピッカー・カメラ・Finder の 3 経路とも検査（カメラ・Finder は 300MB の検査も追加）。長さを読めない形式はサーバー側の判定に任せる
- [x] **会話一覧の検索**（相手の名前・ハンドル / グループ名） — `ConversationListView` に検索欄を追加。読み込み済みの会話を絞り込み、検索中は続きのページを最大 10 ページまで自動で読み込む
- [x] **クイックリアクションの絵文字変更**（😢 → 😭） — `ChatThreadView.swift` の `reactionPresets`

### 確認
- [x] 第 1 段（Web 版で開く・引用の並び替え・動画の長さ検査・クイックリアクション）: 単体テスト 101 件成功、iOS シミュレータ・Mac Catalyst 向けビルド成功（2026-12-20）。画面での目視確認は未実施
- [x] 第 2 段（代名詞表示・プロフィールリンク・会話一覧の検索）: 単体テスト 116 件成功、iOS シミュレータ・Mac Catalyst 向けビルド成功（2026-12-20）。画面での目視確認は未実施

- [x] 第 3 段のうち「投稿を画像として保存・コピー」: 単体テスト 123 件成功、iOS シミュレータ・Mac Catalyst 向けビルド成功（2026-12-20）。カードの描画はテストで書き出した画像で確認（ライト / ダーク）。実際の投稿での保存・コピーは未確認

- [x] 第 3 段のうち「ハッシュタグメニュー」: 単体テスト 128 件成功、iOS シミュレータ・Mac Catalyst 向けビルド成功（2026-12-20）。画面での目視確認は未実施
- [x] 画面確認（iOS / macOS） — 2026-12-20 総司さんが両方とも確認

### 完了時
- [x] README（EN / JA）を更新
- [x] PLATFORM_MATRIX の iOS / macOS (Catalyst) 列を ⬜ → ✅ に更新（kazahana#37、2026-12-20 マージ済み）

### v3.10.0 リリース
- [x] **バージョン** — 3.10.0 (build 35)
- [x] **iOS / macOS 版のアップロード** — 2026-12-20 Xcode 27.3 (27C47) でアーカイブし、`xcodebuild -exportArchive` で両方アップロード成功
- [x] **リリースノート** — `RELEASE_NOTES_v3.10.0.md`（App Store「最新情報」の日本語・英語の文面を含む）
- [x] **iOS / macOS 版の審査提出** — 2026-12-20 両方提出（総司さんより報告）
- [x] **審査通過・公開** — iOS / macOS とも公開済み（2026-12-22 総司さんより報告）
- [x] 公開後、PLATFORM_MATRIX の備考の「次期リリース」を「v3.10.0」に更新（kazahana#39、2026-12-22 マージ済み）

### メモ
- 「知り合いのいいね表示」「モデレーション受信箱」は Desktop に倣い iOS / Catalyst でも実装しない（2026-12-20 決定、PLATFORM_MATRIX は N/A）
- 「投稿の編集 / 編集済み表示・編集履歴」は公式の正式公開後、「通知タブ分割 / 投稿アラート購読」は API の安定化後に実装する（Desktop と同じ方針、PLATFORM_MATRIX は ⬜）

---

## 既知の課題・TODO

- [x] **ブックマーク**: `app.bsky.bookmark.*` API で実装済み（PostCardView / ThreadView ボタン + プロフィールタブ）
- [ ] **画像読み込み**: 現在 `AsyncImage` を使用。Kingfisher or Nuke の導入を検討
- [x] **Unit Tests**: モデル・サービス層の単体テスト 91 件を追加（2026-10-10）。ネットワーク層（ATProtoClient 等）は未対象
- [x] **Bundle ID**: `com.osprey74.kazahana-ios` のまま使用（変更しない方針に決定）
- [ ] **検索デバウンス**: SearchViewModel は Task キャンセルで対応しているが、厳密なデバウンス実装は未対応

---

## ファイル構成（2026-03-26 棚卸し時点）

```
kazahana-ios/
├── kazahana_iosApp.swift          # AppSettings環境注入・preferredColorScheme適用・BGTask登録
├── ContentView.swift              # ルートビュー + MainTabView + ディープリンク処理
├── Info.plist                     # BGTaskSchedulerPermittedIdentifiers / CFBundleURLTypes / UIAppFonts
├── Localizable.xcstrings          # 11言語対応 String Catalog（ja/en/pt/de/zh-TW/zh-CN/fr/ko/es/ru/id）
├── SmartToy.ttf                   # Material Symbols Rounded サブセット（smart_toy グリフのみ、6.2KB）
├── Models/
│   ├── Session.swift
│   ├── Bsaf.swift                 # BsafBotDefinition / BsafRegisteredBot / BsafParsedTags / BsafDuplicateInfo / BsafError
│   ├── Post.swift                 # PostEmbedCreate / ImageEmbedCreate / BlobRef / VideoEmbedCreate / EmbedImageView(aspectRatio) / tags など
│   ├── PostDraft.swift            # PostDraft: Codable, Identifiable（下書き保存用）
│   ├── Profile.swift              # PinnedPost struct 追加
│   ├── Notification.swift         # AppNotification, isViaRepost, reasonLabel/Icon/Color
│   └── Conversation.swift         # ConvoView / ChatMember / ChatMessageView など DM モデル
├── Services/
│   ├── ATProtoClient.swift        # XRPC クライアント + getRecord + uploadBlob + getWithProxy/postWithProxy
│   ├── AuthService.swift
│   ├── SessionStore.swift
│   ├── AppSettings.swift          # テーマ/via/言語/モデレーション/ポーリング/pinnedFeedURIs/hiddenFeedURIs/showAllFeedsInSelector/bsafEnabled/bsafRegisteredBots（@Observable singleton）
│   ├── ModerationService.swift    # ラベル判定（none/inform/mediaBlur/blur/filter）
│   ├── TimelineService.swift
│   ├── PostService.swift          # createPost / uploadImage / getLikes / getRepostedBy / reportPost / reportAccount
│   ├── RichTextParser.swift       # Facet 解析・AttributedString 変換・自動検出
│   ├── NotificationService.swift  # listNotifications / getUnreadCount / updateSeen
│   ├── GraphService.swift         # follow / unfollow / muteActor / unmuteActor / blockActor / unblockActor / getMyLists / getListMemberships / addToList / removeFromList / getFollowers / getFollows / getAuthorFeed(filter) / getActorLikes
│   ├── SearchService.swift        # searchActors / searchPosts / searchPostsByAuthor
│   ├── FeedService.swift          # getSavedFeeds / getFeed / getTimeline / GraphListView / GraphListViewBasic / FeedSource enum / StarterPack モデル群
│   ├── ChatService.swift          # chat.bsky.convo.* 全 API ラッパー
│   ├── DraftService.swift         # 下書き保存/読込/削除（Documents/drafts/ + UserDefaults JSON）
│   ├── BackgroundRefreshService.swift # BGAppRefreshTask + UNUserNotificationCenter
│   ├── BsafService.swift          # parseBsafTags / shouldShowBsafPost / duplicateKey / severityBorderColor / fetchBotDefinition / checkBotUpdates
│   ├── IAPService.swift           # StoreKit 2 / fetchProducts / purchase / restorePurchases / listenForTransactions
│   └── ClaudeService.swift        # ALT テキスト自動生成（Claude API）
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── TimelineViewModel.swift    # FeedSource対応 + removePost(uri:) + filterAndProcessPosts + BSAF重複検出/フィルタ + ポーリング + savedLists + visibleFeedSources
│   ├── ComposeViewModel.swift
│   ├── ThreadViewModel.swift
│   ├── NotificationViewModel.swift # resolvedRepostURIs キャッシュ
│   ├── ProfileViewModel.swift     # フォロー/ミュート/ブロック 楽観的 UI + ProfileTab enum（6タブ）+ タブ別フィード管理 + ピン留め投稿 + プロフィール内検索
│   ├── SearchViewModel.swift      # タブ切り替え・Task キャンセルデバウンス + filterModeratedPosts + 検索履歴
│   ├── ConversationListViewModel.swift # 会話一覧 + 30秒ポーリング + ミュート/退出
│   └── ChatThreadViewModel.swift  # メッセージ一覧 + 送信 + 削除 + 15秒ポーリング + 既読
├── Views/
│   ├── Auth/
│   │   ├── LoginView.swift        # パスワード表示切替（eye/eye.slash トグル）対応
│   │   └── AccountPickerView.swift # 複数アカウント選択・追加・削除
│   ├── Timeline/
│   │   ├── TimelineView.swift     # FAB・返信・引用・横スクロールタブバー（フィード2件以上で表示）・ナビバー右上にログイン中アカウント @handle 表示（タップでアカウント切替）
│   │   └── PostCardView.swift     # モデレーション(blur/mediaBlur/filter) + 通報メニュー + 共有 + BSAFボーダー/タグバッジ/重複インジケーター
│   ├── Compose/
│   │   ├── ComposeView.swift      # 返信・引用投稿・画像添付・動画添付・スレッドゲート・ポストゲート・下書き
│   │   ├── ImageCropView.swift    # 画像クロップエディタ（オリジナル/正方形/自由、フルスクリーン）
│   │   └── DraftListView.swift    # 下書き一覧シート（スワイプ削除・一括削除）
│   ├── Thread/
│   │   └── ThreadView.swift       # モデレーション(mediaBlur) + 通報メニュー + 共有
│   ├── Notification/
│   │   ├── NotificationListView.swift
│   │   └── NotificationItemView.swift
│   ├── Profile/
│   │   ├── ProfileView.swift      # ProfileScreenView + ProfileHeaderView（3点メニュー付き）+ 横スクロールタブバー（6タブ: posts/replies/media/likes/bookmarks/starterPacks）+ コンパクトヘッダー + ピン留め表示 + 内部検索バー + ミュート/ブロック確認ダイアログ
│   │   ├── AddToListView.swift    # リスト管理シート（自分のリスト一覧・メンバーシップトグル）
│   │   ├── UserListView.swift     # フォロワー/フォロー中一覧 + フォロー/解除ボタン
│   │   ├── ListFeedView.swift     # リストフィード表示（getListFeed・無限スクロール）※ホームフィード管理経由でのみ使用
│   │   ├── FeedGeneratorFeedView.swift # カスタムフィード投稿一覧（getFeed・無限スクロール）※ホームフィード管理経由でのみ使用
│   │   └── StarterPackView.swift  # スターターパック一覧（StarterPackListTabView）+ 詳細（StarterPackDetailView）
│   ├── Search/
│   │   └── SearchView.swift       # SearchView + ActorRowView + SearchPostRowView（スレッド遷移・著者プロフィール遷移）+ 検索履歴一覧
│   ├── Settings/
│   │   ├── SettingsView.swift     # テーマ/言語切替・via表示・モデレーション設定・Claude API キー管理・アカウント情報・ホームフィード管理・BSAFセクション
│   │   ├── FeedManagementView.swift # フィード/リスト表示管理（表示/非表示トグル・ドラッグ並び替え）
│   │   └── BsafBotsView.swift     # BSAF Bot登録・管理（URL入力・動的フィルタチップ・自動フォロー/アンフォロー）
│   ├── Messages/
│   │   ├── ConversationListView.swift # 会話一覧 + ConversationRowView + スワイプアクション
│   │   ├── ChatThreadView.swift   # メッセージバブル + 送信ボックス + コンテキストメニュー削除
│   │   └── NewConversationView.swift  # ユーザー検索 → 会話作成・検索履歴
│   └── Common/
│       ├── AvatarView.swift
│       ├── ImageGridView.swift    # 1枚画像はaspectRatio対応（scaledToFit/最大400pt）・複数枚はグリッドクロップ
│       ├── ImageViewer.swift      # ALTテキストScrollView(maxHeight:100pt)・閉じるボタンshadow・黒半透明背景
│       ├── VideoPlayerView.swift  # AVPlayer + HLS + aspectRatio対応サムネイル
│       ├── LinkCardView.swift
│       ├── QuoteEmbedView.swift
│       ├── BotBadge.swift         # Bot自動化ラベルバッジ（smart_toy グリフ + isBotAccount() ユーティリティ）
│       ├── WrappingHStack.swift   # Layout プロトコル準拠の折り返し水平スタック（BSAFタグチップ用）
│       ├── SafariView.swift        # SFSafariViewController SwiftUI ラッパ（長文投稿サービス連携用）
│       ├── FeedSelectorView.swift # フィード選択シート（showAllFeedsInSelector 対応）
│       ├── PostActorListView.swift # いいね/リポストユーザー一覧
│       ├── PostQuoteListView.swift # 引用一覧
│       ├── ContentWarningView.swift # PostBlurOverlay / MediaBlurOverlay
│       └── ReportView.swift        # 投稿/アカウント通報UI
├── Extensions/
│   ├── IdentifiableString.swift   # Notification.Name.kazahanaDeepLink / searchHashtag 追加
│   ├── String+DateFormatting.swift # relativeFormatted（相対時刻表示）
│   └── View+InteractivePop.swift  # .enableInteractivePop()：ナビバー非表示時もスワイプバック有効化（UIViewControllerRepresentable）
├── Assets.xcassets/
│   └── AppIcon.appiconset/
│       ├── AppIcon-1024.png       # kazahana デスクトップ icon.png から生成（1024×1024）
│       └── Contents.json
└── Documentation/
    └── tasks.md
```

```
ShareExtension/
├── ShareExtension.entitlements    # keychain-access-groups + com.apple.security.application-groups
├── Info.plist                     # NSExtensionActivationSupports{Text,WebURL,Image} 設定
├── ShareViewController.swift      # @objc(ShareViewController) + UIHostingController で SwiftUI をホスト
├── ShareComposeView.swift         # テキスト入力・URLプレビュー（OGP）・画像プレビュー（最大4枚）・投稿送信
├── ShareATProtoClient.swift       # 軽量 AT Protocol クライアント（createPost / uploadImage / fetchLinkCard / detectFacets）
├── ShareModels.swift              # Session / SessionStore（accessGroup 共有）/ ShareSettings / BlobRef / Facet / PostRecordCreate
└── Localizable.xcstrings          # share.title / share.notLoggedIn / share.notLoggedInMessage（11言語）
```

---

## 将来タスク: macOS Catalyst 機能強化

### Catalyst システムトレイアイコン（NSStatusItem）

- [ ] `MacStatusBar` サービスクラスを作成（NSStatusItem ライフサイクル管理）
- [ ] `NSClassFromString("NSApplication")` → `NSStatusBar.system` で NSStatusItem を KVC 経由で作成
- [ ] NSMenu を構築し、既存の `MenuCommandRelay` 経由で SwiftUI と連携
- [ ] `AppSettings` にシステムトレイ表示 ON/OFF 設定を追加
- [ ] `MacSceneDelegate` のライフサイクルでトレイアイコンの表示/非表示を管理

**実現性:** 検証済み。既存の KVC ベース AppKit ブリッジ（`hostWindow` 経由の NSWindow アクセス）が動作実績あり。中程度の工数。

**リスク:** KVC/Objective-C ランタイム依存（Private API ではないが macOS Catalyst の正式サポート範囲外）。App Store Review での指摘リスクは低い。

### Catalyst ドラッグ＆ドロップ画像添付

- [ ] 既存の `SubmitTextView`（UITextView サブクラス）に `UIDropInteraction` を追加
- [ ] `UIDropInteractionDelegate` で画像ドロップを処理（`session.loadObjects(ofClass: UIImage.self)`）
- [ ] Finder からのファイルドロップ対応（`NSItemProvider.loadFileRepresentation` が必要な場合あり）
- [ ] `onDropImages` コールバック経由で `ComposeView` の `selectedImages` に追加
- [ ] 実機検証：SwiftUI ボタンのクリック干渉が発生しないことを確認

**経緯:** v3.7.0 で SwiftUI `.onDrop` を実装→ macOS Catalyst でボタンクリックを奪うため削除（commit 25b62cf）。現在は Cmd+V ペースト + Finder ダイアログで代替中。

**推奨アプローチ:** UIKit レベルの `UIDropInteraction` は SwiftUI のヒットテストに干渉しないため、`.onDrop` の問題を回避可能。実機での動作検証が必須。
