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
proxy.ts                          # Basic Auth (Next 16; middleware.ts on Next 15 or earlier)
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

## Basic Auth proxy (`proxy.ts`)

Next.js 16 (our stack) calls this file `proxy.ts` (project root, or `src/proxy.ts` when using `src/`) and the exported function `proxy`. On Next.js 15 or earlier, put the same code in `middleware.ts` and rename the function to `middleware`; nothing else changes (it only uses Web-standard APIs, so it runs on both the Node.js and Edge runtimes).

```ts
import { NextResponse, type NextRequest } from "next/server";

/**
 * BASIC認証(複数のリポジトリで同じ形にそろえている共通の実装)
 *
 * - ID とパスワードは、環境変数 BASIC_AUTH_USER / BASIC_AUTH_PASS に置く。コードに既定値は持たない
 * - 設定があるとき: 画面も API も、すべてに BASIC認証をかける
 * - 設定がないとき: 手元の開発(next dev)ではかけない。Vercel の上と本番ビルドでは NOT_CONFIGURED のとおりに閉じる
 *   - "all": だれも入れない(クライアント向けデモの既定)
 *   - "api": 画面は通し、API だけ止める(画面を公開するもの。費用のかかる AI の呼び出しを、設定なしで外から叩けないようにする)
 * - Host や URL を見て認証を飛ばすことはしない(Host は送る側が自由に書けるうえ、本番も <project>.vercel.app で開ける)
 */
const NOT_CONFIGURED: "all" | "api" = "all";
const REALM = "app"; // プロジェクト名にしてよい
/** NOT_CONFIGURED が "api" のときに止める経路。route handler を /api の外に置いたら、ここに足す */
const API_PREFIXES = ["/api/"];

export async function proxy(request: NextRequest) {
  const user = process.env.BASIC_AUTH_USER;
  const password = process.env.BASIC_AUTH_PASS;
  if (!user || !password) return whenNotConfigured(request);
  if (await isAllowed(request.headers.get("authorization"), user, password)) return NextResponse.next();
  return new NextResponse("ID とパスワードが必要です", {
    status: 401,
    headers: { "WWW-Authenticate": `Basic realm="${REALM}", charset="UTF-8"` },
  });
}

function whenNotConfigured(request: NextRequest) {
  // 手元の開発だけ通す。Vercel の上(VERCEL がある)と本番ビルド(next build / next start)では閉じる
  if (!process.env.VERCEL && process.env.NODE_ENV !== "production") return NextResponse.next();
  if (NOT_CONFIGURED === "all" || isApi(request)) {
    return new NextResponse("BASIC認証の設定がありません", { status: 503 });
  }
  return NextResponse.next();
}

/** API(route handler)か Server Action への要求か。判定に迷う形の URL は API として扱う(閉じる側に倒す) */
function isApi(request: NextRequest): boolean {
  if (request.headers.has("next-action")) return true;
  let path: string;
  try {
    path = decodeURIComponent(request.nextUrl.pathname);
  } catch {
    return true;
  }
  path = path.replace(/\\/g, "/").replace(/\/{2,}/g, "/").toLowerCase();
  return API_PREFIXES.some((prefix) => path === prefix.slice(0, -1) || path.startsWith(prefix));
}

async function isAllowed(header: string | null, user: string, password: string): Promise<boolean> {
  if (!header || !/^basic /i.test(header)) return false;
  let decoded: string;
  try {
    const bytes = Uint8Array.from(atob(header.slice(6).trim()), (c) => c.charCodeAt(0));
    decoded = new TextDecoder("utf-8", { fatal: true }).decode(bytes);
  } catch {
    return false;
  }
  const i = decoded.indexOf(":");
  if (i < 0) return false;
  // 両方を必ず比べて、どちらが違ったかを時間の差で悟られないようにする
  const [okUser, okPassword] = await Promise.all([
    sameText(decoded.slice(0, i), user),
    sameText(decoded.slice(i + 1), password),
  ]);
  return okUser && okPassword;
}

/** SHA-256 にしてから、最後まで比べる(長さの違いも、途中で止めることによる時間の差も出さない) */
async function sameText(a: string, b: string): Promise<boolean> {
  const encoder = new TextEncoder();
  const [x, y] = await Promise.all([
    crypto.subtle.digest("SHA-256", encoder.encode(a)),
    crypto.subtle.digest("SHA-256", encoder.encode(b)),
  ]);
  const p = new Uint8Array(x);
  const q = new Uint8Array(y);
  let diff = 0;
  for (let k = 0; k < p.length; k++) diff |= p[k] ^ q[k];
  return diff === 0;
}

export const config = {
  // 次は、ID とパスワードを付けずに取りにくるので外す。/api は外さない
  // - /_next/static/: 画像を縮小する仕組みが、元の画像を内部で取りにくる(ファイル名に乱数が入っていて、画面を開けない人には URL がわからない)
  // - アイコンとマニフェスト: ブラウザが付けずに取りにくる(このプロジェクトに実際にあるものだけを書く)
  // 前方一致にはしない(/_next/static/ は末尾の / まで、アイコンは $ まで)。/_next/staticx のような実在しない経路が、認証なしで 404 の画面を返さないようにする
  matcher: ["/((?!_next/static/|(?:manifest\\.webmanifest|icon\\.svg|apple-icon\\.png|favicon\\.ico)$).*)"],
};
```

Rules (do not weaken them when adapting the template):

- **No default credentials** — not in code, comments, `.env.example`, or docs. `BASIC_AUTH_USER` / `BASIC_AUTH_PASS` come only from env vars.
- **Unset env vars fail closed.** On Vercel (`process.env.VERCEL` is set) or in a production build, the app returns 503 until both vars are set. Only local `next dev` passes without them. Set them in the Vercel project for **Production and Preview** (a different password for Preview is fine) and in v0's environment variables if the v0 preview shows 503.
- **Never skip auth by Host or URL** (no `DEV_HOSTS` / `host.includes("vercel.app")` whitelist). The Host header is client-controlled, and every production deployment is also reachable at `<project>.vercel.app`. Previews are gated the same way as production. If previews need a different gate (e.g. Vercel login for the team), use Vercel **Deployment Protection** — never a host check in code. The env vars are still required on Preview, or it returns 503.
- **Constant-time comparison** (SHA-256, then compare every byte). Never `===` on credentials. Passwords may contain `:` and non-ASCII characters.
- **matcher stays exact-match**: `_next/static/` up to the trailing `/`, icon files anchored with `$`. List only icon files that actually exist in the project. Do not exclude `/api` or `/_next/image`.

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
