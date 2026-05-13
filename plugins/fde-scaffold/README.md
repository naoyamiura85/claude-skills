# fde-scaffold

FDE 人材が新規エンタープライズプロト立ち上げを **1 コマンド `/fde-init`** で完結させる Plugin。
v0 が出す Next.js 16 + Tailwind v4 + shadcn/ui スタックをベースに、Claude Code 連携設定
(CLAUDE.md, hooks, settings) と FDE 標準規約を自動配置する。

## できること

- Next.js 16 + React 19 + TypeScript strict + pnpm の骨格を一発生成
- Tailwind v4 (`@tailwindcss/postcss`) + shadcn/ui (`new-york` / `neutral`) を初期化済みで配置
- `CLAUDE.md` に FDE 規約 + Naoya 3 原則を埋め込み
- `.claude/settings.json` の `extraKnownMarketplaces` で `claude-skills` を自動認識させ、
  関連 Plugin (image-gen / shadcn-helper / mockdata-ja 等) をすぐ `install` できる状態にする
- `.claude/hooks/session-start.sh` で Web 版セッション開始時に `pnpm install` を自動実行
- 日本語ロケール (`Zen Kaku Gothic New` + `Inter`) と `lang="ja"` でレイアウトを初期化

## インストール

```text
/plugin marketplace add naoyamiura85/claude-skills
/plugin install fde-scaffold@claude-skills
```

または、プロジェクトの `.claude/settings.json` で `extraKnownMarketplaces.claude-skills`
を宣言済みなら、`install` 一発で使える。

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
├── app/
│   ├── globals.css         # Tailwind v4 + CSS 変数 (light/dark)
│   ├── layout.tsx          # lang="ja" + 日本語フォント
│   └── page.tsx            # 初期ダッシュボード雛形
├── components/
│   └── ui/                 # shadcn 追加コンポーネント (要 add)
├── lib/
│   ├── utils.ts            # cn() ヘルパー + JP フォーマッタ
│   └── mock/
│       └── index.ts        # faker-js (ja locale) ベース
├── public/
│   └── images/             # 画像アセット (image-gen で生成)
├── .claude/
│   ├── settings.json       # extraKnownMarketplaces + SessionStart hook
│   └── hooks/
│       └── session-start.sh
├── CLAUDE.md               # FDE 規約 + 3 原則
├── README.md
├── package.json            # FDE 標準パッケージセット
├── tsconfig.json
├── next.config.mjs         # プロト向け設定 (ignoreBuildErrors 等)
├── postcss.config.mjs      # Tailwind v4 用
├── components.json         # shadcn 設定
├── vercel.json             # リージョン hnd1 + デプロイ設定
├── .gitignore
├── .npmrc
└── .nvmrc                  # Node 20
```

## カスタマイズ

### スタックを変更したい

`plugins/fde-scaffold/templates/` 配下のテンプレを直接編集する。
**ただしこの marketplace 全体に影響するので**、案件固有の調整は生成後にプロジェクト側で
行うのが基本。

### shadcn の baseColor を変えたい

`templates/components.json.template` の `"baseColor"` を変更 (例: `slate`, `stone`, `zinc`)。
同時に `templates/globals.css.template` のカラー変数も差し替える。

### パッケージを追加 / 削除したい

`templates/package.json.template` を編集。よく追加されるもの:

- `swr` / `@tanstack/react-query` — データフェッチ
- `react-dropzone` — ファイルアップロード
- `@formkit/auto-animate` — 軽量アニメ

### Hook で別のセットアップを足したい

`templates/session-start.sh.template` を編集。
例えば DB マイグレーション、`.env` のサンプル展開、初期 seed データ流し込みなど。

## トラブルシューティング

| 症状 | 対処 |
| --- | --- |
| `pnpm install` で peer dep エラー | `.npmrc` に `auto-install-peers=true` が入っているか確認 |
| `app/globals.css` でスタイルが当たらない | `@import 'tailwindcss';` 形式になっているか確認 |
| shadcn 追加コマンドで対話プロンプトが出る | `components.json` がプロジェクト直下に配置されているか確認 |
| Vercel build エラー | `next.config.mjs` で `ignoreBuildErrors: true` が効いているか確認 |
| `.claude/hooks/session-start.sh` が動かない | 実行権限を確認 (`chmod +x`) |

## 関連 Plugin

- [`image-gen`](../image-gen) — ペルソナ・ヒーロー・商品画像の生成
- `shadcn-helper` (準備中) — shadcn コンポーネント追加の対話ヘルパー
- `mockdata-ja` (準備中) — 日本語ビジネス文脈モックデータ
- `fde-pitch-review` (準備中) — クライアントピッチ前の多視点レビュー
- `fde-ship` (準備中) — Vercel デプロイ統合

## バージョニング

SemVer に従う。templates の変更は破壊的変更とみなしやすいので、慎重に minor / patch を切る。

## ライセンス

社内 / 電通 FDE プロジェクト内部利用。
