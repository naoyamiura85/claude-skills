# FDE 標準ワークフロー

電通 FDE プロジェクトの 1 案件で、本 marketplace の Plugin 群がどう連携するかをまとめる。

## 全体像

```text
1. 企画段階          →  /fde-office-hours
2. プロト立ち上げ    →  /fde-init                                (fde-scaffold)
3. 日常業務          →  shadcn-helper / mockdata-ja / image-gen
4. ピッチ前ゲート    →  /fde-design-review + /fde-pitch-review
5. デプロイ          →  /fde-ship
6. レビュー反映      →  /fde-toolbar-pull                        (fde-vercel-toolbar-loop)
```

## フェーズ詳細

### Phase 1: 企画段階 (まだ手を動かさない)

`/fde-office-hours` で 6 つの問いを順に発し、案件の問題設定を整理する。

| ステップ | アクション |
| --- | --- |
| 1.1 | `/fde-office-hours` を起動 |
| 1.2 | 6 つの問いに順に答える (本当に作っているもの / 受益者 / 今やる理由 / 捨てるもの / 成功の定義 / 1 年後視点) |
| 1.3 | 整理ブロックを受け取り、チーム / クライアントと共有 |

出力: 整理された問題設定 (1 ページ)

### Phase 2: プロト立ち上げ

`/fde-init` で Next.js 16 + Tailwind v4 + shadcn の FDE 標準スタックを 1 コマンド構築。

| ステップ | アクション |
| --- | --- |
| 2.1 | 空ディレクトリで `/fde-init` を起動 |
| 2.2 | プロジェクト名 / クライアント名 / 概要をヒアリングに回答 |
| 2.3 | 18 テンプレが展開され、`pnpm install` + git 初期化まで自動進行 |
| 2.4 | `pnpm dev` で `localhost:3000` が起動することを確認 |
| 2.5 | (任意) GitHub リポジトリ作成 + Vercel 連携 |

出力: 動作するプロト雛形 (5 分以内)

### Phase 3: 日常業務 (中身を作る)

Claude Code セッションで対話的に画面・データ・ビジュアルを組み立てる。

| やりたいこと | キーワード例 | 起動 Plugin |
| --- | --- | --- |
| UI コンポーネント追加 | 「ダッシュボード組んで」「ボタン作って」「フォーム作って」 | `shadcn-helper` |
| モックデータ生成 | 「飲料業界の販売モック 50 件作って」「ペルソナデータ」 | `mockdata-ja` |
| 画像生成 | 「ペルソナ画像作って」「ヒーロー画像」「商品画像」 | `image-gen` |

3 つの Plugin はキーワードベースで自律起動するので、明示的にスキル名を呼ぶ必要はない。

### Phase 4: ピッチ前ゲート (品質確認)

ピッチ直前にプロト全体の品質をチェック。

| ステップ | アクション | Plugin |
| --- | --- | --- |
| 4.1 | UI 品質チェック (アクセシビリティ / レスポンシブ / タイポ / 余白 等 7 軸) | `/fde-design-review` |
| 4.2 | ピッチ全体の多視点レビュー (CMO / CTO / CD 3 役) | `/fde-pitch-review` |
| 4.3 | 致命的指摘を 24 時間以内に対応 |

出力: 致命的 / 重要 / 望ましい で分類された TODO リスト

### Phase 5: デプロイ

`/fde-ship` で 10 項目のチェック → Vercel デプロイ。

| ステップ | アクション |
| --- | --- |
| 5.1 | `/fde-ship` を起動 (緊急モード切替可能) |
| 5.2 | TypeScript / lint / build / シークレット / ドキュメント鮮度 等を自動確認 |
| 5.3 | 致命的問題があれば停止、無ければ Vercel デプロイ |
| 5.4 | 発行された URL をクライアント / レビュアーに共有 |

出力: 公開済み URL

### Phase 6: クライアントレビュー反映

`/fde-toolbar-pull` で Vercel Toolbar コメントを取り込み、自動修正。

| ステップ | アクション |
| --- | --- |
| 6.1 | クライアントが Vercel Toolbar 上でコメントを投稿 |
| 6.2 | `/fde-toolbar-pull` で取り込み |
| 6.3 | 視覚 / 文言 / 機能要望 / バグ報告に分類 |
| 6.4 | 視覚 / 文言は自動修正提案 → 承認後 commit + push |
| 6.5 | 機能要望は別タスク化 (GitHub Issue 起票推奨) |
| 6.6 | 新プレビュー URL をクライアント共有 |

出力: 反映済みデプロイ URL + 別タスク化リスト

## ループの設計思想

- **Phase 1 (思考)** → **Phase 2-3 (構築)** → **Phase 4 (検証)** → **Phase 5-6 (公開とフィードバック)** が 1 ループ
- Phase 6 で受け取ったフィードバックが大きければ Phase 1 に戻る
- 軽微なフィードバックなら Phase 3-5 のみで回す
- 各 Plugin は単独でも使えるが、ワークフローに乗せると価値が最大化する

## 参照する Plugin

- 全 9 Plugin: `image-gen` / `fde-scaffold` / `shadcn-helper` / `mockdata-ja` / `fde-office-hours` / `fde-pitch-review` / `fde-design-review` / `fde-ship` / `fde-vercel-toolbar-loop`
- インストールは [README](../README.md#インストール) 参照
