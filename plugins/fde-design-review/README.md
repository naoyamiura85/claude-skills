# fde-design-review

UI/UX デザインの品質を専門的にレビューする Plugin。
WCAG 2.2 AA 準拠・レスポンシブ・コントラスト・タイポグラフィ・余白・インタラクション・一貫性の **7 軸** で精緻にチェックする。

## できること

- `/fde-design-review` で対象 (ローカル / Vercel URL / Figma / スクショ) をレビュー
- 7 軸の評価軸ごとに「致命的 / 重要 / 望ましい」で分類
- 各指摘に具体的な修正コード片 (CSS / Tailwind / React) を添える
- 全体サマリと推奨アクションを時系列で提示

## 7 つの評価軸

1. **アクセシビリティ** — WCAG 2.2 AA、コントラスト 4.5:1、フォーカス可視、キーボード操作
2. **レスポンシブ** — 375 / 768 / 1024 / 1440px の挙動
3. **タイポグラフィ** — フォントスタック (日本語含)、サイズ階層、行間、文字間
4. **余白・整列** — 8px グリッド、余白の意味の一貫性
5. **カラー** — CSS 変数経由、ライト / ダーク、ブランド整合性
6. **インタラクション** — 状態網羅 (default / hover / focus / active / disabled / loading / error / success)
7. **一貫性** — コンポーネント挙動、アイコンスタイル、データ表示形式

## 前提

- レビュー対象: ローカル `localhost:3000` / Vercel プレビュー URL / Figma URL / スクショ
- Tailwind v4 + shadcn 前提のスタックを想定 (FDE 標準スタック)

スタックの詳細は [`docs/fde-stack.md`](../../docs/fde-stack.md) を参照。

## インストール

```text
/plugin install fde-design-review@claude-skills
```

## 使い方

```text
/fde-design-review
```

その後、確認される:

- レビュー対象: ローカル `localhost:3000` / Vercel プレビュー URL / Figma URL / スクショ
- 対象範囲: 全画面 / 特定パス
- 目的: ピッチ前 / 本番リリース前 / 中間レビュー

## 参照リファレンス

スキルが内部で参照:

- [`references/wcag-checklist.md`](./skills/design-quality-checker/references/wcag-checklist.md) — WCAG 2.2 AA 最小チェックリスト
- [`references/typography-rules.md`](./skills/design-quality-checker/references/typography-rules.md) — 日本語環境前提のタイポ規約
- [`references/spacing-rules.md`](./skills/design-quality-checker/references/spacing-rules.md) — 8px グリッド運用ルール

## 出力例

```markdown
## 1. アクセシビリティ
### 致命的
- ナビゲーションのアクティブ表示が色のみ (青/灰の違い) → アイコンの太さ変化 + 下線も追加
- フォーカスインジケータが `outline: none` で消されている → `:focus-visible` でリングを再設定

### 重要
- フォームに label がなく placeholder のみ → `<label htmlFor="...">` 追加
```

## 想定する起動シチュエーション

- クライアントピッチ前の品質ゲート
- 本番リリース前のアクセシビリティ確認
- 中間レビュー (デザイン品質の現状把握)
- 「コントラスト大丈夫?」「タッチターゲット小さくない?」のような部分確認

## 完了基準

- 7 軸すべてで最低 1 件は指摘 (完璧と判定された軸はその旨明記)
- 致命的指摘には必ず修正コード片が添えられている
- ユーザーがそのまま手元の TODO に転記できる粒度

## 注意事項

- 動的挙動 (hover / focus / animation) は静的スクショから完全には判定できない → 「未確認」と明記
- 主観的な「好み」は致命的 / 重要には入れない (望ましいに留める)
- Tailwind v4 + shadcn 前提の修正コードを優先 (FDE 標準スタック)
- 日本語表示特有の問題 (`palt` の有無、句読点処理、折り返し) を見逃さない

## 関連 Plugin

- [`fde-pitch-review`](../fde-pitch-review) — ピッチ全体の戦略レビュー (CMO / CTO / CD 並走)
- [`shadcn-helper`](../shadcn-helper) — 指摘箇所の修正に shadcn コンポーネントを追加する場合
- [`fde-scaffold`](../fde-scaffold) — レビュー前提のスタック (Tailwind v4 / shadcn / 日本語フォント) を 1 コマンド構築

ワークフロー全体: [`docs/fde-workflow.md`](../../docs/fde-workflow.md)

## ライセンス

社内 / 電通 FDE プロジェクト内部利用。
