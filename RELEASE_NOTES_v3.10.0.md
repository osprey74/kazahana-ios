# Release Notes — kazahana for iOS / macOS v3.10.0

v3.10.0 (build 35) — iOS / macOS (Mac Catalyst)

## App Store「最新情報」/ What's New

### 日本語

デスクトップ版で先に追加された機能を、iOS 版・macOS 版にも追加しました。

・プロフィールに代名詞とプロフィールリンクを表示するようにしました。
・プロフィールから公式 Web 版（bsky.app）を開けるようにしました。
・投稿を 1 枚の画像として保存・コピーできるようにしました（投稿メニュー）。
・投稿や DM のメニューから、ハッシュタグを付けて投稿したり、タグをコピーしたりできるようにしました。
・引用一覧を「人気順」「新着順」で並び替えられるようにしました。
・会話一覧を相手の名前・ハンドル・グループ名で検索できるようにしました。
・10 分を超える動画は、選んだ時点でお知らせするようにしました。
・DM のクイックリアクションの絵文字を公式アプリに合わせました。

### English

This update brings features from the desktop version to iOS and macOS.

- Profiles now show pronouns and profile links.
- You can open a profile in the official web app (bsky.app).
- Save or copy a post as an image from the post menu.
- Post with a hashtag or copy it from the post and DM menus.
- Sort the quote list by Top or Latest.
- Search the conversation list by name, handle, or group name.
- Videos longer than 10 minutes are now flagged when you select them.
- The DM quick reaction emoji now match the official app.

---

## EN

### New Features

- **Pronouns** — Shown next to the handle on profiles, on the reply target in the composer, and in the header of 1:1 DMs. Hidden when either side blocks the other. Display only; edit them in the official web app.
- **Profile links** — Links set on a profile (`app.bsky.actor.link`) appear below the bio as pills and open in the browser. Up to 10 links; shortened URLs, non-HTTPS links, duplicates, and links hidden by moderation labels are not shown. Display only.
- **Open in Bluesky web** — Open a profile on bsky.app from the header button (your own profile) or the "…" menu (other profiles).
- **Save or copy a post as an image** — "Save as image" and "Copy as image" in the post menu (timeline and thread) render the post as a card with the author, text, up to four images or a video thumbnail, link card, quoted post, and date. Media blurred by moderation is left out.
- **Hashtag menu** — The post menus and the DM message menu list each hashtag in the text, with "Post with tag" and "Copy tag". Tapping a hashtag still opens search.
- **Quote list sorting** — Switch the quote list between Top and Latest (Top by default).
- **Conversation list search** — Filter conversations by name, handle, or group name. More pages load automatically while searching.

### Improvements

- **Video length check** — Videos over 10 minutes are rejected with a message when selected, instead of failing after upload. The 300 MB size check now also applies to videos from the camera and from Finder (macOS).
- **Quick reactions** — The DM quick reaction set is now ❤️ 👍 😂 😮 😭 🎉, matching the official app.

### Documentation

- `README.md` / `README.ja.md` updated with the features above

---

## JA

### 新機能

- **代名詞の表示** — プロフィールのハンドル横、返信作成欄の返信先、1:1 DM のヘッダーに表示します。どちらかがブロックしている場合は表示しません。表示のみで、編集は公式 Web 版で行います。
- **プロフィールリンク** — プロフィールに設定されたリンク（`app.bsky.actor.link`）を自己紹介の下にピルで表示し、タップするとブラウザで開きます。最大 10 件で、短縮 URL、HTTPS でないリンク、重複、モデレーションのラベルで隠れるリンクは表示しません。表示のみです。
- **Web 版で開く** — プロフィールを bsky.app で開けます。自分のプロフィールはヘッダーのボタン、他のユーザーのプロフィールは「…」メニューから開きます。
- **投稿を画像として保存・コピー** — 投稿メニュー（タイムライン・スレッド）の「画像として保存」「画像としてコピー」で、投稿をカード画像にします。著者、本文、画像（4 枚まで）または動画のサムネイル、リンクカード、引用、日時を描きます。モデレーションでぼかされるメディアは描きません。
- **ハッシュタグメニュー** — 投稿のメニューと DM メッセージのメニューに、本文内のハッシュタグごとの項目を表示し、「このタグで投稿」「タグをコピー」を選べます。タグをタップすると検索が開く動作は従来どおりです。
- **引用一覧の並び替え** — 引用一覧を「人気順」「新着順」で切り替えられます（既定は人気順）。
- **会話一覧の検索** — 相手の名前、ハンドル、グループ名で会話を絞り込めます。検索中は続きの会話を自動で読み込みます。

### 改善

- **動画の長さの検査** — 10 分を超える動画は、アップロード後に失敗するのではなく、選んだ時点でメッセージを表示します。300 MB のサイズ検査を、カメラで撮影した動画と Finder から選んだ動画（macOS）にも適用しました。
- **クイックリアクション** — DM のクイックリアクションを、公式アプリと同じ ❤️ 👍 😂 😮 😭 🎉 にしました。

### ドキュメント

- `README.md` / `README.ja.md` — 上記の機能を追記
