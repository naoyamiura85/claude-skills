#!/usr/bin/env bash
# scripts/build-zips.sh — 全 skill を dist/ に zip 化する
#
# 使い方:
#   bash scripts/build-zips.sh
#
# 出力:
#   dist/<skill-name>.zip  (各スキルごと)
#   dist/bundle.zip        (MEMORY + conventions + 全 skill を1つにまとめたもの)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

DIST="$ROOT_DIR/dist"
rm -rf "$DIST"
mkdir -p "$DIST"

echo "==> Building individual skill zips"

# v0 の Import ZIP は {skill-name}/SKILL.md という構造が必須
cd "$ROOT_DIR/skills"
for skill_dir in */; do
  name="${skill_dir%/}"
  zip -r "$DIST/${name}.zip" "$name/" \
    -x "*.DS_Store" "__MACOSX/*" \
    > /dev/null
  printf "  ✓ %-30s → %s\n" "$name" "dist/${name}.zip"
done
cd "$ROOT_DIR"

echo
echo "==> Building bundle.zip (everything in one file)"
# 新規メンバーが一発で取り込めるパッケージ
TMP_BUNDLE="$(mktemp -d)"
mkdir -p "$TMP_BUNDLE/dentsu-fde-standards"
cp -r memory conventions skills settings "$TMP_BUNDLE/dentsu-fde-standards/"
cp README.md .editorconfig "$TMP_BUNDLE/dentsu-fde-standards/" 2>/dev/null || true

(cd "$TMP_BUNDLE" && zip -r "$DIST/bundle.zip" "dentsu-fde-standards/" \
  -x "*.DS_Store" "__MACOSX/*" \
  > /dev/null)

rm -rf "$TMP_BUNDLE"
printf "  ✓ bundle.zip\n"

echo
echo "==> Summary"
ls -la "$DIST"

echo
echo "Done. Upload individual skill zips to v0 Custom Skills, "
echo "and use bundle.zip for sharing the whole package with new members."
