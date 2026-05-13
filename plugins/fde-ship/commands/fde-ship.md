---
name: fde-ship
description: デプロイ前のチェックリスト実行と Vercel デプロイの統合コマンド。deployment-checklist スキルを起動 → hooks/pre-deploy.sh で TypeScript 型チェック・lint・build を順に実行 → すべてパスしたら Vercel に本番デプロイ。完了後 URL を提示し、Vercel Toolbar での動作確認を促す。
---

# /fde-ship

デプロイ前のチェックリスト実行と Vercel デプロイ実行を 1 コマンドに統合する。

## 動作

### Step 1: デプロイ目的の確認

ユーザーに以下を確認 (指定済みなら skip):

- デプロイ目的: プレビュー / ステージング / 本番
- 対象環境: Preview (個別 URL) / Production (本番 URL)
- 緊急度: 通常 / クライアントピッチ直前

### Step 2: deployment-checklist Skill を起動

`skills/deployment-checklist/SKILL.md` の指示に従って、チェックリストを確認:

- 全 TypeScript 型エラーなし
- ESLint エラーなし
- `pnpm build` 成功
- `.env` のシークレットが `.gitignore` 済み
- README / CLAUDE.md が最新
- 不要な `console.log` が残っていないか
- TODO コメントの棚卸し
- `public/images/` に重複や巨大ファイルがないか

### Step 3: pre-deploy.sh の実行

`hooks/pre-deploy.sh` を実行して自動チェックを通す。

```bash
.claude/hooks/fde-ship/pre-deploy.sh
```

または Plugin の hooks 配置先から直接実行:

```bash
bash $(claude plugins path fde-ship)/hooks/pre-deploy.sh
```

すべてパスしないとデプロイに進まない。

### Step 4: 未コミットの確認

```bash
if [ -n "$(git status --porcelain)" ]; then
  echo "⚠ 未コミット変更があります"
  git status --short
  # ユーザーに「コミットしてから進むか? このまま進むか?」を確認
fi
```

### Step 5: Vercel デプロイ実行

#### 通常パス: Vercel CLI

```bash
# プレビュー
vercel

# 本番
vercel --prod
```

#### 代替パス: Vercel MCP

Vercel MCP が接続済みなら、MCP 経由でも可:

```
mcp__vercel__deploy_to_vercel
```

### Step 6: デプロイ完了報告

```markdown
✅ デプロイ完了

📍 URL: https://[project]-[hash].vercel.app
📦 タイプ: [Preview / Production]
⏱ 所要時間: [N 秒]
📊 ビルドログ: [Vercel ダッシュボード URL]

🔍 動作確認の次ステップ:
1. デプロイ URL をブラウザで開く
2. Vercel Toolbar で各セクションの動作確認
3. (本番なら) DNS / カスタムドメインの反映確認
4. (Toolbar コメントを受け取る場合) `/fde-toolbar-pull` で取り込み
```

## エラーハンドリング

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| `tsc --noEmit` 失敗 | TypeScript 型エラー | 型エラーの場所を提示してユーザーに修正依頼 |
| `pnpm lint` 失敗 | ESLint エラー | ルール違反箇所を提示 / 自動修正可なら `pnpm lint --fix` 提案 |
| `pnpm build` 失敗 | ビルドエラー | エラーメッセージを解析、原因切り分け |
| `vercel` コマンドが見つからない | Vercel CLI 未インストール | `pnpm add -g vercel` or `npx vercel` を提案 |
| Vercel 未認証 | `vercel login` 未実行 | `vercel login` を実行してもらう |
| 環境変数不足 | `.env.production` を Vercel に未登録 | `vercel env add` / `vercel env pull` を案内 |

## 緊急度別の挙動

### 通常デプロイ

- すべてのチェックリストを通過してからデプロイ
- 警告レベルもユーザーに提示

### クライアントピッチ直前

- 致命的チェック (TypeScript / build) のみ実行
- 軽微な警告 (lint warning, console.log 残存) はスキップ可能と判断
- ただし、シークレット漏洩リスクは絶対に skip しない

## 注意事項

- 本番デプロイは `--prod` フラグ必須 (誤ってプレビューに上げて気づかないことを防ぐ)
- デプロイ前に `git push` 推奨 (Vercel が GitHub 連携している場合、push がトリガー)
- `vercel pull` で最新環境変数を取得してから build しないと、本番設定と差異が出る
- 過去のデプロイにロールバックする場合は `vercel rollback <deployment-url>`

## 完了基準

- pre-deploy.sh のすべてのステップがパス
- デプロイが成功し、URL が発行されている
- ユーザーに URL を提示し、次の動作確認手順を案内している
