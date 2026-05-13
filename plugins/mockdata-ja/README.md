# mockdata-ja

日本のビジネス文脈に最適化したエンタープライズプロト用モックデータ生成 Plugin。
Lorem ipsum や西洋圏 faker のデフォルトでは即座に違和感が出る FDE 案件向けに、業界別 (飲料 / 金融 / 放送 / 小売 / 自動車 / 医療) のリアルな分布・命名・時系列を提供する。

## できること

- `@faker-js/faker` の ja ロケール + 業界別パターンファイルでリアルなデータ生成
- TypeScript 型定義 + ファクトリ関数 + (任意) JSON ファイル出力
- 対数正規 / Pareto / べき分布で「業界らしい」数値分布を実現
- 時系列の連続性 (前日比 ±5%、季節性、曜日変動) を反映
- 名寄せの一貫性 (顧客 ID と取引明細を ID で繋ぐ)

## 設計原則

1. **業界リアリティ**: その業界で実際にありそうな名称・数値・分布 (Lorem ipsum 禁止)
2. **分布の自然さ**: 対数正規 / Pareto / べき分布 (均一分布を避ける)
3. **時系列の連続性**: 前日比 ±5% 程度、季節性反映
4. **名寄せの一貫性**: ID で複数テーブル間の名寄せ可能

## 前提

- `@faker-js/faker` がインストール済み

```bash
pnpm add -D @faker-js/faker
```

`fde-scaffold` で生成したプロジェクトには同梱済み。
スタック詳細は [`docs/fde-stack.md`](../../docs/fde-stack.md) を参照。

## インストール

```text
/plugin install mockdata-ja@claude-skills
```

## 使い方

Claude Code セッション内で以下のような依頼をするだけで、`mockdata-ja` スキルが自動起動する:

- 「モックデータ作って」
- 「飲料業界の販売データを 50 件、リアルな日本のものでモック」
- 「金融業界の顧客一覧を 500 件、KYC ステータス分布もリアルに」
- 「保険契約モック、家族構成・年代別にリアルな分布で」
- 「視聴率データ、放送業界感で 1 ヶ月分」
- 「コンビニの POS データ、1 店舗 30 日分、曜日変動・時間帯入り」

## 業界別パターン

スキルが内部で参照する業界別パターン:

- [`patterns/beverage-fmcg.md`](./skills/mockdata-ja/patterns/beverage-fmcg.md) — 飲料・FMCG (Suntory / McDonald's 文脈)
- [`patterns/finance.md`](./skills/mockdata-ja/patterns/finance.md) — 金融・保険 (SMBC / Aflac / AEON FS 文脈)
- [`patterns/broadcast.md`](./skills/mockdata-ja/patterns/broadcast.md) — 放送・メディア (Fuji TV / 民放系 文脈)
- [`patterns/retail.md`](./skills/mockdata-ja/patterns/retail.md) — 小売 (Seven-Eleven / AEON 文脈)
- [`patterns/auto.md`](./skills/mockdata-ja/patterns/auto.md) — 自動車 (Toyota / Honda 文脈)
- [`patterns/healthcare.md`](./skills/mockdata-ja/patterns/healthcare.md) — 医療・ヘルスケア

各パターンに含まれるもの:

- カテゴリ分類とシェア構成
- 仮名命名規則 (実在ブランド回避)
- 都道府県別・時間帯別・季節性の係数
- TypeScript 型定義
- 実データ例 (3〜5 件)
- ファクトリ関数のサンプル

## 起動するキーワード

「モックデータ」「ダミーデータ」「サンプルデータ」「テストデータ」「seed データ」「日本語のサンプル」「リアルなデータ」「ダッシュボードのデータ作って」「ユーザー一覧のダミー」「業界データ」「飲料データ」「金融データ」「保険データ」「放送データ」「視聴率データ」「小売データ」「自動車データ」「医療データ」「ヘルスケアデータ」「ペルソナデータ」「KPI データ」

## 完了基準

- TypeScript 型定義が `lib/mock/types.ts` (または相当ファイル) に配置されている
- ファクトリ関数が `lib/mock/factory.ts` (または相当ファイル) に配置されている
- (任意) JSON ファイルが `public/mock/*.json` に出力されている
- 使用シード値、使った分布パラメータ、サンプル 3〜5 件がユーザーに報告されている

## 注意事項

- **実在ドメイン** (`@gmail.com`, `@docomo.ne.jp`) は絶対に使わない → `@example.jp` 固定
- 実在企業名・商品名は仮名で代替 (`patterns/<industry>.md` の命名規則参照)
- 電話番号は `090-0000-0000` のような明らかなダミー
- **マイナンバー / 被保険者番号** は絶対に生成しない (12 桁数字や保険番号フォーマットを避ける)
- 医療領域では実在医薬品名・医療機関名・KOL 名は使わない

## 関連 Plugin

- [`fde-scaffold`](../fde-scaffold) — `@faker-js/faker` を同梱した雛形を生成
- [`image-gen`](../image-gen) — モックデータと連動した画像 (アバター・商品画像) を生成
- [`shadcn-helper`](../shadcn-helper) — モックデータを表示する `data-table` / `chart` を追加

ワークフロー全体: [`docs/fde-workflow.md`](../../docs/fde-workflow.md)

## ライセンス

社内 / 電通 FDE プロジェクト内部利用。
