---
name: toolbar-comment-handler
description: Vercel Toolbar のコメントを取り込んで構造化し、該当 React コンポーネントを特定して修正案を出すスキル。「Toolbar コメント取り込んで」「Vercel フィードバック反映」「fde-toolbar-pull」「Toolbar スレッド処理」「プレビューデプロイのコメント対応」などのキーワードで起動する。視覚的修正・文言修正・機能追加要望・バグ報告に分類し、自動修正可能なものは差分提示、要追加検討のものは別タスク化を提案する。
---

# toolbar-comment-handler Skill

## 概要

Vercel Toolbar 上で受け取ったコメント (クライアント / PdM / レビュアーからのフィードバック) を構造化し、コード修正に直結させるスキル。

`/fde-toolbar-pull` コマンドから自動起動される他、Vercel コメントに関する明示的な依頼でも起動する。

## 前提

- Vercel MCP が接続済み
- 対象プロジェクトの Vercel Toolbar コメント機能が有効

## 動作

### Step 1: コメント取得

Vercel MCP 経由でコメント一覧を取得:

```
mcp__vercel__list_toolbar_threads
```

各スレッドの詳細:

```
mcp__vercel__get_toolbar_thread
```

### Step 2: 構造化

各コメントを以下のフィールドに整理:

```ts
type ToolbarComment = {
  threadId: string
  deploymentUrl: string
  pagePath: string         // 例: "/dashboard/analytics"
  selector?: string        // 例: ".kpi-card:nth-child(3)"
  coordinates?: { x: number; y: number }
  body: string             // コメント本文
  attachments?: string[]   // スクショ等の画像 URL
  author: string
  createdAt: string
  status: 'open' | 'resolved'
  classification: 'visual' | 'copy' | 'feature' | 'bug'
  priority: 'critical' | 'important' | 'nice-to-have'
}
```

### Step 3: 該当コードの特定

selector や page path から、React コンポーネントを特定:

#### 戦略 1: パス → ファイル

```bash
# /dashboard/analytics → app/dashboard/analytics/page.tsx
ls app/dashboard/analytics/
```

#### 戦略 2: selector → コンポーネント

```bash
# .kpi-card → "kpi-card" を含むクラス名を grep
grep -rn 'kpi-card' app/ components/
```

#### 戦略 3: コメント本文 → キーワード

「KPI 数字」「タイトル」「サイドバー」などの語彙から該当箇所を推測。

### Step 4: 分類

各コメントを以下に分類:

#### 視覚的修正 (visual)

- フォントサイズ / 色 / 余白の調整
- アイコンの差し替え
- レイアウトの微調整

→ Tailwind クラスの変更で完結することが多い
→ 自動修正可能

例:
- 「数字が読みづらい」 → `text-2xl` → `text-4xl`
- 「余白が狭い」 → `p-4` → `p-6`
- 「色が地味」 → `text-muted-foreground` → `text-foreground`

#### 文言修正 (copy)

- ラベル / タイトル / ボタンの文言変更

→ 該当文字列の特定 + 置換
→ 自動修正可能

例:
- 「『売上』を『実績』に変更」 → `>売上<` → `>実績<`

#### 機能追加要望 (feature)

- 「ここにフィルター追加してほしい」
- 「並び順を変えられるようにしてほしい」

→ 自動修正しない
→ 「別タスクとして起票」と回答
→ GitHub Issue / Notion タスク化を提案

#### バグ報告 (bug)

- 「ここをクリックすると 404」
- 「画像が表示されない」
- 「Form 送信時にエラー」

→ 該当箇所を特定して原因切り分け
→ 修正可能なら即修正、不明なら調査ログを残す

### Step 5: 優先度判定

- **致命的 (critical)**: 機能が動かない、ピッチ前に必ず対応
- **重要 (important)**: 視覚的な大きな違和感、文言の誤り
- **望ましい (nice-to-have)**: 細かい改善、別タスク化候補

### Step 6: 修正案の提示

各コメントに対して、ファイルパスと差分形式で修正案を提示:

```diff
File: components/blocks/kpi-card.tsx
コメント: "ここの数字が読みづらい" by client@example.jp

- <span className="text-2xl font-bold">{value}</span>
+ <span className="text-4xl font-bold tabular-nums">{value}</span>
```

### Step 7: 承認とまとめて適用

ユーザーから個別承認を取り、まとめて適用:

```
[1/5] components/blocks/kpi-card.tsx (視覚的修正: KPI 数字拡大)
  適用しますか? (y/n/skip/diff)
> y

[2/5] components/blocks/page-header.tsx (文言修正: "売上" → "実績")
  適用しますか? (y/n/skip/diff)
> y

[3/5] (機能追加要望: フィルター追加)
  → 別タスク化を推奨。GitHub Issue を起こしますか? (y/n)
> y
```

### Step 8: コミット + push

承認された修正をまとめてコミット:

```bash
git add <修正したファイル>
git commit -m "fix: address Vercel Toolbar feedback from preview

- KPI card font size enlarged (client@example.jp)
- Header copy '売上' → '実績' (pdm@example.jp)

Refs: $TOOLBAR_THREAD_IDS"
git push
```

### Step 9: 新デプロイ URL の取得

```
mcp__vercel__list_deployments
mcp__vercel__get_deployment
```

新しいプレビュー URL を提示。

### Step 10: コメント resolve (任意)

ユーザー承認のもと、対応済みコメントを resolved に更新:

```
mcp__vercel__change_toolbar_thread_resolve_status
```

## 認証エラー時

```
Vercel MCP の認証が切れている可能性があります。
ユーザー側で再認証してから再試行してください:
  - Vercel ダッシュボードで API トークンを確認
  - MCP 設定を再ロード
```

## スクリーンショット解釈

コメント本文に画像 (スクショ) が含まれる場合:

1. 画像をローカルに取得
2. 画像内の UI 要素・テキストを解釈
3. 「この箇所が問題」とユーザーに説明
4. 該当コードを特定

## 注意事項

- 大量コメント (10 件以上) は優先度順に処理し、致命的のみ即修正、それ以外は提案のみ
- 機能追加要望は **絶対に自動修正しない**。必ずユーザー判断を仰ぐ
- バグ報告は再現できない場合「再現手順を教えてください」と聞き返す
- 同一ファイルへの複数修正は 1 コミットにまとめる
- コミットメッセージに投稿者と簡潔な意図を残す (後で監査可能に)

## 出力報告

完了後、ユーザーに以下を報告:

1. 取得したコメント総数 (open / resolved 別)
2. 適用した修正 N 件 (ファイル別、投稿者付き)
3. 別タスク化を推奨した要望 N 件
4. 調査が必要なバグ報告 N 件
5. 新プレビュー URL
6. クライアントに共有する次のステップ提案
