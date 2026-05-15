---
name: device-frame-preview
description: モバイル向けに作られたNext.jsアプリを、PC幅・タブレット幅でアクセスしたユーザーには iPhone(または Android Pixel)の画面フレーム(ノッチ・ダイナミックアイランド・ステータスバー・ホームインジケータ込み)の中に表示するスキル。モバイル幅(640px未満)では通常通り全画面で表示。components/device-frame.tsx + 必要なら app/layout.tsx の更新 + CSS変数の追加まで一括で導入する。設計思想 III.1「業務ツールでも洗練を捨てない」+ III.3「リアリティが説得力を生む」の実装。「モバイルアプリ作って」「モバイル表示」「iPhone フレーム」「iPhone モックアップ」「iPhone モック」「デバイスフレーム」「device frame」「phone frame」「モバイルプレビュー」「PCでスマホ画面」「スマホ画面の枠」「タブレットでモバイル表示」「iPhone の中に表示」「レスポンシブ モック」のキーワードで起動する。
---

# device-frame-preview — PC/タブレット幅で iPhone フレーム内に表示

モバイル向けNext.jsアプリを大画面で見ると、コンテンツが横に間延びして「Lorem ipsum 級のデモ感」が出る。このスキルはそれを解決する。

- **モバイル幅 (< 640px)**: 通常通り全画面表示 (ユーザーは実機で見ている)
- **タブレット/PC幅 (≥ 640px)**: 画面中央に iPhone フレームを描画、その中にモバイルUIを表示

クライアントレビュー / Vercel preview / 社内デモで、PCで開いても「**実機で動いている感**」を維持できる。設計思想 III.3 を体現する。

## When to use

- **モバイル向け Webアプリを新規作成**するとき (LPでもダッシュボードでもなく、スマホで使う前提のアプリ)
- 既存モバイルアプリの「PCで見ると違和感がある」状態を解消したいとき
- クライアントピッチで PC からデモする予定があるとき
- v0 / Vercel preview をデスクトップから確認する開発フェーズ全般

## When NOT to use

- **PC ファースト のダッシュボード** → 不要 (これは Web 業務ツールであって、モバイルファーストではない)
- **LP / マーケティングサイト** → 不要 (フル responsive で各幅に最適化されているべき)
- レスポンシブ Web デザインを「学習目的で」きちんと作りたいとき → このスキルではなく、純粋なレスポンシブ実装

## Inputs to clarify (最大1問)

- **デバイス種類**: iPhone (デフォルト・推奨) / iPhone Pro Max / Android Pixel
- それ以外（カスタムサイズ・iPad含むか等）は指定がなければ聞かない

指定がなければ **iPhone 15 (390×844px)** をデフォルトに進める。

---

## 実装ファイル

### 1. `components/device-frame.tsx` (Client Component)

```tsx
"use client"

import { useEffect, useState } from "react"
import { cn } from "@/lib/utils"
import { Signal, Wifi, BatteryFull } from "lucide-react"

type DeviceType = "iphone-15" | "iphone-15-pro-max" | "android-pixel"

interface DeviceFrameProps {
  children: React.ReactNode
  device?: DeviceType
  showStatusBar?: boolean
  /** モバイル幅でも常にフレーム表示にしたい場合 true */
  alwaysShowFrame?: boolean
  className?: string
}

const dimensions: Record<DeviceType, {
  width: number
  height: number
  radius: number
  bezel: number
  hasDynamicIsland: boolean
}> = {
  "iphone-15": { width: 390, height: 844, radius: 55, bezel: 12, hasDynamicIsland: true },
  "iphone-15-pro-max": { width: 430, height: 932, radius: 60, bezel: 12, hasDynamicIsland: true },
  "android-pixel": { width: 412, height: 915, radius: 38, bezel: 10, hasDynamicIsland: false },
}

export function DeviceFrame({
  children,
  device = "iphone-15",
  showStatusBar = true,
  alwaysShowFrame = false,
  className,
}: DeviceFrameProps) {
  const [isLargeScreen, setIsLargeScreen] = useState(false)
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
    const mq = window.matchMedia("(min-width: 640px)")
    setIsLargeScreen(mq.matches)
    const listener = (e: MediaQueryListEvent) => setIsLargeScreen(e.matches)
    mq.addEventListener("change", listener)
    return () => mq.removeEventListener("change", listener)
  }, [])

  // SSR ハイドレーション衝突を避けるため、初回マウント前はフレームなしで描画
  if (!mounted || (!alwaysShowFrame && !isLargeScreen)) {
    return <div className="min-h-screen bg-background">{children}</div>
  }

  const { width, height, radius, bezel, hasDynamicIsland } = dimensions[device]

  return (
    <div className="min-h-screen w-full flex items-center justify-center bg-zinc-100 dark:bg-zinc-900 py-8 px-4">
      <div
        className={cn(
          "relative bg-zinc-900 dark:bg-zinc-950 shadow-2xl",
          "ring-1 ring-zinc-700/50",
          className,
        )}
        style={{
          width: `${width + bezel * 2}px`,
          height: `${height + bezel * 2}px`,
          borderRadius: `${radius + bezel}px`,
          padding: `${bezel}px`,
        }}
      >
        {/* インナースクリーン — overflow-hidden + isolate + contain でフレーム外への飛び出しを完全ブロック */}
        <div
          className="relative bg-background overflow-hidden isolate"
          style={{
            width: `${width}px`,
            height: `${height}px`,
            borderRadius: `${radius}px`,
            contain: "layout paint size",
          }}
        >
          {showStatusBar && <StatusBar />}

          {hasDynamicIsland && <DynamicIsland />}
          {device === "android-pixel" && <PunchHoleCamera />}

          {/* スクロール可能なコンテンツ領域 — 横スクロールは禁止、スクロールバーも非表示 */}
          <div
            className="h-full overflow-y-auto overflow-x-hidden overscroll-contain [scrollbar-width:none] [&::-webkit-scrollbar]:hidden"
            style={{
              paddingTop: showStatusBar ? "48px" : "0",
              paddingBottom: "24px",
              // children が --frame-width / --frame-height を参照できるように露出
              // (例: w-screen の代わりに `w-[var(--frame-width)]` を使える)
              ["--frame-width" as string]: `${width}px`,
              ["--frame-height" as string]: `${height}px`,
            }}
          >
            {children}
          </div>

          <HomeIndicator />
        </div>
      </div>
    </div>
  )
}

function StatusBar() {
  const [time, setTime] = useState<string>("")

  useEffect(() => {
    const update = () => {
      const now = new Date()
      const h = now.getHours()
      const m = String(now.getMinutes()).padStart(2, "0")
      setTime(`${h}:${m}`)
    }
    update()
    const id = setInterval(update, 30_000)
    return () => clearInterval(id)
  }, [])

  return (
    // bg-background で完全不透明。透過すると下のコンテンツが透けて見える事故が起きる
    <div className="absolute top-0 left-0 right-0 h-12 flex items-center justify-between px-7 z-20 text-sm font-semibold text-foreground tabular-nums bg-background">
      <span>{time}</span>
      <div className="flex items-center gap-1.5 text-foreground">
        <Signal className="w-4 h-4" strokeWidth={2.5} />
        <Wifi className="w-4 h-4" strokeWidth={2.5} />
        <BatteryFull className="w-5 h-5" strokeWidth={2} />
      </div>
    </div>
  )
}

function DynamicIsland() {
  return (
    <div
      className="absolute top-2.5 left-1/2 -translate-x-1/2 bg-black z-30 rounded-full"
      style={{ width: "120px", height: "35px" }}
    />
  )
}

function PunchHoleCamera() {
  return (
    <div
      className="absolute top-3 left-1/2 -translate-x-1/2 bg-black z-30 rounded-full"
      style={{ width: "12px", height: "12px" }}
    />
  )
}

function HomeIndicator() {
  return (
    <div
      className="absolute bottom-2 left-1/2 -translate-x-1/2 bg-foreground/40 z-20 rounded-full"
      style={{ width: "140px", height: "5px" }}
    />
  )
}
```

### 2. `app/layout.tsx` の更新

既存の `app/layout.tsx` の `<body>` で children を直接出さず、`<DeviceFrame>` でラップする。さらに **`viewportFit: "cover"`** を viewport export に追加することで、実機モバイルで safe-area-inset が有効になる（ノッチ・ホームインジケータの避難域）：

```tsx
import type { Viewport } from "next"
import { DeviceFrame } from "@/components/device-frame"

// ... fonts / metadata は既存通り ...

export const viewport: Viewport = {
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#ffffff" },
    { media: "(prefers-color-scheme: dark)", color: "#0a0a0a" },
  ],
  width: "device-width",
  initialScale: 1,
  maximumScale: 1, // モバイルアプリらしさ。ピンチズーム禁止
  viewportFit: "cover", // safe-area-inset を有効にする
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ja" className={`${zenKaku.variable} ${inter.variable}`}>
      <body className="font-sans antialiased">
        <ThemeInjector />
        <DeviceFrame>
          {children}
        </DeviceFrame>
        <Analytics />
      </body>
    </html>
  )
}
```

特定の画面 (例: モバイル幅でも常にフレーム表示するデモ用ルート) で挙動を変えたい場合：

```tsx
<DeviceFrame alwaysShowFrame device="iphone-15-pro-max">
  {children}
</DeviceFrame>
```

### 3. `app/globals.css` の更新 (必須)

飛び出し防止 + スクロールバー非表示のため、以下を `@layer base` の中に追加：

```css
@layer base {
  /* === 飛び出し防止：横スクロールを root レベルで禁止 === */
  html {
    overflow-x: hidden;
  }

  body {
    overflow-x: hidden;
    -webkit-overflow-scrolling: touch;
    /* iOS の bounce スクロール上での過剰な引っ張りを抑制 */
    overscroll-behavior-y: none;
  }

  /* === スクロールバー完全非表示 (モバイルアプリ用) ===
     縦スクロールはできるがバーは見えない。Mobile UI のクリーンさのため */
  html, body {
    scrollbar-width: none;          /* Firefox */
    -ms-overflow-style: none;        /* IE/legacy Edge */
  }
  html::-webkit-scrollbar,
  body::-webkit-scrollbar {
    display: none;                   /* Chrome / Safari / new Edge */
  }

  /* === 実機モバイルの safe-area 対応 ===
     PC ではすべての env(safe-area-inset-*) は 0 を返すので無害。
     実機ではノッチ・ホームインジケータの避難域を body 内に確保する。
     ただしフレーム内コンテンツに対しては不要なので、DeviceFrame の
     外側（フレーム表示時の zinc-100 背景）でのみ効く想定。 */
  body {
    padding-top: env(safe-area-inset-top, 0px);
    padding-bottom: env(safe-area-inset-bottom, 0px);
    padding-left: env(safe-area-inset-left, 0px);
    padding-right: env(safe-area-inset-right, 0px);
  }

  /* === フレーム外背景 (PC/タブレットでフレーム表示時) === */
  @media (min-width: 640px) {
    body {
      background: hsl(var(--muted));
      /* PC では safe-area 不要 (どうせ 0 になるが明示的に外す) */
      padding: 0;
    }
  }
}

/* === 再利用可能ユーティリティ ===
   children 側の任意のスクロール領域でスクロールバーを隠したいとき:
   <div className="no-scrollbar overflow-y-auto">...</div> */
@utility no-scrollbar {
  scrollbar-width: none;
  -ms-overflow-style: none;
  &::-webkit-scrollbar {
    display: none;
  }
}
```

これで以下が同時に成立：

- **PC幅**: フレーム外は muted 背景、フレーム内コンテンツは inner 領域から出ない
- **実機モバイル**: body に safe-area padding が入る (ノッチ・ホームインジケータと UI が重ならない)
- **横スクロール**: どちらのモードでも禁止
- **スクロールバー**: 縦・横とも非表示（スクロール自体は可能）
- **`no-scrollbar` ユーティリティ**: 任意のスクロール領域に適用可能

---

## 不透明ルール（モバイルアプリ専用 — 必読）

モバイルアプリの sticky 要素（ヘッダー / タブバー / ボトムナビ / モーダル背景）は **完全不透明** を原則とする。Dashboard 用 LP 用とは方針が違う。

### なぜ不透明か

モバイルでは画面が小さく、コンテンツがすぐ sticky 要素の下に潜り込む。透過 (`bg-background/80` + `backdrop-blur`) にすると：

- KPI 数字 / 画像 / グラフのピークが sticky 要素を**チラッと透ける**
- 「Lorem ipsum 級のデモ感」を作り出してしまう (設計思想 III.3 違反)
- スクロール中に視覚的なノイズになる

PC ダッシュボードでは画面に余裕があり、透過 + blur は「現代的」に見えるが、モバイルアプリでは**邪魔**になる。

### 必ず不透明にすべき要素

| 要素 | NG | OK |
|---|---|---|
| ステータスバー (StatusBar) | 背景なし | `bg-background` |
| アプリヘッダー (sticky top) | `bg-background/95 backdrop-blur` | `bg-background` |
| タブバー (sticky bottom) | `bg-background/90 backdrop-blur` | `bg-background border-t` |
| ボトムナビ | 半透明グラデ | `bg-background border-t` |
| モーダル / シート背景 | 透過 + blur のみ | 不透明シート + 別途オーバーレイ |
| Toast / Snackbar | デフォルト sonner 設定の半透明 | `bg-background` overrideする |

### 推奨コードパターン

```tsx
{/* ヘッダー: モバイルアプリ用 — 不透明 */}
<header className="sticky top-0 z-40 bg-background border-b h-14 flex items-center px-4">
  ...
</header>

{/* ボトムタブバー: 不透明 + safe-area 避難 */}
<nav
  className="sticky bottom-0 z-40 bg-background border-t flex justify-around"
  style={{ paddingBottom: "env(safe-area-inset-bottom, 0px)" }}
>
  ...
</nav>
```

### 例外: PC dashboard / LP

PC ダッシュボードや LP のスティッキーヘッダーは、従来通り `bg-background/95 backdrop-blur` でも可。**この不透明ルールはモバイルアプリ専用**。

---

## 飛び出し防止チェックリスト（最重要）

このスキルが効くためには、フレーム内 children の書き方も合わせて守る必要がある。children が `100vw` や `absolute inset-0 left-[1000px]` のような書き方をしていると、いくらフレーム側で `overflow-hidden` しても**ブラウザの強制スクロールバー出現**や **`absolute` の z-index トリック失敗**が起きる。

### ❌ フレーム内で使ってはいけない CSS / クラス

| パターン | なぜダメか | 代替 |
|---|---|---|
| `w-screen` / `w-[100vw]` | PC ではビューポート幅 = フレームを突き抜ける | `w-full` または `w-[var(--frame-width)]` |
| `min-h-screen` / `min-h-[100vh]` | 同上、垂直方向に突き抜ける | `min-h-full` または `min-h-[var(--frame-height)]` |
| `100vh` 直書き | iOS Safari の URLバー考慮で挙動が不安定 | `100dvh` (dynamic viewport height) |
| `fixed` で `inset-0` | viewport 基準で固定される = フレーム外に出る | `absolute inset-0` (親フレームを relative に) |
| `position: fixed` のモーダル | 同上、ビューポート基準で被さる | `<DeviceFrame>` 内の独自モーダル実装 (absolute + portal を frame 内に) |
| 横方向 absolute (`left-[-100px]` 等) | フレームの内側 overflow:hidden で切られるが、デバッグ時に困る | `transform: translateX(...)` の安全範囲で |
| `vw` 単位のフォント (`text-[5vw]`) | PC ではフレーム幅と無関係に巨大化 | `text-base` / `text-lg` の Tailwind スケール |

### ✅ 安全なパターン

```tsx
// ✓ Full width (フレーム内基準)
<div className="w-full">...</div>

// ✓ フレーム幅明示参照
<div className="w-[var(--frame-width)]">...</div>

// ✓ 高さ全部 (フレーム内基準)
<div className="min-h-full">...</div>

// ✓ dynamic viewport (実機モバイル時のみ意味、フレーム時は無視される)
<div className="min-h-[100dvh]">...</div>

// ✓ モーダル: 親に relative、子に absolute inset-0
<div className="relative h-full">
  <main>...</main>
  {open && (
    <div className="absolute inset-0 bg-background/95 backdrop-blur z-50">
      <Modal />
    </div>
  )}
</div>
```

### ✅ Safe-area-inset を使うべき箇所（実機モバイル）

実機で「上下端まで使う UI」を作るときは、env() を入れて避難域を確保する：

```tsx
{/* 上部ヘッダー: ノッチを避ける */}
<header
  className="sticky top-0 bg-background z-40"
  style={{ paddingTop: "env(safe-area-inset-top, 0px)" }}
>
  ...
</header>

{/* 下部タブバー: ホームインジケータを避ける */}
<nav
  className="sticky bottom-0 bg-background border-t z-40"
  style={{ paddingBottom: "env(safe-area-inset-bottom, 0px)" }}
>
  ...
</nav>
```

または Tailwind v4 で arbitrary 値として：

```tsx
<header className="pt-[env(safe-area-inset-top,0px)]">...</header>
```

PC でフレーム表示時は `env(safe-area-inset-*)` が 0 を返すので、何の影響もない。実機でだけ効く。

### 内部スクロールエリアでの注意

`<DeviceFrame>` の内側は **縦スクロールのみ許可・横スクロール禁止**にしてある。children 側で横スクロール UI（カルーセル等）を作る場合は、**その要素内に閉じ込めて**、フレーム全体に漏れないようにする：

```tsx
{/* ✓ 横スクロール許可エリアを明示的に隔離 */}
<div className="w-full overflow-x-auto overflow-y-hidden">
  <div className="flex gap-4 w-max">
    {/* カルーセルアイテム */}
  </div>
</div>
```



### ブレークポイント

- 切り替え基準: **`(min-width: 640px)`** = Tailwind の `sm` ブレークポイント
- 640px 未満: フレームなし (実機モバイルとみなす)
- 640px 以上: iPhone フレーム表示

### デバイス寸法

| Device | Width | Height | Radius | Bezel | Notch |
|---|---|---|---|---|---|
| iPhone 15 (default) | 390px | 844px | 55px | 12px | Dynamic Island |
| iPhone 15 Pro Max | 430px | 932px | 60px | 12px | Dynamic Island |
| Android Pixel | 412px | 915px | 38px | 10px | Punch hole |

### ステータスバー

- 現在時刻を `HH:MM` 形式で表示 (30秒ごとに更新)
- アイコン: 電波 / Wifi / バッテリー (lucide-react)
- `tabular-nums` で数字幅を固定し、表示の揺れを防ぐ

### ダイナミックアイランド / パンチホール

- iPhone 15 / Pro Max: ダイナミックアイランド (120×35px, 角丸full)
- Android Pixel: パンチホールカメラ (12×12px, 円形)
- どちらも z-30 で上層に固定

### ホームインジケータ

- 全デバイス共通で底部に表示 (140×5px, 半透明)
- `bg-foreground/40` でテーマ追随 (light は黒系、dark は白系)

### SSRハイドレーション対策

- 初回レンダー時は `mounted = false` でフレームなしレンダー
- `useEffect` 内で `setMounted(true)` してから判定
- これにより SSR と CSR の出力が一致し、hydration error を回避

---

## 動作テスト用ページ (`app/_dev/device-test/page.tsx`)

スキル投入後の動作確認に便利な簡易テストページ：

```tsx
"use client"
import { DeviceFrame } from "@/components/device-frame"
import { useState } from "react"

export default function DeviceTestPage() {
  const [device, setDevice] = useState<"iphone-15" | "iphone-15-pro-max" | "android-pixel">("iphone-15")

  return (
    <DeviceFrame device={device} alwaysShowFrame>
      <div className="p-6 space-y-4">
        <h1 className="text-2xl font-bold">デバイスフレーム確認</h1>
        <p className="text-sm text-muted-foreground">
          ステータスバー / ノッチ / ホームインジケータが正しく見えるか確認。
        </p>
        <div className="space-y-2">
          {(["iphone-15", "iphone-15-pro-max", "android-pixel"] as const).map((d) => (
            <button
              key={d}
              onClick={() => setDevice(d)}
              className="block w-full px-4 py-2 rounded-lg bg-primary text-primary-foreground"
            >
              {d}
            </button>
          ))}
        </div>
        {/* スクロール確認用ダミー */}
        {Array.from({ length: 20 }).map((_, i) => (
          <div key={i} className="p-4 rounded-lg bg-muted">
            <p>スクロールテストブロック {i + 1}</p>
          </div>
        ))}
      </div>
    </DeviceFrame>
  )
}
```

このページは本番リリース時に削除する。`app/_dev/` 配下に置くことで、build 時に意図的に分離できる構成。

---

## カスタマイズの典型例

### A. フレーム背景を変えたい

`app/globals.css` で：

```css
@media (min-width: 640px) {
  body {
    background: linear-gradient(135deg, hsl(var(--muted)) 0%, hsl(var(--background)) 100%);
  }
}
```

### B. 複数台並べてランディングページ風にしたい

`DeviceFrame` を外側コンテナで横並びにする：

```tsx
<div className="flex gap-8 justify-center items-center min-h-screen">
  <DeviceFrame alwaysShowFrame device="iphone-15">
    <ScreenA />
  </DeviceFrame>
  <DeviceFrame alwaysShowFrame device="iphone-15">
    <ScreenB />
  </DeviceFrame>
</div>
```

これはモバイルアプリの紹介LP用パターン。

### C. ステータスバーを消す

```tsx
<DeviceFrame showStatusBar={false}>
  {children}
</DeviceFrame>
```

### D. ダークモード時のフレーム色変化

すでに実装済み。`bg-zinc-900 dark:bg-zinc-950` で自動切り替わる。

---

## Anti-patterns

- ❌ **Dashboard やLP に適用する** → このスキルはモバイルアプリ専用。横に間延びしないコンテンツに使うと害になる
- ❌ **ステータスバー時刻を毎秒更新** → 30秒間隔で十分。毎秒だと re-render コストが増える
- ❌ **フレーム寸法をハードコード** → device 引数で切り替え可能にしておく
- ❌ **モバイル幅でも常にフレーム表示をデフォルトにする** → ユーザーが実機で開いているのに枠が出るのは違和感大。`alwaysShowFrame` はデモ用途のみ
- ❌ **`useEffect` の matchMedia をクリーンアップ忘れ** → ページ遷移で memory leak
- ❌ **status bar の時刻を SSR で確定する** → サーバーとクライアントで時刻がずれて hydration error。必ず Client Component 内で `useEffect` で確定
- ❌ **children 内で `w-screen` / `100vw` を使う** → PC でフレームを突き抜ける。`w-full` か `w-[var(--frame-width)]` を使う
- ❌ **children 内で `position: fixed` のモーダル** → ビューポート基準でフレーム外に被さる。`absolute inset-0` + 親 `relative` で対応
- ❌ **`viewportFit: "cover"` を入れずに `env(safe-area-inset-*)` を使う** → safe-area-inset がすべて 0 になり機能しない
- ❌ **実機で上下端まで使う UI で safe-area を考慮しない** → ノッチやホームインジケータと UI が重なる
- ❌ **横スクロールカルーセルをフレーム全体に流す** → 内側に閉じ込めるエリアを `overflow-x-auto` で明示する
- ❌ **モバイルアプリのヘッダーを `bg-background/95 backdrop-blur` で半透明にする** → スクロール時にKPI数字や画像が透けて Lorem ipsum 級のデモ感を作り出す。モバイルでは `bg-background` 完全不透明
- ❌ **StatusBar や sticky 要素を背景色なしで放置** → デフォルトで透明 = コンテンツが透ける事故。常に `bg-background` を明示
- ❌ **スクロールバーを表示したままモバイルアプリを作る** → モバイルアプリの UI ルールに反する。`globals.css` の `scrollbar-width: none` + `::-webkit-scrollbar { display: none }` を必ず入れる

---

## 設計思想原則との対応

### III.1 業務ツールでも洗練を捨てない

モバイルアプリを PC で開いたときの「中央寄せされたモバイルUI + 周りの空白」状態は、洗練の不在そのもの。このスキルはそれを「実機を見ている体験」に格上げする。

### III.3 リアリティが説得力を生む

ステータスバーに現在時刻が出る、ノッチ / ダイナミックアイランドがある、スクロールがちゃんと効く。これらは「これは実機で動く前提のアプリだ」というシグナルを発し続ける。Lorem ipsum 的レビュー体験を防ぐ。

### II.5 1つの入力から多くを生成する

`<DeviceFrame>` 1つラップするだけで、レスポンシブ判定 + フレーム描画 + ステータスバー + 各デバイスバリエーションがすべて自動で動く。利用側の入力は1〜2行で済む。

### II.6 統合パッケージとして設計する

「モバイルプレビュー」という概念を単一の `<DeviceFrame>` コンポーネントに集約。`components/mobile/StatusBar.tsx` `components/mobile/Notch.tsx` のように分散させない。
