---
name: mockdata-ja
description: 日本のビジネス文脈に沿った業界別のリアリティのあるモックデータを生成するスキル。消費財・金融・放送/メディア・自動車・通信・小売・製造・医薬・サービス・テックの10業種別に、典型的な数値分布(対数正規/Pareto/正規)、日本の姓名・地名・企業名・商品名パターン、時系列の連続性(前日比±5%・週次季節性・トレンド)を組み込んだ TypeScript / JSON / CSV / SQL seed を生成する。設計思想 III.3「リアリティが説得力を生む」の実装。サンプル太郎・テスト株式会社・Lorem ipsum を絶滅させる。「モックデータ作って」「ダミーデータ」「サンプルデータ」「リアルなデータ」「業界別データ」「カフェチェーンのデータ」「自動車業界のデータ」「ECサイトのダミーデータ」「fixture」「seed data」「seed.ts」「テストデータ」「プロトデータ」「lib/data 生成」のキーワードで起動する。
---

# mockdata-ja — リアリティ駆動の日本向けモックデータ生成

設計思想 **III.3「リアリティが説得力を生む」** の実装スキル。

プロトの説得力は、データのリアリティに比例する。`サンプル太郎` `テスト株式会社` `売上が完全に均等な棒グラフ` `Lorem ipsum` — これらは「これは仮の話です」というシグナルを発し、クライアントの想像力を削ぐ。このスキルはそれを徹底的に排除する。

## When to use

- 新規プロジェクトのモックデータを生成するとき
- 既存プロジェクトの「ダミー感のあるデータ」を本格データに置き換えるとき
- プロト・ピッチ・デモ用にリアリティのあるデータが必要なとき
- `lib/data/<feature>.ts` の fixture を作るとき
- DB seed (`prisma/seed.ts`, Drizzle seed) を書くとき

## When NOT to use

- 本番の実データを扱う場合（モックではなく実データ取り込み問題なのでスキル違い）
- 単純な単体テストの fixture（vitest/jest の `mock()` で十分なケース）

## Inputs to clarify (1〜2問だけ)

1. **業界**: 消費財 / 金融 / 放送・メディア / 自動車 / 通信 / 小売 / 製造 / 医薬 / サービス / テック のどれか
2. **規模感**: 何件 / 何ヶ月分 / 何店舗 など、データ量の目安
3. **出力形式**: 暗黙のデフォルトは `lib/data/<feature>.ts` の TypeScript ファイル。SQL seed / JSON / CSV が必要なら明示

業界が会話文脈から自明なら 1 は省く。規模感が指示にあれば 2 も省く。

---

## ❌ 絶対 NG リスト

以下を出力に含めたら**即座にやり直し**：

| NG例 | 理由 |
|---|---|
| `サンプル太郎` `テスト 一郎` `山田太郎` | 教科書的な名前。仮データのシグナル |
| `テスト株式会社` `ABC商事` `株式会社サンプル` | 仮想感が強すぎる企業名 |
| `Lorem ipsum dolor sit amet` | 日本語コンテキストで論外 |
| `test@test.com` `example@example.com` | 機械的すぎる |
| 売上が完全に均等な棒グラフ (1000, 1000, 1000...) | 現実のデータは絶対に揃わない |
| ユーザー1, ユーザー2, ユーザー3... の連番 | データではなくループの出力 |
| 桁感が業界実情から逸脱 | B2B SaaS で月収100万円のユーザー等 |
| 完全に新しい日付ばかり (全部今日) | 時系列の連続性が無い |
| 完璧に整数の数値ばかり | 現実には端数が出る |

---

## 必須ライブラリ：`lib/data/utils/random.ts`

これを最初に作る。すべての業界生成で共通利用：

```ts
// lib/data/utils/random.ts

/** 対数正規分布。売上・所得・店舗規模など、裾の重いデータに */
export function logNormal(median: number, sigma: number): number {
  const u1 = Math.random()
  const u2 = Math.random()
  const z = Math.sqrt(-2 * Math.log(u1)) * Math.cos(2 * Math.PI * u2)
  return Math.exp(Math.log(median) + sigma * z)
}

/** Pareto分布。富の集中・売上ランキング上位の偏りに */
export function pareto(scale: number, alpha = 1.5): number {
  return scale / Math.pow(Math.random(), 1 / alpha)
}

/** 正規分布。評価値・年齢・身長など、平均周りに集中するものに */
export function normal(mean: number, sd: number): number {
  const u1 = Math.random()
  const u2 = Math.random()
  const z = Math.sqrt(-2 * Math.log(u1)) * Math.cos(2 * Math.PI * u2)
  return mean + sd * z
}

/** 整数の正規分布で範囲制限。年齢・回数などに */
export function normalInt(mean: number, sd: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, Math.round(normal(mean, sd))))
}

/** 配列から1つ選ぶ */
export function pick<T>(arr: readonly T[]): T {
  return arr[Math.floor(Math.random() * arr.length)]
}

/** 重み付きでpick。[[item, weight], ...] */
export function pickWeighted<T>(items: readonly [T, number][]): T {
  const total = items.reduce((s, [, w]) => s + w, 0)
  let r = Math.random() * total
  for (const [item, w] of items) {
    r -= w
    if (r <= 0) return item
  }
  return items[items.length - 1][0]
}

/** 配列をシャッフル */
export function shuffle<T>(arr: readonly T[]): T[] {
  return [...arr].sort(() => Math.random() - 0.5)
}

/** 範囲内のランダム整数 */
export function randInt(min: number, max: number): number {
  return Math.floor(Math.random() * (max - min + 1)) + min
}

/**
 * AR(1) 時系列。前日比±sigmaのノイズ、週次季節性、長期トレンドを持つ
 * 売上・PV・ユーザー数など、連続性のある日次データに
 */
export function timeseriesAR1(opts: {
  base: number
  days: number
  drift?: number          // 日次の成長率 (例: 0.001 = +0.1%/日)
  sigma?: number          // 日次ノイズ振幅 (例: 0.025 = ±2.5%)
  seasonalAmp?: number    // 週次季節性振幅 (例: 0.08 = ±8%)
  seasonalPeriod?: number // 季節性周期 (デフォルト 7日)
  startDate?: Date
}): Array<{ date: Date; value: number }> {
  const { base, days, drift = 0.001, sigma = 0.025, seasonalAmp = 0.08, seasonalPeriod = 7 } = opts
  const start = opts.startDate ?? (() => {
    const d = new Date()
    d.setDate(d.getDate() - days)
    return d
  })()
  const series: Array<{ date: Date; value: number }> = []
  let prev = base
  for (let i = 0; i < days; i++) {
    const noise = 1 + (Math.random() - 0.5) * 2 * sigma
    const trend = 1 + drift
    const seasonal = 1 + seasonalAmp * Math.sin((2 * Math.PI * i) / seasonalPeriod)
    prev = prev * trend * noise
    const value = Math.round(prev * seasonal)
    const date = new Date(start)
    date.setDate(date.getDate() + i)
    series.push({ date, value })
  }
  return series
}
```

---

## 必須ライブラリ：`lib/data/locale/jp.ts`

日本のリアルな名前・地名・企業名パターン。常に**実在風だが架空**。

```ts
// lib/data/locale/jp.ts

/** 日本人姓 (実頻度上位 + 中頻度から30) */
export const surnames = [
  "佐藤", "鈴木", "高橋", "田中", "伊藤", "渡辺", "山本", "中村",
  "小林", "加藤", "吉田", "山田", "佐々木", "山口", "松本", "井上",
  "木村", "林", "斎藤", "清水", "山崎", "森", "池田", "橋本",
  "阿部", "石川", "山下", "中島", "石井", "小川",
] as const

/** 男性名 (現代風、サンプル太郎は禁止) */
export const givenNamesMale = [
  "翔太", "大輝", "拓海", "颯太", "蓮", "陽斗", "悠真", "湊",
  "結翔", "瑛太", "晴也", "悠斗", "海斗", "陽翔", "颯", "樹",
  "悠人", "颯希", "陽向", "蒼", "健太郎", "拓也", "大樹", "翔",
  "亮", "誠", "智也", "雄一", "和也", "直樹",
] as const

/** 女性名 */
export const givenNamesFemale = [
  "陽菜", "結愛", "葵", "美月", "心春", "莉子", "美咲", "結菜",
  "凛", "陽葵", "結衣", "杏", "心愛", "彩花", "美羽", "桜",
  "心結", "詩織", "凪", "莉央", "愛", "明日香", "彩香", "千夏",
  "美穂", "佳奈", "麻衣", "美香", "由美", "真由美",
] as const

/** 都道府県＋地域分布 */
export const prefectures = [
  ["東京都", 0.18], ["神奈川県", 0.10], ["大阪府", 0.08], ["愛知県", 0.07],
  ["埼玉県", 0.07], ["千葉県", 0.06], ["兵庫県", 0.05], ["福岡県", 0.05],
  ["北海道", 0.05], ["静岡県", 0.04], ["茨城県", 0.03], ["広島県", 0.03],
  ["京都府", 0.02], ["宮城県", 0.02], ["新潟県", 0.02], ["長野県", 0.02],
  ["岐阜県", 0.02], ["群馬県", 0.02], ["栃木県", 0.02], ["岡山県", 0.02],
] as const

/** 駅・エリア名パターン (店舗名生成に) */
export const stationFragments = [
  "駅前", "中央", "本", "南", "東", "西", "北", "公園前",
  "プラザ", "タワー", "新", "イースト", "ウエスト", "サウス",
] as const

/** 企業名サフィックスとプレフィックス */
export const companyPatterns = {
  /** 業種別のミドルネーム要素 */
  cpg: ["食品", "製菓", "飲料", "化粧品", "ホールディングス"],
  finance: ["銀行", "信託銀行", "信用金庫", "証券", "アセットマネジメント", "保険"],
  tech: ["テクノロジー", "システムズ", "ソリューションズ", "ラボラトリー", "ネクスト", "ワークス"],
  trade: ["商事", "貿易", "産業", "通商", "コーポレーション"],
  service: ["サービス", "パートナーズ", "コンサルティング", "エージェンシー"],
}

/** 企業名フラグメント (先頭) */
export const companyPrefixes = [
  "東和", "三和", "日新", "光和", "信和", "東洋", "日本", "東京", "関西",
  "中央", "新和", "和光", "明光", "ライト", "アクト", "ブリッジ", "ノーザン",
  "サザン", "イースタン", "ウエスタン", "セントラル",
] as const
```

---

## 業界別パターン辞書

各業界について、**典型エンティティ・典型数値レンジ・典型カテゴリ・典型語彙**を提示する。コード生成時はこれを元に組み立てる。

### 1. 消費財 (CPG) — 食品・飲料・日用品・化粧品

**典型エンティティ**: SKU / ブランド / 店舗 / 流通チャネル / 消費者 / キャンペーン

**典型数値レンジ**:
- SKU 月間売上: median 800万円、sigma 0.55 (対数正規) → 数十万〜数億の裾
- ブランド全体 月商: 数億〜数百億円
- 店舗数 (チェーンなら): 50〜2000
- 消費者ID: 10万〜数千万

**典型カテゴリ**:
- 流通チャネル: スーパー / コンビニ / ドラッグストア / EC / 専門店
- 価格帯: プレミアム / レギュラー / バリュー
- ターゲット: F1 (20-34F) / F2 (35-49F) / F3 (50+F) / M1 / M2 / M3

**ボキャブラリ**:
- SKU 命名例: `<ブランド> <フレーバー> <容量>` (例: 「華薫り 緑茶 500ml」)
- ブランド名サンプル: 漢字2文字 / カタカナ4-6文字
- キャンペーン: 「春の新生活フェア」「夏のひんやり大集合」「冬のあったか祭り」

### 2. 金融 — 銀行・証券・保険・カード

**典型エンティティ**: 口座 / 顧客 / 取引 / 商品 / 支店 / 担当者

**典型数値レンジ**:
- 個人預金残高: median 320万円、sigma 1.2 (対数正規・極めて裾が重い)
- 法人口座取引額/月: median 5,000万円、sigma 1.4
- カード月利用額: median 8万円、sigma 0.7
- クレカ保有数: 平均 3.0、sd 1.5、min 1 max 12

**典型カテゴリ**:
- 商品: 普通預金 / 定期預金 / 投資信託 / 個人向け国債 / 住宅ローン / カードローン
- リスク等級: 1 / 2 / 3 / 4 / 5
- 顧客属性: 富裕層 / マス富裕層 / アッパーマス / マス
- 業種コード (法人): 製造業 / 卸売業 / 小売業 / サービス業 / 不動産業 / 建設業 / 情報通信業

**ボキャブラリ**: コンプライアンス的にリアル金融機関名を直接使うのは避ける (`東和銀行` `信和証券` のような架空パターンを使う)

### 3. 放送・メディア — TV・配信・出版

**典型エンティティ**: 番組 / 視聴者 / 時間帯 / ジャンル / タレント / コンテンツ

**典型数値レンジ**:
- 番組視聴率 (世帯): 平均 5.0%、sd 3.5、min 0.5 max 30
- 個人視聴率: 視聴率の60-70%
- VOD視聴回数: median 12,000、sigma 1.8 (Pareto的)
- 配信プラットフォーム会員数: 10万〜500万

**典型カテゴリ**:
- ジャンル: 報道 / 情報 / バラエティ / ドラマ / 映画 / スポーツ / アニメ / 音楽
- 時間帯: 早朝 / 朝 / 昼 / 夕方 / プライム (19-23) / 深夜
- ターゲット: M1 / M2 / M3 / F1 / F2 / F3 / C (子供) / T (Teen)

**ボキャブラリ**: 番組名は架空 (例: `朝の情報ライン` `日曜サンセット劇場`)

### 4. 自動車 — OEM・ディーラー・サービス

**典型エンティティ**: 車種 / グレード / 販売店 / 営業 / 顧客 / 試乗予約 / 修理履歴

**典型数値レンジ**:
- 月販売台数 (1販売店): 平均 35台、sd 18、min 3 max 200
- 車両価格: ハッチ 180-350万、セダン 280-650万、SUV 320-900万、ミニバン 280-700万、軽 100-200万
- 修理単価: median 35,000円、sigma 0.85
- 営業1人あたり月販: 平均 4.5台、sd 2.0

**典型カテゴリ**:
- 車種タイプ: 軽 / コンパクト / セダン / SUV / ミニバン / ステーションワゴン / スポーツ
- パワートレイン: ガソリン / HEV / PHEV / BEV / ディーゼル
- 購入区分: 新車 / 中古車 / リース / サブスク
- 営業ステージ: 来店 / 商談 / 試乗 / 見積 / 成約 / 納車

**ボキャブラリ**: 既存OEM名・車種名は避け、`A社` `B社` または架空名

### 5. 通信 — キャリア・ISP・コンテンツ

**典型エンティティ**: 回線 / 顧客 / プラン / オプション / 解約理由

**典型数値レンジ**:
- ARPU (月額平均収入/契約): 平均 3,800円、sd 1,200
- 解約率 (月次): 1.5-3.5%
- データ使用量 (月/契約): median 8GB、sigma 0.7

**典型カテゴリ**:
- プラン: ライト / スタンダード / プレミアム / 無制限
- オプション: 端末保証 / セキュリティ / 動画見放題 / 通話定額
- 解約理由: 料金 / 通信品質 / 端末 / サービス内容 / 他社への乗り換え

### 6. 小売 — EC・量販・専門店

**典型エンティティ**: 商品 / カテゴリ / 注文 / 顧客 / カート / レビュー

**典型数値レンジ**:
- 客単価 (EC): median 4,800円、sigma 0.85
- 客単価 (量販): median 3,200円、sigma 0.65
- リピート率 (12ヶ月): 35-65%
- レビュー件数/商品: Pareto α=1.6、scale=5

**典型カテゴリ**:
- ECチャネル: 自社EC / 楽天 / Amazon / Yahoo / アプリ
- 配送: 通常 / 翌日 / 当日 / 店舗受取
- 決済: クレカ / コンビニ / 代引 / QR / 後払い

### 7. 製造 (B2B) — 機械・素材・部品

**典型エンティティ**: 製品 / 取引先 / 案件 / 見積 / 受注 / 出荷

**典型数値レンジ**:
- 案件単価: median 280万円、sigma 1.1 (Pareto的)
- 1取引先 月商: median 800万円、sigma 1.3
- リードタイム (受注→出荷): 平均 28日、sd 15

**典型カテゴリ**:
- 取引区分: 直販 / 商社経由 / 代理店経由
- 業種: 自動車 / 電機 / 化学 / 鉄鋼 / 食品 / 建設
- 案件ステージ: 引合 / 見積 / 商談 / 受注 / 製造 / 出荷 / 検収

### 8. 医薬 — 製薬・医療機器

**典型エンティティ**: 製品 / 疾患領域 / 医療機関 / MR / 処方データ

**典型数値レンジ**:
- 製品月間売上: median 1.2億円、sigma 1.0
- MR1人あたり訪問件数/月: 平均 85件、sd 30

**典型カテゴリ**:
- 疾患領域: 循環器 / 代謝 / 腫瘍 / 中枢神経 / 免疫 / 感染症 / 整形外科
- 医療機関種別: 大学病院 / 総合病院 / クリニック / 調剤薬局

**コンプライアンス**: 薬機法・GVP / GPSP の関連用語は正確に使う。架空製品名でも「効能効果」を断定形で書かない (`〜の改善が期待される`)

### 9. サービス — 人材・教育・コンサル・外食・宿泊・フィットネス

**典型エンティティ** (サブカテゴリで変動):
- 人材: 求人 / 求職者 / マッチング
- 教育: コース / 受講生 / 講師
- 外食: 店舗 / メニュー / 来店客
- 宿泊: 物件 / 予約 / 客室
- フィットネス: 会員 / プログラム / 利用ログ

**典型数値レンジ** (フィットネスを例に):
- 月会費: 7,000-15,000円
- 月利用回数: median 5、sigma 0.8 (対数正規)
- 退会率/月: 3-7%

### 10. テック — SaaS・Webサービス・ゲーム

**典型エンティティ**: ユーザー / 組織 (B2B SaaS) / セッション / イベント / プラン

**典型数値レンジ**:
- B2B SaaS ARPA (月): median 12万円、sigma 1.4
- DAU/MAU 比: 0.15-0.45
- 課金率 (ゲーム): 2-8%
- 課金者ARPPU: median 3,500円、sigma 1.2

**典型カテゴリ**:
- プラン: Free / Starter / Pro / Business / Enterprise
- イベント: signup / login / pageview / feature_use / purchase / churn

---

## 完全なテンプレート例：カフェチェーン

業界別パターンを使った完成形の参考実装：

```ts
// lib/data/cafe.ts
import { logNormal, pick, pickWeighted, timeseriesAR1, normalInt, randInt } from "./utils/random"
import { surnames, givenNamesMale, givenNamesFemale, prefectures, stationFragments } from "./locale/jp"

export type Store = {
  id: string
  name: string
  prefecture: string
  monthlyRevenueJPY: number
  staffCount: number
  openedAt: string  // ISO date
}

export type DailyRevenue = {
  storeId: string
  date: string
  revenueJPY: number
}

export type MenuItem = {
  id: string
  name: string
  category: "coffee" | "tea" | "food" | "dessert" | "merchandise"
  priceJPY: number
  monthlyUnitsSold: number
}

export function generateStores(count: number): Store[] {
  return Array.from({ length: count }, (_, i): Store => {
    const pref = pickWeighted([...prefectures]) as string
    return {
      id: `store-${String(i + 1).padStart(4, "0")}`,
      name: `${pref.replace(/(都|道|府|県)$/, "")}${pick(stationFragments)}店`,
      prefecture: pref,
      monthlyRevenueJPY: Math.round(logNormal(8_500_000, 0.45)),
      staffCount: normalInt(8, 3, 3, 25),
      openedAt: new Date(2018 + randInt(0, 7), randInt(0, 11), randInt(1, 28)).toISOString().slice(0, 10),
    }
  }).sort((a, b) => b.monthlyRevenueJPY - a.monthlyRevenueJPY)
}

const menuTemplates = [
  { name: "ブレンドコーヒー", category: "coffee", priceBase: 380 },
  { name: "深煎りカフェラテ", category: "coffee", priceBase: 480 },
  { name: "季節限定フラッペ", category: "coffee", priceBase: 580 },
  { name: "アイスティー", category: "tea", priceBase: 420 },
  { name: "ほうじ茶ラテ", category: "tea", priceBase: 450 },
  { name: "ハムチーズサンド", category: "food", priceBase: 520 },
  { name: "BLTサンドイッチ", category: "food", priceBase: 580 },
  { name: "クロワッサン", category: "food", priceBase: 280 },
  { name: "チーズケーキ", category: "dessert", priceBase: 420 },
  { name: "オリジナルタンブラー", category: "merchandise", priceBase: 2_400 },
] as const

export function generateMenu(): MenuItem[] {
  return menuTemplates.map((t, i) => ({
    id: `menu-${String(i + 1).padStart(3, "0")}`,
    name: t.name,
    category: t.category,
    priceJPY: t.priceBase,
    monthlyUnitsSold: Math.round(logNormal(t.category === "merchandise" ? 800 : 12_000, 0.4)),
  }))
}

export function generateDailyRevenue(store: Store, days = 90): DailyRevenue[] {
  // 月商を日次に分解。weekly seasonality (週末売上 +20%程度) + drift
  const dailyBase = store.monthlyRevenueJPY / 30
  const series = timeseriesAR1({
    base: dailyBase,
    days,
    drift: 0.0008,
    sigma: 0.035,
    seasonalAmp: 0.12,
    seasonalPeriod: 7,
  })
  return series.map(({ date, value }) => ({
    storeId: store.id,
    date: date.toISOString().slice(0, 10),
    revenueJPY: value,
  }))
}

// 利用例:
// const stores = generateStores(45)
// const menu = generateMenu()
// const revenues = stores.flatMap((s) => generateDailyRevenue(s, 90))
```

---

## 業界フィット・チェックリスト

生成後に必ず確認：

- [ ] 数値の桁感が業界実情と合っている (例: B2B SaaS の MRR が「10万円」ではなく「数十万円〜数千万円」のレンジになっている)
- [ ] 上位 N% に偏りがある (Pareto性。完全に均等ではない)
- [ ] 時系列に連続性がある (前日比 ±5% 程度、ジャンプが頻発しない)
- [ ] 季節性が出ている (週末/週内、または季節要因)
- [ ] 名前リストに「太郎・花子・サンプル・テスト」が混入していない
- [ ] 企業名が「テスト株式会社」「ABC商事」になっていない
- [ ] カテゴリ用語が業界の実用語彙になっている
- [ ] 日付が偏っていない (全部今日、ではなく現実的な分布)
- [ ] null や欠損が現実的な比率で含まれている (実データには必ず欠損がある)

---

## 出力形式の選び方

| 用途 | 推奨形式 | パス例 |
|---|---|---|
| Next.js プロジェクトの fixture | TypeScript `.ts` | `lib/data/<feature>.ts` |
| DB seed (Drizzle / Prisma) | TypeScript `.ts` でDBに insert | `scripts/seed.ts` |
| 外部ツール (Excel / BI) 取り込み | CSV | `data/<feature>.csv` |
| API モック | JSON | `mocks/<endpoint>.json` |
| SQL Postgres seed | SQL `.sql` | `prisma/seed.sql` |

デフォルトは TypeScript ファイル。型情報が残るので Next.js プロジェクトでそのまま import 可能。

---

## Anti-patterns

- ❌ Faker.js の `faker.name.findName()` をそのまま使う → 英米系の名前が混入する。`@faker-js/faker/locale/ja` を使うか、本スキルの `lib/data/locale/jp.ts` を使う
- ❌ 全データをランダム生成して保存しない → 毎リクエストで違う値が出ると、デモが不安定になる。一度生成してファイルに保存
- ❌ 業界を聞かずに「汎用」モックデータを作る → リアリティが死ぬ
- ❌ 同じ姓の人が大量に出る (`佐藤太郎` `佐藤花子` `佐藤次郎`...) → 姓も独立にサンプリング
- ❌ プログラム的に整いすぎた数値 (毎日 5% 増、毎月 +10万円) → 必ずノイズを乗せる
- ❌ 顧客データの個人情報リアリティを上げすぎ → メアド・住所はあえて不完全に (`tokyo@example.local` のような独自TLDで)
