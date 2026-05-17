# FDE 標準スタック

`fde-scaffold` で生成され、`shadcn-helper` / `mockdata-ja` / `fde-design-review` / `fde-ship` が
共通の前提とする技術スタック。

## 採用バージョン

| 要素 | バージョン / 規約 |
| --- | --- |
| Framework | Next.js 16.x (App Router, Turbopack) |
| Language | TypeScript 5.7+ (strict) |
| Runtime | Node.js 20+ |
| Styling | Tailwind CSS v4 (`@tailwindcss/postcss`, `@import 'tailwindcss'` 方式) |
| UI Library | shadcn/ui (style: `new-york`, baseColor: `neutral`, RSC: `true`) |
| Icon | `lucide-react` |
| Form | `react-hook-form` + `@hookform/resolvers` + `zod` |
| Data Mock | `@faker-js/faker` (ja ロケール) |
| Charts | `recharts` |
| Date | `date-fns` + `react-day-picker` |
| AI | `@ai-sdk/react` + `ai` |
| Toast | `sonner` |
| Analytics | `@vercel/analytics` |
| Animation | `framer-motion` + `tw-animate-css` |
| Package Manager | pnpm (corepack 経由) |
| Deploy | Vercel (region: `hnd1` 東京) |

## ディレクトリ規約

```text
{{project_name}}/
├── app/
│   ├── globals.css         # Tailwind v4 + CSS 変数 (light/dark)
│   ├── layout.tsx          # lang="ja" + 日本語フォント
│   └── page.tsx
├── components/
│   ├── ui/                 # shadcn 追加コンポーネント (直接編集禁止、再生成想定)
│   ├── blocks/             # ページレベルのブロック
│   └── (案件固有のコンポーネント)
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
├── CLAUDE.md               # FDE 規約 + コミュニケーション 3 原則
├── README.md
├── package.json
├── tsconfig.json
├── next.config.mjs
├── postcss.config.mjs
├── components.json
└── vercel.json
```

## デザイントークン規約

- カラー定義は `app/globals.css` の `:root` と `.dark` に集約
- `@theme inline` ブロックで Tailwind ユーティリティに橋渡し
- **ハードコードした hex 値は本文では使わない** (CSS 変数経由のみ)
- クライアントカラーは `--primary`, `--secondary`, `--accent` で表現
- 8px グリッドベース (`gap-2 / 4 / 6 / 8 / 12 / 16` を基本)

## プロト前提の割り切り (本番リリース時は見直し)

`next.config.mjs`:

```js
typescript: { ignoreBuildErrors: true }
eslint: { ignoreDuringBuilds: true }
images: { unoptimized: true }
```

理由: プロト段階では「ピッチに通す」「動くものを早く見せる」が最優先。型エラー / ESLint
warnings で本番デプロイを止めない設計にする。リリース時には false に戻す。

## タイポグラフィ標準

- 欧文: `Inter` (Google Fonts)
- 日本語: `Zen Kaku Gothic New` (Google Fonts)
- フォント機能設定: タイトル系に `font-feature-settings: 'palt'` (詰め組み)
- 数値テーブルに `font-feature-settings: 'tnum'` (等幅数字)
- 本文行間: 1.6〜1.8
- 文字間: 0〜0.02em

詳細は [`fde-design-review`](../plugins/fde-design-review/skills/design-quality-checker/references/typography-rules.md) を参照。

## 余白規約

- 8px の倍数で統一 (4, 8, 16, 24, 32, 48, 64, 96)
- グループ内 8〜16px / グループ間 24〜48px / セクション間 64〜96px
- カード / フォーム / ボタン群のパディングは画面内で統一

詳細は [`fde-design-review`](../plugins/fde-design-review/skills/design-quality-checker/references/spacing-rules.md) を参照。

## カラー規約

- shadcn `neutral` ベース
- light モードと dark モードの両方を `:root` / `.dark` で定義
- ブランドカラーは CSS 変数 `--primary` などで表現し、ハードコードしない
- 警告 / 成功 / 情報 / エラーは色だけでなくアイコン + テキストで区別

## アクセシビリティ最低限

WCAG 2.2 AA 準拠を目標:

- コントラスト比 4.5:1 以上 (本文)
- フォーカスインジケータがすべての操作可能要素に可視
- すべての機能はキーボードのみで操作可能
- フォーム入力に明示的な `<label>`
- ページに `<h1>` が 1 つ、見出しレベルが論理順
- `<html lang="ja">`

詳細は [`fde-design-review`](../plugins/fde-design-review/skills/design-quality-checker/references/wcag-checklist.md) を参照。

## .claude/settings.json テンプレ (extraKnownMarketplaces)

`fde-scaffold` が生成する `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "claude-skills": {
      "source": "github",
      "owner": "naoyamiura85",
      "repo": "claude-skills"
    }
  },
  "hooks": {
    "SessionStart": [
      {
        "type": "command",
        "command": ".claude/hooks/session-start.sh",
        "mode": "sync",
        "timeout": 60000
      }
    ]
  }
}
```

これにより、生成プロジェクト内では `/plugin marketplace add ...` 不要で
`/plugin install <name>@claude-skills` がそのまま使える。

## SessionStart Hook

Web 版 Claude Code (`CLAUDE_CODE_REMOTE=true`) でセッション開始時に `pnpm install` を
自動実行する。lockfile があれば `--frozen-lockfile`。

## このスタックを前提とする Plugin

- [`fde-scaffold`](../plugins/fde-scaffold) — このスタックそのものを生成
- [`shadcn-helper`](../plugins/shadcn-helper) — Tailwind v4 + shadcn `new-york` 前提
- [`mockdata-ja`](../plugins/mockdata-ja) — `@faker-js/faker` (ja) 前提
- [`fde-design-review`](../plugins/fde-design-review) — タイポ / 余白規約をレビュー軸に
- [`fde-ship`](../plugins/fde-ship) — `pnpm build` / Vercel 連携前提
