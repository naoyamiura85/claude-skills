# Visual rules — DDS detailed specs

Reference: https://dds.d-demo.app/

The high-level rules in MEMORY.md are the contract. This file contains the detailed scales, templates, and component-specific behaviors.

> **絶対ルール — Dark theme は禁止（明示要求がない限り）**
>
> ユーザー入力に「ダーク」「dark」「黒基調」「ナイトモード」「dark mode」のいずれも含まれていない場合、`bg-zinc-900` / `bg-black` / `dark:` modifier を含む UI を作ってはいけない。サイドバー・ヘッダー・カードなど**どの要素も**例外なく light variant で構築する。

## Typography scale

Use these classes; do not invent sizes:

| Tier | Tailwind class | Pixel | Use |
|---|---|---|---|
| Large title | `text-[70px] font-bold leading-tight` | 70px | Hero / landing only |
| Title XL | `text-4xl font-bold` | 36px | Page title |
| Title L | `text-[28px] font-bold` | 28px | Section title |
| Title M | `text-2xl font-medium tracking-[0.03em]` | 24px | Card title |
| Title S | `text-[21px] font-bold` | 21px | Subsection |
| Body L | `text-lg font-medium tracking-[0.05em]` | 18px | Lead paragraph |
| Body M | `text-base` | 16px | Default body |
| Body S | `text-sm font-medium tracking-[0.03em]` | 14px | Dense lists / table cells |
| Caption | `text-xs font-medium` | 12px | Labels / metadata |
| Tiny | `text-[11px]` | 11px | Footnotes only |

## Font setup (`app/layout.tsx`)

```tsx
import type { Metadata, Viewport } from "next"
import { Zen_Kaku_Gothic_New, Inter } from "next/font/google"
import { Analytics } from "@vercel/analytics/react"
import { ThemeInjector } from "@/components/theme-injector"
import "./globals.css"

const zenKaku = Zen_Kaku_Gothic_New({
  subsets: ["latin"],
  weight: ["300", "400", "500", "700"],
  display: "swap",
  variable: "--font-zen-kaku",
})
const inter = Inter({
  subsets: ["latin"],
  weight: ["300", "400", "500", "600", "700"],
  display: "swap",
  variable: "--font-inter",
})

export const metadata: Metadata = { /* ... */ }
export const viewport: Viewport = {
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#ffffff" },
    { media: "(prefers-color-scheme: dark)", color: "#0a0a0a" },
  ],
  width: "device-width",
  initialScale: 1,
}

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ja" className={`${zenKaku.variable} ${inter.variable}`}>
      <body className="font-sans antialiased">
        <ThemeInjector />
        {children}
        <Analytics />
      </body>
    </html>
  )
}
```

In `app/globals.css`:

```css
body {
  font-family: var(--font-zen-kaku), var(--font-inter), "Hiragino Sans",
               "Hiragino Kaku Gothic ProN", "Yu Gothic", "Meiryo",
               system-ui, sans-serif;
}
```

Special case: **Orbitron** for digital / numeric displays only (KPI counters, time displays). Add a 3rd `next/font/google` import as `--font-orbitron`.

## Spacing scale (4px base, 8-multiple primary)

- Section gap: `gap-8` (32px) within sections, `gap-12` / `gap-16` between
- Card padding: `p-4` (compact) / `p-6` (standard) / `p-8` (spacious)
- Form: label `mb-2`, fields `space-y-4`
- Container: `max-w-4xl` for content, `max-w-2xl` for forms
- Grid in dashboards: `grid-cols-1 md:grid-cols-2 xl:grid-cols-3`

## Color tokens (light theme — dark mode adds `.dark` variant)

```css
:root {
  --background: 0 0% 100%;          /* #FFFFFF */
  --foreground: 240 10% 3.9%;       /* #1A1A1A */
  --muted: 240 4.8% 96%;            /* #FAFAFA */
  --muted-foreground: 240 3.8% 46%;
  --border: 240 5.9% 90%;           /* #E6E7E4 */
  --input: 240 5.9% 90%;
  --ring: 240 5.9% 10%;
  --radius: 0.5rem;

  /* Brand — set per project via ThemeInjector */
  --primary: <oklch L C H>;
  --primary-foreground: 0 0% 98%;

  /* Semantic — fixed across all clients */
  --success: 142 71% 45%;           /* #22C55E */
  --warning: 38 92% 50%;             /* #F59E0B */
  --destructive: 0 84% 60%;          /* #EF4444 */
  --info: 217 91% 60%;               /* #3B82F6 */

  /* Charts */
  --chart-1: var(--primary);
  --chart-2: 217 91% 60%;            /* blue */
  --chart-3: 142 71% 45%;            /* green */
  --chart-4: 38 92% 50%;             /* amber */
  --chart-5: 263 70% 65%;            /* violet */

  /* Sidebar */
  --sidebar-background: 0 0% 100%;
  --sidebar-foreground: 240 10% 3.9%;
  --sidebar-border: 240 5.9% 90%;
  --sidebar-accent: 240 4.8% 96%;
}
```

## Component-specific rules

### Sticky header

**デフォルトは完全不透明** (`bg-background`)。透過 + blur はモバイルアプリでKPIや画像が透ける事故を起こす。

```tsx
{/* デフォルト: 完全不透明 — モバイル / Dashboard / LP 全てでこれが安全 */}
<header className="h-14 border-b bg-background sticky top-0 z-50">
  {/* ... */}
</header>
```

PC ダッシュボードで「現代的な透過感」を出したい場合のみ、明示的に opt-in：

```tsx
{/* PC dashboard 限定: 半透明 + blur (モバイルアプリでは使わない) */}
<header className="h-14 border-b bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60 sticky top-0 z-50">
  {/* ... */}
</header>
```

**モバイルアプリでは絶対に半透明版を使わない**（`device-frame-preview` スキルの不透明ルール参照）。

### Sidebar (必読 — 飛び出し・共スクロール禁止)

#### ポジショニング (最重要)

- **`fixed left-0 top-0 h-screen w-64`** または **`sticky top-0 h-screen`** で必ず viewport に固定する
- **メインコンテンツと一緒にスクロールしてはいけない**。これは v0 が頻繁にやらかすミス
- メインコンテンツ側は `lg:pl-64`（または sidebar 幅に応じた左padding）で逃げる

#### スクロール

- サイドバー内部の項目数が画面高さを超えるなら、サイドバー**内部**で `overflow-y-auto` する
- 下部の「通知 / 設定 / ユーザー情報」リンクは `mt-auto` で常に下端固定
- 構造例:
  ```tsx
  <aside className="fixed left-0 top-0 h-screen w-64 border-r bg-background flex flex-col">
    <div className="p-4 border-b">{/* Logo */}</div>
    <nav className="flex-1 overflow-y-auto p-2">{/* NAV_ITEMS */}</nav>
    <div className="mt-auto p-4 border-t">{/* Notifications, Settings */}</div>
  </aside>
  ```

#### テーマ

- **Light theme: `bg-background` / `text-foreground` / `border-border` で構成する**
- **`bg-zinc-900` / `bg-black` / dark 系の背景は禁止**（ユーザーが明示要求した場合のみ可）
- 「サイドバーは黒くしないとプロっぽくない」は誤解。DDS の標準は light サイドバー
- アクティブ項目: `bg-accent text-accent-foreground` または `bg-primary/10 text-primary`

#### その他

- Collapsible state は localStorage ではなく Cookie か React state（hydration mismatch 回避）
- `NAV_ITEMS` は module scope const で memoization
- アクティブ状態は `usePathname()` + `pathToScreen` map
- ロゴ画像がない場合: `h-8 w-8 rounded-lg bg-primary` + 内側に initial（`text-primary-foreground font-bold text-sm`）

### Charts

- Recharts containers: `min-h-[280px]`, typically 320–400px in dashboard cards
- Wrap in `<ResponsiveContainer>` always
- Use `formatCompactJP` for axis labels (saves horizontal space)
- Tooltip uses semantic shadcn card styling

### Tables

- `overflow-x-auto` on `md` breakpoint and below
- Numeric columns: right-aligned + `tabular-nums` class
- Header rows: `text-sm font-medium text-muted-foreground`
- Zebra striping: avoid by default; use border-bottom only

## What to avoid

- Heavy gradients (`bg-gradient-to-br from-X via-Y to-Z`)
- Decorative blobs / floating circles / animated background patterns
- Glassmorphism (`backdrop-blur` outside of sticky headers)
- Stock-photo-style illustrations
- Emoji in production UI (unless explicitly requested)
- Arbitrary spacing values like `p-[13px]`
