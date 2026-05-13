# タイポグラフィルール (日本語環境前提)

FDE エンタープライズプロトで採用するタイポグラフィ規約。
日本語 (CJK) と欧文 (ラテン) の混植が前提なので、両方を意識した規約にする。

## フォントスタック

### FDE 標準 (`fde-scaffold` 同梱)

```tsx
import { Inter, Zen_Kaku_Gothic_New } from 'next/font/google'

const inter = Inter({
  subsets: ['latin'],
  variable: '--font-sans',
})

const zenKaku = Zen_Kaku_Gothic_New({
  subsets: ['latin'],
  weight: ['400', '500', '700'],
  variable: '--font-jp',
})
```

CSS:

```css
:root {
  --font-sans: 'Inter', system-ui, -apple-system, sans-serif;
  --font-jp: 'Zen Kaku Gothic New', 'Hiragino Sans', 'Yu Gothic UI', sans-serif;
}

body {
  font-family: var(--font-sans), var(--font-jp);
}
```

### 代替候補

| フォント | 特徴 | 用途 |
| --- | --- | --- |
| Zen Kaku Gothic New | 視認性高、現代的 | FDE 標準 |
| Noto Sans JP | Google フォント、汎用 | 互換性重視 |
| BIZ UDPGothic | UD フォント、視認性最優先 | 公共・医療系 |
| Hiragino Sans | macOS 標準、上品 | macOS で読める前提のとき |
| Yu Gothic UI | Windows 標準 | Windows で読める前提のとき |

## サイズ階層

### 推奨サイズスケール (Tailwind 4)

| 用途 | px | rem | Tailwind |
| --- | --- | --- | --- |
| Display L | 60 | 3.75 | `text-6xl` |
| Display M | 48 | 3.0 | `text-5xl` |
| Display S | 36 | 2.25 | `text-4xl` |
| H1 | 30 | 1.875 | `text-3xl` |
| H2 | 24 | 1.5 | `text-2xl` |
| H3 | 20 | 1.25 | `text-xl` |
| H4 | 18 | 1.125 | `text-lg` |
| Body L | 16 | 1.0 | `text-base` |
| Body | 14 | 0.875 | `text-sm` |
| Caption | 12 | 0.75 | `text-xs` |

### 階層の原則

- 隣接サイズ差は **1.2 倍以上** (例: 14 → 18, 18 → 24)
- 1 画面で使うサイズは **5 種類以内** (Display を 1, H1-H3 を 3, Body を 1)
- スマホでは Display L をワンサイズ下げる (60 → 48px)

## 行間 (line-height)

### 日本語本文

- **1.6 〜 1.8** が最適
- 詰めすぎると視認性低下、開けすぎると塊として読めない

```css
.body-text {
  line-height: 1.7; /* 14-16px 本文の標準 */
}
.headline {
  line-height: 1.3; /* 見出しは詰める */
}
```

### Tailwind

| 用途 | クラス | 倍率 |
| --- | --- | --- |
| 見出し | `leading-tight` | 1.25 |
| サブ見出し | `leading-snug` | 1.375 |
| 本文 (推奨) | `leading-relaxed` | 1.625 |
| 緩い | `leading-loose` | 2.0 |

## 文字間 (letter-spacing)

### 日本語

- **0 〜 0.02em** の範囲。詰めすぎ禁止
- タイトル系は `font-feature-settings: 'palt'` で詰め組みを有効化

```css
.title {
  font-feature-settings: 'palt'; /* 日本語の詰め組み */
  letter-spacing: 0.02em; /* 微調整 */
}
```

### 欧文混植時

- 欧文部分のみ `tracking-wide` (0.025em) を許容

## ウェイト

### 標準セット

- **Regular (400)**: 本文
- **Medium (500)**: 強調、ラベル、小見出し
- **Bold (700)**: 見出し、CTA

### 避けるべき

- Thin (100), ExtraLight (200): 視認性低下、特に小サイズで不可読
- Black (900): 強すぎ、Web では使い所が限定的

```tsx
// ❌ 多すぎ
<h1 className="font-thin">タイトル</h1>
<p className="font-light">サブ</p>
<p className="font-medium">本文</p>
<p className="font-extrabold">強調</p>

// ✅ 抑制
<h1 className="font-bold">タイトル</h1>
<p className="font-medium">サブ</p>
<p>本文</p>
<strong className="font-bold">強調</strong>
```

## 句読点・記号

### 日本語句読点

- 「、」「。」 を使う (`,` `.` は欧文用)
- 中黒「・」は適切に
- 「！」「？」は半角でなく全角を使う (タイトル等で)

### 引用符・括弧

- 日本語コンテキスト: 「 」、『 』
- 欧文コンテキスト: " " " "、' '
- コード内: ` `

### 単位

- パーセント: 半角 `%` (10%)
- 通貨: ¥1,234 (半角)
- 西暦/年号: 2026 年 (年は全角でも半角でも OK、統一する)

## 数字

### Tabular 数字 (数値テーブル / 金額一覧)

```css
.tabular {
  font-feature-settings: 'tnum'; /* 等幅数字 */
}
```

数値が縦に揃って読みやすくなる。FDE ダッシュボードの KPI 数値で必須。

## 注意点 (日本語特有の落とし穴)

### 1. 折り返しの不自然さ

```tsx
// ❌ 「、」の前で折り返す
<p>長い文章、ここで折り返すと不自然です</p>

// ✅ `word-break` 制御
<p className="break-words [word-break:keep-all] [overflow-wrap:break-word]">
  長い文章、ここで折り返しません
</p>
```

### 2. 約物 (記号) の前後の余白

CSS で詰めるなら:

```css
.tight-punctuation {
  text-spacing-trim: trim-start;
}
```

### 3. 縦書き対応 (任意)

縦書きが必要なら:

```css
.vertical {
  writing-mode: vertical-rl;
  text-orientation: upright;
}
```

普通の Web プロトでは不要。

### 4. ふりがな (任意)

```tsx
<ruby>
  漢字<rt>かんじ</rt>
</ruby>
```

教育系・公共系で必要になる場合あり。

## チェックリスト

レビュー時に確認:

- [ ] フォントスタックに日本語フォントが指定されている
- [ ] 階層が一目で分かる (隣接サイズ差 1.2 倍以上)
- [ ] 1 画面で 5 サイズ以内
- [ ] 本文行間が 1.6〜1.8
- [ ] 文字間が 0〜0.02em (詰めすぎていない)
- [ ] ウェイトは 2〜3 種類
- [ ] 句読点が全角統一
- [ ] 数値テーブルに `font-feature-settings: 'tnum'`
- [ ] タイトル系に `font-feature-settings: 'palt'`
