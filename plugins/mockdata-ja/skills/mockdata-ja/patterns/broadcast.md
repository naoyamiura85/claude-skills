# 放送・メディア パターン

Fuji TV / 民放系 / NHK 文脈で頻出するモックデータの設計指針。

## コンテンツ分類

### ジャンル
| ジャンル | 比率 (放送時間ベース) |
| --- | --- |
| ドラマ | 14% |
| バラエティ | 22% |
| ニュース・報道 | 18% |
| 情報・ワイドショー | 12% |
| スポーツ | 8% |
| アニメ | 6% |
| 教養・ドキュメンタリー | 10% |
| 映画 | 5% |
| 通販・その他 | 5% |

### 放送枠
| 枠 | 時間帯 | 視聴者特性 |
| --- | --- | --- |
| 早朝 | 5:00 〜 7:00 | シニア中心 |
| 朝ワイド | 7:00 〜 10:00 | 主婦・出勤前 |
| 昼 | 11:30 〜 14:00 | 主婦・在宅シニア |
| 昼下がり | 14:00 〜 16:00 | シニア |
| 夕方 | 16:00 〜 19:00 | 帰宅後家族 |
| ゴールデン | 19:00 〜 22:00 | 全層 |
| プライム | 22:00 〜 23:00 | F1 / M1 中心 |
| 深夜 | 23:00 〜 26:00 | 若年層・コア |

## 視聴率のリアル感

### 全日平均世帯視聴率
| ランク | 値 |
| --- | --- |
| ゴールデン首位番組 | 12〜18% |
| ゴールデン平均 | 6〜10% |
| プライム平均 | 4〜8% |
| 深夜帯人気番組 | 3〜6% |
| 深夜帯通常 | 1〜3% |
| 早朝・昼下がり | 2〜5% |

### コアターゲット視聴率 (M1, F1 = 20-34 歳男女)
- 全日視聴率の 0.5〜1.2 倍 (番組による)
- バラエティ・ドラマで高、ワイドショーで低

### F1 視聴率 (女性 20-34 歳)
- ドラマ: 1.5〜4.5%
- バラエティ: 1.0〜3.5%

## 番組タイトルの仮名命名規則

### ドラマ
- 「○○の○○ (たち)」「○○ Days」「○○ Stories」
- 例: `海の月のこどもたち` / `Tokyo Romance Days` / `深夜便のヴェロニカ`

### バラエティ
- 「○○王」「○○ Bang!」「炎の○○ 24 時」
- 例: `グルメ王 SP` / `深夜の珍ニュース Bang!` / `炎の検証 24 時`

### 情報・ワイドショー
- 「○○の朝」「ワイド！○○」「めざましアンサー」
- 例: `めざましアンサー` / `情熱の昼スタジオ` / `ワイド！夜更けの真実`

### スポーツ
- 「○○ Sports Live」「Sports Spirits」
- 例: `週末 Sports Live` / `J ストライカー Spirits`

## CX Compass 文脈 (視聴者プロファイル)

FDE系の People Model / CX Compass で使うペルソナ属性:

### 居住エリア
- 関東 47% / 関西 19% / 中部 12% / 九州 9% / その他 13%

### 視聴デバイス
| デバイス | 比率 |
| --- | --- |
| TV (地上波 + BS) | 58% |
| TVer (見逃し配信) | 22% |
| YouTube 切り抜き | 11% |
| Netflix / Amazon Prime | 5% |
| その他 OTT | 4% |

### 視聴行動セグメント (Observed データ)
| セグメント | 説明 | 比率 |
| --- | --- | --- |
| Live Viewer | リアタイ視聴中心 | 25% |
| Catchup Lover | 見逃し配信中心 | 30% |
| Clip Watcher | 切り抜き / SNS 経由 | 18% |
| Bingewatcher | OTT 一気見 | 12% |
| Casual | 偶発的視聴 | 15% |

### People Model 属性 (デモグラ + サイコグラ)
- 年齢層: 13-19 / 20-29 / 30-39 / 40-49 / 50-59 / 60+ (7 区分)
- 性別: F / M / その他
- 興味カテゴリ: スポーツ / 音楽 / グルメ / 旅行 / アニメ / ファッション / ニュース / ビジネス / 投資 / ペット / 育児 / DIY / ゲーム (複数選択)
- メディア接触度: TV ヘビー / TV ライト / SNS ヘビー / 雑誌読者 / ラジオリスナー

## 広告関連

### 業種別 CM 比率
| 業種 | ゴールデン帯比率 |
| --- | --- |
| 飲料・食品 | 22% |
| 通信・通販 | 18% |
| 化粧品・トイレタリー | 15% |
| 金融・保険 | 12% |
| 自動車 | 10% |
| 製薬・OTC | 8% |
| 流通・小売 | 8% |
| その他 | 7% |

### CM 単価 (15 秒スポット、目安)
- ゴールデン首位番組: 80〜150 万円
- ゴールデン平均: 40〜80 万円
- プライム: 25〜50 万円
- 深夜: 10〜25 万円

## サンプル TypeScript 型

```ts
export type ProgramId = `prg_${string}`
export type ViewerId = `vwr_${string}`

export type Program = {
  id: ProgramId
  title: string
  genre: 'drama' | 'variety' | 'news' | 'info' | 'sports' | 'anime' | 'docu' | 'movie'
  station: 'fuji' | 'ntv' | 'tbs' | 'tvasahi' | 'tvtokyo' | 'nhk'
  slot: 'early' | 'morning' | 'noon' | 'afternoon' | 'evening' | 'golden' | 'prime' | 'late'
  airDate: string  // YYYY-MM-DD
  startTime: string  // HH:MM
  durationMin: number
  hhRating: number  // 世帯視聴率 (%)
  c2Rating?: number  // コア視聴率 (%)
  f1Rating?: number
  m1Rating?: number
}

export type ViewerSession = {
  id: `vsn_${string}`
  viewerId: ViewerId
  programId: ProgramId
  device: 'tv' | 'tver' | 'youtube' | 'netflix' | 'other-ott'
  watchedSeconds: number
  completionRate: number  // 0.0 〜 1.0
  watchedAt: string  // ISO
}

export type ViewerProfile = {
  id: ViewerId
  ageGroup: '13-19' | '20-29' | '30-39' | '40-49' | '50-59' | '60+'
  gender: 'f' | 'm' | 'other'
  region: 'kanto' | 'kansai' | 'chubu' | 'kyushu' | 'other'
  segment: 'live' | 'catchup' | 'clip' | 'binge' | 'casual'
  interests: string[]
}
```

## 実データ例 (3 件)

```ts
const programs: Program[] = [
  {
    id: 'prg_8a3b9c2d1e',
    title: '海の月のこどもたち',
    genre: 'drama',
    station: 'fuji',
    slot: 'golden',
    airDate: '2026-04-15',
    startTime: '21:00',
    durationMin: 54,
    hhRating: 9.2,
    c2Rating: 5.8,
    f1Rating: 4.1,
    m1Rating: 3.2,
  },
  {
    id: 'prg_5f7e1a4b8c',
    title: 'めざましアンサー',
    genre: 'info',
    station: 'fuji',
    slot: 'morning',
    airDate: '2026-04-16',
    startTime: '07:00',
    durationMin: 110,
    hhRating: 6.4,
    c2Rating: 2.2,
    f1Rating: 2.8,
    m1Rating: 1.4,
  },
  {
    id: 'prg_2d4f8b3e6a',
    title: '深夜の珍ニュース Bang!',
    genre: 'variety',
    station: 'fuji',
    slot: 'late',
    airDate: '2026-04-17',
    startTime: '23:30',
    durationMin: 30,
    hhRating: 2.9,
    c2Rating: 3.4,
    f1Rating: 3.0,
    m1Rating: 3.8,
  },
]
```

## 時系列パターン

放送業界では「番組改編期 (4 月 / 10 月)」「年末 SP (12 月後半)」「夏休み」が大きな山。

```ts
// 月別視聴率係数 (年平均 = 1.0)
const seasonalRatingFactor = {
  drama:   [0.95, 0.95, 1.00, 1.10, 1.05, 1.00, 0.95, 0.90, 0.95, 1.10, 1.05, 1.15],
  variety: [1.00, 0.95, 1.00, 1.05, 1.00, 0.95, 1.05, 1.10, 1.00, 1.00, 1.05, 1.20],
  sports:  [0.90, 1.10, 1.00, 1.00, 0.95, 1.20, 1.30, 1.40, 1.00, 1.10, 1.10, 0.95],
  news:    [1.05, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.00, 1.05, 1.00, 1.00, 1.05],
}
```
