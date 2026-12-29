# Claude & Codex Usage

Claude と Codex の使用量（5時間制限・週間制限）を、Mac のデスクトップウィジェットとメニューバーに表示します。

<img src="docs/hero.png" width="400" alt="ウィジェットの動作イメージ">

- **ウィジェット**: 残量のリング、リセットまでの時間、作業中のキャラクター、無料リセットの 🎫
- **メニューバー**: Claude のキャラクターやリングで残量を表示。クリックで詳細と設定
- **ログインが簡単**: 約4週間ごとの Claude の再ログインは、ターミナルなしでボタンから。Mac が2台以上あっても、iCloud 共有でログインは1台だけ（[くわしく](#claude-のログイン)）

> **非公式アプリです。** Anthropic・OpenAI とは関係ありません。「Claude」「Codex」の名称とキャラクターは各社の商標・著作物です。

> 🔰 **このアプリができるまで**：AI への指示の出し方や、Claude と Codex を連携させた方法を [制作記録（docs/making-of.md）](docs/making-of.md) にまとめています。

## 動作環境

| 必要なもの | 内容 |
|---|---|
| Mac | **macOS 26 (Tahoe) 以降**、Apple シリコン（M1 以降） |
| ビルド用ツール | Xcode Command Line Tools（`xcode-select --install`。Xcode 本体は不要） |
| Claude | [Claude Code](https://claude.com/claude-code) CLI に Pro / Max プランでログイン済み（`claude auth login`） |
| Codex（任意） | [Codex CLI](https://github.com/openai/codex) に ChatGPT アカウントでログイン済み |

## インストール

```bash
git clone https://github.com/mizumori-24522/claude-codex-usage.git
cd claude-codex-usage
./build.sh install
```

「アプリケーション」フォルダ（`/Applications`）に `ClaudeCodexUsage.app` が入り、起動します。管理者でないユーザーの場合は、ホームの中の `~/Applications` に入ります。更新するときは `git pull` してから `./build.sh install` をもう一度実行します。

## パネル（使用量と設定）

メニューバーのアイコンをクリック、またはウィジェットを右クリックすると開きます。

| 使用量 | 設定（上） | 設定（下） |
|:---:|:---:|:---:|
| <img src="docs/panel-usage.png" width="260" alt="使用量タブ"> | <img src="docs/panel-settings.png" width="260" alt="設定タブの上半分"> | <img src="docs/panel-settings-2.png" width="260" alt="設定タブの下半分。ログインの更新と iCloud 共有"> |

## ウィジェット

| 操作 | 動作 |
|---|---|
| クリック | 背面にあるときは手前に出す |
| ドラッグ | 移動 |
| 右下か左下の角をドラッグ | 大きさを変える（70〜200%） |
| ダブルクリック | 今すぐ更新 |
| 右クリック | パネルを開く |

サイズ（小・中・大）とスタイルは「設定」で切り替えます。

| ガラス | クリアガラス | ダーク |
|:---:|:---:|:---:|
| ![ガラス](docs/style-regular.png) | ![クリアガラス](docs/style-clear.png) | ![ダーク](docs/style-dark.png) |

### 無料リセット（🎫）

配られた「無料リセット」の残り回数を、キャラクターの上に 🎫 で表示します。期限の7日前からオレンジ、2日前から赤になります。

![期限まで余裕あり・7日以内・2日以内](docs/reset-tickets-deadline.png)

- **Codex**: 自動で取得します
- **Claude**: API から取れないため手で入力します。Claude アプリの「設定 → 使用量 → 上限のリセット」の有効期限を、パネルの「設定 → Claude の無料リセット」に入れ、使ったら × で消します。急ぐときは、パネルの「使用量」タブにある **＋／−** ボタンで枚数だけを増減できます（＋ で足した分は期限が未入力になり、色での期限の知らせは出ません）

<img src="docs/claude-reset-settings.png" width="362" alt="Claude の無料リセットの入力欄">

### 作業風景

この Mac の Claude Code と Codex のセッション記録から、作業中・確認待ち・完了を読み取ってキャラクターで表示します。会話の内容は表示・送信しません。

![作業風景のデモ](docs/work-scene.gif)

- 動きは「設定 → 動き」で選べます（片手で入力／ノートPC／**PCデスク**）。PCデスクは、椅子に座ってデスクトップのパソコンに向かう風景です
- 作業中は、画面とキャラクターの間を**やわらかな光の粒子**がたくさん行き来します。「設定 → 光の粒子」でオフにすると負荷が軽くなります
- **キャラクターだけ表示**：ウィジェットにマウスを乗せると右上に小さなボタンが出ます。1回押すと 2 体のキャラクターだけの小さな表示になり、もう1回で元に戻ります。画面が狭いときやスクリーンショットのときに
- キャラクターのデザインは「公式どおり」と、同じ形にほっぺと小さな光を足した「ほっぺ・光つき」から選べます

- 完了したのにまだそのアプリを開いていないときは、頭の上に**青い丸**が付きます
- 「設定 → ChatGPT アプリの作業も検知」をオンにすると、ChatGPT アプリで開いているチャットの処理中も Codex に反映します（アクセシビリティの許可が必要。読むのは「処理中」の表示だけです）
- 対象はこの Mac のローカルの作業だけです。クラウドや別の Mac の作業は検知できません

## メニューバー

![メニューバーのキャラクター](docs/character-styles.png)

「設定 → メニューバー → スタイル」で選べます。**キャラクター**は5時間の残量に応じて体が下から満ち、更新中は跳ねます。ほかにリング・ミニバー・2段の数字などがあります。

![まばたきと更新中の動き](docs/character-animation.gif)

## 色の意味

![色の段階](docs/color-levels.png)

使用率が上がるほど、水色 → 緑 → 紫 → 黄 → 橙 → 赤 と変わります（上限に近いほど段階を細かくしています）。Claude の色は「設定 → Claude の色の段階」で編集できます。

## 仕組み

- **Claude**: Claude Code CLI がキーチェーンに保存しているトークンを**読むだけ**で、`https://api.anthropic.com/api/oauth/usage` を呼びます。トークン切れ（約8時間ごと）のときは `claude -p "ok" --model haiku` を実行して CLI 自身に更新させます（最大15分に1回・数百トークン程度。設定でオフにできます）
- **Codex**: Codex CLI の `codex app-server` に `account/rateLimits/read` で問い合わせます。このアプリはトークンに触れません

「混雑中・16:10 に自動で再取得」と出たら、API に「リクエストが多すぎる」と言われた状態です。表示中の数値はそのまま使え、時刻になると自動で取り直します。

> Claude のエンドポイントは非公開 API、`codex app-server` は実験的機能です。将来の仕様変更で表示できなくなる可能性があります。

### Claude のログイン

Claude CLI のログインには期限（約4週間）があります。期限の3日前からパネルに「ログインを更新」ボタンが出ます。押すとブラウザが開き、claude.ai にログイン済みなら「承認」を押すだけで完了します（中身は公式の `claude auth login` です）。「設定 → 更新」からはいつでも更新できます。

Mac が2台以上あるときは、「設定 → 更新 → Claude の数字を iCloud で共有」を両方でオンにすると、ログインは1台で済みます。ログイン済みの Mac が使用量の数字だけを iCloud Drive の `ClaudeCodexUsage` フォルダに書き、未ログインの Mac がそれを表示します（12時間より古い数字は使いません）。トークンやアカウント名は書きません。

## 開発者向け

ネットワークに接続せずに、見た目をサンプルデータで描画できます。

```bash
build/ClaudeCodexUsage.app/Contents/MacOS/ClaudeCodexUsage --work-scenes build/work-scenes
build/ClaudeCodexUsage.app/Contents/MacOS/ClaudeCodexUsage --character-animation build/animation-preview
build/ClaudeCodexUsage.app/Contents/MacOS/ClaudeCodexUsage --activity
```

## アンインストール

「ログイン時に起動」をオンにしている場合は、先にオフにしてから実行します。

```bash
pkill -x ClaudeCodexUsage; rm -rf /Applications/ClaudeCodexUsage.app ~/Applications/ClaudeCodexUsage.app; defaults delete local.claudecodexusage
```

## 参考

- [steipete/CodexBar](https://github.com/steipete/CodexBar): 同じ Claude OAuth エンドポイントと、`codex app-server` の RPC を使うメニューバーアプリ
- [nicholaspsmith/claude-usage-menubar](https://github.com/nicholaspsmith/claude-usage-menubar) など

## ライセンス

MIT License（[LICENSE](LICENSE)）
