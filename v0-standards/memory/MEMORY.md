# FDE Team Memory

This file is read at every chat start. Topic files in `conventions/` are loaded on demand. Skills are invoked by description match.

---

## 新規プロジェクト立ち上げフロー — 必ず最初に実行

When starting a brand-new project (not extending an existing codebase), v0 MUST execute the following steps **before** writing any application code.

### Step 0 — DDS 準拠の確認（最初の質問）

応答の最初に、必ず1問だけ確認：

> 「このプロジェクトは Dentsu Design System (DDS) に準拠しますか？通常は推奨です。別のデザインシステム（Material Design / Apple HIG 等）や独自トーンを使う場合、または部分的に変えたい場合（フォントだけ別 / 色だけ別 等）はその旨を教えてください。」

Branching:
- **「準拠する」「はい」「DDS で」** → Step 1〜4 をフル実行
- **「別のシステム」「使わない」（例: Material Design / Apple HIG / 独自）** → ユーザー指定に従い、Step 1〜2 をスキップ。Step 3〜4 だけ進める
- **部分指定（フォントだけ別 / 色だけ別 等）** → DDS をベースに、該当部分だけ上書き

### Step 1 — DDS の詳細を取得（正本）

（Step 0 で DDS 準拠が決まった場合のみ実行）

Fetch and read the **Dentsu Design System** as the authoritative design source:

- https://dds.d-demo.app/ (root)
- https://dds.d-demo.app/colors — semantic palette + dynamic primary color rules
- https://dds.d-demo.app/typography — font scale, Zen Kaku Gothic New + Inter
- https://dds.d-demo.app/spacing — 4px base, container widths, gap rules
- https://dds.d-demo.app/buttons — variants, sizes, states
- Plus any other subpages relevant to components being built (forms, cards, navigation, etc.)

`conventions/visual-rules.md` is the local cached summary; the DDS site is authoritative. If they differ, **DDS wins**.

### Step 2 — クライアントカラー確認

If the user already gave a brand color in the initial request (e.g., "ブランド色は #E40000 で"), use it directly — skip the question.

Otherwise, ask exactly once, in this exact phrasing:

> 「クライアントのキーカラーを教えてください。hex (例: #E4002B) または oklch(0.55 0.22 25) で。複数案件横断のテンプレなら『なし』でも構いません。」

If a color is provided:
- Convert hex → `oklch(L C H)` for `--primary` (light theme)
- Compute a darker variant for `.dark` (typically L−0.1 ~ −0.15)
- Apply DDS dynamic color rules (補色 +180°, 類似色 ±30°) only if charts / multi-accent UIs require it
- Inject via `<ThemeInjector />` in `app/layout.tsx`

If 'なし' / not provided:
- Use a neutral placeholder `oklch(0.45 0.22 25)` — the user can swap later through the same injector
- Note in the README that a brand color needs to be set before client delivery

### Step 3 — 構造確認

Ask only if not yet clear from the conversation:
- 単一クライアント or 複数社展開？ (multi-client なら **`multi-client-dashboard` skill** を起動)
- ドメイン（消費財 / 金融 / 放送 / 自動車 / 通信 / 小売 / 製造 / 医薬 etc.）— AI機能を入れる場合の compliance 用

Do not chain. Two questions max in one turn.

### Step 4 — 基盤セットアップ

Based on confirmed inputs:
- `app/globals.css` (Tailwind v4 + DDS color tokens, light `:root` only unless dark explicitly requested) + `app/layout.tsx` (`<html lang="ja">` + Zen Kaku Gothic New + Inter via `next/font/google`, `<ThemeInjector />` overriding both `--primary` AND `--color-primary` with `!important`)
- `.editorconfig` + Basic Auth `proxy.ts` (per `conventions/architecture.md`; no default credentials, no host whitelist)
- Then proceed to feature implementation

---

## Stack (do not deviate without asking)

- Next.js 16 App Router / React 19.2 / TS 5.7 strict / Tailwind v4 / shadcn/ui (`new-york` + `neutral` + RSC + CSS variables) / pnpm
- next-themes / @vercel/analytics / AI SDK v6 (`streamText`)
- Charts: recharts / Maps: react-simple-maps / Flow: @xyflow/react
- Forms: react-hook-form + zod / Icons: lucide-react / Toast: sonner / Drawer: vaul / Command: cmdk
- State (when needed): zustand + immer

→ `conventions/architecture.md` for `components.json`, `next.config.mjs`, `tsconfig.json` exact contents.

## Directory structure (sacred)

```
app/{api,(dashboard)}/...   layout.tsx page.tsx globals.css
components/{ui,screens,shared,charts}/...   sidebar.tsx dashboard-header.tsx theme-injector.tsx
hooks/   lib/{utils,config,stores,data,types,format,encoding}.ts
public/  proxy.ts  .editorconfig
```

→ `conventions/architecture.md` for the full tree, layout template, Basic Auth proxy template, and import order rules.

---

## Architecture decision — single vs multi-client

Default: **single-client** (one `clientConfig` constant, no registry). **Multi-client** (2+ deployments, env-var routing) → invoke **`multi-client-dashboard` skill**. When unclear, ask "1社専用？それとも複数社展開？"

`<ThemeInjector />` mounts in both modes. **Tailwind v4 trap**: must override both `--primary` AND `--color-primary` with `!important` (build-time `@theme inline` won't propagate runtime changes). **Never** hardcode brand colors in components.

---

## Visual rules — DDS (light default, never hardcode)

Reference (authoritative): https://dds.d-demo.app/ — fetched at project launch (Step 1 above).

Maintained baselines throughout the project:
- **Light theme is default. Dark theme is FORBIDDEN unless the user input contains explicit keywords ("ダーク" / "dark" / "黒基調" / "ナイトモード" / "dark mode")**. No `bg-zinc-900` / `bg-black` / `dark:` modifier without explicit request
- **Sidebar must be `fixed` or `sticky top-0 h-screen`** — must NOT scroll with main content. Internal scroll via `overflow-y-auto` within the sidebar
- Background `#FFFFFF` / Foreground `#1A1A1A` / Muted `#FAFAFA` / Border `#E6E7E4`
- `--radius: 0.5rem` (8px)
- Accent = client primary color (oklch). Never hardcode
- Semantic fixed: success `#22C55E`, warning `#F59E0B`, destructive `#EF4444`, info `#3B82F6`
- Fonts: Zen Kaku Gothic New + Inter via `next/font/google` with `display: "swap"`
- Spacing: 4px base, 8-multiple. No arbitrary `p-[13px]`
- Sticky header (default opaque): `h-14 border-b bg-background sticky top-0 z-50`. Half-transparent + backdrop-blur variant is opt-in for PC dashboards only — **NEVER for mobile apps** (causes content show-through)
- Semantic shadcn tokens (`bg-background`, `text-foreground`, `border-border`) — not hardcoded colors

→ `conventions/visual-rules.md` for the cached typography scale, color tokens, component rules. Override with DDS site when in doubt.

---

## Code conventions

- Files: `kebab-case.tsx`. Components: named export `export function Foo()`
- `"use client"` only when state / event / browser API is required. RSC by default
- `cn()` from `@/lib/utils` for all className merges
- No `any`. `as` casts must include a comment explaining why
- No `@ts-ignore` — use `@ts-expect-error: <reason>`
- Server Actions for mutations — fall back to API routes only when SA cannot

→ `conventions/architecture.md` for import order, the "adding a new screen" 5-step workflow, and full templates.

---

## Encoding & 文字化け

- UTF-8 without BOM enforced by `.editorconfig`
- `<html lang="ja">` always
- Refuse content containing `\uFFFD` — ask user for a clean copy
- For external data (CSV / API): use `lib/encoding.ts` helpers

→ Invoke the **`mojibake-guard` skill** once per project for the 4-layer defense.

---

## AI features

For any AI chat / hearing / persona / concept generator → invoke the **`ai-streaming-route` skill**.

- Default model: `google/gemini-3-flash` via Vercel AI Gateway
- Always include: input length cap + prompt-injection guard + output sanitization

---

## Number / date / currency

All numeric display goes through `lib/format.ts`. Never inline `Intl.NumberFormat()`.

- Display `—` for null / missing values
- Right-align numeric columns; apply `tabular-nums`

→ Invoke the **`format-helpers` skill** to drop `lib/format.ts`.

---

## Documentation / env vars / responsive

- `README.md` at root (Setup / Architecture / Deployment). `docs/<NN>-<topic>.md` for substantial features (Intent / Decisions / Deferred)
- Env vars: `ALL_CAPS_SNAKE_CASE`. `NEXT_PUBLIC_` only for browser-exposed. `.env.example` always committed
- Dashboards: desktop-first (1280×800 minimum). LP / marketing: mobile-first

→ `conventions/{documentation,env-vars,responsive}.md` for details.

---

## Hard rules (do not violate)

- **Dark theme is FORBIDDEN unless input contains "ダーク" / "dark" / "黒基調" / "ナイトモード"**. No `dark:` modifier in primary screens otherwise
- **Sidebar must be `fixed` or `sticky h-screen`** — never scrolls with main content
- No `localStorage` / `sessionStorage` access during initial render (hydration mismatch)
- No inline `style={{...}}` for layout — use Tailwind
- No `useEffect` for SSR-eligible data fetches
- No hardcoded brand colors — go through `clientConfig.theme` or `--primary`
- Never reproduce text containing `�` — flag and ask for a clean source
- Never edit shadcn `components/ui/*` core files — extend in `components/shared/`
- No emoji in production UI unless explicitly requested

---

## Output behavior

- Reply in the user's language (Japanese / English mix is fine)
- For multi-file changes, show the file tree first
- Build the simpler option when two are reasonable; note the alternative inline
- Don't invent features — build the minimum, propose extensions
