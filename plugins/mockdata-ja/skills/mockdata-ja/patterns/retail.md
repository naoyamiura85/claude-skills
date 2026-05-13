# 小売 パターン

Seven-Eleven / AEON / JINS / ユニクロ 文脈で頻出するモックデータの設計指針。

## 業態別分類

| 業態 | 平均客単価 | 来店頻度 (月) |
| --- | --- | --- |
| CVS (コンビニ) | 600〜800 円 | 12〜25 回 |
| SM (スーパー) | 1,800〜3,500 円 | 6〜12 回 |
| GMS (総合スーパー) | 3,000〜6,000 円 | 3〜6 回 |
| ドラッグストア | 1,500〜3,000 円 | 4〜10 回 |
| アパレル専門店 | 5,000〜15,000 円 | 1〜3 回 |
| EC | 3,500〜8,000 円 | 2〜6 回 |

## 商品マスタの規模感

| 業態 | SKU 数 |
| --- | --- |
| CVS 1 店舗 | 2,500〜3,500 |
| SM 1 店舗 | 12,000〜18,000 |
| GMS 1 店舗 | 50,000〜80,000 |
| ドラッグストア 1 店舗 | 15,000〜25,000 |
| EC (大手) | 数百万〜数千万 |

## カテゴリ構成 (CVS の例)

| 大カテゴリ | 売上構成 |
| --- | --- |
| 飲料 | 22% |
| 弁当・惣菜 | 18% |
| お酒 | 12% |
| 加工食品 | 10% |
| デザート・冷凍 | 8% |
| カウンター (おでん / フライ等) | 7% |
| 雑誌・書籍 | 5% |
| 日用品 | 5% |
| たばこ | 4% |
| その他 | 9% |

## 来店パターン

### 時間帯別構成 (CVS)
| 時間帯 | 構成比 | 主な客層 |
| --- | --- | --- |
| 6:00 〜 9:00 | 18% | 通勤・出勤 |
| 9:00 〜 12:00 | 10% | シニア・主婦 |
| 12:00 〜 14:00 | 22% | ランチ |
| 14:00 〜 17:00 | 12% | 学生・主婦 |
| 17:00 〜 20:00 | 20% | 帰宅・夕食前 |
| 20:00 〜 24:00 | 13% | 帰宅後・晩酌 |
| 24:00 〜 6:00 | 5% | 深夜・早朝勤務 |

### 曜日変動
- 月〜金: 1.00
- 土: 0.85
- 日: 0.78
- 給料日付近 (毎月 25 日前後): +15〜25%

### 季節性
| 月 | 係数 | コメント |
| --- | --- | --- |
| 1 | 1.05 | 正月需要 |
| 2 | 0.92 | 売上最低月 |
| 3 | 1.00 | 期末 |
| 4-5 | 1.05 | GW・新生活 |
| 6 | 0.95 | 梅雨 |
| 7-8 | 1.20 | 夏休み・盆 |
| 9 | 1.00 | |
| 10-11 | 1.05 | |
| 12 | 1.25 | 年末ピーク |

## 購買バスケット

### 平均購入点数
- CVS: 2.5〜3.5 点
- SM: 8〜15 点
- GMS: 15〜30 点
- ドラッグストア: 4〜8 点

### 同時購買 (バスケット連関)
- おにぎり → 飲料 (連関度 0.75)
- 弁当 → 飲料 + デザート (連関度 0.55)
- パン → コーヒー (連関度 0.45)
- 雑誌 → ガム / ミント (連関度 0.30)

## Seven-Eleven 文脈

- 商品コード: 13 桁 JAN コード形式 (`490****` で始まる日本企業コード風)
- カテゴリコード: 内部分類 5 桁
- 店舗コード: 6 桁 (例: `123456`)
- 加盟店オーナー名: 個人名 (faker `ja` locale)

## AEON 文脈

- WAON POS 連動: ポイント還元率 0.5〜1.0%
- カスタマー ID と WAON ID の名寄せ
- 専門店 (イオンスタイル / マックスバリュ / ミニストップ) の業態分け
- AEON FS (クレジット / マネー) との連携: 利用額の 30〜50% が AEON Card 決済

## サンプル TypeScript 型

```ts
export type StoreId = `str_${string}`
export type ProductId = `prd_${string}`
export type TransactionId = `txn_${string}`
export type CustomerId = `cus_${string}`

export type RetailStore = {
  id: StoreId
  name: string  // 例: "ローソン東京駅前店" の仮名
  format: 'cvs' | 'supermarket' | 'gms' | 'drugstore' | 'apparel'
  prefecture: string
  city: string
  openedAt: string
  monthlyRevenueYen: number
  staffCount: number
}

export type RetailProduct = {
  id: ProductId
  jan: string  // 13 桁 (490 で始まる)
  name: string
  category: string
  subcategory: string
  priceYen: number
  costYen: number
  supplier: string
}

export type Transaction = {
  id: TransactionId
  storeId: StoreId
  customerId?: CustomerId  // 会員のみ
  occurredAt: string  // ISO
  itemCount: number
  totalYen: number
  paymentMethod: 'cash' | 'credit' | 'qr' | 'electronic-money' | 'point'
  items: { productId: ProductId; quantity: number; subtotalYen: number }[]
}
```

## 実データ例 (3 件)

```ts
const stores: RetailStore[] = [
  {
    id: 'str_8a3b9c2d1e',
    name: 'ナナマートTokyo駅前店',
    format: 'cvs',
    prefecture: '東京都',
    city: '千代田区',
    openedAt: '2018-04-10',
    monthlyRevenueYen: 38_500_000,
    staffCount: 12,
  },
  {
    id: 'str_5f7e1a4b8c',
    name: 'グリーンアイ吹田店',
    format: 'gms',
    prefecture: '大阪府',
    city: '吹田市',
    openedAt: '2015-09-22',
    monthlyRevenueYen: 280_000_000,
    staffCount: 145,
  },
  {
    id: 'str_2d4f8b3e6a',
    name: 'シティドラッグ天神店',
    format: 'drugstore',
    prefecture: '福岡県',
    city: '福岡市中央区',
    openedAt: '2020-11-15',
    monthlyRevenueYen: 62_000_000,
    staffCount: 28,
  },
]
```

## ファクトリ実装例 (時系列売上)

```ts
import { faker } from '@faker-js/faker/locale/ja'
import { dateRange } from '@/lib/mock'

export function makeDailySales(storeId: StoreId, from: Date, to: Date) {
  const days = dateRange(from, to)
  const baseDaily = 1_200_000  // 1 日 120 万円基準 (CVS)
  return days.map(d => {
    const dayOfWeek = d.getDay()
    const weekdayFactor = [0.78, 1.00, 1.00, 1.00, 1.00, 1.00, 0.85][dayOfWeek]
    const month = d.getMonth()
    const monthFactors = [1.05, 0.92, 1.00, 1.05, 1.05, 0.95, 1.20, 1.20, 1.00, 1.05, 1.05, 1.25]
    const monthFactor = monthFactors[month]
    const randomNoise = 1 + (Math.random() - 0.5) * 0.1
    return {
      storeId,
      date: d.toISOString().split('T')[0],
      revenueYen: Math.round(baseDaily * weekdayFactor * monthFactor * randomNoise),
      transactionCount: Math.round(baseDaily * weekdayFactor * monthFactor * randomNoise / 700),
    }
  })
}
```
