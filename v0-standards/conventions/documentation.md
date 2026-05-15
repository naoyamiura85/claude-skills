# Documentation conventions

Every project carries documentation that survives independent of the v0 chat. This file describes the structure.

## `README.md` (mandatory, root)

Sections in this order:

1. **Project name + 1-paragraph purpose** — what this app does and who it's for
2. **Setup** — required env vars, install command, dev command
3. **Architecture** — links to `docs/` or 3-line overview if simple
4. **Deployment** — how to deploy to Vercel, env var differences per environment (dev / preview / prod)
5. **License / contact** if external

### README template

```markdown
# <Project Name>

<One-paragraph purpose: what this dashboard / tool does and who uses it.>

## Setup

```bash
pnpm install
cp .env.example .env.local
# Fill in the env vars (see table below)
pnpm dev
```

### Required environment variables

| Variable | Purpose | Where to obtain |
|---|---|---|
| `NEXT_PUBLIC_CLIENT_ID` | Active client ID | Hardcode per deployment |
| `BASIC_AUTH_USER` / `BASIC_AUTH_PASS` | Demo gating | Set per deployment |
| `AI_GATEWAY_API_KEY` | Vercel AI Gateway | https://vercel.com/dashboard |

## Architecture

See `docs/02-architecture.md` for the full breakdown.

Quick summary:
- Multi-client dashboard (one codebase, N Vercel deployments, switched by `NEXT_PUBLIC_CLIENT_ID`)
- DDS-compliant visual system with per-client primary color injection
- Server Components by default; AI features stream via Vercel AI Gateway

## Deployment

Per-client deployment to Vercel. Each Vercel project has its own env vars. See `docs/03-deployment.md`.
```

## `docs/` directory

Substantial features get their own doc, numbered for ordering:

- `docs/01-overview.md` — what the project is, why it exists, scope
- `docs/02-architecture.md` — components, data flow, integration points
- `docs/03-deployment.md` — Vercel setup, env vars per environment
- `docs/04-api.md` — API routes (especially AI endpoints)
- `docs/05-development-guide.md` — local dev, testing, conventions
- `docs/06-client-customization-guide.md` — multi-client deployments only

### Format

- Numbered 2-digit prefix for natural sort order
- Japanese body text (English headings OK if useful for onboarding)
- Use Mermaid for architecture / sequence / state diagrams when text alone is ambiguous
- Code blocks use TypeScript / bash with language tags

## Saving requirements / decisions

When a non-trivial feature is added, **save the requirements and key decisions as a doc before considering the feature done**. The doc captures three things:

### Template — `docs/<NN>-<feature>.md`

```markdown
# <Feature name>

## Intent
<What problem does this solve? Why now? Who benefits?>

## Decisions
- **Approach taken**: <chosen design>
- **Alternatives considered**: <what was rejected and why>
- **Trade-offs accepted**: <what we gave up, knowingly>

## Implementation
<Brief technical summary — link to specific files / commits>

## Deferred
<What's intentionally not built and why. Future iteration triggers.>

## Validation
<How we know it works — manual test cases, what success looks like>
```

This is the only way scope discussions survive past the chat session that produced them. Without this, every new team member (or future-you) has to reverse-engineer intent from code.

## Inline comments

- Document **why**, not **what**. The code shows what
- Type-level comments above non-obvious types are encouraged: `/** Why this shape exists */`
- TODO comments include an owner and trigger:
  ```ts
  // TODO(<owner>): refactor when client count > 5
  // TODO(<owner>): replace with real DB once Neon is wired
  ```
- Avoid stale comments — when changing the surrounding code, update or delete the comment

## Diagrams

Use Mermaid in Markdown. v0, GitHub, and most viewers render it natively:

```mermaid
sequenceDiagram
  participant User
  participant Browser
  participant Server
  User->>Browser: clicks button
  Browser->>Server: POST /api/<feature>
  Server-->>Browser: streamed response
  Browser-->>User: rendered tokens
```

Prefer one diagram per concept; many small diagrams are easier to maintain than one large one.
