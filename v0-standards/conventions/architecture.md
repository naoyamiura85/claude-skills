# Architecture & file templates

Detailed structure that MEMORY.md references.

## Full directory tree

```
app/
  api/{feature}/route.ts          # AI streaming endpoints (per ai-streaming-route skill)
  (dashboard)/{screen}/page.tsx   # Route group for sidebar nav
  (dashboard)/layout.tsx          # Sidebar + header shell
  layout.tsx                      # <html lang="ja"> + fonts + ThemeInjector
  page.tsx                        # redirect() to first dashboard route
  globals.css                     # Tailwind v4 CSS-first theme + DDS tokens
components/
  ui/                             # shadcn primitives — do not edit core files
  screens/                        # screen-level page components
  shared/                         # reusable composites
  charts/                         # recharts wrappers
  sidebar.tsx
  dashboard-header.tsx
  theme-injector.tsx              # client color injection
  theme-provider.tsx              # next-themes wrapper
hooks/
lib/
  utils.ts                        # cn() = twMerge(clsx(...))
  config/
    client.ts                     # client config (single or registry router)
    types.ts
    clients/                      # only for multi-client mode
  stores/                         # zustand
  data/                           # mock fixtures
  types/                          # shared types
  format.ts                       # number/date/currency helpers (format-helpers skill)
  encoding.ts                     # mojibake guards (mojibake-guard skill)
public/
middleware.ts                     # Basic Auth (skip on dev hosts)
.editorconfig                     # mojibake guard layer 1
next.config.mjs
postcss.config.mjs
tsconfig.json
components.json                   # shadcn config
```

## components.json (always exactly this)

```json
{
  "$schema": "https://ui.shadcn.com/schema.json",
  "style": "new-york",
  "rsc": true,
  "tsx": true,
  "tailwind": {
    "config": "",
    "css": "app/globals.css",
    "baseColor": "neutral",
    "cssVariables": true,
    "prefix": ""
  },
  "aliases": {
    "components": "@/components",
    "utils": "@/lib/utils",
    "ui": "@/components/ui",
    "lib": "@/lib",
    "hooks": "@/hooks"
  },
  "iconLibrary": "lucide"
}
```

## next.config.mjs (default)

```js
/** @type {import('next').NextConfig} */
const nextConfig = {
  typescript: { ignoreBuildErrors: true }, // v0 fast iteration
  images: {
    unoptimized: true,
    remotePatterns: [
      // add as needed
    ],
  },
}
export default nextConfig
```

## Basic Auth middleware (`middleware.ts`)

```ts
import { NextRequest, NextResponse } from "next/server"

const BASIC_AUTH_USER = process.env.BASIC_AUTH_USER ?? "<client>"
const BASIC_AUTH_PASS = process.env.BASIC_AUTH_PASS ?? "<client>"

const DEV_HOSTS = [
  "localhost", "127.0.0.1",
  "vusercontent.com", "v0.dev", "vfs.cloud", // v0 preview
  "vercel.app", "vercel-sandbox.com",         // Vercel preview
]

function isDev(host: string | null) {
  return !!host && DEV_HOSTS.some(h => host.includes(h))
}

export function middleware(req: NextRequest) {
  if (isDev(req.headers.get("host"))) return NextResponse.next()
  const auth = req.headers.get("authorization")
  if (auth?.startsWith("Basic ")) {
    try {
      const [u, p] = atob(auth.slice(6)).split(":")
      if (u === BASIC_AUTH_USER && p === BASIC_AUTH_PASS) return NextResponse.next()
    } catch {}
  }
  return new NextResponse("Authentication required", {
    status: 401,
    headers: { "WWW-Authenticate": 'Basic realm="Secure Area"' },
  })
}
```

The `DEV_HOSTS` whitelist is critical — without it, v0 preview / Vercel preview / localhost will all prompt for Basic Auth credentials and break the iteration loop.

## Import order (in every TS / TSX file)

1. React / Next
2. External libs
3. `@/components/ui/*`
4. `@/components/shared/*`, `@/components/screens/*`
5. `@/lib/*`
6. types (`@/lib/types`)

## Adding a new screen (full 5-step expansion)

1. **Route page** — `app/(dashboard)/<screen>/page.tsx`:
   ```tsx
   import { ScreenComponent } from "@/components/screens/<screen>"
   export default function Page() { return <ScreenComponent /> }
   ```

2. **Screen component** — `components/screens/<screen>.tsx`:
   ```tsx
   export function ScreenComponent() {
     return <div className="p-6 space-y-6">{/* ... */}</div>
   }
   ```

3. **Barrel export** — `components/screens/index.ts`:
   ```ts
   export { ScreenComponent } from "./<screen>"
   ```

4. **Sidebar entry** — add to `NAV_ITEMS` in `components/sidebar.tsx`:
   ```ts
   { id: "<screen>", href: "/<screen>", label: "画面名", icon: SomeIcon }
   ```

5. **Layout type union** — in `app/(dashboard)/layout.tsx`:
   - Add to the `Screen` union type
   - Add to the `breadcrumbs` map
   - Add to the `pathToScreen` map for active state
