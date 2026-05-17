# SKILLS.md - Claude Code Skills セットアップガイド (汎用)

Claude Code で **Skills** (再利用可能なプロンプトテンプレート) を全サーフェスで使えるようにするための、ゼロからのセットアップ手順。
プロジェクト固有の内容は含めず、複数プロジェクトで使い回せる汎用ルールとしてまとめています。

本ガイドは以下を対象に書かれています:

- Claude Code **CLI** (npm でインストールするターミナル版)
- Claude Code **Desktop** (Mac / Windows のアプリ版)
- Claude Code **VS Code Extension**
- Claude Code **on the Web** (https://claude.ai/code, クラウド実行)

> ℹ️ **このドキュメントについて**
>
> Claude Code の **Skills + MCP server** を汎用的にセットアップする手順。
> 本 `claude-skills` マーケットプレイスの 9 Plugin は内部に SKILL を含むため、Plugin として配布する場合は本ドキュメントの個別 Skill 設定は不要。
> **プロジェクト固有の `.claude/skills/`** を追加する場合や、新しい MCP server を導入する場合の参照として使う。

> このリポジトリ専用の Skills 一覧は末尾の §A 「このプロジェクトで使う Skill」を参照。

---

## 0. 全体マップ

```
┌──────────────────────────────────────────────────────────────┐
│  Skills と MCP は Claude Code 全サーフェスで共通の仕組み      │
│                                                              │
│  ┌─ Skills (SKILL.md) ─────┐  ┌─ MCP servers (.mcp.json) ─┐ │
│  │ プロンプト/手順の再利用   │  │ 外部ツール/API への橋渡し │ │
│  │ ・/skill-name で起動    │  │ ・GitHub, Vercel, Slack 等 │ │
│  │ ・description で自動起動 │  │ ・Skill から呼び出し可能   │ │
│  └─────────────────────────┘  └───────────────────────────┘ │
│                                                              │
│  共有方式:                                                   │
│  ・~/.claude/skills/ (個人) ── CLI/Desktop/VSCode 共有       │
│  ・.claude/skills/  (リポジトリ) ── Web 含む全サーフェス     │
└──────────────────────────────────────────────────────────────┘
```

| 保存場所 | CLI | Desktop | VS Code | Web |
|---|---|---|---|---|
| `~/.claude/skills/` (個人 Skill) | ✅ | ✅ | ✅ | ❌ |
| `.claude/skills/` (プロジェクト Skill, git管理) | ✅ | ✅ | ✅ | ✅ |
| `~/.claude.json` (個人 MCP 設定) | ✅ | ✅ | ✅ | ❌ |
| `.mcp.json` (プロジェクト MCP 設定, git管理) | ✅ | ✅ | ✅ | ✅ |

**運用ルール**:
- チーム共有したいもの → 必ずリポジトリ側 (`.claude/skills/` と `.mcp.json`)
- 自分専用 → ホーム側 (`~/.claude/skills/` と `~/.claude.json`)
- Web サーフェスを使う場合 → ホーム側は同期されないのでリポジトリ側必須
- **複数プロジェクトに横展開したい場合** → 本 `claude-skills` マーケットプレイスの Plugin として配布するのが最も摩擦が少ない (採用先は `.claude/settings.json` の `extraKnownMarketplaces` を 1 行書くだけ)

---

## 1. 前提: アカウント・ツール

### 1.1 必須アカウント

| サービス | URL | 用途 |
|---|---|---|
| Anthropic (Claude) | https://claude.ai | 全サーフェスの認証 |
| GitHub | https://github.com | コード管理 + GitHub MCP の OAuth/PAT |
| Vercel (オプション) | https://vercel.com | デプロイ + Vercel MCP |

### 1.2 ローカルマシンに必要なソフト

```bash
# Node.js LTS (v20+)
# nvm / volta などで導入

# パッケージマネージャ
corepack enable        # pnpm を使う場合
# または npm install -g pnpm

# GitHub CLI
# macOS
brew install gh
# Windows
winget install GitHub.cli
# Linux (Debian/Ubuntu)
sudo apt install gh    # 事前にリポジトリ追加が必要、詳細は gh docs

# Vercel CLI (オプション)
npm install -g vercel
```

---

## 2. サーフェス別: Claude Code 本体のインストールと認証

### 2.1 CLI

```bash
# インストール
npm install -g @anthropic-ai/claude-code

# プロジェクトディレクトリで起動
cd /path/to/your-repo
claude

# 初回起動時に OAuth が走るので、ブラウザでサインイン
# 認証情報は ~/.claude/credentials.json に保存される

# 確認
claude --version
```

### 2.2 Desktop (Mac / Windows)

1. https://claude.com/download から OS 用インストーラを取得
2. インストール → 起動 → Anthropic アカウントでサインイン
3. **CLI と同じ `~/.claude/` を読む**ので、後述の MCP 設定や Skill は CLI と共通

### 2.3 VS Code Extension

1. VS Code → Extensions → "Claude Code" を検索 → インストール
2. コマンドパレット (`Cmd/Ctrl + Shift + P`) → `Claude Code: Sign In`
3. ブラウザに飛んで認証 → VS Code に戻ると Claude パネルが使用可能
4. **CLI と同じ `~/.claude/` を共有**

### 2.4 Web (claude.ai/code)

1. https://claude.ai/code を開く → ブラウザでサインイン
2. **"Connect GitHub"** で対象 repo を選択 (organization の場合は admin が許可済みであること)
3. セッション設定で:
   - Branch を指定 (default は新規ブランチ)
   - 必要に応じて `Auto-fix CI & address comments` を ON
4. **"New Session"** で起動

> Web は **クラウド側で fresh clone** されるので、ローカルの `~/.claude/` は見えません。リポジトリ側 (`.claude/skills/`, `.mcp.json`) に置いた設定だけが効きます。

---

## 3. 認証セットアップ (CLI / Desktop / VS Code 共通)

ローカル系サーフェスでは下記をシェル経由で済ませます。一度実行すれば 4 サーフェス中 3 つに効きます (Web を除く)。

### 3.1 GitHub: gh CLI 認証

```bash
gh auth login

# 対話プロンプト:
# ? What account do you want to log into?  → GitHub.com
# ? What is your preferred protocol?         → HTTPS
# ? Authenticate Git with your GitHub credentials? → Yes
# ? How would you like to authenticate?      → Login with a web browser
#   (代替: Paste an authentication token  ← PAT を使う場合)

# 確認
gh auth status
# ✓ Logged in to github.com account <username>

# スコープが足りない場合は追加
gh auth refresh -s repo,read:org,workflow
```

これで:
- `gh pr checks`, `gh pr view` などが使える (Claude Code CLI/Desktop/VSCode の CI バッジが点灯)
- git push の認証も同時に通る

### 3.2 GitHub: MCP server 追加 (Claude が API 経由で操作できるようにする)

GitHub MCP は GitHub 公式ホスト型を推奨。PAT (Personal Access Token) で認証します。

```bash
# 1. PAT を発行
# https://github.com/settings/personal-access-tokens
# Scopes: repo, read:org, workflow (最低限)

# 2. MCP サーバを追加 (project 共有用)
claude mcp add --transport http github https://api.githubcopilot.com/mcp/ \
  --header "Authorization: Bearer ghp_xxxxxxxxxxxx" \
  --scope project

# あるいは個人用 (user スコープ)
claude mcp add --transport http github https://api.githubcopilot.com/mcp/ \
  --header "Authorization: Bearer ghp_xxxxxxxxxxxx" \
  --scope user

# 確認
claude mcp list

# Claude セッション内で
/mcp                # サーバ一覧と接続状態が見える
```

`--scope project` を選ぶと **`.mcp.json` がリポジトリに作られる**ので git に commit すればチームに共有できます (`Authorization` ヘッダ部分は環境変数で `${GH_TOKEN}` のように差し替えるとトークンを commit せずに済みます)。

### 3.3 Vercel: CLI 認証 (オプション)

```bash
vercel login
# ブラウザに飛んで認証

# プロジェクト接続
cd /path/to/your-repo
vercel link
# 対話で team / project を選択
# → .vercel/project.json が作られる (これは .gitignore 推奨)
```

### 3.4 Vercel: MCP server 追加

Vercel MCP は OAuth 認証 (PAT 不要)。

```bash
# 1. MCP サーバ追加
claude mcp add --transport http vercel https://mcp.vercel.com --scope project

# 2. Claude セッション内で OAuth
/mcp
# Vercel の行で Authenticate を選択
# ブラウザに飛んで権限承認 → 完了

# 確認
/mcp           # Connected と表示されればOK
```

これで Claude が `list_toolbar_threads` / `get_deployment_build_logs` などの Vercel API 群を呼べるようになります。

### 3.5 その他の MCP server (任意)

よく使う公式 / コミュニティ MCP:

```bash
# Slack
claude mcp add --transport http slack https://mcp.slack.com --scope user

# Notion
claude mcp add --transport http notion https://mcp.notion.com --scope user

# Google Calendar (OAuth)
claude mcp add --transport http calendar https://mcp.google.com/calendar --scope user

# 自前のローカル MCP (Stdio)
claude mcp add --transport stdio mytool --scope user -- node /path/to/mcp-server.js
```

各サービスのトークン取得手順は MCP 提供元のドキュメント参照。

### 3.6 Web サーフェスでの MCP

Web は `claude mcp add` が使えません。代わりに:

1. ローカルで `.mcp.json` をリポジトリに作る (CLI で `--scope project` で追加されたもの)
2. git に commit & push
3. Web セッション起動時に自動で読み込まれる

ただし **トークンを直接 commit しないこと**。`.mcp.json` 内では環境変数で参照し、Web のセッション設定 (workspace secrets) でトークンを供給します。

```jsonc
// .mcp.json
{
  "mcpServers": {
    "github": {
      "transport": "http",
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer ${GITHUB_TOKEN}"
      }
    }
  }
}
```

---

## 4. Skill ファイルの作り方

### 4.1 ディレクトリ構成

```
~/.claude/skills/             # 個人 Skill (ローカル全サーフェス共有)
  ├── apply-toolbar-fix/
  │   └── SKILL.md
  └── audit-mojibake/
      └── SKILL.md

<repo>/.claude/skills/         # プロジェクト Skill (Web 含む全サーフェス)
  └── preflight-commit/
      └── SKILL.md
```

### 4.2 SKILL.md のテンプレート

```markdown
---
description: いつ使うかの簡潔な説明。Claude が auto-invoke 判断に使う。
# 以下任意
when_to_use: 追加トリガーヒント (description で足りない場合)
disable-model-invocation: false   # true にすると `/skill` 明示時のみ動く
user-invocable: true              # false にすると Claude のみが起動
agent: general-purpose            # Explore / Plan / general-purpose のサブエージェントで実行
allowed-tools: Bash(git *) Read Grep mcp__github__*  # 事前承認するツール群
arguments:
  - name: target
    description: 修正対象のファイルまたは PR 番号
paths: "**/*.ts,**/*.tsx"         # 対象ファイルパターン
---

# Skill 名 (見出しは省略可)

## いつ使うか
- 状況 A の時
- 状況 B の時

## 手順
1. まず ... を確認する
2. 次に ... を実行する
3. 最後に ... で報告する

## 注意
- 〜 はしないこと
- 〜 の時は AskUserQuestion で確認する
```

**重要なフィールド:**

| フィールド | 意味 |
|---|---|
| `description` | 必須に近い。Claude の auto-invoke 判定に使う。明確に書く |
| `allowed-tools` | このSkill実行中は permission prompt をスキップするツール群 |
| `agent` | サブエージェントで分離実行したい場合に指定 (context消費削減) |
| `paths` | 対象ファイルパターン (glob) |
| `arguments` | `/skill arg1 arg2` で渡される位置引数 |

### 4.3 起動方法

| 方法 | 例 |
|---|---|
| 明示起動 | `/apply-toolbar-fix` をチャットに入力 |
| 引数付き起動 | `/apply-toolbar-fix PR#42` |
| 自動起動 | ユーザーが "Toolbar コメントの XXX を直して" と発言すると、`description` の文脈マッチで Claude が起動 |
| 確認 | チャットで `/` を打って候補一覧を表示 |

---

## 5. 確認手順 (新規 Skill / MCP が効いているか)

### Skill が見えるか

```
チャットで `/` と入力
→ 一覧に Skill 名が表示されればロード済み
```

### MCP server が接続済みか

```
チャットで `/mcp` と入力
→ 各サーバが Connected / Disconnected と表示
→ Disconnected の場合は Authenticate を選択して再認証
```

### Claude が auto-invoke してくれるか

```
description に書いた文脈と近い発言をしてみる:
例) "未解決の Toolbar コメントを処理して"
→ Claude が該当 Skill を内部的に呼び出す
→ Skill 内の手順に従って動く
```

---

## 6. ベストプラクティス

1. **個人 vs プロジェクト vs マーケットプレイスの判断基準**
   - **チーム全員 + 複数プロジェクトに横展開** → 本 `claude-skills` マーケットプレイスの Plugin として配布
   - **このリポジトリのチーム全員が使う** Skill / MCP → リポジトリ側 (`.claude/`, `.mcp.json` を commit)
   - **自分専用 / 実験中** Skill → ホーム側 (`~/.claude/`)
2. **MCP トークンは commit しない**
   - `.mcp.json` 内では `${ENV_VAR}` で参照
   - 個人マシンでは `~/.zshrc` / `~/.bashrc` で export
   - CI / Web では各サーフェスの secret 機能を使う
3. **Skill は手順より「いつ使うか」を書く**
   - `description` が薄いと auto-invoke が効かない
   - 「〜の時に呼ばれるべき」を明示する
4. **`agent: Explore` を活用する**
   - read-only な調査系 Skill は Explore サブエージェントで分離するとメイン context を消費しない
5. **`allowed-tools` で摩擦を減らす**
   - Skill 実行中に permission prompt が連発すると体験が悪い
   - 必要なツール (Bash の特定パターン、MCP のサブセット) を事前承認

---

## 7. トラブルシューティング

| 症状 | 原因 | 対処 |
|---|---|---|
| `/skill-name` を打っても出ない | `SKILL.md` の場所が違う / frontmatter が壊れている | パス確認 / YAML を validate |
| Web で個人 Skill が見えない | 仕様 (Web は `~/.claude/` を見ない) | リポジトリの `.claude/skills/` にコピーして commit |
| MCP が `Disconnected` のまま | トークン期限切れ / OAuth 未完了 | `/mcp` から Authenticate / `claude mcp remove` → 再追加 |
| `claude mcp add` でエラー | `--scope` 指定漏れ | `--scope project|user|local` のどれかを明示 |
| Web セッションで MCP が動かない | リポジトリの `.mcp.json` 未 commit | local の追加 → 必ず `git add .mcp.json` |
| Skill の auto-invoke が効かない | `description` が抽象的 / `disable-model-invocation: true` | description を具体的に / フラグ確認 |
| `gh` 認証済みなのに CLI で CI バッジ灰色 | `claude` 起動時に PATH が通っていない | which gh / `gh auth status` でログイン状態を再確認 |
| 別マシンで Skill が見えない | `~/.claude/skills/` はマシン依存 | OS 同期 (iCloud/OneDrive) で配置 or リポジトリ管理 or マーケットプレイス化 |

---

## 8. 参考: 公式ドキュメント

- Skills 概要: https://code.claude.com/docs/en/skills.md
- MCP server 設定: https://code.claude.com/docs/en/mcp.md
- Claude Code on the Web: https://code.claude.com/docs/en/claude-code-on-the-web.md
- 各サーフェス: https://code.claude.com/docs/en/platforms.md
- VS Code Extension: https://code.claude.com/docs/en/vs-code.md
- 設定ファイルリファレンス: https://code.claude.com/docs/en/settings.md

---

## §A. 典型的なプロジェクト固有 Skill (運用テンプレート)

v0 + Vercel + Claude Code 運用で典型的に使われるプロジェクト固有 Skill のセット。各プロジェクトの `.claude/skills/` 配下に置くと、リポジトリを clone した瞬間に全サーフェスで使えるようになる。

| Skill 名 | 用途 | 自動起動の合図 (例) | 本マーケットプレイスでの代替 |
|---|---|---|---|
| `apply-toolbar-fix` | Vercel Toolbar の未解決コメントを 1 件ずつ修正→push→reply→resolved | 「Toolbar 直して」「未解決スレッド処理して」 | [`fde-vercel-toolbar-loop`](../../plugins/fde-vercel-toolbar-loop) Plugin |
| `audit-mojibake` | `���` (U+FFFD) を検出して文脈から正しい文字に戻す | 「文字化け直して」「mojibake チェック」 | [v0-standards/skills/mojibake-guard](../../v0-standards/skills/mojibake-guard) (v0 Skill / 予防型) |
| `triage-ts-errors` | TS エラー大量時のファイル別 triage と最小修正 | 「型エラー直して」「typecheck 失敗」 | (本マーケットプレイスに直接対応なし、プロジェクト固有 Skill で実装) |
| `preflight-commit` | push 前のチェックリスト (branch / typecheck / lint / mojibake / コミットメッセージ) | 「push していい?」「preflight」 | [`fde-ship`](../../plugins/fde-ship) Plugin が近い (10 項目 pre-deploy チェック) |

### 使い分けフロー

```
                       ┌──────────────────┐
                       │ Toolbar に新コメント │
                       └──────┬───────────┘
                              ▼
                       /apply-toolbar-fix
                              │
                              │ 修正中に...
                ┌─────────────┼─────────────┐
                ▼             ▼             ▼
       /audit-mojibake  /triage-ts-errors  (普通の編集)
                └─────────────┼─────────────┘
                              ▼
                       /preflight-commit
                              ▼
                          git push
```

### Skill の編集ルール

- `description` を変える時は **auto-invoke 判定に直接効く**ので慎重に
- 新しい Skill を追加したら、この §A の表に必ず 1 行足す
- リポジトリの `CLAUDE.md` に「このプロジェクトでは X 時に Y skill を使う」も簡潔に書く
- 個人専用の Skill を作りたい時は `~/.claude/skills/` 側に置く (commit しない)
- **複数プロジェクトで使いたくなったら**: 本 `claude-skills` マーケットプレイスの Plugin として上流化する判断
