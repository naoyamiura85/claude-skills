---
name: shadcn-helper
description: shadcn/ui コンポーネントとブロックを追加するヘルパースキル。「shadcn」「shadcn を入れて」「shadcn 追加」「コンポーネント追加」「ボタン作って」「フォーム作って」「ダッシュボード組んで」「サイドバー追加」「テーブル追加」「ログイン画面作って」「UIコンポーネント追加」「shadcn ブロック追加」「データテーブル作って」「カード作って」「ダイアログ追加」「shadcn 初期化」といったキーワードで起動する。components.json の有無確認 → 必要なら `pnpm dlx shadcn@latest init` → 該当コンポーネントの `add` 実行 → import + 使用例提示まで一気通貫で行う。`references/components.md`・`blocks.md`・`patterns.md` を参照して、FDE 案件で頻出する組み合わせを優先的に提案する。
---

# shadcn-helper Skill

## 概要

shadcn/ui コンポーネントの追加・ブロック導入を統合するヘルパー。
ユーザーが「ボタン作って」「ダッシュボード組んで」など UI 関連のキーワードを口にしたら自律的に起動し、必要なコンポーネントを判別して `pnpm dlx shadcn@latest add` まで実行する。

参照ファイル:

- `references/components.md` — 全コンポーネント一覧 (FDE 頻出に ★)
- `references/blocks.md` — ブロックカタログ (dashboard-01, sidebar-07 など)
- `references/patterns.md` — FDE 頻出パターン (組み合わせレシピ)

## 起動フロー

### Step 1: 前提確認

```bash
# components.json が無ければ shadcn 未初期化
if [ ! -f "components.json" ]; then
  echo "⚠ shadcn 未初期化。先に init します"
  pnpm dlx shadcn@latest init
fi

# 利用可能なパッケージマネージャ確認
if command -v pnpm &> /dev/null; then
  PM="pnpm dlx"
elif command -v npx &> /dev/null; then
  PM="npx"
else
  echo "❌ pnpm / npx のいずれも見つかりません"
  exit 1
fi
```

`fde-scaffold` で生成されたプロジェクトなら `components.json` が既にあるので init は skip される。

### Step 2: 要望のパース

ユーザーの言葉から「単独コンポーネント」「ブロック」「パターン (組み合わせ)」のどれかを判別する。

| ユーザー発話 | 判別 | 例 |
| --- | --- | --- |
| 「ボタン作って」 | 単独 | `add button` |
| 「フォーム作って」 | 単独 + 周辺 | `add form input label button` |
| 「ダッシュボード組んで」 | パターン | `references/patterns.md` のダッシュボード起点 |
| 「サイドバー追加」 | ブロック候補あり | `add sidebar-07` (ブロック) or `add sidebar` (コンポーネント) |
| 「ログイン画面作って」 | ブロック | `add login-01` |
| 「データテーブル」 | 単独 | `add data-table` |

判別に迷ったら、ユーザーに「ブロック (まるごと一式) でいいですか? それとも個別コンポーネントですか?」と聞く。

### Step 3: 追加コマンド実行

```bash
# 単独・複数コンポーネント
pnpm dlx shadcn@latest add button card input label --yes

# ブロック
pnpm dlx shadcn@latest add dashboard-01 --yes

# 複数まとめて
pnpm dlx shadcn@latest add sidebar chart data-table card --yes
```

`--yes` を付けて非対話で進める。既存ファイルがある場合は `-o` (overwrite) の要否を確認。

### Step 4: 使用例の提示

追加後、すぐ使える import + 最小 JSX を示す。

例: `button` を追加した場合

```tsx
import { Button } from '@/components/ui/button'

export function Example() {
  return (
    <div className="flex gap-2">
      <Button>Primary</Button>
      <Button variant="secondary">Secondary</Button>
      <Button variant="outline">Outline</Button>
      <Button variant="ghost">Ghost</Button>
      <Button variant="destructive">Destructive</Button>
    </div>
  )
}
```

### Step 5: 関連追加の提案

`references/patterns.md` を参照して、よく一緒に使われるものを 1〜2 個提案する。

例: `form` を追加したら → 「`zod` でバリデーション、`@hookform/resolvers` で接続するセットも入れますか?」

## パターン判別ガイド

### ダッシュボード組んで

`patterns.md` のエンタープライズダッシュボード起点を呼び出す:

```bash
pnpm dlx shadcn@latest add sidebar chart data-table card badge separator --yes
```

その後、`app/page.tsx` をダッシュボードレイアウトに書き換える提案。

### AI チャット UI 作って

```bash
pnpm dlx shadcn@latest add command dialog sheet scroll-area avatar input button --yes
```

`@ai-sdk/react` の `useChat` フックを使う構成を提案。

### 分析画面作って

```bash
pnpm dlx shadcn@latest add tabs card chart data-table select calendar --yes
```

`recharts` ベースの線グラフ / 棒グラフ / エリアグラフをカテゴリ別に並べる。

### 設定画面作って

```bash
pnpm dlx shadcn@latest add form input textarea select switch card label separator --yes
```

`react-hook-form` + `zod` でフォーム検証する構成。

## エラーハンドリング

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| `Cannot find module 'tailwindcss'` | Tailwind が未インストール | `pnpm add -D tailwindcss @tailwindcss/postcss` |
| `components.json not found` | shadcn 未初期化 | `pnpm dlx shadcn@latest init` |
| `Style "new-york" not found` | shadcn のバージョンが古い | `pnpm dlx shadcn@latest@canary add ...` を試す |
| 追加した import パスが解決しない | `tsconfig.json` の `paths` 不足 | `"@/*": ["./*"]` が入っているか確認 |
| `tw-animate-css` 関連の警告 | `globals.css` の `@import 'tw-animate-css'` 不足 | `globals.css` に追加 |

## アウトプット報告

完了後、必ず以下をユーザーに報告:

1. 追加したコンポーネント / ブロック一覧
2. 配置されたファイルパス (`components/ui/*.tsx` 等)
3. 使用例コード (1〜2 個)
4. 関連で追加を提案するもの (依存コンポーネント、関連ライブラリ)
5. 次のステップ (どこに組み込むか、`app/page.tsx` の書き換え提案など)

## 注意事項

- `components/ui/*` は shadcn の `add` で再生成可能なため、**直接編集しない**。
  カスタマイズは `components/` 直下の薄いラッパーで行う。
- ブロック (e.g., `sidebar-07`) を `add` すると `components/` 直下にもファイルが配置される。
  これらは「コピーされたソース」なので、直接編集してよい。
- `dashboard-01` などの大型ブロックは依存コンポーネントが多い。実行前に「これだけ入りますがよいですか?」と確認する。
