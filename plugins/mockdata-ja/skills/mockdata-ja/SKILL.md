---
name: mockdata-ja
description: 日本のビジネス文脈に最適化したエンタープライズプロト用モックデータを生成するスキル。「モックデータ」「ダミーデータ」「サンプルデータ」「テストデータ」「seed データ」「日本語のサンプル」「リアルなデータ」「ダッシュボードのデータ作って」「ユーザー一覧のダミー」「業界データ」「飲料データ」「金融データ」「保険データ」「放送データ」「視聴率データ」「小売データ」「自動車データ」「医療データ」「ヘルスケアデータ」「ペルソナデータ」「KPIデータ」といったキーワードで起動する。@faker-js/faker の ja ロケール + 対数正規/Pareto 分布 + 時系列の連続性 + ID 名寄せの一貫性、を満たすリアルなデータを TypeScript 型 + ファクトリ関数 + (任意で) JSON ファイルとして生成する。
---

# mockdata-ja Skill

## 概要

日本のビジネス文脈で「クライアントピッチに耐える」モックデータを生成するスキル。
Lorem ipsum や西洋圏の faker デフォルトでは、エンタープライズ案件では即座に違和感が出る。
このスキルは以下を厳守する:

1. **業界リアリティ**: その業界で実際にありそうな名称・数値・分布
2. **分布の自然さ**: 均一分布を避ける (対数正規 / Pareto / べき分布)
3. **時系列の連続性**: 前日比 ±5% 程度、季節性反映
4. **名寄せの一貫性**: ID で複数テーブル間の名寄せ可能

参照ファイル (`skills/mockdata-ja/patterns/`):

- `beverage-fmcg.md` — 飲料・FMCG (Suntory / McDonald's / Coca-Cola 風)
- `finance.md` — 金融・保険・ノンバンク (SMBC / Aflac / AEON FS 風)
- `broadcast.md` — 放送・メディア (Fuji TV / 民放系 風)
- `retail.md` — 小売 (Seven-Eleven / AEON / JINS 風)
- `auto.md` — 自動車 (Toyota / Honda 風)
- `healthcare.md` — 医療・ヘルスケア (製薬・医療機器 風)

## 前提パッケージ

```bash
pnpm add -D @faker-js/faker
```

`fde-scaffold` で生成したプロジェクトには同梱済み。

## 起動フロー

### Step 1: ヒアリング

ユーザーから「モックデータを作って」が来たら、不足情報を確認する。

| 確認項目 | 例 |
| --- | --- |
| 業界・ドメイン | 飲料 / 金融 / 放送 / 小売 / 自動車 / 医療 / 汎用 |
| データ型 | 顧客一覧 / 売上時系列 / 商品マスタ / 取引明細 / KPI 集計 |
| 件数 | 50 件 / 500 件 / 1 万件 |
| 出力形式 | TypeScript 型 + ファクトリ関数 / JSON ファイル / 両方 |
| 時系列なら期間 | 直近 30 日 / 直近 1 年 / 過去 5 年月次 |
| 名寄せ要件 | 顧客 ID と取引明細を ID で繋ぐか |

### Step 2: pattern 参照

該当業界の `patterns/<industry>.md` を読み、命名規則・分布パラメータ・サンプル型を取得する。

### Step 3: TypeScript 型定義の生成

ファクトリ関数より先に型定義を出す。`lib/mock/types.ts` に配置する想定:

```ts
export type CustomerId = `cus_${string}`
export type Customer = {
  id: CustomerId
  name: string
  email: string
  prefecture: string
  age: number
  segment: 'premium' | 'standard' | 'casual'
  ltv: number
  createdAt: string
}
```

### Step 4: ファクトリ関数の生成

`@faker-js/faker` の `ja` ロケール固定。シード値で再現性を確保:

```ts
import { faker } from '@faker-js/faker/locale/ja'

faker.seed(2026)

export function makeCustomer(overrides?: Partial<Customer>): Customer {
  const segment = pickWeighted([
    ['premium', 15],
    ['standard', 60],
    ['casual', 25],
  ])
  const baseLtv = lognormal({ mu: 11, sigma: 0.8 })
  return {
    id: `cus_${faker.string.alphanumeric({ length: 10, casing: 'lower' })}`,
    name: faker.person.fullName(),
    email: faker.internet.email().replace(/@.+$/, '@example.jp'),
    prefecture: faker.location.state(),
    age: faker.number.int({ min: 22, max: 78 }),
    segment,
    ltv: Math.round(baseLtv * (segment === 'premium' ? 3 : segment === 'standard' ? 1 : 0.4)),
    createdAt: faker.date.between({ from: '2023-01-01', to: '2026-04-30' }).toISOString(),
    ...overrides,
  }
}

export function makeCustomers(n: number): Customer[] {
  return Array.from({ length: n }, () => makeCustomer())
}
```

ヘルパー (`pickWeighted`, `lognormal`, `dateRange`) は `fde-scaffold` の `lib/mock/index.ts` に同梱済み。
プロジェクトに無い場合はスキルが自動生成する。

### Step 5: JSON 吐き出し (任意)

ユーザー要望に応じて `public/mock/customers.json` 等に保存:

```bash
node -e "
  import('./lib/mock/factory.js').then(({ makeCustomers }) => {
    require('fs').writeFileSync(
      'public/mock/customers.json',
      JSON.stringify(makeCustomers(500), null, 2)
    )
  })
"
```

### Step 6: 名寄せの確認

複数テーブル (顧客 / 取引明細 / 商品) を生成する場合、ID で繋がっているか確認:

```ts
const customers = makeCustomers(100)
const orders = customers.flatMap(c =>
  Array.from({ length: faker.number.int({ min: 0, max: 10 }) }, () =>
    makeOrder({ customerId: c.id })
  )
)
```

## 設計原則の徹底

### 1. 業界リアリティ

❌ `faker.commerce.productName()` をそのまま使う (西洋圏向け)
✅ `patterns/<industry>.md` の命名規則テーブルから選ぶ

例 (飲料): `["金麦", "麒麟一番搾り", "アサヒスーパードライ"]` のような実在ブランドは使わず、
`["北海一番", "蔵元の極み", "ザ・プレミアム麦"]` のような仮名で業界感を出す。

### 2. 分布の自然さ

❌ `faker.number.int({ min: 0, max: 1000 })` (均一分布)
✅ 対数正規 / Pareto / べき分布

```ts
// 売上は対数正規 (少数の大口顧客が大半を占める)
const sales = lognormal({ mu: 12, sigma: 1.2 })

// クライアント数の上位 20% が売上 80% を占める (Pareto)
function pareto(alpha: number, xm: number) {
  const u = Math.random()
  return xm / Math.pow(1 - u, 1 / alpha)
}
```

### 3. 時系列の連続性

❌ 毎日完全ランダム
✅ 前日比 ±5% + 曜日変動 + 月次トレンド

```ts
function makeTimeSeries(start: Date, end: Date, base: number) {
  const days = dateRange(start, end)
  let current = base
  return days.map(d => {
    // 前日比 ±5%
    current *= 1 + (Math.random() - 0.5) * 0.1
    // 土日 -20% (BtoB の場合)
    const dayOfWeek = d.getDay()
    const weekdayFactor = dayOfWeek === 0 || dayOfWeek === 6 ? 0.8 : 1
    // 月末ピーク (BtoB 受発注)
    const dayOfMonth = d.getDate()
    const monthEndFactor = dayOfMonth >= 25 ? 1.2 : 1
    return {
      date: d.toISOString().split('T')[0],
      value: Math.round(current * weekdayFactor * monthEndFactor),
    }
  })
}
```

### 4. 名寄せの一貫性

ID は接頭辞付きで業務的に意味のあるものに:

| エンティティ | 接頭辞 | 例 |
| --- | --- | --- |
| 顧客 | `cus_` | `cus_8a3b9c2d1e` |
| 注文 | `ord_` | `ord_5f7e1a4b8c` |
| 商品 | `prd_` | `prd_2d4f8b3e6a` |
| 店舗 | `str_` | `str_9c1e3a7d5b` |
| 契約 | `ctr_` | `ctr_4b8d2f6e1a` |

`@faker-js/faker` の `string.alphanumeric` で 10 文字英数小文字を組み合わせる。

## エラーハンドリング

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| 同じデータが何度も出る | シード固定なのは正常 | 別シードに変える (`faker.seed(2027)` 等) |
| 県名が西洋圏 | `faker` を `locale/ja` から import 忘れ | `from '@faker-js/faker/locale/ja'` |
| メールに実在ドメイン | デフォルトの `faker.internet.email()` | `.replace(/@.+$/, '@example.jp')` を必ず付ける |
| 電話番号が国際フォーマット | 同上 | `faker.phone.number('0##-####-####')` のような JP フォーマット指定 |
| 数値が極端な値ばかり | 分布パラメータ過大 | `mu` / `sigma` を調整、対数正規なら `mu: 10, sigma: 0.5` 程度から |

## アウトプット報告

完了後、必ず以下をユーザーに報告:

1. 生成したファイル一覧 (`lib/mock/customers.ts`, `public/mock/customers.json` 等)
2. レコード件数とサンプル 3〜5 件 (見た目チェック用)
3. 使用したシード値 (再現性のため)
4. 使った分布 (対数正規 mu/sigma / Pareto alpha / weights)
5. ID 名寄せの構造図 (テーブル間の関係)
6. 次のステップ提案:
   - 別業界 / 別データ型も生成するか
   - JSON ファイルとして固定保存するか
   - 画面で使う前提なら `mockdata-ja` で関連エンティティ (取引明細など) も追加するか

## 個人情報・商標の注意

- 実在ドメイン (`@gmail.com`, `@docomo.ne.jp` 等) は絶対に使わない → `@example.jp` 固定
- 実在企業名・商品名は仮名で代替 (`patterns/<industry>.md` の命名規則参照)
- 電話番号は `090-0000-0000` のような明らかにダミーと分かる形式推奨
- 住所は都道府県 + 市区町村レベルまで、丁番地は無作為
