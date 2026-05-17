# v0 + Claude Code 運用ガイド

v0 で生成した Next.js プロジェクトを Vercel に乗せ、Vercel Toolbar コメントを起点に Claude が修正 PR を返す運用フローを、ゼロから構築〜日常運用までを 1 本でカバーするガイド。

Claude Code の全サーフェス (Web / CLI / Desktop / VS Code) に対応しています。

> 検証: 2026 年 5 月時点の公式ドキュメント ([code.claude.com/docs](https://code.claude.com/docs/), [docs.claude.com](https://docs.claude.com)) で確認した内容に基づいています。

## 目次

- **Part 1. セットアップ (初回のみ)**
  - [§0 サーフェスの選び方](#0-サーフェスの選び方)
  - [§1 必要なアカウント](#1-必要なアカウント-初回のみ)
  - [§2 v0 → GitHub → Vercel](#2-v0--github--vercel-全サーフェス共通)
  - [§3 Claude Code 本体のインストールと初期接続](#3-サーフェス別-claude-code-本体のインストールと初期接続)
  - [§4 認証・MCP セットアップ](#4-認証mcp-セットアップ-ローカル共通-clidesktopvs-code)
  - [§5 初回プロンプト](#5-初回プロンプト-全サーフェス共通--コピペ用)
  - [§6 動作確認](#6-動作確認)
- **Part 2. 日常運用**
  - [§7 自動修正フローの仕組み](#7-自動修正フローの仕組み-web-限定)
  - [§8 Toolbar コメントの書き方](#8-toolbar-コメントの書き方)
  - [§9 ブランチ運用](#9-ブランチ運用)
  - [§10 Claude セッションの作法](#10-claude-セッションの作法)
  - [§11 人間が気をつけること](#11-人間が気をつけること)
- **Part 3. トラブルシューティング・補足**
  - [§12 つまずきポイント早見表](#12-つまずきポイント早見表)
  - [§13 ライセンス・プラン](#13-ライセンスプラン補足)
  - [§14 関連ドキュメント / 公式リンク](#14-関連ドキュメント--公式リンク)

---

## Part 1. セットアップ (初回のみ)

### §0. サーフェスの選び方

| サーフェス | 強み | 弱み | プラン要件 |
| --- | --- | --- | --- |
| **Web** (https://claude.ai/code) | ・PR / Toolbar の自動修正フロー対応<br>・ローカル環境構築不要<br>・複数セッション並列可 | ・ローカルファイル操作はクラウド経由<br>・`~/.claude/` 同期不可 | Pro 以上 (Web セッションは Pro 最小、Max 推奨) |
| **CLI** | ・shell の `gh` / `vercel` と同居<br>・スクリプト連携が強い<br>・MCP のローカル開発に便利 | ・auto-resume なし (人が起動)<br>・ターミナル UI のみ | Pro 以上 |
| **Desktop** | ・GUI で見やすい<br>・PR モニタリング (Auto-fix トグル) | ・auto-resume はポーリング型 | Pro 以上 |
| **VS Code Extension** | ・コードと同じ画面で対話<br>・Checkpoints (rewind) サポート | ・大きなリファクタは画面狭くなる | Pro 以上 |

推奨パターン:
- 個人開発 → **Web + CLI 併用** (Web で運用フロー、CLI で精密作業)
- チーム開発 → **Web をベース**に、コードを深く触る人は **VS Code Extension** を併用

> 自動修正フロー (Toolbar コメント / CI 失敗 → 自動で Claude が修正 PR) は **Web 限定** です。ローカルサーフェスは人が指示を出す前提です。

### §1. 必要なアカウント (初回のみ)

| サービス | URL | プラン |
| --- | --- | --- |
| Anthropic (Claude) | https://claude.ai | Pro 以上 (Web 使用なら Max 推奨) |
| GitHub | https://github.com/signup | Free で可 |
| Vercel | https://vercel.com/signup | Hobby で十分動く、Pro なら Toolbar 高度機能 |
| v0 | https://v0.app | Vercel と同アカウントで自動連携 |

組織で動かす場合、管理者に以下を依頼:
- GitHub Organization Member 招待 (repo 作成権限)
- Vercel Team Member 招待 (Project 作成権限)
- Anthropic Team / Enterprise (Web 共有を組織で運用するなら)

### §2. v0 → GitHub → Vercel (全サーフェス共通)

#### 2.1 v0 でコード生成 → GitHub Push

1. https://v0.app で UI を生成
2. 画面右上の **"Sync with a repo"** (旧称: "Add to GitHub") で新規 repo を作成
3. Visibility: Private で可
4. default branch: `main`

> v0 の UI ボタン名は変わることがあります。見当たらない場合は "GitHub" を含むメニューを探してください。`gh repo create` で手動 push も可。

#### 2.2 Vercel に接続

1. https://vercel.com/new → "Import Git Repository" で該当 repo を選択 → Deploy
2. デプロイ完了後、Project Settings:
   - **Settings → Toolbar → Live Feedback Comments** を **Enabled**
   - **Settings → Git → Production Branch** が `main`

これでプレビュー URL の右下に 💬 アイコンが出ます。

### §3. サーフェス別: Claude Code 本体のインストールと初期接続

自分が使うサーフェスのセクションだけ実施。複数のサーフェスを使う場合は全て。

#### 3.1 Claude Code Web

1. https://claude.ai/code を開く (要 Pro 以上)
2. 初回は **GitHub App のインストール** が要求される (organization の場合は admin に承認依頼)
3. "Connect GitHub" から対象 repo を選択
4. セッション設定:
   - **Branch**: 作業ブランチ名を指定 (例: `claude/setup-XXX`)
   - **Default permission mode**: 最初は "Ask before each action" が安全
5. "New Session" で起動
6. §5 の初回プロンプトを投入

> **Auto-fix トグル** は PR 作成後に PR の CI ステータス UI 上に出現します (セッション開始時ではない)。

#### 3.2 Claude Code CLI

```bash
# インストール (現在の推奨は公式インストーラ)
# macOS / Linux
curl -fsSL https://claude.ai/install.sh | bash
# Windows (PowerShell)
irm https://claude.ai/install.ps1 | iex

# 補助: Homebrew (macOS)
brew install --cask claude-code

# 補助: 既存の npm 環境を使う場合
npm install -g @anthropic-ai/claude-code

# 起動と認証
claude --version
cd /path/to/your-repo   # クローン済み repo に移動
claude                  # 初回は OAuth ブラウザ認証

# サインアウト/別アカウント切替
claude logout
```

認証情報は `~/.claude/credentials.json` に保存。同一マシン上の Desktop / VS Code Extension はこの認証を共有します。

#### 3.3 Claude Code Desktop (Mac / Windows)

1. https://claude.com/download から OS 別インストーラを取得
2. インストール → 起動 → Anthropic アカウントでサインイン
3. 左サイドの "Open project" → repo のディレクトリを指定
4. PR 画面で **"Auto-fix" トグル** を ON にすると、PR の CI 失敗時に Desktop アプリが自動修正セッションを開始 (ポーリング型 — Web のような即時 webhook ではない)

CLI を同マシンに導入済みなら、認証・Skill・MCP 設定はすべて共有されます。

#### 3.4 Claude Code VS Code Extension

1. VS Code → Extensions パネルで `anthropic.claude-code` を検索 (公式拡張)
2. インストール → アクティビティバーに Claude アイコンが追加
3. Sidebar から Sign In → ブラウザで OAuth 完了
4. プロジェクトを VS Code で開いた状態でチャットパネルが repo を自動認識

特徴:
- **Checkpoints**: 会話の rewind / fork が可能
- **インラインジャンプ**: コード参照を Cmd+Click で開ける
- CLI / Desktop と認証・Skill・MCP を共有

### §4. 認証・MCP セットアップ (ローカル共通: CLI/Desktop/VS Code)

ローカル系サーフェスは `gh` / Vercel CLI / MCP server をセットアップしておくと Claude の動作範囲が広がります。Web のみ使う場合は §4.4 だけ実施してください。

#### 4.1 GitHub: gh CLI 認証

```bash
# インストール
brew install gh           # macOS
winget install GitHub.cli # Windows
sudo apt install gh       # Ubuntu (リポジトリ事前追加が必要、gh docs 参照)

# 認証 (Web ブラウザ経由 推奨)
gh auth login
# - GitHub.com
# - HTTPS
# - Authenticate Git: Yes
# - Login with web browser

# 確認
gh auth status   # ✓ Logged in to github.com account <user>

# スコープが不足する場合
gh auth refresh -s repo,read:org,workflow
```

これで:
- `git push` が自動で通る
- Claude Code CLI / Desktop / VS Code の CI ステータスバッジが点灯する
- `gh pr checks`, `gh pr view` などが Claude のシェル経由で使える

#### 4.2 GitHub MCP server

```bash
# 1. PAT を発行
# https://github.com/settings/personal-access-tokens
# Scopes: repo, read:org, workflow

# 2. MCP サーバを追加 (チーム共有なら --scope project)
claude mcp add --transport http github https://api.githubcopilot.com/mcp/ \
  --header "Authorization: Bearer ghp_xxxxxxxxxxxx" \
  --scope project

# 確認
claude mcp list
# セッション中: /mcp で接続状態が見える
```

> `--scope project` の場合は `.mcp.json` がリポジトリに作られます。`Authorization` ヘッダ部分は `${GITHUB_TOKEN}` 形式で環境変数参照に書き換えてから commit してください (トークンを直接 commit しない)。

#### 4.3 Vercel MCP server

Vercel MCP は OAuth (PAT 不要)。Vercel 公式: https://vercel.com/docs/mcp

```bash
# 1. MCP サーバ追加
claude mcp add --transport http vercel https://mcp.vercel.com --scope project

# 2. Claude セッション内で OAuth
/mcp
# Vercel の行で Authenticate を選択
# ブラウザで承認 → 完了

# 確認
/mcp   # Connected と表示されれば OK
```

これで Toolbar スレッド一覧 / Deployment ログ / Project 設定が Claude から触れます。

#### 4.4 Web セッションでの MCP

Web には `claude mcp add` がありません。代わりに:

1. ローカルで `.mcp.json` を作る (`claude mcp add --scope project` で生成)
2. トークンは環境変数参照に書き換える:

```json
{
  "mcpServers": {
    "github": {
      "transport": "http",
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer ${GITHUB_TOKEN}"
      }
    },
    "vercel": {
      "transport": "http",
      "url": "https://mcp.vercel.com"
    }
  }
}
```

3. リポジトリに commit & push
4. Web のセッション設定で `GITHUB_TOKEN` を Secrets として登録
5. 新規 Web セッション起動時に自動ロード (`/mcp` で確認可能)

### §5. 初回プロンプト (全サーフェス共通 / コピペ用)

サーフェスを問わず、新規プロジェクトのセッションの最初の発言として以下を貼ります。

````text
このリポジトリは v0 で生成された Next.js プロジェクトです。
これから Vercel Toolbar のコメントを起点に Claude が修正→PR の
フローを回したいので、まず最初に「現状診断 + 土台整備」をして
ください。以下を順に進めてください。

## A. 現状診断 (read-only、結果を箇条書きで報告)

1. package.json の framework / Node 要件 / scripts を確認
2. 既存の .github/workflows があるか、ESLint / Prettier / TS の
   設定状態を確認
3. `pnpm install --frozen-lockfile` が通るか
4. `pnpm typecheck` (なければ tsc --noEmit) のエラー件数
5. `pnpm lint` のエラー件数 (config が壊れているならその旨)
6. `pnpm build` がローカルで通るか
7. .vercel/project.json があるか (なければ手動で設定が必要)

報告したら、私の承認を待たずに次の B 以降に進んでよいです。

## B. 最低限の土台整備

8. package.json に下記 scripts を足す
   - "typecheck": "tsc --noEmit"
   - "lint": "eslint ."
   - "build": "next build" (既にあればそのまま)
   `packageManager` フィールドが空なら使っている pnpm の
   バージョンを記載 (例: "pnpm@10.33.0")

9. eslint.config が壊れていたら作り直す
   - Next.js 16 以降: `eslint-config-next/core-web-vitals`
     を flat config で直接 import
   - v0 生成コード由来の noisy rule
     (react/no-unescaped-entities,
      react-hooks/set-state-in-effect,
      @next/next/no-img-element,
      no-unused-vars, prefer-const 等) は warn に下げて、
     CI を一旦緑にする
   - rules-of-hooks 違反や TDZ 参照など、明確なバグだけ
     error として残して即修正する

10. TS の型ドリフトを軽減する
    - 既存データに合わせて型を optional に広げる方が、
      データを書き換えるより安全
    - react-simple-maps など型のない外部 lib は
      types/*.d.ts に最小限の ambient declaration を追加
    - data files の Record ネスト過多など明確なバグは修正
    - 「ignoreBuildErrors: true」は意図的に残してよい

11. .github/workflows/ci.yml を新規作成
    - PR と main への push で発火
    - typecheck / lint / build を**並列ジョブ**で実行
       (どのジョブが落ちたか個別に分かるように)
    - pnpm セットアップは `corepack enable` を使う
       (pnpm/action-setup と packageManager の version 指定が
        競合するため)
    - node-version: 22, ubuntu-latest, timeout-minutes は 10〜15

## C. 初回 PR

12. 上記の変更を 1〜3 コミットに分けて、現在のブランチに
    commit & push する (コミットメッセージは日本語可)

13. Web セッションで「Auto-fix」を ON にする予定なら PR 作成まで
    進めて構いません。それ以外のサーフェス (CLI/Desktop/VS Code)
    は PR を作成する前に確認を取ってください。

## D. 動作確認チェックリストの提示

最後に、私がブラウザ上で確認すべき項目を提示してください。
例:
- [ ] Vercel プレビュー URL が READY になっている
- [ ] 画面右下に Vercel Toolbar の💬 が表示される
- [ ] GitHub Actions の 3 ジョブが緑
- [ ] PR コメント欄に Vercel preview / Comment links がある

報告は Markdown で。途中で判断に迷う箇所があれば AskUserQuestion
で確認してください。
````

> CLI/Desktop/VS Code でこのプロンプトを使う場合は「Auto-fix を ON に〜」の文言を「人が PR を作る前に確認」と読み替えてください。

### §6. 動作確認

PR ができたら以下を確認します。

- [ ] Vercel Preview URL が READY になっている
- [ ] プレビュー画面右下に Vercel Toolbar の 💬 が表示される
- [ ] GitHub Actions の typecheck / lint / build が全て緑
- [ ] PR コメント欄に Vercel から Preview / Comment のリンクが投稿されている
- [ ] **(Web 利用時)** PR の CI ステータスバーに Auto-fix トグルが見える
- [ ] **(Web 利用時)** Toolbar に 💬 コメントを書いて 1〜2 分後、Claude セッションが自動再開して修正 commit が来る
- [ ] **(ローカル利用時)** `claude` 起動 → `/mcp` で Vercel が `Connected` と表示される

ここまで動けばセットアップ完了。Part 2 に進みます。

---

## Part 2. 日常運用

### §7. 自動修正フローの仕組み (Web 限定)

Web セッションで Auto-fix を有効化すると、以下のループが回ります。

```text
                        ┌─ ① Vercel Toolbar コメント (人間)
                        ▼
                ┌──────────────────────┐
                │ Vercel               │
                │ Preview Comments check │ ② 未解決があれば check failure を投稿
                └──────┬───────────────┘
                       ▼
                ┌──────────────┐
                │ GitHub PR    │
                │ Auto-fix ON  │ ③ CI failure を検知 → Claude セッション再開
                └──────┬───────┘
                       ▼
                ┌──────────────┐
                │ Claude       │
                │ Session      │ ④ MCP 経由で Toolbar スレッド一覧取得
                │              │ ⑤ 該当コード特定 → 修正 → commit & push
                │              │ ⑥ スレッドを resolved にして返信
                └──────┬───────┘
                       ▼ ⑦ Vercel が check を緑に戻す (ループ終了)
```

ポイント:
- 「Toolbar コメント → Claude」は直接 webhook ではない。Vercel の "Preview Comments" check が GitHub に状態を投げ → Auto-fix がそれを拾う間接ルート
- Auto-fix トグルは **PR ごとに ON にする** (セッション全体ではない)
- 修正は同じ作業ブランチに追加 commit される (PR ID は変わらない)
- Webhook 通知は中間状態のエコーで failure 扱いが届くことがある。Claude 側は毎回 `list_toolbar_threads(unresolved)` を確認してから動くのでノイズで二重修正は起きにくい

#### Claude が自動で起きるトリガー (Web)

| Event | 何が起きるか |
| --- | --- |
| PR の CI 失敗 | 失敗ジョブのログから原因推定 → 修正コミット → push |
| Toolbar の新規コメント (未解決) | 該当ファイル特定 → 修正コミット → push → スレッドに対応報告 → resolved |
| GitHub PR review コメント (`subscribe_pr_activity` 後) | 内容を踏まえて修正 |

> ローカルサーフェスにはこの自動再開機能はありません。人が `claude` を起動して「Toolbar のコメント直して」と発話する運用になります。

### §8. Toolbar コメントの書き方

```text
✅ よい: 「年齢層」の文字が逆さまで表示されているので修正してください
✅ よい: カードの上下の余白が大きすぎるので全体を縮めてください
✅ よい: 棒グラフも色を合わせてください  (※ スクショと組み合わせると最強)

❌ ぼんやり: かっこよくして
❌ 範囲不明: ここおかしい
```

ポイント:
- **どこ** (Toolbar の要素選択で自動的にセレクタが付くので問題なし)
- **何を** (現状と期待値の差を書く)
- **やってほしくないこと** があれば明記 (「色だけ変えて、サイズは触らないで」など)

> **スクショ + 一文** が一番効率がよい。

### §9. ブランチ運用

| ブランチ | 用途 |
| --- | --- |
| `main` | 本番デプロイ (Vercel Production) |
| `claude/<topic>-XXX` | Claude セッションが作業する PR ブランチ |

- **1 PR = 1 Toolbar セッション分の修正**、というスタイルがクリーン
- Claude は同じブランチに追加 commit するだけなので、PR ID は変わらない
- main にマージしたら次のラウンドのために新ブランチでセッションを開く

### §10. Claude セッションの作法

Claude 側が守るべきルール (`CLAUDE.md` にも記載):

- Push 前に typecheck / lint を確認している (CI 待たない)
- 重要な決定 (削除、別 PR 化、大規模リファクタ) は `AskUserQuestion` で確認
- Toolbar スレッドは「対応しました + 何をしたか」を簡潔に返信して resolved にする
- ブランチ名・PR 番号・コミット SHA をなるべく報告に含める

### §11. 人間が気をつけること

1. **同じ PR を 2 つのセッションで触らない**
   - Webhook で勝手に起きる枠と、手動セッションが重なると push 競合が起きる
2. **main ブランチで Claude を走らせない**
   - 必ず PR ブランチ。何かあったら revert できる
3. **マージは人間が行う**
   - Auto-merge は基本オフ。CI が緑 + Toolbar が全 resolved を目視確認してからマージ
4. **大きな機能追加は普通のローカル開発で**
   - 小〜中の修正ループには Claude + Toolbar が圧倒的に速いが、新画面追加など構造変更は普通に手を動かす方が早いことも多い

---

## Part 3. トラブルシューティング・補足

### §12. つまずきポイント早見表

#### セットアップ系

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| Toolbar の 💬 が出ない | Vercel Project Settings で OFF | Settings → Toolbar → Comments を ON |
| Auto-fix トグルが見当たらない | PR がまだ作られていない | 先に PR を作成、CI ステータスバーで確認 |
| Web セッションが自動起動しない | Auto-fix が PR で OFF / Pro プラン未満 | PR 上で Auto-fix を ON、プラン確認 |
| ローカル `claude` が動かない | OAuth 未完了 / PATH 設定なし | `claude logout && claude` で再認証 |
| `claude mcp add` 後も Disconnected | OAuth 未完了 (Vercel など) | セッション内 `/mcp` から Authenticate |
| CI install が失敗 | `pnpm/action-setup` と `packageManager` 競合 | workflow から pnpm/action-setup を外し `corepack enable` 使用 |
| `pnpm install --frozen-lockfile` が失敗 | lockfile が古い | ローカルで `pnpm install` し直して lockfile を commit |
| Vercel build が失敗 | TS エラーで止まる | `next.config.mjs` で `typescript.ignoreBuildErrors: true` |
| Web 版 Claude で CI バッジが灰色 | gh CLI 未インストール (リモート環境では仕様) | 仕様。ローカル CLI 版を併用すれば点灯 |
| Web で MCP が一切ない | `.mcp.json` 未 commit | local の `claude mcp add --scope project` で生成 → commit |

#### 運用中

| 状況 | 対処 |
| --- | --- |
| Claude が同じ修正を繰り返す | 該当 thread を一度 resolved にしてから書き直す |
| webhook が連発して落ち着かない | Toolbar の未解決スレッドを全部捌くと自然に止まる |
| PR が増えて分からない | `mcp__github__list_pull_requests` か GitHub UI で整理 |
| 型エラーが大量に出始めた | 一旦 lint rules を warn に下げて、別 PR で型整備 |
| Vercel Preview が壊れた | Vercel UI から該当 Deployment を rollback |
| Toolbar コメントが PR に反映されない | 作業 branch が PR と異なる |
| 文字化け (`U+FFFD ���`) | データのコピー時に encoding 喪失 |

### §13. ライセンス・プラン補足

> プラン要件は頻繁に変わるため、契約前に必ず公式ページで確認してください。
>
> - Anthropic プラン一覧 (最新): https://claude.com/pricing
> - Claude Code が含まれるプラン詳細: https://code.claude.com/docs/en/setup

2026 年 5 月時点の大まかな目安:

| プラン | Web セッション | CLI/Desktop/VS Code | Auto-fix | 備考 |
| --- | --- | --- | --- | --- |
| Pro | ⚠️ 利用制限あり | ✅ | ⚠️ | チーム共有なし |
| Max | ✅ | ✅ | ✅ | Web 拡張、自動化向き |
| Team / Enterprise | ✅ + 共有 | ✅ | ✅ | 組織管理、SSO、監査ログ |

> 最新の制限値・含まれる機能は公式ページが正です。本表は契約判断の参考としてのみ使ってください。

### §14. 関連ドキュメント / 公式リンク

#### このリポジトリ内
- [`docs/operations/SKILLS.md`](./docs/operations/SKILLS.md) — Claude Code Skills + MCP 設定 (全サーフェス)
- [`docs/operations/HANDOVER.md`](./docs/operations/HANDOVER.md) — 他プロジェクトへの展開・引き継ぎ手順
- [`docs/fde-workflow.md`](./docs/fde-workflow.md) — FDE 標準ワークフロー (プラグイン連携の全体像)
- [`docs/fde-stack.md`](./docs/fde-stack.md) — FDE 標準スタック (Next.js / shadcn / Vercel など技術選定)
- [`docs/communication-three-principles.md`](./docs/communication-three-principles.md) — コミュニケーション 3 原則 (`fde-office-hours` / `fde-pitch-review` で参照)

#### 公式
- Claude Code 全体: https://code.claude.com/docs/
- セットアップ: https://code.claude.com/docs/en/setup
- Web (claude.ai/code): https://code.claude.com/docs/en/claude-code-on-the-web
- Desktop: https://code.claude.com/docs/en/desktop
- VS Code Extension: https://code.claude.com/docs/en/vs-code
- MCP server 設定: https://code.claude.com/docs/en/mcp
- Skills: https://code.claude.com/docs/en/skills
- Vercel Toolbar: https://vercel.com/docs/workflow-collaboration/comments
- Vercel MCP: https://vercel.com/docs/mcp
- Anthropic プラン: https://claude.com/pricing
