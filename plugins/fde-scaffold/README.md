# fde-scaffold

FDE 人材が新規エンタープライズプロト立ち上げを **1 コマンド `/fde-init`** で完結させる Plugin。
Next.js 16 + Tailwind v4 + shadcn/ui の FDE 標準スタックに、Claude Code 連携設定 (CLAUDE.md, hooks, settings) と FDE 共通規約を自動配置する。

## できること

- Next.js 16 + React 19 + TypeScript strict + pnpm の骨格を一発生成
- Tailwind v4 (`@tailwindcss/postcss`) + shadcn/ui (`new-york` / `neutral`) を初期化済みで配置
- `CLAUDE.md` に FDE 規約 + [コミュニケーション 3 原則](../../docs/communication-three-principles.md) を埋め込み
- `.claude/settings.json` の `extraKnownMarketplaces` で `claude-skills` を自動認識させ、関連 Plugin をすぐ `install` できる状態にする
- `.claude/hooks/session-start.sh` で Web 版セッション開始時に `pnpm install` を自動実行
- 日本語ロケール (`Zen Kaku Gothic New` + `Inter`) と `lang="ja"` でレイアウトを初期化
- 初期ダッシュボード雛形 (`app/page.tsx`) と JP フォーマッタ (`lib/utils.ts`) を同梱

## 前提

- Node.js 20+
- pnpm (corepack 経由で自動取得可能)
- Git
- (任意) Vercel CLI / GitHub CLI

採用スタックの詳細は [`docs/fde-stack.md`](../../docs/fde-stack.md) を参照。

## インストール

```text
/plugin install fde-scaffold@claude-skills
```

## 使い方

新規プロジェクト用の空ディレクトリで Claude Code セッションを起動し:

```text
/fde-init
```

以下を順にヒアリングされる:

| 項目 | 例 |
| --- | --- |
| プロジェクト名 | `aflac-insight-dashboard` |
| クライアント名 | `aflac` (未定なら `internal`) |
| プロダクト概要 | `Aflac 営業担当向け契約 LTV 可視化のプロト` |
| GitHub リポジトリ名 | (任意、空ならローカルのみ) |

その後 5 分以内に、`pnpm dev` で `localhost:3000` が立ち上がる状態まで持っていく。

## 生成されるディレクトリ構造

```text
{{project_name}}/
├── app/                    # globals.css / layout.tsx / page.tsx
├── components/             # ui/ (shadcn) + blocks/ + 案件固有
├── lib/
│   ├── utils.ts            # cn() + JP フォーマッタ
│   └── mock/index.ts       # faker-js (ja locale) ベース
├── public/images/          # 画像アセット (image-gen 連携)
├── .claude/
│   ├── settings.json       # extraKnownMarketplaces + SessionStart hook
│   └── hooks/session-start.sh
├── CLAUDE.md               # FDE 規約 + 3 原則
├── README.md
├── package.json            # FDE 標準パッケージセット
├── tsconfig.json
├── next.config.mjs         # プロト向け設定 (ignoreBuildErrors 等)
├── postcss.config.mjs      # Tailwind v4 用
├── components.json         # shadcn 設定
├── vercel.json             # region hnd1 + デプロイ設定
├── .gitignore
├── .npmrc
└── .nvmrc                  # Node 20
```

完全なディレクトリ規約は [`docs/fde-stack.md`](../../docs/fde-stack.md) を参照。

## カスタマイズ

### スタックを変える

`plugins/fde-scaffold/templates/` 配下のテンプレを直接編集する。**marketplace 全体に影響するので**、案件固有の調整は生成後にプロジェクト側で行うのが基本。

### shadcn の baseColor を変える

`templates/components.json.template` の `"baseColor"` を変更 (例: `slate`, `stone`, `zinc`)。
同時に `templates/globals.css.template` のカラー変数も差し替え。

### パッケージを追加 / 削除

`templates/package.json.template` を編集。よく追加されるもの:

- `swr` / `@tanstack/react-query` — データフェッチ
- `react-dropzone` — ファイルアップロード
- `@formkit/auto-animate` — 軽量アニメ

### Hook で別のセットアップを足す

`templates/session-start.sh.template` を編集。
例: DB マイグレーション、`.env` のサンプル展開、初期 seed データ流し込み。

## エラーハンドリング

| 症状 | 対処 |
| --- | --- |
| `pnpm install` で peer dep エラー | `.npmrc` に `auto-install-peers=true` が入っているか確認 |
| `app/globals.css` でスタイルが当たらない | `@import 'tailwindcss';` 形式になっているか確認 |
| shadcn 追加コマンドで対話プロンプト | `components.json` がプロジェクト直下に配置されているか確認 |
| Vercel build エラー | `next.config.mjs` で `ignoreBuildErrors: true` が効いているか確認 |
| `.claude/hooks/session-start.sh` が動かない | 実行権限を確認 (`chmod +x`) |

## 完了基準

- `pnpm dev` で `localhost:3000` が立ち上がる
- ヒアリングで聞いた `project_name` / `client_name` / `description` が README.md / CLAUDE.md / package.json / layout.tsx の metadata に反映されている
- `.claude/settings.json` で `claude-skills` が自動認識される
- `git log` に初回コミットがある

## 注意事項

- 既に何かファイルがあるディレクトリで実行する場合は必ず確認を取る
- `package.json.template` のパッケージは FDE 標準セット。個別プロジェクトで不要なら、初回コミット後に剥がす
- 生成プロジェクトは「プロト前提」(`ignoreBuildErrors: true` 等)。本番リリース時は設定見直しが必要

## 関連 Plugin

- [`shadcn-helper`](../shadcn-helper) — 生成プロジェクトで shadcn コンポーネントを追加するヘルパー
- [`mockdata-ja`](../mockdata-ja) — 同梱の `@faker-js/faker` を活用したモックデータ生成
- [`image-gen`](../image-gen) — `public/images/` 配下に画像生成
- [`fde-ship`](../fde-ship) — 生成プロジェクトをデプロイ

ワークフロー全体: [`docs/fde-workflow.md`](../../docs/fde-workflow.md)

## ライセンス

社内 / FDE プロジェクト内部利用。
