---
name: mojibake-guard
description: プロジェクトに「文字化け（mojibake / `�` / U+FFFD）を仕組みで防ぐ」4層防御を導入するスキル。エディタ層（.editorconfig）、コミット層（Husky + lint-staged + ESLintカスタムルール）、CI層（GitHub Actions）、ランタイム層（lib/encoding.ts — Shift_JIS自動変換 / 文字列検証 / NFC正規化）を一括セットアップする。新規プロジェクトの初期化時、または既存プロジェクトに文字化け対策を後付けで入れたい時に使う。「文字化け対策」「mojibake」「エンコーディング」「UTF-8強制」「文字化け防止」「Shift_JIS変換」「U+FFFD」「文字化けチェック」「encoding guard」「事故防止」のキーワードで起動する。
---

# Mojibake Guard

Implements a 4-layer defense against `�` (U+FFFD REPLACEMENT CHARACTER) and broken Japanese text. Each layer catches what the previous layer missed.

| Layer | Mechanism | When it fires |
|---|---|---|
| 1. Editor | `.editorconfig` | On every file save |
| 2. Commit | Husky + lint-staged + ESLint custom rule | On `git commit` |
| 3. CI | GitHub Actions | On push / PR |
| 4. Runtime | `lib/encoding.ts` | When the app reads / receives external data |

## When to use

- Starting a new project — invoke this once during scaffolding
- Adding mojibake protection to an existing project that doesn't have it
- After a near-miss where a `�` slipped into committed code
- Before importing a CSV / Excel / external data feed that may not be UTF-8

## Inputs to clarify

None usually. Just confirm the project uses pnpm + ESLint v9 flat config (our default) before starting.

---

## Layer 1 — Editor (`.editorconfig`)

Force UTF-8 + LF on every save in any editor that respects EditorConfig (VS Code, Cursor, JetBrains all do).

`.editorconfig` at the project root:

```ini
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 2

[*.md]
trim_trailing_whitespace = false

[Makefile]
indent_style = tab
```

---

## Layer 2 — Commit-time

Three pieces: Husky pre-commit hook, lint-staged to scope checks to changed files, and a custom ESLint rule that fails on `\uFFFD` in source.

### Install

```bash
pnpm add -D husky lint-staged eslint-plugin-local-rules
pnpm exec husky init
```

### `.husky/pre-commit`

Replace the auto-generated content with:

```bash
pnpm exec lint-staged
```

### `package.json` additions

Add to `scripts`:

```json
{
  "check:encoding": "node --import tsx scripts/check-encoding.ts",
  "lint": "eslint ."
}
```

Add `lint-staged` config (top-level):

```json
{
  "lint-staged": {
    "*.{ts,tsx,js,jsx,mjs,cjs}": [
      "eslint --max-warnings=0"
    ],
    "*.{md,mdx,css,json,yml,yaml,html,svg,csv,tsv}": [
      "node --import tsx scripts/check-encoding.ts"
    ]
  }
}
```

The split is intentional: ESLint already lints `.ts`/`.tsx`, so we ride on it for code files and only invoke the standalone script for non-JS files that ESLint doesn't see.

### `eslint-local-rules/index.js`

```js
"use strict"

/** @type {import("eslint").Rule.RuleModule} */
const noReplacementChar = {
  meta: {
    type: "problem",
    docs: {
      description: "Disallow U+FFFD (replacement character `\uFFFD`) in source files",
    },
    schema: [],
    messages: {
      mojibake:
        "Replacement character (U+FFFD) found at column {{column}}. The file or its source data is corrupted — fix the upstream encoding before committing.",
    },
  },
  create(context) {
    return {
      Program() {
        const source = context.sourceCode.text
        let lineStart = 0
        for (let i = 0; i < source.length; i++) {
          if (source[i] === "\n") {
            lineStart = i + 1
            continue
          }
          if (source.charCodeAt(i) === 0xfffd) {
            const lines = source.slice(0, i).split("\n")
            context.report({
              loc: {
                line: lines.length,
                column: i - lineStart,
              },
              messageId: "mojibake",
              data: { column: String(i - lineStart) },
            })
          }
        }
      },
    }
  },
}

module.exports = {
  "no-replacement-character": noReplacementChar,
}
```

### `eslint.config.mjs` additions

Add to the existing flat config (don't replace it):

```js
import localRules from "eslint-plugin-local-rules"

// inside the existing config array, add a new entry:
{
  files: ["**/*.{ts,tsx,js,jsx,mjs,cjs}"],
  plugins: { "local-rules": localRules },
  rules: {
    "local-rules/no-replacement-character": "error",
  },
}
```

### `scripts/check-encoding.ts`

For files ESLint doesn't lint (Markdown, CSS, JSON, CSV, etc.):

```ts
import { readFile } from "node:fs/promises"
import { resolve } from "node:path"

const REPLACEMENT_CHAR = "\uFFFD"
const args = process.argv.slice(2)

if (args.length === 0) {
  console.error("Usage: check-encoding <file> [<file>...]")
  process.exit(2)
}

let bad = 0

for (const file of args) {
  const path = resolve(file)
  let buf: Buffer
  try {
    buf = await readFile(path)
  } catch (err) {
    console.error(`✗ ${file} — read failed: ${(err as Error).message}`)
    bad++
    continue
  }

  // BOM check
  if (buf.length >= 3 && buf[0] === 0xef && buf[1] === 0xbb && buf[2] === 0xbf) {
    console.error(`✗ ${file} — UTF-8 BOM detected. Re-save without BOM.`)
    bad++
    continue
  }

  // UTF-8 validity check
  let text: string
  try {
    text = buf.toString("utf8")
    // Round-trip check: if the bytes don't survive a UTF-8 round-trip, the file
    // contained invalid sequences that Node silently replaced with U+FFFD.
    const reEncoded = Buffer.from(text, "utf8")
    if (!reEncoded.equals(buf)) {
      console.error(`✗ ${file} — file is not valid UTF-8 (some bytes were lost in decode).`)
      bad++
      continue
    }
  } catch (err) {
    console.error(`✗ ${file} — decode failed: ${(err as Error).message}`)
    bad++
    continue
  }

  // Replacement character check
  if (text.includes(REPLACEMENT_CHAR)) {
    const idx = text.indexOf(REPLACEMENT_CHAR)
    const before = text.slice(0, idx).split("\n")
    const line = before.length
    const col = before[before.length - 1]?.length ?? 0
    console.error(
      `✗ ${file}:${line}:${col} — U+FFFD (replacement character) found. The source data is corrupted.`
    )
    bad++
    continue
  }
}

if (bad > 0) {
  console.error(`\n${bad} file(s) failed encoding check.`)
  process.exit(1)
}

console.log(`✓ ${args.length} file(s) OK`)
```

`tsx` is needed in `devDependencies`:

```bash
pnpm add -D tsx
```

---

## Layer 3 — CI (GitHub Actions)

Catches anything that bypassed local hooks (e.g., commits made via the GitHub web UI, force-pushes from forks).

`.github/workflows/encoding-check.yml`:

```yaml
name: Encoding check

on:
  push:
    branches: [main]
  pull_request:

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
        with:
          version: 9
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: pnpm
      - run: pnpm install --frozen-lockfile

      - name: Scan repository for U+FFFD
        run: |
          if grep -r --include='*.ts' --include='*.tsx' --include='*.js' \
                  --include='*.jsx' --include='*.mjs' --include='*.cjs' \
                  --include='*.md' --include='*.mdx' --include='*.css' \
                  --include='*.json' --include='*.yml' --include='*.yaml' \
                  --include='*.html' --include='*.svg' --include='*.csv' \
                  --include='*.tsv' \
                  -P $'\xef\xbf\xbd' .
          then
            echo "::error::Replacement character (U+FFFD) detected. See above."
            exit 1
          fi

      - name: ESLint (includes local mojibake rule)
        run: pnpm lint
```

The `grep -P $'\xef\xbf\xbd'` matches the UTF-8 byte sequence of U+FFFD directly. Cheap and fast — typically under 2 seconds on a 200-file repo.

---

## Layer 4 — Runtime (`lib/encoding.ts`)

For data that enters the app at runtime: CSV uploads, external API responses, DB fields, AI model outputs. The first three layers protect committed code; this protects ingested data.

### Install

```bash
pnpm add iconv-lite chardet
```

### `lib/encoding.ts`

```ts
import iconv from "iconv-lite"
import chardet from "chardet"

const REPLACEMENT_CHAR = "\uFFFD"

/**
 * Throws if the string contains U+FFFD. Use to assert that data
 * coming out of a parser is clean before persisting or rendering.
 */
export function assertNoMojibake(s: string, context = "string"): void {
  if (s.includes(REPLACEMENT_CHAR)) {
    const idx = s.indexOf(REPLACEMENT_CHAR)
    const snippet = s.slice(Math.max(0, idx - 20), idx + 20)
    throw new Error(
      `Mojibake detected in ${context}: U+FFFD at index ${idx}. ` +
      `Context: "${snippet}". The upstream encoding is wrong — do not store this value.`
    )
  }
}

/** Returns true if the buffer parses cleanly as UTF-8 with no replacement chars. */
export function isValidUtf8(buf: Buffer): boolean {
  const decoded = buf.toString("utf8")
  if (decoded.includes(REPLACEMENT_CHAR)) return false
  // Round-trip
  return Buffer.from(decoded, "utf8").equals(buf)
}

/**
 * Detects encoding (typically UTF-8 / Shift_JIS / EUC-JP / ISO-2022-JP)
 * and decodes to a UTF-8 string. Common case for Japanese CSV imports.
 *
 * Use this for any file uploaded by users — never assume UTF-8.
 */
export function decodeJapaneseBuffer(buf: Buffer): string {
  if (isValidUtf8(buf)) return buf.toString("utf8")

  const detected = chardet.detect(buf)
  if (!detected) {
    throw new Error("Could not detect encoding. Ask the user to save the file as UTF-8.")
  }

  // Normalize chardet's labels (sometimes returns "windows-31j" for Shift_JIS)
  const normalized = detected.toLowerCase().replace(/[-_]/g, "")
  const encoding =
    normalized.includes("shift") || normalized.includes("31j") || normalized.includes("932")
      ? "Shift_JIS"
      : normalized.includes("euc")
        ? "EUC-JP"
        : normalized.includes("2022")
          ? "ISO-2022-JP"
          : detected

  if (!iconv.encodingExists(encoding)) {
    throw new Error(`Detected encoding "${detected}" is not supported. Convert the file manually.`)
  }

  const decoded = iconv.decode(buf, encoding)
  assertNoMojibake(decoded, `decoded ${encoding} buffer`)
  return decoded
}

/**
 * NFC-normalize. Use before comparing user input that may have combining marks
 * (e.g., decomposed Katakana from macOS clipboard).
 */
export function normalizeJP(s: string): string {
  return s.normalize("NFC")
}

/**
 * Strict comparison after NFC normalization. Two visually identical
 * Japanese strings can be byte-different — always go through this
 * for equality checks on user input.
 */
export function equalsJP(a: string, b: string): boolean {
  return normalizeJP(a) === normalizeJP(b)
}
```

### Usage at the data boundary

CSV upload route example:

```ts
import { decodeJapaneseBuffer, assertNoMojibake } from "@/lib/encoding"

export async function POST(req: Request) {
  const formData = await req.formData()
  const file = formData.get("file") as File
  const buf = Buffer.from(await file.arrayBuffer())

  // Encoding-safe: works for UTF-8 / Shift_JIS / EUC-JP / ISO-2022-JP
  const text = decodeJapaneseBuffer(buf)

  // Now parse with papaparse / csv-parse / whatever
  // ...

  return Response.json({ ok: true })
}
```

External API response example:

```ts
import { assertNoMojibake } from "@/lib/encoding"

const res = await fetch(externalUrl)
const json = await res.json()
assertNoMojibake(JSON.stringify(json), "external API response")
return json
```

---

## Onboarding the user

After files are placed, the user runs:

```bash
pnpm install
pnpm exec husky init   # only if husky wasn't initialized yet
```

Then test the system:

```bash
# Should fail with a clear message
echo 'export const x = "broken \uFFFD text"' > /tmp/test-mojibake.ts
pnpm exec eslint /tmp/test-mojibake.ts

# Should pass
echo 'export const x = "clean text"' > /tmp/test-clean.ts
pnpm exec eslint /tmp/test-clean.ts
```

Document the system in `README.md` "Setup" section so other team members understand why their commit was rejected when it inevitably happens.

---

## Anti-patterns

- Don't disable the ESLint rule with `// eslint-disable-next-line` to "ship now". The `�` will reach production. Fix the upstream data instead
- Don't catch and ignore `assertNoMojibake` errors at runtime. The whole point is to fail loudly
- Don't try to "auto-fix" mojibake by running additional decode passes. Once the bytes are lost, they're lost — get a clean copy
- Don't add the BOM by saving as "UTF-8 with BOM" in any editor. Some build tools choke on BOM
- Don't run `iconv-lite` on every string by default — only on data crossing a trust boundary (file uploads, external APIs). It's a CPU cost
- Don't treat this as a one-time install. New file types added later (e.g., `.xml`, `.proto`) need to be added to the lint-staged glob and the CI grep list
