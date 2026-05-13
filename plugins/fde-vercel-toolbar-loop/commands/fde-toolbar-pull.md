---
name: fde-toolbar-pull
description: Vercel Toolbar 上のコメントを取り込み、該当箇所を特定して自動修正する。Vercel MCP で現在の PR / プレビューデプロイのコメントを取得 → 構造化 → toolbar-comment-handler スキルで該当 React コンポーネントを特定 → 修正提案 → 承認後 commit + push → 新プレビュー URL を提示。
---

# /fde-toolbar-pull

Vercel Toolbar 上で受け取ったコメント (クライアント / PdM / レビュアーからのフィードバック) を、コード修正に直結させるためのコマンド。

## 前提

- Vercel MCP が接続済み (ユーザー側で有効化)
- 対象プロジェクトで Vercel Toolbar コメント機能が有効
- 現在の作業ブランチが Vercel と連携している (Preview デプロイされている)

## 動作

### Step 1: 対象デプロイの特定

Vercel MCP を使って現在の PR またはプレビューデプロイを特定:

```
mcp__vercel__list_deployments  # 直近のデプロイ
mcp__vercel__get_deployment    # 詳細
```

または、ユーザー提供のデプロイ URL を使う。

### Step 2: コメントの取得

```
mcp__vercel__list_toolbar_threads
mcp__vercel__get_toolbar_thread
```

各コメントは以下の情報を持つ:

- スレッド ID
- 場所 (URL パス、座標、selector など)
- コメント本文 (テキスト + 画像)
- 投稿者
- 解決ステータス (open / resolved)

### Step 3: 構造化

`toolbar-comment-handler` スキルを起動し、各コメントを構造化:

| フィールド | 例 |
| --- | --- |
| スレッド ID | `thr_abc123` |
| ページパス | `/dashboard/analytics` |
| 該当要素 (selector) | `.kpi-card:nth-child(3)` |
| 座標 | x: 420, y: 280 |
| コメント本文 | "ここの数字が読みづらいので大きくしてください" |
| 投稿者 | "client@example.jp" |
| 種別 | 視覚 / 文言 / 機能 / バグ報告 |
| 優先度 | 致命的 / 重要 / 望ましい |

### Step 4: 該当箇所の特定

selector / page path / 座標から、コード上の React コンポーネントを特定:

```bash
# 例: /dashboard/analytics ページの .kpi-card 要素
grep -rn 'kpi-card' app/dashboard/analytics/ components/
```

### Step 5: 修正案の提示

各コメントに対して具体的な修正案を出す。
ファイルパスと差分の形式で:

```diff
File: components/blocks/kpi-card.tsx

- <span className="text-2xl font-bold">{value}</span>
+ <span className="text-4xl font-bold tabular-nums">{value}</span>
```

### Step 6: ユーザー承認

各修正案について個別に承認を取る:

```
[1/5] components/blocks/kpi-card.tsx (KPI 数字のサイズ拡大)
適用しますか? (y/n/skip/diff)

> y

[2/5] ...
```

`skip` で個別スキップ、`diff` で差分を再表示。

### Step 7: 適用と commit

承認された修正をまとめて適用し、コミット:

```bash
git add <修正したファイル>
git commit -m "fix: address Vercel Toolbar feedback from preview deployment

- KPI card font size enlarged for readability (client@example.jp)
- Header copy adjusted to '実績ダッシュボード' (pdm@example.jp)

https://claude.ai/code/session_..."
```

### Step 8: push と新デプロイ URL の提示

```bash
git push
```

Vercel が自動的に新しいプレビューデプロイを生成する。
URL を取得して提示:

```
mcp__vercel__get_deployment
```

### Step 9: コメントの resolve (任意)

修正後、Toolbar コメントを resolved に更新する提案:

```
mcp__vercel__change_toolbar_thread_resolve_status
```

ユーザー承認のもとで実行。

## 修正タイプの分類

### 視覚的修正
- フォントサイズ / 色 / 余白の調整
- アイコンの差し替え
- レイアウトの微調整

→ Tailwind クラスの変更が多い

### 文言修正
- コピーの差し替え
- ラベル / タイトルの変更

→ 該当文字列の特定 + 置換

### 機能追加要望
- 「ここにフィルター追加してほしい」
- 「並び順を変えられるようにしてほしい」

→ 「機能追加要望として記録、別タスク化」と回答
→ 自動修正しない、ユーザーの判断を仰ぐ

### バグ報告
- 「ここをクリックすると 404」
- 「画像が表示されない」

→ 該当箇所を特定して原因切り分け
→ 修正可能なら即修正、不明なら調査ログを残す

## 出力フォーマット

```markdown
# /fde-toolbar-pull レポート

対象デプロイ: https://[project]-[hash].vercel.app
取得したコメント: N 件
うち未対応 (open): M 件
うち解決済 (resolved): K 件

---

## 適用した修正 (N 件)

### 1. KPI 数字の視認性向上
- 場所: /dashboard/analytics > .kpi-card
- 投稿者: client@example.jp
- 修正: components/blocks/kpi-card.tsx
- 差分: `text-2xl` → `text-4xl tabular-nums`

### 2. ...

---

## スキップしたコメント (N 件)

### 1. (機能追加要望) フィルター機能追加
- 場所: /dashboard/segments
- 理由: 別タスクとして起票が必要
- 推奨アクション: GitHub Issue を起こす

---

## 新プレビュー URL

https://[project]-[new-hash].vercel.app

クライアントに共有: [PR / Slack / メール]
```

## 注意事項

- Vercel MCP の認証が切れている場合、再認証を促す
- コメント本文に画像 (スクショ) が含まれる場合、画像を解釈してテキストに変換
- 大量コメント (10 件以上) は、優先度順に分割処理を提案
- 同じファイルへの複数修正は 1 コミットにまとめる
- 機能追加要望は自動修正しない (ユーザー判断必須)

## 完了基準

- すべてのコメントが「適用 / スキップ / 別タスク化」のいずれかに分類されている
- 適用した修正が commit + push されている
- 新プレビュー URL が発行されている
- ユーザーが次のレビュー依頼を出せる状態
