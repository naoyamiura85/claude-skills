# shadcn-helper

shadcn/ui コンポーネントの追加・ブロック導入を統合する Plugin。
ユーザーが「ボタン作って」「ダッシュボード組んで」のような UI 関連キーワードを口にしたら、スキルが自律起動して `pnpm dlx shadcn@latest add` まで一気通貫で実行する。

## できること

- `components.json` の有無を確認、無ければ `shadcn init` を実行
- ユーザーの要望から該当コンポーネント / ブロックを判別 (単独 / 複数 / パターン)
- `pnpm dlx shadcn@latest add` で追加 (`--yes` で非対話)
- 追加後の import + 最小 JSX 使用例を提示
- 関連で追加するとよいものを 1〜2 個提案 (例: `form` を追加したら `zod` + `@hookform/resolvers` セットも案内)

## 前提

- `pnpm` が使える環境 (corepack 経由でも可)
- Tailwind CSS v4 がインストール済み (`@tailwindcss/postcss` 推奨)
- Next.js プロジェクトであること (App Router でも Pages Router でも可)

`fde-scaffold` で生成したプロジェクトなら、すべての前提が満たされている。
スタック詳細は [`docs/fde-stack.md`](../../docs/fde-stack.md) を参照。

## インストール

```text
/plugin install shadcn-helper@claude-skills
```

## 使い方

Claude Code セッション内で UI 関連の依頼をするだけで、`shadcn-helper` スキルが自動起動する:

- 「shadcn を入れて」
- 「ボタン作って」
- 「フォーム作って」(form + input + label + button をまとめて追加)
- 「ダッシュボード組んで」(sidebar + chart + data-table + card のパターン)
- 「サイドバー追加」
- 「ログイン画面作って」(`login-03` ブロック追加)
- 「データテーブル作って」

## 参照リファレンス

スキルが内部で参照する 3 つのカタログ:

- [`references/components.md`](./skills/shadcn-helper/references/components.md) — 全コンポーネント (FDE 頻出に ★ マーク)
- [`references/blocks.md`](./skills/shadcn-helper/references/blocks.md) — ブロック (dashboard-01, sidebar-07 など)
- [`references/patterns.md`](./skills/shadcn-helper/references/patterns.md) — FDE 頻出 6 パターン

## 起動するキーワード

「shadcn」「shadcn を入れて」「shadcn 追加」「コンポーネント追加」「ボタン作って」「フォーム作って」「ダッシュボード組んで」「サイドバー追加」「テーブル追加」「ログイン画面作って」「UI コンポーネント追加」「shadcn ブロック追加」「データテーブル作って」「カード作って」「ダイアログ追加」「shadcn 初期化」

## エラーハンドリング

| 症状 | 対処 |
| --- | --- |
| `components.json not found` | `pnpm dlx shadcn@latest init` を実行 |
| `Style "new-york" not found` | shadcn のバージョンを上げる (`pnpm dlx shadcn@latest@canary`) |
| import が解決しない | `tsconfig.json` の `paths` に `"@/*": ["./*"]` |
| `tw-animate-css` 警告 | `globals.css` に `@import 'tw-animate-css';` |
| `Cannot find module 'tailwindcss'` | `pnpm add -D tailwindcss @tailwindcss/postcss` |

## 完了基準

- 追加要望のコンポーネント / ブロックが `components/ui/*` 配下に配置されている
- 使用例コード (import + JSX) がユーザーに提示されている
- 関連で追加するとよいものが 1〜2 個提案されている

## 注意事項

- `components/ui/*` は shadcn の `add` で再生成可能なため、**直接編集しない**。
  カスタマイズは `components/` 直下の薄いラッパーで行う
- ブロック (e.g., `sidebar-07`) を `add` すると `components/` 直下にもファイルが配置される。
  これらは「コピーされたソース」なので、直接編集してよい
- `dashboard-01` などの大型ブロックは依存コンポーネントが多い。実行前に「これだけ入りますがよいですか?」と確認

## 関連 Plugin

- [`fde-scaffold`](../fde-scaffold) — このスキルが想定する Next.js + Tailwind v4 + shadcn 環境を 1 コマンドで生成
- [`fde-design-review`](../fde-design-review) — 追加した UI の品質確認

ワークフロー全体: [`docs/fde-workflow.md`](../../docs/fde-workflow.md)

## ライセンス

社内 / 電通 FDE プロジェクト内部利用。
