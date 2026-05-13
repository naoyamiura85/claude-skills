# 医療・ヘルスケア パターン

製薬 / 医療機器 / 医療機関 / 健康保険 文脈で頻出するモックデータの設計指針。

## 疾病分類

| 大分類 | サブ分類例 | 罹患率傾向 |
| --- | --- | --- |
| 循環器疾患 | 高血圧 / 心不全 / 虚血性心疾患 / 脳卒中 | 加齢で増加 |
| 代謝・内分泌 | 糖尿病 / 脂質異常症 / 肥満症 / 甲状腺 | 40 代以降増 |
| 呼吸器疾患 | COPD / 喘息 / 肺炎 / 睡眠時無呼吸 | 喫煙者で増 |
| がん | 肺 / 胃 / 大腸 / 乳 / 前立腺 | 加齢で増 |
| 精神・神経 | うつ / 不安 / 統合失調症 / 認知症 | 多様 |
| 整形外科 | 骨粗鬆症 / 関節症 / 腰痛 | 加齢・運動不足 |
| 消化器疾患 | 逆流性 / 機能性ディスペプシア / 過敏性腸 | 全年代 |
| 眼科 | 緑内障 / 白内障 / 加齢黄斑変性 | 加齢で増 |
| 皮膚科 | アトピー / 乾癬 / 蕁麻疹 | 全年代 |
| 産婦人科 | 不妊 / 更年期 / 月経関連 | 女性のみ |

## 診療科分類

| 診療科 | 平均待ち時間 | 平均診察時間 |
| --- | --- | --- |
| 内科 | 35 分 | 8 分 |
| 整形外科 | 50 分 | 6 分 |
| 小児科 | 40 分 | 10 分 |
| 皮膚科 | 60 分 | 5 分 |
| 眼科 | 45 分 | 7 分 |
| 耳鼻咽喉科 | 50 分 | 6 分 |
| 産婦人科 | 35 分 | 12 分 |
| 心療内科 / 精神科 | 25 分 | 25 分 |
| 歯科 | 15 分 (予約制) | 30 分 |

## 製薬・医療機器の商習慣

### 製薬企業
- MR (医薬情報担当者) が病院・診療所を訪問
- 1 MR の担当病院数: 80〜150 施設
- KOL (Key Opinion Leader) ネットワーク: 各疾病領域に 20〜50 名の中核医師
- 学会 / 講演会の参加が大きな比重

### 医療機器企業
- 営業の専門性が高い (整形外科手術機器 / 透析装置 / 画像診断装置など領域別)
- 病院購買部門との関係性
- 学会展示が新規開拓の主軸

## KOL ネットワークの構造

```
KOL (中核医師) → 連携医師 (5〜10 名) → 一般医師 (50〜100 名)
```

- KOL の学術論文 / 講演がエビデンスソース
- ガイドライン作成委員会のメンバー
- 治験プロトコル作成への参加

## サンプル TypeScript 型

```ts
export type PatientId = `pat_${string}`
export type DoctorId = `doc_${string}`
export type FacilityId = `fac_${string}`
export type DrugId = `drg_${string}`

export type Patient = {
  id: PatientId
  ageGroup: '0-9' | '10-19' | '20-29' | '30-39' | '40-49' | '50-59' | '60-69' | '70-79' | '80+'
  gender: 'f' | 'm' | 'other'
  prefecture: string
  primaryDiagnosis: string  // 主疾病
  comorbidities: string[]   // 併存疾患
  insuranceType: 'national' | 'employee' | 'late-elderly' | 'mutual-aid' | 'self-pay'
  registeredAt: string
}

export type Doctor = {
  id: DoctorId
  name: string
  specialty: string
  facilityId: FacilityId
  isKol: boolean
  yearsOfPractice: number
}

export type Facility = {
  id: FacilityId
  name: string  // "○○総合病院" の仮名
  type: 'university-hospital' | 'general-hospital' | 'clinic' | 'dental-clinic' | 'pharmacy'
  prefecture: string
  bedCount?: number
  doctorCount: number
}

export type Drug = {
  id: DrugId
  name: string  // 一般名 (仮名)
  brandName: string  // 商品名 (仮名)
  indications: string[]
  manufacturer: string
  unitPriceYen: number  // 薬価
  isGeneric: boolean
}
```

## 仮名命名規則

### 医療機関
- 「○○総合病院」「○○記念病院」「○○大学医学部附属病院」「○○クリニック」
- 例: `海風総合病院` / `桜橋記念クリニック` / `北極星大学医学部附属病院`

### 医薬品 (商品名)
- 製造方法・効能を示唆するカタカナ語
- 例: `アルトリンS` / `カルディフレックス` / `ネオパンチン` / `グルコブロック`

### 一般名 (国際一般名 INN 風)
- 「-mab」「-prazol」「-statin」「-tinib」などの語尾規則
- 例: `セルツマブ` / `エソメプラゾル` / `ロスバスタチン`

## 実データ例 (3 件)

```ts
const patients: Patient[] = [
  {
    id: 'pat_8a3b9c2d1e',
    ageGroup: '60-69',
    gender: 'm',
    prefecture: '東京都',
    primaryDiagnosis: '2型糖尿病',
    comorbidities: ['高血圧', '脂質異常症'],
    insuranceType: 'employee',
    registeredAt: '2019-04-12',
  },
  {
    id: 'pat_5f7e1a4b8c',
    ageGroup: '40-49',
    gender: 'f',
    prefecture: '神奈川県',
    primaryDiagnosis: '関節リウマチ',
    comorbidities: [],
    insuranceType: 'national',
    registeredAt: '2022-08-30',
  },
  {
    id: 'pat_2d4f8b3e6a',
    ageGroup: '80+',
    gender: 'f',
    prefecture: '兵庫県',
    primaryDiagnosis: '心不全',
    comorbidities: ['慢性腎臓病', '骨粗鬆症', '認知症'],
    insuranceType: 'late-elderly',
    registeredAt: '2015-11-05',
  },
]
```

## 個人情報・規制の重要注意

医療領域は規制が厳しい。モックデータでも以下を厳守:

- **マイナンバー / 被保険者番号は絶対に生成しない** (12 桁数字や保険番号フォーマットを避ける)
- 実在医薬品名 (アムロジピン、メトホルミン等) は使わず、必ず仮名
- 実在医療機関名は使わず、必ず仮名
- 実在医師名 (公開されている KOL 含む) は使わない
- ICD-10 コードは正しく使ってよいが、それと結びつく症例は架空
- 治験データ風の生成は避ける (規制違反のリスク)
- HIV / 精神疾患などセンシティブな疾病でモックを作る場合は、その目的をユーザーに確認
