# fde-ship

デプロイ前チェックリストと Vercel デプロイの統合 Plugin。
`/fde-ship` 1 コマンドで TypeScript 型 + ESLint + build + シークレット漏洩 + ドキュメント鮮度等を確認し、すべて通ったら Vercel に本番デプロイする。

## できること

- `/fde-ship` でデプロイ前 10 項目のチェックリストを実行
- `hooks/pre-deploy.sh` で TypeScript / Lint / Build を自動検証
- 通過したら Vercel CLI (もしくは Vercel MCP) でデプロイ実行
- デプロイ URL を提示し、Vercel Toolbar での動作確認を案内
- 緊急時 (ピッチ直前) は最小チェックモードに切り替え可能

## チェック項目 (10 項目)

1. TypeScript 型チェック (`tsc --noEmit`)
2. ESLint
3. `pnpm build`
4. シークレット漏洩 (`.env` の gitignore / hex 直書き API キー)
5. README / CLAUDE.md の鮮度
6. `console.log` の残存
7. TODO / FIXME コメントの棚卸し
8. 画像アセットの重複・巨大化 (5MB 超など)
9. package.json と lockfile の整合
10. 環境変数の整合 (`.env.example` vs Vercel Production)

## インストール

```text
/plugin install fde-ship@claude-skills
```

## 使い方

```text
/fde-ship
```

その後、確認される:

- デプロイ目的: Preview / Staging / Production
- 緊急度: 通常 / クライアントピッチ直前

通常モードでは 10 項目すべて、緊急モードでは致命的 3 項目 (TypeScript / build / シークレット) のみ実行。

## 前提

- `pnpm` が使える環境
- Vercel CLI または Vercel MCP が利用可能
- (本番デプロイなら) Vercel 側でプロジェクトが連携済み

## 出力例

```markdown
# デプロイ前チェックリスト結果

## ✅ 通過したチェック (7 件)
- TypeScript 型チェック
- ビルド成功
- シークレット漏洩なし
- ...

## ❌ 致命的な問題 (0 件)
(なし)

## ⚠ 重要な警告 (2 件)
1. README.md 最終更新が 45 日前 — 直近の追加機能を反映推奨
2. 公開 console.log が 3 件残存 — `app/dashboard/page.tsx:42` 等

## 判定: デプロイ可

警告 2 件は本番後に対応で OK
```

## 緊急デプロイ

「ピッチ直前で時間がない」「30 分後にプレゼン」のような緊急時:

```
/fde-ship
> 緊急度: クライアントピッチ直前
```

致命的 3 項目 (TypeScript / build / シークレット) のみ実行し、警告レベルはスキップ。

## エラーハンドリング

| 症状 | 対処 |
| --- | --- |
| TypeScript 型エラー | 該当ファイルを提示、ユーザーに修正依頼 |
| ESLint エラー | `pnpm lint --fix` で自動修正を試す |
| build 失敗 | エラーメッセージ解析、原因切り分け |
| Vercel CLI 未インストール | `pnpm add -g vercel` |
| Vercel 未認証 | `vercel login` を実行 |
| 環境変数不足 | `vercel env pull` / `vercel env add` で同期 |

## 関連 Plugin

- [`fde-vercel-toolbar-loop`](../fde-vercel-toolbar-loop) — デプロイ後の Toolbar コメント取り込みループ
- [`fde-design-review`](../fde-design-review) — デプロイ前に UI 品質を確認 (こちらは設計レビュー)
- [`fde-pitch-review`](../fde-pitch-review) — デプロイ前にピッチ全体を多視点レビュー

## ライセンス

社内 / 電通 FDE プロジェクト内部利用。
