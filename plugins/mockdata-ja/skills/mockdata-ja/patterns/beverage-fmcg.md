# 飲料・FMCG パターン

Suntory / McDonald's / Coca-Cola / Kirin / Asahi 文脈で頻出するモックデータの設計指針。

## カテゴリ分類

| 大カテゴリ | サブカテゴリ | 想定シェア |
| --- | --- | --- |
| ビール | レギュラー / プレミアム / クラフト / ノンアルビールテイスト | 35% |
| 発泡酒・新ジャンル | 第三のビール / 機能性表示 | 20% |
| RTD・チューハイ | 高アルコール / レモンサワー / ハイボール / 果汁系 | 18% |
| 焼酎・日本酒 | 本格焼酎 / 純米酒 / スパークリング日本酒 | 8% |
| ノンアル | ノンアルビール / ノンアルチューハイ / 機能性ドリンク | 6% |
| ソフトドリンク | 炭酸 / コーヒー / 茶 / 水 / スポーツ | 13% |

## 商品名の命名規則 (仮名)

実在ブランド回避。業界感を出す造語パターン:

### ビール / 発泡酒
- 「○○一番搾り」「ザ・○○プレミアム」「○○エール」「○○麦」
- 例: `北海一番搾り` / `ザ・蔵プレミアム` / `本麦極み` / `富士山麦酒`

### RTD・チューハイ
- 「○○サワー」「氷彩○○」「果実の○○」「Bar○○」
- 例: `檸檬サワー氷彩` / `果実のシャインマスカット` / `Bar富士山ハイボール`

### ノンアル
- 「オールフリー○○」「ゼロ○○」「○○ZERO」
- 例: `オールフリーレモン` / `ゼロ麦極み` / `ハイボールZERO`

### ソフトドリンク
- 茶系: 「○○の茶」「玉露○○」「お○○」
- コーヒー: 「BLACK○○」「Cafe○○」「○○ラテ」
- 水: 「南○○の水」「ピュア○○」

## 都道府県別販売指数

東京を 100 とした相対指数。沖縄は通年で高め、北海道は夏季のみ高い。

| 都道府県 | 通年指数 | 備考 |
| --- | --- | --- |
| 沖縄県 | 105〜115 | 通年高、Orion 風地ビール文化 |
| 東京都 | 100〜110 | ベースライン |
| 大阪府 | 95〜105 | お好み焼き / 串カツ屋多 |
| 北海道 | 90〜100 (夏季 +20%) | 夏のジンギスカン需要 |
| 福岡県 | 95〜105 | 屋台文化 |
| 京都府 | 80〜90 | 日本酒比率高 |
| 愛知県 | 90〜100 | 通常分布 |
| 神奈川県 | 95〜105 | 東京の延長 |
| 兵庫県 | 90〜100 | 神戸ワイン文化 |
| 鳥取県・島根県 | 70〜80 | 過疎エリア |

## 流通チャネル比率

| チャネル | 比率 | 価格帯特徴 |
| --- | --- | --- |
| コンビニ | 25% | 単価高 (350ml × 1 本売り) |
| スーパー | 35% | 6 缶パック / 24 缶ケース |
| ドラッグストア | 15% | スーパーより安価 |
| 業務用 (居酒屋 / 飲食店) | 15% | 大瓶 / 樽生 |
| EC | 7% | ケース買い、定期便 |
| 自販機 | 3% | ソフトドリンク中心 |

## 季節性

```ts
// 月別需要係数 (年平均 = 1.0)
const seasonalFactor = {
  beer:    [0.85, 0.80, 0.90, 1.00, 1.15, 1.25, 1.40, 1.45, 1.20, 1.00, 0.95, 1.05], // ビール: 夏季ピーク、年末上昇
  rtd:     [0.90, 0.85, 0.95, 1.05, 1.15, 1.20, 1.30, 1.30, 1.10, 1.00, 0.95, 1.25], // チューハイ: 同様
  hotTea:  [1.30, 1.30, 1.10, 0.85, 0.70, 0.60, 0.55, 0.55, 0.70, 0.95, 1.20, 1.40], // 温茶: 冬季ピーク
  coldTea: [0.55, 0.55, 0.70, 0.95, 1.20, 1.40, 1.55, 1.50, 1.20, 0.95, 0.75, 0.65], // 冷茶: 夏季ピーク
  water:   [0.80, 0.80, 0.90, 1.00, 1.15, 1.25, 1.40, 1.40, 1.15, 1.00, 0.90, 0.85],
}
```

## 曜日変動

| 曜日 | 係数 | コメント |
| --- | --- | --- |
| 月 | 0.85 | 週末あけ低い |
| 火 | 0.90 | |
| 水 | 0.95 | |
| 木 | 1.05 | プレ金前 |
| 金 | 1.30 | 飲み会需要ピーク |
| 土 | 1.15 | |
| 日 | 0.95 | 家飲み |

## サンプル TypeScript 型

```ts
export type ProductId = `prd_${string}`

export type BeverageProduct = {
  id: ProductId
  name: string
  category: 'beer' | 'happoshu' | 'rtd' | 'shochu' | 'non-alcoholic' | 'soft-drink'
  subcategory: string
  abv: number  // アルコール度数 (%、ノンアルは 0)
  volumeMl: number
  retailPriceYen: number
  launchedAt: string  // YYYY-MM-DD
  isLimitedEdition: boolean
}

export type DailySales = {
  date: string  // YYYY-MM-DD
  productId: ProductId
  prefecture: string
  channel: 'cvs' | 'supermarket' | 'drugstore' | 'foodservice' | 'ec' | 'vending'
  units: number
  revenueYen: number
}
```

## 実データ例 (5 件)

```ts
const products: BeverageProduct[] = [
  {
    id: 'prd_8a3b9c2d1e',
    name: '北海一番搾り',
    category: 'beer',
    subcategory: 'レギュラー',
    abv: 5.0,
    volumeMl: 350,
    retailPriceYen: 230,
    launchedAt: '2018-04-01',
    isLimitedEdition: false,
  },
  {
    id: 'prd_5f7e1a4b8c',
    name: '檸檬サワー氷彩',
    category: 'rtd',
    subcategory: 'レモンサワー',
    abv: 7.0,
    volumeMl: 350,
    retailPriceYen: 170,
    launchedAt: '2022-06-15',
    isLimitedEdition: false,
  },
  {
    id: 'prd_2d4f8b3e6a',
    name: 'ザ・蔵プレミアム',
    category: 'beer',
    subcategory: 'プレミアム',
    abv: 5.5,
    volumeMl: 350,
    retailPriceYen: 280,
    launchedAt: '2015-03-01',
    isLimitedEdition: false,
  },
  {
    id: 'prd_9c1e3a7d5b',
    name: 'オールフリーレモン',
    category: 'non-alcoholic',
    subcategory: 'ノンアルビールテイスト',
    abv: 0,
    volumeMl: 350,
    retailPriceYen: 150,
    launchedAt: '2024-04-01',
    isLimitedEdition: false,
  },
  {
    id: 'prd_4b8d2f6e1a',
    name: '夏限定 ハイボール富士山',
    category: 'rtd',
    subcategory: 'ハイボール',
    abv: 9.0,
    volumeMl: 500,
    retailPriceYen: 280,
    launchedAt: '2026-05-01',
    isLimitedEdition: true,
  },
]
```

## ファクトリ関数例

```ts
import { faker } from '@faker-js/faker/locale/ja'
import { pickWeighted, lognormal } from '@/lib/mock'

const productNames = {
  beer: ['北海一番搾り', 'ザ・蔵プレミアム', '本麦極み', '富士山麦酒', '黒帯麦', '銀嶺ラガー'],
  rtd: ['檸檬サワー氷彩', '果実のシャインマスカット', 'Bar富士山ハイボール', '青桃チューハイ'],
  shochu: ['薩摩の極み', '蔵元一徹', '芋焼酎 黒帯'],
  'non-alcoholic': ['オールフリーレモン', 'ゼロ麦極み', 'ハイボールZERO'],
  'soft-drink': ['玉露の茶', 'BLACK珈琲 無糖', 'ピュア南阿蘇の水'],
  happoshu: ['第三の麦', '金麦倶楽部', '極コクLABO'],
}

export function makeBeverageProduct(): BeverageProduct {
  const category = pickWeighted([
    ['beer', 35],
    ['happoshu', 20],
    ['rtd', 18],
    ['shochu', 8],
    ['non-alcoholic', 6],
    ['soft-drink', 13],
  ]) as BeverageProduct['category']
  const name = faker.helpers.arrayElement(productNames[category])
  return {
    id: `prd_${faker.string.alphanumeric({ length: 10, casing: 'lower' })}`,
    name,
    category,
    subcategory: subcategories[category],
    abv: category === 'non-alcoholic' || category === 'soft-drink'
      ? 0
      : faker.number.float({ min: 3, max: 9, fractionDigits: 1 }),
    volumeMl: faker.helpers.arrayElement([250, 350, 500, 1000]),
    retailPriceYen: Math.round(lognormal({ mu: 5.2, sigma: 0.3 })),
    launchedAt: faker.date.between({ from: '2015-01-01', to: '2026-04-30' }).toISOString().split('T')[0],
    isLimitedEdition: faker.datatype.boolean({ probability: 0.15 }),
  }
}
```
