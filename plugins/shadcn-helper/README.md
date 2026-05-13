# shadcn-helper

shadcn/ui コンポーネントの追加・ブロック導入を統合する Claude Code Plugin。
ユーザーが「ボタン作って」「ダッシュボード組んで」のような UI 関連キーワードを口にしたら、
スキルが自律起動して `pnpm dlx shadcn@latest add` まで一気通貫で実行する。

## できること

- `components.json` の有無を確認、無ければ `shadcn init` を実行
- ユーザーの要望から該当コンポーネント / ブロックを判別 (単独 / 複数 / パターン)
- `pnpm dlx shadcn@latest add` で追加
- 追加後の import + 最小 JSX 使用例を提示
- 関連で追加するとよいものを 1〜2 個提案

## インストール

```text
/plugin install shadcn-helper@claude-skills
```

`.claude/settings.json` で `claude-skills` マーケットプレイスを宣言済みなら、上記コマンドだけで使える。

## 使い方

Claude Code セッション内で UI 関連の依頼をするだけで、`shadcn-helper` スキルが
自動起動する:

- 「shadcn を入れて」
- 「ボタン作って」
- 「フォーム作って」(form + input + label + button をまとめて追加)
- 「ダッシュボード組んで」(sidebar + chart + data-table + card のパターン)
- 「サイドバー追加」
- 「ログイン画面作って」(`login-03` ブロック追加)
- 「データテーブル作って」

## 参照ファイル

スキルが起動すると、内部で以下を参照する:

- [`references/components.md`](./skills/shadcn-helper/references/components.md) — 全コンポーネントカタログ (FDE 頻出に ★)
- [`references/blocks.md`](./skills/shadcn-helper/references/blocks.md) — ブロック (dashboard-01, sidebar-07 等)
- [`references/patterns.md`](./skills/shadcn-helper/references/patterns.md) — FDE 頻出 6 パターン

## 前提

- `pnpm` が使える環境 (corepack 経由でも可)
- Tailwind CSS v4 がインストール済み (`@tailwindcss/postcss` 推奨)
- Next.js プロジェクトであること (App Router でも Pages Router でも可)

`fde-scaffold` で生成したプロジェクトなら、すべての前提が満たされている。

## トラブルシューティング

| 症状 | 対処 |
| --- | --- |
| `components.json not found` | `pnpm dlx shadcn@latest init` を実行 |
| `Style "new-york" not found` | shadcn のバージョンを上げる |
| import が解決しない | `tsconfig.json` の `paths` に `"@/*": ["./*"]` |
| `tw-animate-css` 警告 | `globals.css` に `@import 'tw-animate-css';` |

## 関連 Plugin

- [`fde-scaffold`](../fde-scaffold) — このスキルが想定する Next.js + Tailwind v4 + shadcn 環境を 1 コマンドで生成

## ライセンス

社内 / 電通 FDE プロジェクト内部利用。
