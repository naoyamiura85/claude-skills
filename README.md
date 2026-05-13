# FDE Claude Skills Marketplace

電通 FDE 人材プロジェクト向けの Claude Code Plugin Marketplace。
クライアントピッチ用プロト立ち上げから、画像生成・モックデータ・UI 構築・レビュー・デプロイまで、
FDE が日常で踏むワークフローを Plugin として配布する。

## インストール手順

Claude Code 上で以下のコマンドを実行すると、このマーケットプレイスが追加される:

```
/plugin marketplace add naoyamiura85/claude-skills
```

その後、利用したい Plugin をインストール:

```
/plugin install fde-scaffold@claude-skills
/plugin install image-gen@claude-skills
```

または、プロジェクトの `.claude/settings.json` で
`extraKnownMarketplaces.claude-skills` を宣言済みなら、`marketplace add` は不要で
`install` だけで使える (`fde-scaffold` で生成したプロジェクトは自動的にこの状態になる)。

## 提供 Plugin

### 汎用層 (FDE 共通の道具)

| Plugin | 説明 |
| --- | --- |
| [`image-gen`](./plugins/image-gen) | Google Gemini 3 Pro Image Preview (Nano Banana Pro) を使った高リアリティ画像生成。ペルソナ・ヒーロー・商品・提案資料用ビジュアルを、Web 上の実在画像と見分けがつかないレベルで生成する。 |
| [`shadcn-helper`](./plugins/shadcn-helper) | shadcn/ui コンポーネント追加・ブロック導入の対話ヘルパー。「ボタン作って」「ダッシュボード組んで」等のキーワードで自律起動し、`pnpm dlx shadcn@latest add` までを一気通貫で実行。 |
| [`mockdata-ja`](./plugins/mockdata-ja) | 日本のビジネス文脈に最適化したモックデータ生成。`@faker-js/faker` (ja) + 業界別パターン (飲料/金融/放送/小売/自動車/医療) でリアルな分布・命名・時系列を出力。 |

### FDE 共通層 (クライアントピッチ前提)

| Plugin | 説明 |
| --- | --- |
| [`fde-scaffold`](./plugins/fde-scaffold) | `/fde-init` で新規エンタープライズプロト雛形を 1 コマンド生成。Next.js 16 + Tailwind v4 + shadcn/ui + pnpm の FDE 標準スタックに、CLAUDE.md・SessionStart hook・`extraKnownMarketplaces` 連携を同梱。 |
| [`fde-office-hours`](./plugins/fde-office-hours) | Naoya 3 原則と構造的問題設定で「実際は何を作っているのか」を炙り出す。`/fde-office-hours` で 6 つの問いを順に発し、ピッチ・企画・キックオフ前の整理を支援。 |
| [`fde-pitch-review`](./plugins/fde-pitch-review) | クライアントピッチ前のレビューを CMO / CTO / クリエイティブディレクター (鷲尾的視点) の 3 役で並走。「致命的 / 重要 / 望ましい」で分類し、ピッチ前 24 時間の必須対応リストと Q&A 想定を出力。 |
| [`fde-design-review`](./plugins/fde-design-review) | UI/UX デザイン品質を WCAG 準拠・レスポンシブ・タイポグラフィ・余白・カラー・インタラクション・一貫性の 7 軸で精緻にチェック。プロト → ピッチ前の品質ゲート。 |
| [`fde-ship`](./plugins/fde-ship) | デプロイ前チェックリストと Vercel デプロイの統合。`/fde-ship` で TypeScript 型・lint・build・シークレット漏洩・ドキュメント鮮度等を確認し、すべて通ったら Vercel CLI / MCP 経由でデプロイ。緊急モード対応。 |
| [`fde-vercel-toolbar-loop`](./plugins/fde-vercel-toolbar-loop) | Vercel Toolbar 上のコメントを取り込み、該当箇所を自動修正する。`/fde-toolbar-pull` でクライアント・PdM のフィードバック → 実装反映 → 新プレビュー URL までを 1 コマンドで完結。 |

## 推奨ワークフロー (FDE 1 案件の流れ)

```text
1. 企画段階
   /fde-office-hours              # 問題設定を整理 (Naoya 3 原則)

2. プロト立ち上げ
   /fde-init                       # Next.js + Tailwind + shadcn 雛形生成

3. 中身を作る (日常業務)
   「ダッシュボード組んで」        # shadcn-helper が起動
   「飲料業界の販売モック作って」  # mockdata-ja が起動
   「ペルソナ画像作って」          # image-gen (nano-banana-pro) が起動

4. ピッチ前の品質ゲート
   /fde-design-review              # UI 品質 7 軸チェック
   /fde-pitch-review               # CMO / CTO / CD 並走レビュー

5. デプロイ
   /fde-ship                       # 10 項目チェック → Vercel デプロイ

6. クライアントレビュー後
   /fde-toolbar-pull               # Toolbar コメント → 自動修正 → 再デプロイ
```

## 前提条件

### 共通

- Claude Code が利用できる環境
- Plugin Marketplace 機能が有効

### `image-gen`

- 環境変数 `GEMINI_API_KEY` が設定済み
- ネットワーク: `*.googleapis.com` への接続が許可されている
- Bash で `curl`, `jq`, `base64` が使える
- 1 枚あたり約 $0.10 のコストを許容できる

### `fde-scaffold`

- Node.js 20+
- pnpm (corepack 経由で自動取得)
- Git
- (任意) Vercel CLI / GitHub CLI

## ディレクトリ構成

```text
claude-skills/
├── .claude-plugin/
│   └── marketplace.json
├── plugins/
│   ├── image-gen/
│   │   ├── .claude-plugin/plugin.json
│   │   └── skills/image-gen/SKILL.md
│   └── fde-scaffold/
│       ├── .claude-plugin/plugin.json
│       ├── commands/fde-init.md
│       ├── skills/fde-scaffold/SKILL.md
│       ├── templates/                # 18 個の .template ファイル
│       └── README.md
└── README.md
```

## 開発・コントリビュート

新しい Plugin を追加する場合の手順:

1. `plugins/<plugin-name>/` ディレクトリを作成
2. `plugins/<plugin-name>/.claude-plugin/plugin.json` でプラグインメタデータを宣言
3. 必要なコンポーネント (`commands/`, `skills/`, `agents/`, `hooks/`, `templates/`) を配置
4. `plugins/<plugin-name>/README.md` で使い方を説明
5. ルートの `.claude-plugin/marketplace.json` の `plugins` 配列に新規エントリを追加
6. ルートの `README.md` の Plugin 一覧を更新
7. プルリクエストを作成

詳細な命名規則:

- プレフィックスなし — 汎用層 (例: `image-gen`, `shadcn-helper`)
- `fde-*` — FDE 共通層 (例: `fde-scaffold`, `fde-pitch-review`)
- `client-*` — クライアント固有層 (将来用)

## ライセンス・利用範囲

- 本リポジトリの Plugin は FDE 人材プロジェクト内部での利用を想定。
- `image-gen` で生成される画像は、社内資料・PoC・提案資料用途を主眼にしている。
  本番サービス利用時は、商標・著作権・肖像権の確認と、実写素材の利用を推奨。
- `fde-scaffold` で生成されるプロジェクトは「プロト前提」(`typescript.ignoreBuildErrors: true` 等)。
  本番リリース時には設定の見直しが必要。
