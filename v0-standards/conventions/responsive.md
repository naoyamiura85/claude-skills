# Responsive design

The high-level rule (dashboards = desktop-first, LP = mobile-first) is in MEMORY.md. This file is the detailed playbook.

## Tailwind breakpoint reference

| Breakpoint | Width | Typical device |
|---|---|---|
| (default) | < 640px | Mobile portrait |
| `sm` | ≥ 640px | Phone landscape (rare for dashboards) |
| `md` | ≥ 768px | Tablet portrait |
| `lg` | ≥ 1024px | Small laptop / dashboard minimum |
| `xl` | ≥ 1280px | Standard dashboard target |
| `2xl` | ≥ 1536px | Wide / multi-monitor |

## Dashboard responsive rules

### Layout

- **Sidebar**:
  - Full sidebar at `lg` and above (288px / `w-72`)
  - Icon-only at `md`–`lg` (64px / `w-16`)
  - Drawer (vaul) below `md`, opened by hamburger button
- **Header**: sticky `h-14` at all breakpoints. Hamburger button shows below `md`
- **Main content**: padding `p-4` (mobile) → `p-6` (`md`) → `p-8` (`lg`)

### Components

- **Charts**:
  - Wrap in responsive container with `min-h-[280px]`
  - Chart labels can hide below `md` if cluttered (`hidden md:block`)
  - Use `formatCompactJP` for axis labels at all breakpoints
- **Tables**:
  - `overflow-x-auto` on `md` and below
  - Never break a wide table into stacked cards unless data density allows (rule of thumb: ≤ 4 columns total)
- **Grid layouts**:
  - Prefer `grid-cols-1 md:grid-cols-2 xl:grid-cols-3` over CSS subgrid
  - Cards reflow naturally; do not enforce equal heights with absolute positioning

### Testing

- Always test at **1280×800** (most common laptop) and **1920×1080** before considering done
- Mobile is a bonus tier, not a target — don't add mobile-specific code unless explicitly requested
- Verify the sidebar drawer works on touch (`md` breakpoint)

## LP / marketing responsive rules

### Layout

- **Mobile-first**: write base styles for narrow viewport, expand at `md`/`lg`
- **Hero**:
  - Stack vertically below `md`
  - Side-by-side at `md`+
  - CTA button full-width below `sm`
- **Sections**: `py-12 md:py-20 lg:py-28`
- **Container**: `max-w-6xl mx-auto px-4 md:px-6 lg:px-8`

### Components

- **Touch targets**: ≥ 44×44px on mobile (`h-11` minimum for buttons)
- **Typography**:
  - Heading: `text-3xl md:text-4xl lg:text-5xl`
  - Body: `text-base md:text-lg`
- **Images**: `next/image` with `sizes="(max-width: 768px) 100vw, 50vw"` at minimum
- **Forms**: full-width inputs below `md`, max-width container above

### Testing

- Test at **375×667** (iPhone SE class) and **414×896** (iPhone Pro class)
- Test at **768×1024** (iPad portrait)
- Verify touch interactions, no hover-only states without tap fallback

## Patterns to avoid

- **Hover-only states** without tap fallback (mobile users can't hover)
- **Fixed pixel dimensions** that break at smaller widths (`w-[800px]`)
- **Horizontal scroll on the page itself** (only inside designated containers like tables)
- **Auto-zooming on input focus** on iOS — set `font-size: 16px` minimum on inputs
- **Disabling responsive viewport** — never `<meta name="viewport" content="width=1024">`

## Detecting breakpoints in code

When you really need to differentiate behavior (rare), use the `matchMedia` pattern via a hook:

```tsx
"use client"
import { useEffect, useState } from "react"

export function useBreakpoint(query: string) {
  const [matches, setMatches] = useState(false)
  useEffect(() => {
    const mq = window.matchMedia(query)
    setMatches(mq.matches)
    const listener = (e: MediaQueryListEvent) => setMatches(e.matches)
    mq.addEventListener("change", listener)
    return () => mq.removeEventListener("change", listener)
  }, [query])
  return matches
}

// usage
const isMobile = useBreakpoint("(max-width: 768px)")
```

Prefer Tailwind responsive classes over JS branching whenever possible — they ship zero JS and behave correctly during SSR.
