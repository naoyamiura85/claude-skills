---
name: multi-client-dashboard
description: 複数クライアント向けに同一コードベースから N 案件を展開するダッシュボードを立ち上げるスキル。1コードベース×N Vercelデプロイ × NEXT_PUBLIC_CLIENT_ID 切替の構造。app/(dashboard)ルートグループ、サイドバー、ヘッダー、ThemeInjector、lib/config/clients/{id}.tsレジストリ、middleware.tsのBasic Auth、shadcn/ui v4 + DDS準拠のglobals.cssまで一括で構築する。「マルチクライアント」「マルチテナント」「クライアント別デモを増やす」「2社目を追加」「複数案件展開」「クライアント横展開」のキーワードで起動する。**単一クライアント案件には使わない** — その場合はMEMORY.mdの単純構造に従う。
---

# Multi-Client Dashboard Scaffold

This is the architecture for shipping N branded deployments from one codebase.

**Do not use this skill for one-off / single-client projects.** Those follow MEMORY.md's simpler pattern: a single `clientConfig` constant, no registry, no env-var routing.

## When to use

- 2+ deployments planned from the same codebase (different Vercel projects, different `NEXT_PUBLIC_CLIENT_ID`)
- The user explicitly asks for "multi-client", "マルチクライアント", "クライアント別デモ"
- Adding a 2nd/3rd client to an existing single-client codebase (refactor case)

## When NOT to use

- One client, one demo, no plan to extend → use the simpler single-client pattern (single `clientConfig`, no registry)
- Internal tools or non-client-facing features
- Marketing / landing pages

## Inputs to clarify (ask only if missing — one short question max each)

1. Client name (display name — Latin + Japanese)
2. Client primary color in hex or "use existing X config"
3. Initial set of screens (defaults appropriate to the dashboard's domain — analytics overview, segmentation, product/asset analysis, planning workspace, etc.)

## Architecture

```
NEXT_PUBLIC_CLIENT_ID
        ↓
lib/config/client.ts (router)
        ↓
lib/config/clients/<id>.ts → clientConfig
        ↓
ThemeInjector → <style> overrides --primary + --color-primary with !important
Sidebar → filters NAV_ITEMS via isScreenEnabled()
Each screen → reads clientConfig.brand / .terminology / .competitors
```

## Files to create / verify

### `lib/config/types.ts`

Define `ClientConfig` with these fields:

```ts
export interface ClientConfig {
  brand: {
    name: string          // English display name
    nameJa: string        // Japanese display name
    shortName: string     // 2-3 char abbreviation, used for logo initial
    appName: string       // App-level title shown in header
    appDescription: string
    logo: string | null   // null = initial box with shortName on primary color
  }
  theme: {
    primaryHue: number       // 0-360
    primaryChroma: number    // 0-0.4 typically 0.20-0.22
    primaryLightness: number // light mode L
    darkPrimaryLightness: number
  }
  products: { featured: string[] }
  competitors: {
    primary: Competitor[]
    secondary: Competitor[]
  }
  enabledScreens: Record<ScreenId, boolean>
  regions: string[]
  defaultRegion: string
  terminology?: Partial<Record<TermKey, string>>
  developmentParts?: DevelopmentPart[]
  threadWorkspaces?: ThreadWorkspace[]
}

export interface Competitor {
  id: string
  name: string
  nameJa: string
  color: string  // hex for chart legends
}
```

### `lib/config/clients/_template.ts`

The boilerplate every new client copies. Inline comments explaining each field.

### `lib/config/clients/<client>.ts`

One file per client. The first config doubles as the reference defaults — use sensible neutral values that other clients can diverge from.

### `lib/config/client.ts` (router)

```ts
import type { ClientConfig } from "./types"
import { defaultConfig } from "./clients/default"
// import { <client>Config } from "./clients/<client>"

const CLIENT_REGISTRY: Record<string, ClientConfig> = {
  default: defaultConfig,
  // <client>: <client>Config,
}

function getClientId(): string {
  return process.env.NEXT_PUBLIC_CLIENT_ID || "default"
}

function resolveConfig(): ClientConfig {
  const id = getClientId()
  const cfg = CLIENT_REGISTRY[id]
  if (!cfg) {
    console.warn(`[ClientConfig] Unknown CLIENT_ID "${id}". Falling back to "default".`)
    return CLIENT_REGISTRY.default
  }
  return cfg
}

export const clientConfig: ClientConfig = resolveConfig()
export const currentClientId: string = getClientId()
export function isScreenEnabled(id: string) { return !!clientConfig.enabledScreens[id as keyof typeof clientConfig.enabledScreens] }
export function getAllCompetitors() { return [...clientConfig.competitors.primary, ...clientConfig.competitors.secondary] }
```

### `components/theme-injector.tsx` (Server Component)

Reads `clientConfig.theme`, computes light + dark `oklch(L C H)` values, emits a `<style>` block that overrides **both** `--primary` and `--color-primary` (and supporting tokens) with `!important`.

Critical: if you only override `--primary`, Tailwind v4's `@theme inline` won't update at runtime because it resolves at build time. You must also override `--color-primary` for utility classes like `bg-primary` to actually use the client color. Use `!important` to win against globals.css and the build-time `@theme` declarations.

Skip rendering the `<style>` block if the values match the default config (avoid unnecessary CSS).

### `app/layout.tsx`

Per the MEMORY.md root layout template, but include `<ThemeInjector />` before `{children}`.

### `app/(dashboard)/layout.tsx`

- Sidebar + sticky header shell
- Defines `Screen` union type for the dashboard's screens (e.g., `"overview" | "analysis" | "..."`)
- Defines `breadcrumbs: Record<Screen, string[]>` map
- Defines `pathToScreen: Record<string, Screen>` for active state

### `components/sidebar.tsx`

- `"use client"`
- `NAV_ITEMS` constant at module scope (cached, prevents re-renders)
- Each item: `{ id, href, label, labelEn?, icon, tasks? }`
- Filter via `NAV_ITEMS.filter(item => isScreenEnabled(item.id))`
- Use `usePathname()` for active state
- Collapsible with persistent state (memo + useMemo for items)
- Logo block: 32x32 rounded-lg using `--primary`

### `app/page.tsx`

```tsx
import { redirect } from "next/navigation"
export default function Home() { redirect("/<first-screen>") }
```

### `app/globals.css`

Tailwind v4 + DDS tokens. Include light root, `.dark` variant, `--sidebar*` tokens, `--chart-1..5`. Follow the DDS color values defined in MEMORY.md.

### `proxy.ts`

Basic Auth per the template in `conventions/architecture.md` (`middleware.ts` on Next.js 15 or earlier). Username/password from env vars only — no default credentials, no dev-host whitelist; returns 503 on Vercel while they are unset.

### Config files

- `next.config.mjs` (per MEMORY.md)
- `postcss.config.mjs` (`@tailwindcss/postcss`)
- `components.json` (exact shadcn config from MEMORY.md)
- `tsconfig.json` (Next.js standard)
- `.editorconfig` (UTF-8 + LF mojibake guard)

## Conventions

- New screen = the 5-step flow from MEMORY.md
- `enabledScreens` flag in client config can hide screens without code changes
- Per-client mock data lives in `lib/data/<feature>.ts` and reads `clientConfig` for branding
- Never hardcode brand strings in screens — go through `clientConfig.brand.*` and `clientConfig.terminology.*`

## Vercel deployment per client

1. Create separate Vercel project per client deployment
2. Connect the same GitHub repo to all of them
3. Set `NEXT_PUBLIC_CLIENT_ID=<id>` in env vars per project
4. Set `BASIC_AUTH_USER` and `BASIC_AUTH_PASS` per client

## Anti-patterns

- Do not duplicate the codebase per client — always go through the config registry
- Do not import from a client config file directly — always go through `lib/config/client.ts`
- Do not hardcode `oklch(...)` brand colors in components — read `--primary`
- Do not edit shadcn `components/ui/*` core files — extend with wrappers in `components/shared/`
- Do not skip `ThemeInjector` for "default" client — leave it in but have it return `null` when values match defaults

## Reference values

- Default initial `ClientConfig.theme` (a neutral starting point that subsequent clients diverge from):
  - `primaryHue: 25, primaryChroma: 0.22, primaryLightness: 0.45, darkPrimaryLightness: 0.58` — warm red-orange. Adjust per the first actual client's brand color
- Common chart palette additions: `#3B82F6 #22C55E #F59E0B #8B5CF6` (chart-2..5)
