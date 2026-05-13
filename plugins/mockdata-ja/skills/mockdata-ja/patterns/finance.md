# 金融・保険・ノンバンク パターン

SMBC / Aflac / AEON Financial Service 文脈で頻出するモックデータの設計指針。

## 業態別分類

| 業態 | 想定案件 | 数値感 |
| --- | --- | --- |
| メガバンク | SMBC / MUFG / みずほ | 残高: 数十万 〜 数千万円 |
| 保険 | Aflac / 日本生命 / 第一生命 | 年間保険料: 数万〜数百万円 |
| ノンバンク (流通系) | AEON FS / セブン銀行 / 楽天カード | カード利用: 月数千〜数万円 |
| 証券 | 野村證券 / SBI | 預かり資産: 数百万〜数億円 |

## ID 体系

| エンティティ | フォーマット | 例 |
| --- | --- | --- |
| 口座番号 | `acc_` + 10 桁英数 | `acc_8a3b9c2d1e` |
| カード番号 (マスク) | `4xxx-xxxx-xxxx-1234` 形式 | 末尾 4 桁のみ可視 |
| 契約番号 (保険) | `ctr_` + 10 桁英数 | `ctr_5f7e1a4b8c` |
| 顧客 ID | `cus_` + 10 桁英数 | `cus_2d4f8b3e6a` |
| 取引 ID | `txn_` + 10 桁英数 | `txn_9c1e3a7d5b` |

実カード番号のフォーマット (16 桁) は使わない。マスク表記 `**** **** **** 1234` 推奨。

## 個人の金額分布

### 預金残高 (普通預金)
- 対数正規分布: `mu = 12.5, sigma = 1.4`
- 中央値: 約 27 万円、上位 5% で 500 万円超

### 年間保険料 (生命保険)
- 対数正規: `mu = 11.5, sigma = 0.7`
- 中央値: 約 10 万円、上位 10% で 30 万円超

### 月間カード利用額
- 対数正規: `mu = 10.2, sigma = 0.9`
- 中央値: 約 2.7 万円、上位 5% で 20 万円超

## 法人の金額分布 (中小〜大企業)

### 法人口座残高
- 対数正規: `mu = 16, sigma = 2.0`
- 中央値: 約 900 万円、上位 5% で数十億円

### 月間取引高
- Pareto: alpha = 1.5, xm = 100 万円

## 与信ステータス分布

| ステータス | 個人 | 法人 |
| --- | --- | --- |
| 正常 | 88% | 92% |
| 延滞 1 回 | 7% | 5% |
| 延滞 3 回以上 | 3% | 2% |
| 債務整理中 | 1.5% | 0.8% |
| 焦付き | 0.5% | 0.2% |

## KYC ステータス分布

| ステータス | 比率 |
| --- | --- |
| 完了 (本人確認済) | 82% |
| 申請中 | 8% |
| 追加書類待ち | 6% |
| 不備リジェクト | 3% |
| 未着手 | 1% |

## 顧客プロファイル

### 年代構成
| 年代 | 比率 |
| --- | --- |
| 20 代 | 12% |
| 30 代 | 22% |
| 40 代 | 24% |
| 50 代 | 20% |
| 60 代 | 14% |
| 70 代以上 | 8% |

### 職業構成 (個人)
| 職業 | 比率 |
| --- | --- |
| 会社員 | 52% |
| 公務員 | 6% |
| 自営業 | 9% |
| パート・アルバイト | 14% |
| 学生 | 4% |
| 専業主婦・主夫 | 8% |
| 無職 (リタイア含む) | 7% |

### 世帯構成
| 構成 | 比率 |
| --- | --- |
| 単身 | 32% |
| 夫婦のみ | 22% |
| 夫婦 + 子 | 30% |
| 三世代同居 | 6% |
| ひとり親 + 子 | 5% |
| その他 | 5% |

## AEON FS 文脈の特殊データ

### Family Compass (家族の家計管理)
- 子の年齢分布: 0〜18 歳 (中央値 8 歳)
- 月間家計支出: 対数正規 `mu = 13.0, sigma = 0.5` (中央値約 44 万円)
- 教育費比率: 12〜25%

### Open Money for Kids (子供向け金融教育)
- 利用者年齢: 6〜15 歳
- お小遣い月額: 対数正規 `mu = 7.5, sigma = 0.6` (中央値約 1800 円)
- 貯金率: 30〜70%

### たいけんモール (体験型 EC)
- 体験カテゴリ: スポーツ / 自然 / クラフト / 食 / 学び
- 平均単価: 5000〜30000 円
- 同伴人数: 1〜4 名 (中央値 2)

## 個人情報の注意事項

- 実在ドメイン (`@gmail.com`, `@docomo.ne.jp`) は使わない → `@example.jp`
- 実在電話番号: `090-0000-0000` のような明らかなダミー
- 住所: 都道府県 + 市区町村のみ、丁番地は無作為
- マイナンバー: 絶対に生成しない (12 桁数字を出さない)
- クレジットカード番号: 末尾 4 桁のみ、それ以外は `****` でマスク

## サンプル TypeScript 型

```ts
export type CustomerId = `cus_${string}`
export type ContractId = `ctr_${string}`

export type FinanceCustomer = {
  id: CustomerId
  name: string
  ageBracket: '20s' | '30s' | '40s' | '50s' | '60s' | '70s+'
  occupation: 'employee' | 'civil-servant' | 'self-employed' | 'part-time' | 'student' | 'homemaker' | 'retired'
  household: 'single' | 'couple' | 'couple-children' | 'three-gen' | 'single-parent' | 'other'
  prefecture: string
  kycStatus: 'completed' | 'in-review' | 'pending-docs' | 'rejected' | 'not-started'
  creditStatus: 'normal' | 'delinquent-1' | 'delinquent-3plus' | 'restructuring' | 'default'
  savingsYen: number
  monthlyCardSpendYen: number
}

export type InsuranceContract = {
  id: ContractId
  customerId: CustomerId
  productName: string
  productCategory: 'life' | 'medical' | 'cancer' | 'income-protection' | 'pension'
  monthlyPremiumYen: number
  startedAt: string
  status: 'active' | 'lapsed' | 'matured' | 'cancelled'
}
```

## 実データ例 (3 件)

```ts
const customers: FinanceCustomer[] = [
  {
    id: 'cus_8a3b9c2d1e',
    name: '山田 太郎',
    ageBracket: '40s',
    occupation: 'employee',
    household: 'couple-children',
    prefecture: '東京都',
    kycStatus: 'completed',
    creditStatus: 'normal',
    savingsYen: 4_280_000,
    monthlyCardSpendYen: 87_300,
  },
  {
    id: 'cus_5f7e1a4b8c',
    name: '佐藤 花子',
    ageBracket: '30s',
    occupation: 'part-time',
    household: 'single-parent',
    prefecture: '神奈川県',
    kycStatus: 'completed',
    creditStatus: 'delinquent-1',
    savingsYen: 320_000,
    monthlyCardSpendYen: 41_500,
  },
  {
    id: 'cus_2d4f8b3e6a',
    name: '鈴木 健一',
    ageBracket: '60s',
    occupation: 'retired',
    household: 'couple',
    prefecture: '兵庫県',
    kycStatus: 'completed',
    creditStatus: 'normal',
    savingsYen: 12_400_000,
    monthlyCardSpendYen: 58_200,
  },
]
```
