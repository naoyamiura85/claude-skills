#!/usr/bin/env bash
# scripts/verify.sh — 全ファイルの検証 (文字化け / 行数 / 固有名)
#
# 使い方:
#   bash scripts/verify.sh
#
# このスクリプトは CI でも実行される (.github/workflows/verify.yml)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

FAIL=0

# ─────────────────────────────────────────
# 1. Mojibake check (文字化け `\uFFFD` がないか)
# ─────────────────────────────────────────
echo "==> 1. Mojibake check (UTF-8 replacement char U+FFFD)"

# 「文字化け禁止」を説明するため意図的に U+FFFD を文中に含むファイル。
# 新規に同種のファイルを追加した時はここに足す。
EXCLUDE_FILES=(
  "memory/MEMORY.md"
  "skills/mojibake-guard/SKILL.md"
  "settings/custom-instructions.md"
)

MOJIBAKE=$(grep -rln $'\xef\xbf\xbd' \
  memory/ conventions/ skills/ settings/ \
  README.md CHANGELOG.md 2>/dev/null || true)

# 除外リストのファイルをフィルタアウト
for excl in "${EXCLUDE_FILES[@]}"; do
  MOJIBAKE=$(printf '%s\n' "$MOJIBAKE" | grep -v "^${excl}$" || true)
done

if [ -n "$MOJIBAKE" ]; then
  echo "  ✗ FAIL: mojibake found in (and these are NOT in the exclude list):"
  printf '%s\n' "$MOJIBAKE" | sed 's/^/    /'
  echo
  echo "  ヒント: 「文字化け禁止」の説明のために意図的に \\uFFFD を含むファイルなら、"
  echo "  scripts/verify.sh の EXCLUDE_FILES 配列に追加してください。"
  FAIL=1
else
  echo "  ✓ PASS (excluded ${#EXCLUDE_FILES[@]} intentional files)"
fi

# ─────────────────────────────────────────
# 2. MEMORY.md line count (200 行以下)
# ─────────────────────────────────────────
echo
echo "==> 2. MEMORY.md line count (must be ≤ 200)"

if [ -f memory/MEMORY.md ]; then
  LINES=$(wc -l < memory/MEMORY.md)
  if [ "$LINES" -gt 200 ]; then
    echo "  ✗ FAIL: memory/MEMORY.md is $LINES lines (max 200)"
    FAIL=1
  else
    echo "  ✓ PASS: $LINES lines"
  fi
else
  echo "  ✗ FAIL: memory/MEMORY.md not found"
  FAIL=1
fi

# ─────────────────────────────────────────
# 3. SKILL.md line counts (500 行を超えたら警告)
# ─────────────────────────────────────────
echo
echo "==> 3. SKILL.md line counts (warn if > 500)"

for skill in skills/*/SKILL.md; do
  if [ -f "$skill" ]; then
    LINES=$(wc -l < "$skill")
    if [ "$LINES" -gt 500 ]; then
      printf "  ⚠  WARN: %-50s %d lines (recommended ≤ 500)\n" "$skill" "$LINES"
    else
      printf "  ✓ PASS: %-50s %d lines\n" "$skill" "$LINES"
    fi
  fi
done

# ─────────────────────────────────────────
# 4. Each SKILL.md has frontmatter with name + description
# ─────────────────────────────────────────
echo
echo "==> 4. Each SKILL.md must have frontmatter (name + description)"

for skill in skills/*/SKILL.md; do
  if [ -f "$skill" ]; then
    if ! head -10 "$skill" | grep -q "^name:"; then
      echo "  ✗ FAIL: $skill missing 'name:' frontmatter"
      FAIL=1
    elif ! head -10 "$skill" | grep -q "^description:"; then
      echo "  ✗ FAIL: $skill missing 'description:' frontmatter"
      FAIL=1
    else
      printf "  ✓ PASS: %s\n" "$skill"
    fi
  fi
done

# ─────────────────────────────────────────
# 5. Personal names check (固有名が混入していないか)
# ─────────────────────────────────────────
# 過去に削った個人名のリスト。新規追加時はここに足す。
# 出ても OK のもの (例: 共通の役職名) は除外する。
echo
echo "==> 5. Personal names check"

FORBIDDEN_NAMES="Naoya naoya"
NAME_FOUND=0

for name in $FORBIDDEN_NAMES; do
  HITS=$(grep -rln "\b$name\b" memory/ conventions/ skills/ settings/ 2>/dev/null || true)
  if [ -n "$HITS" ]; then
    echo "  ✗ FAIL: '$name' found in:"
    echo "$HITS" | sed 's/^/    /'
    NAME_FOUND=1
  fi
done

if [ "$NAME_FOUND" -eq 0 ]; then
  echo "  ✓ PASS: no forbidden personal names"
else
  FAIL=1
fi

# ─────────────────────────────────────────
# Result
# ─────────────────────────────────────────
echo
echo "─────────────────────────────────────────"
if [ "$FAIL" -eq 0 ]; then
  echo "✅ All checks passed"
  exit 0
else
  echo "❌ Some checks failed"
  exit 1
fi
