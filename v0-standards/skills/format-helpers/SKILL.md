---
name: format-helpers
description: 日本語ローカライズされた数値・日付・通貨・パーセンテージ・成長率・人数・市場規模・相対時間などのフォーマッタヘルパー一式（lib/format.ts）をプロジェクトに追加するスキル。Intl APIベースでSSR-safe、TypeScript完全型付き、null/undefinedの安全処理付き。「フォーマッター追加」「数値フォーマット」「日付フォーマット」「通貨表示」「金額表示」「日本円フォーマット」「ローカライズ」「Intl.NumberFormat」「format helpers」「フォーマット関数」「億・万表記」「年月日表示」のキーワードで起動する。新規プロジェクト立ち上げ時、または既存プロジェクトでフォーマット表記が散らばっているときに使う。
---

# Format Helpers

Drops a complete set of locale-aware formatters into `lib/format.ts`. All functions are SSR-safe (use `Intl.*` which works in both Node and browser), null-safe (return `"—"` for invalid input), and TypeScript-typed.

## When to use

- Starting a new project (drop helpers in early so components stay clean)
- Existing project has inline `Intl.NumberFormat(...)` calls in components
- Existing project displays raw numbers without 3-digit grouping
- User asks for "億・万" Japanese number formatting
- Adding tabular data displays (dashboards, reports)

## Inputs to clarify

None usually. If the user has a mixed-currency project, ask which currencies are needed (default JPY only).

## Files to create

### `lib/format.ts` — single file with all helpers

```ts
/**
 * Locale-aware formatters.
 * All functions return "—" for null / undefined / NaN input.
 */

const MISSING = "—"

const isInvalid = (n: unknown): n is null | undefined =>
  n === null || n === undefined || (typeof n === "number" && !Number.isFinite(n))

// ---------- Numbers ----------

/** 1234567 → "1,234,567" */
export function formatNumber(n: number | null | undefined, options?: Intl.NumberFormatOptions): string {
  if (isInvalid(n)) return MISSING
  return new Intl.NumberFormat("ja-JP", options).format(n!)
}

/** 0.123 → "12.3%" — input is decimal (0–1), not 0–100 */
export function formatPercent(n: number | null | undefined, decimals = 1): string {
  if (isInvalid(n)) return MISSING
  return new Intl.NumberFormat("ja-JP", {
    style: "percent",
    minimumFractionDigits: decimals,
    maximumFractionDigits: decimals,
  }).format(n!)
}

/** 12.3 → "12.3%" — input is already a percentage value (0–100) */
export function formatPercentValue(n: number | null | undefined, decimals = 1): string {
  if (isInvalid(n)) return MISSING
  return `${n!.toFixed(decimals)}%`
}

/** Growth / change rate with explicit sign. 5.2 → "+5.2%", -3.4 → "-3.4%" */
export function formatGrowthRate(n: number | null | undefined, decimals = 1): string {
  if (isInvalid(n)) return MISSING
  const sign = n! > 0 ? "+" : n! < 0 ? "" : "±"
  return `${sign}${n!.toFixed(decimals)}%`
}

// ---------- Currency ----------

/** 1234567 → "¥1,234,567" (JPY default) */
export function formatCurrency(
  n: number | null | undefined,
  currency: "JPY" | "USD" | "EUR" | "CNY" = "JPY"
): string {
  if (isInvalid(n)) return MISSING
  const fractionDigits = currency === "JPY" ? 0 : 2
  return new Intl.NumberFormat("ja-JP", {
    style: "currency",
    currency,
    minimumFractionDigits: fractionDigits,
    maximumFractionDigits: fractionDigits,
  }).format(n!)
}

// ---------- Japanese compact units (万・億・兆) ----------

/** 12345 → "1.2万", 123456789 → "1.2億", 1234567890000 → "1.2兆" */
export function formatCompactJP(n: number | null | undefined, decimals = 1): string {
  if (isInvalid(n)) return MISSING
  const v = n!
  const abs = Math.abs(v)
  const sign = v < 0 ? "-" : ""
  if (abs >= 1e12) return `${sign}${(abs / 1e12).toFixed(decimals)}兆`
  if (abs >= 1e8) return `${sign}${(abs / 1e8).toFixed(decimals)}億`
  if (abs >= 1e4) return `${sign}${(abs / 1e4).toFixed(decimals)}万`
  return formatNumber(v)
}

/** 12345 → "1.2万人", 123456789 → "1.2億人" */
export function formatPopulation(n: number | null | undefined): string {
  if (isInvalid(n)) return MISSING
  return `${formatCompactJP(n)}人`
}

/** 1500000000000 → "1.5兆円", 234500000000 → "2,345億円" */
export function formatMarketSize(n: number | null | undefined): string {
  if (isInvalid(n)) return MISSING
  const v = n!
  if (v >= 1e12) return `${(v / 1e12).toFixed(1)}兆円`
  if (v >= 1e8) return `${formatNumber(Math.round(v / 1e8))}億円`
  return formatCurrency(v, "JPY")
}

// ---------- Dates ----------

const ymd = new Intl.DateTimeFormat("ja-JP", {
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
})

const ymdHm = new Intl.DateTimeFormat("ja-JP", {
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
  hour: "2-digit",
  minute: "2-digit",
  hour12: false,
})

/** "2026/05/08" */
export function formatDate(d: Date | string | null | undefined): string {
  if (d === null || d === undefined) return MISSING
  const date = typeof d === "string" ? new Date(d) : d
  if (Number.isNaN(date.getTime())) return MISSING
  return ymd.format(date).replaceAll("-", "/")
}

/** "2026/05/08 14:32" */
export function formatDateTime(d: Date | string | null | undefined): string {
  if (d === null || d === undefined) return MISSING
  const date = typeof d === "string" ? new Date(d) : d
  if (Number.isNaN(date.getTime())) return MISSING
  return ymdHm.format(date).replaceAll("-", "/")
}

/** "3時間前", "5分前", "昨日", "3日前" */
export function formatRelativeTime(
  d: Date | string | null | undefined,
  now: Date = new Date()
): string {
  if (d === null || d === undefined) return MISSING
  const date = typeof d === "string" ? new Date(d) : d
  if (Number.isNaN(date.getTime())) return MISSING

  const diffSec = Math.round((date.getTime() - now.getTime()) / 1000)
  const rtf = new Intl.RelativeTimeFormat("ja-JP", { numeric: "auto" })
  const abs = Math.abs(diffSec)

  if (abs < 60) return rtf.format(diffSec, "second")
  if (abs < 3600) return rtf.format(Math.round(diffSec / 60), "minute")
  if (abs < 86400) return rtf.format(Math.round(diffSec / 3600), "hour")
  if (abs < 86400 * 30) return rtf.format(Math.round(diffSec / 86400), "day")
  if (abs < 86400 * 365) return rtf.format(Math.round(diffSec / (86400 * 30)), "month")
  return rtf.format(Math.round(diffSec / (86400 * 365)), "year")
}

// ---------- Duration ----------

/** 5025 (sec) → "1h 23m 45s", 75 → "1m 15s", 12 → "12s" */
export function formatDuration(seconds: number | null | undefined): string {
  if (isInvalid(seconds) || seconds! < 0) return MISSING
  const s = Math.floor(seconds!)
  const h = Math.floor(s / 3600)
  const m = Math.floor((s % 3600) / 60)
  const sec = s % 60
  if (h > 0) return `${h}h ${m}m ${sec}s`
  if (m > 0) return `${m}m ${sec}s`
  return `${sec}s`
}

// ---------- Parse ----------

/** Extract first number from a free-form string. "1,234.5円" → 1234.5 */
export function parseNumber(s: string | null | undefined): number | null {
  if (!s) return null
  const cleaned = s.replace(/[^\d.\-]/g, "")
  const n = Number(cleaned)
  return Number.isFinite(n) ? n : null
}
```

## Tabular numerals in display

When showing numbers in tables / dashboards, set `tabular-nums` on the cell or container so digit widths align:

```tsx
<td className="text-right tabular-nums font-inter">
  {formatCurrency(row.amount)}
</td>
```

Use `--font-inter` for numerals (slim, consistent width). The `font-inter` Tailwind class assumes the font variable is set per the layout template in MEMORY.md.

## Conventions

- Display `—` (em dash) for null / missing values, never `0`, `N/A`, or empty string
- Right-align numeric columns in tables
- Apply `tabular-nums` to all numeric cells
- For chart axis labels, use `formatCompactJP` instead of full numbers (saves horizontal space)
- For tooltips and details panels, use the full `formatNumber` / `formatCurrency`

## Anti-patterns

- Don't inline `Intl.NumberFormat(...)` in components — always go through these helpers
- Don't use `toLocaleString()` directly — it's locale-dependent on the host (server vs client could differ)
- Don't use `date-fns/format` for dates if you only need YYYY/MM/DD — `Intl.DateTimeFormat` is faster and ships zero bytes
- Don't manually concatenate currency symbols (`"¥" + n.toFixed(0)`) — use `formatCurrency`
- Don't return raw numbers from server actions and format on the client. Format at the display boundary, but pass numeric data structurally
