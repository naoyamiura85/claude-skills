# Claude Skills Marketplace (FDE)

FDE (Frontend Dev for Enterprise) プログラム向けの Claude Code Plugin Marketplace。
クライアントピッチ用プロト立ち上げから、画像生成・モックデータ・UI 構築・レビュー・デプロイまで、
FDE が日常で踏むワークフローを 9 つの Plugin として配布する。

## 対応環境とインストールアプローチ

Claude Code は 4 つのフォームファクタで利用できる。本 marketplace は全てに対応するが、**設定の永続化モデルが Web と他で異なる** ので、最初に環境別の推奨フローを押さえる。

| 環境 | 設定の永続化 | `/plugin` slash command | 推奨インストール方式 |
| --- | --- | --- | --- |
| **Claude Code Web** ([claude.ai/code](https://claude.ai/code)) | ❌ セッション毎に sandbox がリセット | ❌ 利用不可 | プロジェクトに `.claude/settings.json` を埋め込む方式 (必須) |
| **Claude Code Desktop App** (Mac / Windows) | ✅ `~/.claude/` にユーザー設定が永続 | ❌ 利用不可 (`isn't available in this environment` で弾かれる) | プロジェクト埋め込み (Web と同じ) / または同マシンに CLI を入れて併用 |
| **IDE 拡張** (VS Code, JetBrains) | ✅ 同上 (CLI と共有) | ❌ 利用不可 | 同上 |
| **Claude Code CLI** (ターミナル) | ✅ 同上 | ✅ 完全サポート | `/plugin marketplace add` を 1 度実行で OK / もしくはプロジェクト埋め込みでも可 |

つまり **`/plugin` 系の slash command が動くのは CLI のみ**。Web / Desktop / IDE では `/plugin isn't available in this environment` で弾かれる。

従って、**プロジェクトの `.claude/settings.json` に marketplace + plugin を宣言する方式 (プロジェクト埋め込み)** が全サーフェス共通で動く唯一の現実解。CLI ユーザーは、これに加えて slash command も併用できる。

- **Web 版 を使う場合** → 次節 [「Claude Code Web (claude.ai/code) での使い方」](#claude-code-web-claudeaicode-での使い方)
- **Desktop App / IDE 拡張 / CLI を使う場合** → その後の [「Claude Code Desktop App / CLI での使い方」](#claude-code-desktop-app--cli-での使い方)
- **新規プロト案件を 5 分で立ち上げたい** → [`fde-scaffold`](./plugins/fde-scaffold) の `/fde-init` を使う

---

## Claude Code Web (claude.ai/code) での使い方

[claude.ai/code](https://claude.ai/code) は **GitHub リポジトリをセッション単位で開く** Web 版 Claude Code。ブラウザだけで開発が完結する一方、**セッション終了時にユーザー設定 (`~/.claude/`) も sandbox 環境も丸ごと消える** ので、ローカル環境とは違うセットアップが必要になる。

### Step 0. Web セッションを開く

1. [claude.ai/code](https://claude.ai/code) にアクセスしてサインイン
2. 初回は GitHub 連携を許可 (Private リポジトリにアクセスしたい場合は、対象リポジトリにアクセス権限を付与)
3. 開きたいリポジトリを選択 → 新規セッション開始
4. sandbox にリポジトリが自動 clone され、チャット画面が立ち上がる

ここまでは Plugin の話とは関係ない通常のフロー。問題はここから先。

### Web 版の設定永続化モデル (重要)

Claude Code CLI では `/plugin marketplace add naoyamiura85/claude-skills` を **一度だけ** 叩けばユーザー設定ファイル (`~/.claude/config.json` 等) に保存され、次回以降のセッションでも有効。Web 版にはこの「ユーザー設定の永続化」がない:

- 各 Web セッションは **新しい sandbox 環境** で開始
- `~/.claude/` も毎セッションでリセット
- → さらに **Web 版ではそもそも `/plugin` slash command 自体が動かない** (実行すると `/plugin isn't a recognized command here. Some commands only work in the Claude Code terminal.` で弾かれる) ので、「セッション内で `/plugin marketplace add` を叩く」というワークアラウンドも使えない

したがって Web 版で本 marketplace を利用する**唯一の現実解**は、**「リポジトリ内の `.claude/settings.json` に設定を埋め込む」方式**。Web セッション開始時にこのファイルがあれば、Claude Code がそれを読んで marketplace を自動登録する。

### 方法 A: プロジェクトに埋め込む (推奨・継続利用向け)

Claude Code Web で開く GitHub リポジトリの直下に `.claude/settings.json` を置く:

```json
{
  "extraKnownMarketplaces": {
    "claude-skills": {
      "source": "github",
      "owner": "naoyamiura85",
      "repo": "claude-skills"
    }
  },
  "enabledPlugins": {
    "fde-scaffold@claude-skills": true,
    "shadcn-helper@claude-skills": true,
    "mockdata-ja@claude-skills": true,
    "image-gen@claude-skills": true,
    "fde-office-hours@claude-skills": true,
    "fde-pitch-review@claude-skills": true,
    "fde-design-review@claude-skills": true,
    "fde-ship@claude-skills": true,
    "fde-vercel-toolbar-loop@claude-skills": true
  }
}
```

各キーの役割:

- **`extraKnownMarketplaces`** — リポジトリ外の marketplace を Claude Code に教える設定。キー名 (`claude-skills`) が後述の `enabledPlugins` で `<plugin>@claude-skills` の `@` 以降になる
- **`enabledPlugins`** — セッション起動と同時に有効化される Plugin の一覧。`true` を `false` にすれば無効化 (またはエントリ削除)
- 9 個全部入れる必要はない。プロジェクトで必要な Plugin だけ `true` に絞ってよい

これをリポジトリに**コミット**しておけば、次回 Web / Desktop / IDE セッションを開いた時点で全 Plugin が即使える状態になる。CLI を使わない人向けに 2 通りの追加方法がある:

#### A-1. GitHub Web UI から追加 (CLI 不要・Desktop UI 派に推奨)

1. github.com で対象リポジトリを開く
2. **Add file → Create new file** をクリック
3. ファイル名に `.claude/settings.json` と入力 (スラッシュを入れるとサブディレクトリとして扱われる)
4. 上の JSON をペースト
5. 一番下の **Commit changes...** → **Commit directly to the main branch** を選んで commit

→ これで `.claude/settings.json` が main に入った状態になる。あとは Claude Code Web / Desktop App で当該リポを開けば、起動時に marketplace が自動認識される。

#### A-2. ローカル git CLI から追加 (CLI 操作に慣れている人向け)

```bash
git add .claude/settings.json
git commit -m "chore: enable claude-skills marketplace"
git push
```

> 💡 `fde-scaffold` の `/fde-init` で生成されたプロジェクトには、この `.claude/settings.json` が **既に同梱済み**。何もしなくてもそのまま Web で動く。

### SessionStart Hook で `pnpm install` を自動化

Web sandbox は毎セッション空っぽから始まる → `node_modules/` も毎回ない → ターミナルから `pnpm install` を毎回手動で叩く運用は煩わしい。SessionStart Hook を追加すると、セッション開始時に自動で `pnpm install` が走る。

`.claude/settings.json` に追記 (※`command` を `bash .claude/hooks/...` 形式にすることで実行権限 = `chmod +x` 不要):

```json
{
  "extraKnownMarketplaces": { /* 上と同じ */ },
  "enabledPlugins": { /* 上と同じ */ },
  "hooks": {
    "SessionStart": [
      {
        "type": "command",
        "command": "bash .claude/hooks/session-start.sh",
        "mode": "sync",
        "timeout": 60000
      }
    ]
  }
}
```

`.claude/hooks/session-start.sh`:

```bash
#!/bin/bash
set -e

# Web sandbox 内でのみ動かす (ローカル環境では何もしない)
if [ -n "$CLAUDE_CODE_REMOTE" ] && [ -f "package.json" ]; then
  if [ -f "pnpm-lock.yaml" ]; then
    corepack enable && pnpm install --frozen-lockfile
  else
    corepack enable && pnpm install
  fi
fi
```

**追加方法 (CLI 不要)**: 上記 `.claude/settings.json` と同じ要領で GitHub Web UI から **Add file → Create new file** で `.claude/hooks/session-start.sh` を作成 → 内容をペースト → commit。`command` を `bash ...` 起動にしているので **`chmod +x` は不要**。

**ローカル CLI 派の場合**:

```bash
git add .claude/
git commit -m "chore: auto pnpm install on claude code web sessions"
git push
```

ポイント:

- **`CLAUDE_CODE_REMOTE`** 環境変数は Web 版でのみセットされる。Desktop / CLI では未定義なので hook がスキップされる → **ローカルと Web 両方で同じ設定ファイルを使える**
- `timeout: 60000` (60秒) でタイムアウト。重い依存があるプロジェクトは `120000` に上げる
- `corepack enable` で pnpm が自動で有効化されるので、pnpm が無い sandbox でも動く
- `command` を `bash <script>` 形式にすることで、GitHub Web UI で作った (= 実行ビットがない) スクリプトでもそのまま動く

### 方法 B: ローカル CLI で先に試す (お試し用・任意)

「リポジトリに `.claude/settings.json` をコミットする前に動作を確認したい」場合は、同じリポジトリをローカルに clone して CLI で確認するのが現実的:

```bash
git clone https://github.com/<owner>/<your-project>
cd <your-project>
claude
# セッション内で:
/plugin marketplace add naoyamiura85/claude-skills
/plugin install fde-scaffold@claude-skills
```

これは **CLI 限定**で、Web セッション内では `/plugin isn't available in this environment` で弾かれる (Web で使えるのは方法 A の `.claude/settings.json` 埋め込みのみ)。

### セッション内で動作確認

設定が効いているかは、Web セッションでチャット欄に `/` を打って Plugin 由来の slash command 候補 (例: `/fde-init`, `/fde-design-review` 等) が表示されるかで確認する。

> ⚠️ `/plugin marketplace list` / `/plugin list` 自体は Web では動かない (CLI 限定)。Web では Plugin 由来の slash command が候補に出るかどうかが実質的な動作確認方法になる。

### Web 版で外部 API を使う Plugin の環境変数

外部 API を呼ぶ Plugin は事前に Web 版設定で環境変数を登録する必要がある:

| Plugin | 環境変数 | 登録先 |
| --- | --- | --- |
| `image-gen` | `GEMINI_API_KEY` | claude.ai/code の設定 → Environment variables |
| `fde-ship` | `VERCEL_TOKEN` (Vercel CLI 直叩きの場合) | 同上 (Vercel MCP 接続なら不要) |
| `fde-vercel-toolbar-loop` | (Vercel MCP 接続のみ) | claude.ai/code の MCP 設定 |

### つまずきがちなポイント

| 症状 | 対処 |
| --- | --- |
| `.claude/settings.json` を置いたのに marketplace が読まれない | リポジトリが Private な場合、Web 側の GitHub 連携 (Settings → Integrations → GitHub App) で該当リポジトリへのアクセス権限を有効化。Public ならこの問題は起きない |
| `enabledPlugins` を書いたのに反映されない | `extraKnownMarketplaces` のキーと `enabledPlugins` の `@` 以降が一致しているか確認 (両方とも `claude-skills`) |
| `/plugin marketplace add` を Web で叩いたら `isn't available in this environment` | 仕様。Web では slash command 系は使えないので、`.claude/settings.json` 埋め込み (方法 A) に切り替える |
| `image-gen` が動かない | `GEMINI_API_KEY` が Web 版の Environment variables に登録されているか |
| `pnpm install` が timeout | `session-start.sh` の `timeout` を `120000` (120秒) 等に増やす |
| セッション毎にコマンド入力が必要 | 方法 A (`.claude/settings.json` 埋め込み) に切り替える |
| `enabledPlugins` を書いたが特定の Plugin だけ無効化したい | エントリを `false` にする (またはキー削除)。reload で反映 |
| プロト雛形をゼロから立ち上げたい | ローカル CLI で `/fde-init` を実行 (`fde-scaffold`)。生成物は `.claude/settings.json` 同梱で次回 Web セッションも即動く |

---

## Claude Code Desktop App / CLI での使い方

Claude Code Desktop App (Mac/Windows) / CLI (ターミナル) / IDE 拡張 (VS Code, JetBrains) は **ユーザー設定が `~/.claude/` に永続化** される。Web 版と違って sandbox はリセットされないので、一度入れた設定は次回以降のセッションでも有効。**3 つのサーフェスは同じ `~/.claude/` を共有**する。

ただし **plugin 関連の slash command (`/plugin marketplace add` 等) は CLI 限定**。Desktop App / IDE で `/plugin` を打つと以下のエラーで弾かれる:

```text
/plugin isn't a recognized command here. Some commands only work in the Claude Code terminal.
```

従って、**全サーフェス共通で動く唯一の現実解は「プロジェクト埋め込み方式」** (Web セクションの「方法 A」と同じ仕組み)。CLI を入れていない人でも Desktop App / IDE だけで完結する。

### 方法 1: プロジェクトに埋め込む (全サーフェスで動く・推奨)

開きたい GitHub リポジトリの直下に `.claude/settings.json` を置く:

```json
{
  "extraKnownMarketplaces": {
    "claude-skills": {
      "source": "github",
      "owner": "naoyamiura85",
      "repo": "claude-skills"
    }
  },
  "enabledPlugins": {
    "fde-scaffold@claude-skills": true,
    "shadcn-helper@claude-skills": true,
    "mockdata-ja@claude-skills": true,
    "image-gen@claude-skills": true,
    "fde-office-hours@claude-skills": true,
    "fde-pitch-review@claude-skills": true,
    "fde-design-review@claude-skills": true,
    "fde-ship@claude-skills": true,
    "fde-vercel-toolbar-loop@claude-skills": true
  }
}
```

ポイント:
- Desktop App / IDE 拡張で「Open project」したリポジトリにこのファイルがあれば、**セッション起動時に自動で** marketplace を認識 + 必要な Plugin を有効化
- 9 個全部 enabled にする必要はない。プロジェクトで必要な Plugin だけ `true` にすればよい
- 各キーの役割は Web セクションの方法 A と同じ (`extraKnownMarketplaces` のキー名が `enabledPlugins` の `@` 以降になる)

リポジトリにコミットしておけば、チームメンバーが Desktop / Web / IDE どれで開いても同じ Plugin セットが即使える状態になる。

**追加方法は Web セクションの「方法 A」と同じ** ([A-1 GitHub Web UI](#a-1-github-web-ui-から追加-cli-不要desktop-ui-派に推奨) / [A-2 ローカル git CLI](#a-2-ローカル-git-cli-から追加-cli-操作に慣れている人向け))。

> 💡 `fde-scaffold` の `/fde-init` で生成されたプロジェクトには、この `.claude/settings.json` が **既に同梱済み**。

### 方法 2: CLI 限定 — slash command 経由 (CLI ユーザーのみ)

CLI を使える環境では、`~/.claude/` 直接のレベルで marketplace と Plugin を管理できる:

```text
claude   # セッション開始

# セッション内で:
/plugin marketplace add naoyamiura85/claude-skills
/plugin install fde-scaffold@claude-skills
/plugin install image-gen@claude-skills
/plugin install shadcn-helper@claude-skills
/plugin install mockdata-ja@claude-skills
/plugin install fde-office-hours@claude-skills
/plugin install fde-pitch-review@claude-skills
/plugin install fde-design-review@claude-skills
/plugin install fde-ship@claude-skills
/plugin install fde-vercel-toolbar-loop@claude-skills
```

`~/.claude/` に記録されるので:
- ✅ 同マシン上の Desktop App / IDE 拡張で別プロジェクトを開いても参照される
- ❌ 別マシンには波及しない (同期したいならプロジェクト埋め込み方式の方法 1 を併用)
- ❌ Web 版には反映されない (Web は sandbox なので)

### (任意) 新規プロト案件の立ち上げ

CLI を持っている人は、空ディレクトリで `/fde-init` を実行すると、`fde-scaffold` が Next.js 16 + Tailwind v4 + shadcn の FDE 標準プロト雛形を 5 分以内に展開する。

生成されたプロジェクトには `.claude/settings.json` で `claude-skills` が自動登録 + 9 Plugin の `enabledPlugins` が同梱されている (= 方法 1 が自動構築された状態)。**そのプロジェクトを別の人が Desktop / Web / IDE のどれで開いても即動く**。

---

## 提供 Plugin (全 9 個)

### 汎用層

| Plugin | 起動方法 | 用途 |
| --- | --- | --- |
| [`image-gen`](./plugins/image-gen) | `「ペルソナ画像作って」` 等 | Nano Banana Pro で高リアリティ画像生成 |
| [`shadcn-helper`](./plugins/shadcn-helper) | `「ダッシュボード組んで」` 等 | shadcn コンポーネント・ブロック追加 |
| [`mockdata-ja`](./plugins/mockdata-ja) | `「飲料業界モック作って」` 等 | 日本語ビジネス文脈モックデータ |

### FDE 共通層

| Plugin | 起動方法 | 用途 |
| --- | --- | --- |
| [`fde-scaffold`](./plugins/fde-scaffold) | `/fde-init` | FDE 標準プロト雛形を 1 コマンド生成 |
| [`fde-office-hours`](./plugins/fde-office-hours) | `/fde-office-hours` | 6 つの問いで構造的問題設定 |
| [`fde-pitch-review`](./plugins/fde-pitch-review) | `/fde-pitch-review` | CMO / CTO / CD 3 役並走レビュー |
| [`fde-design-review`](./plugins/fde-design-review) | `/fde-design-review` | UI 品質 7 軸チェック |
| [`fde-ship`](./plugins/fde-ship) | `/fde-ship` | デプロイ前 10 項目チェック → Vercel |
| [`fde-vercel-toolbar-loop`](./plugins/fde-vercel-toolbar-loop) | `/fde-toolbar-pull` | Vercel Toolbar コメント → 自動修正 |

## 共通ドキュメント

すべての Plugin にまたがる規約・思想・スタック情報は `docs/` に集約:

| ドキュメント | 内容 |
| --- | --- |
| [`docs/fde-workflow.md`](./docs/fde-workflow.md) | 1 案件のフェーズ別ワークフロー (企画 → 立ち上げ → 構築 → レビュー → デプロイ → フィードバック反映) |
| [`docs/fde-stack.md`](./docs/fde-stack.md) | FDE 標準スタック (Next.js 16 + Tailwind v4 + shadcn + pnpm + Vercel) とディレクトリ規約 |
| [`docs/communication-three-principles.md`](./docs/communication-three-principles.md) | コミュニケーション 3 原則 (`fde-office-hours` / `fde-pitch-review` CD agent / `fde-scaffold` CLAUDE.md が参照) |

### 実運用ガイド (`docs/operations/`)

採用先プロジェクトで実際に v0 + Vercel + Claude Code の運用フローを回す際の手順テンプレート。本リポジトリ自体の設定ではなく、**マーケットプレイスを採用する各プロジェクト** が参照する想定。

| ドキュメント | 内容 |
| --- | --- |
| [`docs/operations/SETUP.md`](./docs/operations/SETUP.md) | v0 → GitHub → Vercel → Claude Code の初回セットアップ + 日常運用 + トラブルシュートを 1 本で網羅 (Web / CLI / Desktop / VS Code 全サーフェス対応) |
| [`docs/operations/HANDOVER.md`](./docs/operations/HANDOVER.md) | 既に動いている運用を別案件に横展開する手順。新規 (Path A) / 既存後付け (Path B) の 2 ルートと、CLAUDE.md / `.mcp.json` テンプレ、10 項目の動作確認チェックリスト |
| [`docs/operations/SKILLS.md`](./docs/operations/SKILLS.md) | Claude Code Skills + MCP server の汎用セットアップ。プロジェクト固有 Skill を `.claude/skills/` に追加する場合のリファレンス (本マーケットプレイス Plugin との対応表あり) |

## v0 配布レイヤー (`v0-standards/`)

Claude Code Plugin と並走する **v0 Custom Skills + Team Memory** の配布パッケージを [`v0-standards/`](./v0-standards) に同居させている。

| 項目 | 内容 |
| --- | --- |
| 用途 | v0 (Vercel 製 AI ツール) 用の MEMORY.md / conventions / Custom Skills を一元管理 |
| 配布物 | `v0-standards/scripts/build-zips.sh` → `v0-standards/dist/` に個別 9 zip + `bundle.zip` |
| 含む skill | `ai-streaming-route` / `device-frame-preview` / `format-helpers` / `mojibake-guard` / `multi-client-dashboard` / `fde-scaffold` / `mockdata-ja` / `fde-design-review` / `fde-pitch-review` |
| 検証 | `bash v0-standards/scripts/verify.sh` (文字化け・行数・固有名チェック) |
| CI | `.github/workflows/verify.yml` が PR / main push で自動実行 |

Claude Code 側の Plugin と内容は意図的に重複する箇所がある (`fde-scaffold` / `fde-design-review` / `fde-pitch-review` / `mockdata-ja`) — 配布先プラットフォーム別に最適化された別実装として共存している。

## 推奨ワークフロー

```text
1. 企画段階          →  /fde-office-hours
2. プロト立ち上げ    →  /fde-init                                (fde-scaffold)
3. 日常業務          →  shadcn-helper / mockdata-ja / image-gen
4. ピッチ前ゲート    →  /fde-design-review + /fde-pitch-review
5. デプロイ          →  /fde-ship
6. レビュー反映      →  /fde-toolbar-pull                        (fde-vercel-toolbar-loop)
```

詳細は [`docs/fde-workflow.md`](./docs/fde-workflow.md) を参照。

## 前提条件

### 共通

- Claude Code が利用できる環境 (Web / Desktop / CLI / IDE 拡張のいずれか)
- Plugin Marketplace 機能が有効

### Plugin 個別の前提

| Plugin | 追加要件 |
| --- | --- |
| `image-gen` | `GEMINI_API_KEY` 環境変数、`*.googleapis.com` アクセス、$0.10/枚 コスト許容 |
| `fde-scaffold` | Node.js 20+、pnpm (corepack 経由可)、Git |
| `fde-ship` | pnpm、Vercel CLI または Vercel MCP |
| `fde-vercel-toolbar-loop` | Vercel MCP、Vercel Toolbar コメント機能が有効 |

## ディレクトリ構成

```text
claude-skills/
├── .claude-plugin/marketplace.json     # 9 plugin エントリ
├── docs/                                # 共通ドキュメント
│   ├── fde-workflow.md
│   ├── fde-stack.md
│   ├── communication-three-principles.md
│   └── operations/                      # 採用先プロジェクト向け実運用ガイド
│       ├── SETUP.md                     # v0 → Vercel → Claude Code の総合セットアップ
│       ├── HANDOVER.md                  # 別案件への横展開手順
│       └── SKILLS.md                    # Skills + MCP 汎用セットアップ
├── plugins/
│   ├── image-gen/                       # nano-banana-pro SKILL
│   ├── fde-scaffold/                    # /fde-init + 18 templates
│   ├── shadcn-helper/                   # SKILL + 3 references
│   ├── mockdata-ja/                     # SKILL + 6 industry patterns
│   ├── fde-office-hours/                # /fde-office-hours + agent
│   ├── fde-pitch-review/                # /fde-pitch-review + 3 agents
│   ├── fde-design-review/               # /fde-design-review + 3 references
│   ├── fde-ship/                        # /fde-ship + deployment-checklist + hook
│   └── fde-vercel-toolbar-loop/         # /fde-toolbar-pull + skill
├── v0-standards/                        # v0 配布レイヤー (memory + 9 skills + scripts)
└── README.md
```

## 開発・コントリビュート

新しい Plugin を追加する場合の手順:

1. `plugins/<plugin-name>/` ディレクトリを作成
2. `plugins/<plugin-name>/.claude-plugin/plugin.json` でメタデータ宣言 (フォーマットは既存 Plugin に合わせる)
3. 必要なコンポーネント (`commands/`, `skills/`, `agents/`, `hooks/`, `templates/`) を配置
4. `plugins/<plugin-name>/README.md` を以下の統一構造で作成:
   - 1 行要約
   - `## できること`
   - `## 前提`
   - `## インストール`
   - `## 使い方`
   - (Plugin 固有セクション: トリガーキーワード / 出力例 等)
   - `## 完了基準`
   - `## 注意事項`
   - `## 関連 Plugin`
   - `## ライセンス`
5. ルートの `.claude-plugin/marketplace.json` の `plugins` 配列に新規エントリを追加
6. ルートの `README.md` の Plugin 一覧テーブルを更新
7. プルリクエストを作成

### 命名規則

- プレフィックスなし — 汎用層 (`image-gen`, `shadcn-helper`, `mockdata-ja`)
- `fde-*` — FDE 共通層 (`fde-scaffold`, `fde-pitch-review` 等)
- `client-*` — クライアント固有層 (将来用)

## ライセンス・利用範囲

- 本 marketplace の Plugin は **FDE (Frontend Dev for Enterprise) プログラム発の標準パッケージ** だが、内容は汎用の Next.js / v0 開発ノウハウなので、社外利用も妨げない。Public リポジトリとしての利用を想定
- クライアント案件の実コード・実データ・社内固有名は本リポジトリには含めない (生成プロジェクト側で別管理)
- `image-gen` で生成される画像は、社内資料・PoC・提案資料用途を主眼。
  本番サービス利用時は商標・著作権・肖像権の確認と、実写素材の利用を推奨
- `fde-scaffold` で生成されるプロジェクトは「プロト前提」設定 (`ignoreBuildErrors: true` 等)。
  本番リリース時は設定の見直しが必要
