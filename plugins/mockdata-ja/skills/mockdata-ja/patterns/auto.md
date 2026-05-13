# 自動車 パターン

Toyota / Honda / Nissan / Mazda / Lexus 文脈で頻出するモックデータの設計指針。

## セグメント別分類

| セグメント | 価格帯 | 顧客年代中心 |
| --- | --- | --- |
| 軽自動車 | 100〜180 万円 | 全年代 (女性比率高) |
| コンパクト | 180〜260 万円 | 20〜40 代 |
| セダン | 250〜400 万円 | 40〜60 代男性 |
| ミニバン | 280〜450 万円 | 30〜50 代ファミリー |
| SUV (小型) | 250〜400 万円 | 30〜50 代 |
| SUV (中大型) | 400〜650 万円 | 40〜60 代 |
| EV | 350〜800 万円 | 30〜50 代アーリーアダプタ |
| 高級 / Lexus | 600〜1500 万円 | 50〜70 代 |
| スーパーカー | 1500 万円〜 | 富裕層 |

## モデル名の命名規則 (仮名)

実在モデル回避。業界感を出す造語パターン:

### コンパクト
- 「Aqua○○」「Note○○」「○○ Yaris」 のような単語感
- 例: `Cyan` / `Lume` / `Arc Mini` / `Verbena`

### セダン
- 「○○ STAR」「○○ STERLING」「○○ Avante」
- 例: `Crown Stellar` / `Lineage` / `Avante GT`

### ミニバン
- 「○○ Wagon」「○○ Family」「○○ Plus」
- 例: `Vellfire Family` / `Stepwagon Plus`

### SUV
- 「○○ Cross」「○○ Trek」「○○ Adventurer」
- 例: `RAV Cross` / `Forester Trek` / `Outback Adventurer`

### EV
- 「e-○○」「○○ Volt」「Lightning ○○」
- 例: `e-Cyan` / `Volt Crossover` / `Lightning EV`

### Lexus 系
- アルファベット 2〜3 文字 + 数値
- 例: `LX 550` / `RZ 450` / `IS 350`

## 顧客プロファイル

### 年代別購買モデル
| 年代 | 主な志向 | 平均購入価格 |
| --- | --- | --- |
| 20 代 | 軽 / コンパクト、中古重視 | 180 万円 |
| 30 代 | コンパクト〜ミニバン、家族用 | 280 万円 |
| 40 代 | ミニバン / SUV、機能重視 | 350 万円 |
| 50 代 | SUV / セダン、品質重視 | 450 万円 |
| 60 代 | セダン / 軽、安全重視 | 320 万円 |
| 70 代+ | 軽 / コンパクト、降りやすさ | 200 万円 |

### 購入動機分布
| 動機 | 比率 |
| --- | --- |
| 既存車の買い替え | 58% |
| 新規購入 (初めて) | 18% |
| 家族車を追加 | 12% |
| ライフステージ変化 (結婚 / 子) | 8% |
| 法人車 | 4% |

### 利用シーン
- 通勤・通学: 60%
- 買い物・近距離: 75%
- 週末レジャー: 45%
- 長距離旅行: 30%
- 仕事・営業: 15%

## ディーラーの規模感

| 区分 | 月間販売台数 | スタッフ数 |
| --- | --- | --- |
| 都市部大型店 | 80〜150 | 60〜120 |
| 都市部中型店 | 30〜80 | 25〜50 |
| 郊外店 | 15〜40 | 10〜25 |
| 高級ブランド専売 (Lexus 等) | 8〜25 | 15〜30 |

## Toyota Lexus 文脈

- 顧客はリピート率高 (70% 以上)
- LTV: 平均 1500〜3000 万円 (生涯 3〜5 台買い替え)
- メンテナンスパック加入率: 85%+
- 試乗 → 購入転換率: 25〜35%

## Honda 文脈

- N シリーズの軽自動車ユーザー比率が高い
- バイク事業との顧客重複 (10〜15%)
- N-BOX / N-WGN ユーザーは女性比率 50% 超

## サンプル TypeScript 型

```ts
export type CarModelId = `mdl_${string}`
export type CustomerId = `cus_${string}`
export type DealerId = `dlr_${string}`
export type OrderId = `ord_${string}`

export type CarModel = {
  id: CarModelId
  name: string
  segment: 'kei' | 'compact' | 'sedan' | 'minivan' | 'suv-small' | 'suv-large' | 'ev' | 'luxury' | 'sports'
  brand: 'toyota' | 'honda' | 'nissan' | 'mazda' | 'lexus' | 'subaru' | 'suzuki' | 'daihatsu'
  basePriceYen: number
  powertrains: ('gasoline' | 'hybrid' | 'phev' | 'ev' | 'diesel')[]
  releasedAt: string
}

export type AutoCustomer = {
  id: CustomerId
  name: string
  ageGroup: '20s' | '30s' | '40s' | '50s' | '60s' | '70s+'
  prefecture: string
  household: 'single' | 'couple' | 'couple-children' | 'three-gen' | 'single-parent'
  occupation: string
  annualIncomeYen: number
  ownedCarModelIds: CarModelId[]
}

export type AutoOrder = {
  id: OrderId
  customerId: CustomerId
  dealerId: DealerId
  modelId: CarModelId
  trim: string
  optionsYen: number
  totalPriceYen: number
  paymentMethod: 'cash' | 'loan' | 'lease' | 'subscription'
  status: 'inquiry' | 'test-drive' | 'estimate' | 'contracted' | 'delivered' | 'cancelled'
  createdAt: string
}
```

## 実データ例 (3 件)

```ts
const models: CarModel[] = [
  {
    id: 'mdl_8a3b9c2d1e',
    name: 'Lume Cross',
    segment: 'suv-small',
    brand: 'toyota',
    basePriceYen: 2_980_000,
    powertrains: ['gasoline', 'hybrid'],
    releasedAt: '2024-09-01',
  },
  {
    id: 'mdl_5f7e1a4b8c',
    name: 'e-Cyan',
    segment: 'ev',
    brand: 'honda',
    basePriceYen: 4_580_000,
    powertrains: ['ev'],
    releasedAt: '2025-04-20',
  },
  {
    id: 'mdl_2d4f8b3e6a',
    name: 'LX 550',
    segment: 'luxury',
    brand: 'lexus',
    basePriceYen: 12_400_000,
    powertrains: ['gasoline', 'hybrid'],
    releasedAt: '2023-11-15',
  },
]
```

## 受注パイプライン (時系列)

```ts
// 1 ディーラーあたりの月間受注ファネル
const monthlyFunnel = {
  inquiry: 320,        // 問い合わせ
  testDrive: 180,      // 試乗
  estimate: 95,        // 見積もり
  contracted: 38,      // 成約
  delivered: 34,       // 納車 (キャンセル含むため成約 < 納車)
  cancelled: 4,
}
```
