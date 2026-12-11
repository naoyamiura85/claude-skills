# Environment variables

The high-level naming rules are in MEMORY.md. This file holds the standard variable table and validation patterns.

## Standard variable table

| Variable | Purpose | Visibility |
|---|---|---|
| `NEXT_PUBLIC_CLIENT_ID` | Active client ID for multi-client deployments | Browser-exposed |
| `NEXT_PUBLIC_APP_VERSION` | Build / version display in footer (optional) | Browser-exposed |
| `BASIC_AUTH_USER` | Basic Auth username (`proxy.ts`) | Server-only |
| `BASIC_AUTH_PASS` | Basic Auth password (`proxy.ts`) | Server-only |
| `AI_GATEWAY_API_KEY` | Vercel AI Gateway primary | Server-only |
| `OPENAI_API_KEY` | Direct OpenAI fallback | Server-only |
| `ANTHROPIC_API_KEY` | Direct Anthropic fallback | Server-only |
| `GOOGLE_API_KEY` | Direct Google fallback | Server-only |
| `DATABASE_URL` | Postgres connection string (Neon) | Server-only |
| `BLOB_READ_WRITE_TOKEN` | Vercel Blob storage | Server-only |
| `KV_REST_API_URL` | Vercel KV endpoint | Server-only |
| `KV_REST_API_TOKEN` | Vercel KV token | Server-only |

## Required files

### `.env.example` (committed)

The single source of truth for "what env vars does this app need". Always include:

- All required variables with **dummy values** (no real secrets)
- Inline comment for each describing purpose + format
- Group related vars together (Auth, AI, DB, Storage)

Example:

```
# ===== Multi-client deployment =====
# Set per Vercel project. Determines which lib/config/clients/<id>.ts is loaded.
NEXT_PUBLIC_CLIENT_ID=default

# ===== Basic Auth (client demo gating) =====
# REQUIRED on Vercel (Production and Preview): proxy.ts returns 503 while either is empty.
# Leave empty here. Set a per-deployment user and a long random password in the Vercel dashboard
# (e.g. `openssl rand -base64 24`). Never commit real values or reuse a sample value.
BASIC_AUTH_USER=
BASIC_AUTH_PASS=

# ===== AI =====
# Vercel AI Gateway — preferred. https://vercel.com/dashboard
AI_GATEWAY_API_KEY=

# Direct provider fallbacks (only if Gateway is unavailable)
OPENAI_API_KEY=
ANTHROPIC_API_KEY=
GOOGLE_API_KEY=

# ===== Database (only if using Postgres) =====
# Neon — https://console.neon.tech
DATABASE_URL=postgresql://user:pass@host/db?sslmode=require
```

### `.env.local` (gitignored)

Local development. Never commit. Vercel deployments use the Vercel dashboard env vars instead.

## Validation at startup

For server-only critical vars, validate presence at module load time. Don't let the app boot in a broken state silently.

### Pattern: per-feature env access

```ts
// lib/env.ts (or co-locate per feature)
function required(name: string): string {
  const value = process.env[name]
  if (!value) {
    throw new Error(`Missing required env var: ${name}. See .env.example.`)
  }
  return value
}

export const env = {
  databaseUrl: required("DATABASE_URL"),
  basicAuthUser: required("BASIC_AUTH_USER"),
  basicAuthPass: required("BASIC_AUTH_PASS"),
}
```

### Optional: `zod`-based env validation

For projects with more complex env setups, use `zod` to validate types and shapes at startup:

```ts
import { z } from "zod"

const envSchema = z.object({
  NEXT_PUBLIC_CLIENT_ID: z.string().default("default"),
  BASIC_AUTH_USER: z.string().min(1),
  BASIC_AUTH_PASS: z.string().min(1),
  AI_GATEWAY_API_KEY: z.string().min(1),
  DATABASE_URL: z.string().url().optional(),
})

export const env = envSchema.parse(process.env)
```

This catches typos and wrong shapes (e.g., `DATABASE_URL` set to something that isn't a URL) at boot, not runtime.

## Per-environment differences

Vercel has 3 environments — set vars carefully:

| Environment | When | Typical differences |
|---|---|---|
| Development | local `pnpm dev` | Use `.env.local`. Lower-rate API keys OK |
| Preview | PR deploys | Real API keys (limited tier), separate `BASIC_AUTH_PASS` |
| Production | `main` branch | Production API keys, production DB, real `BASIC_AUTH_PASS` |

Document the differences in `docs/03-deployment.md` so they don't get lost.

## Anti-patterns

- Don't put secrets in `NEXT_PUBLIC_*` vars — they're shipped to the browser
- Don't read `process.env.X` directly throughout the codebase. Centralize in `lib/env.ts`
- Don't silently fall back to defaults for security-critical vars (auth, DB). Throw
- Don't commit `.env.local` — even with placeholder values it confuses the precedence chain
