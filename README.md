# Claude Skills Marketplace (FDE)

電通 FDE 人材プロジェクト向けの Claude Code Plugin Marketplace。
クライアントピッチ用プロト立ち上げから、画像生成・モックデータ・UI 構築・レビュー・デプロイまで、
FDE が日常で踏むワークフローを 9 つの Plugin として配布する。

## クイックスタート

Claude Code 上で以下を実行:

```text
/plugin marketplace add naoyamiura85/claude-skills
/plugin install fde-scaffold@claude-skills
```

その後、空ディレクトリで `/fde-init` を実行すると、Next.js 16 + Tailwind v4 + shadcn の FDE 標準プロトが 5 分以内に立ち上がる。生成されたプロジェクトには `.claude/settings.json` の `extraKnownMarketplaces` で `claude-skills` が自動登録されているので、以降は `/plugin install <name>@claude-skills` だけで他の Plugin が使える。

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
| [`docs/naoya-three-principles.md`](./docs/naoya-three-principles.md) | コミュニケーション 3 原則 (`fde-office-hours` / `fde-pitch-review` CD agent / `fde-scaffold` CLAUDE.md が参照) |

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

## インストール

### マーケットプレイス追加

```text
/plugin marketplace add naoyamiura85/claude-skills
```

### 個別 Plugin インストール

```text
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

### プロジェクト単位の自動配布

プロジェクトの `.claude/settings.json` に以下を入れておくと、`marketplace add` 不要で `install` だけで使える:

```json
{
  "extraKnownMarketplaces": {
    "claude-skills": {
      "source": "github",
      "owner": "naoyamiura85",
      "repo": "claude-skills"
    }
  }
}
```

`fde-scaffold` が生成するプロジェクトは、この設定を自動で含む。

## 前提条件

### 共通

- Claude Code が利用できる環境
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
│   └── naoya-three-principles.md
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

- 本 marketplace の Plugin は **電通 FDE 人材プロジェクト内部** での利用を想定
- `image-gen` で生成される画像は、社内資料・PoC・提案資料用途を主眼。
  本番サービス利用時は商標・著作権・肖像権の確認と、実写素材の利用を推奨
- `fde-scaffold` で生成されるプロジェクトは「プロト前提」設定 (`ignoreBuildErrors: true` 等)。
  本番リリース時は設定の見直しが必要
