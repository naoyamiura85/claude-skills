#!/bin/bash
# Pre-deploy checks for /fde-ship
# 致命的問題があれば exit 1 でデプロイ停止
set -e

echo "🔍 [1/3] TypeScript check..."
if pnpm tsc --noEmit 2>&1 | tail -20; then
  echo "✅ TypeScript: OK"
else
  echo "❌ TypeScript: 型エラー検出"
  exit 1
fi

echo ""
echo "🔍 [2/3] Lint check..."
if pnpm lint 2>&1 | tail -20; then
  echo "✅ Lint: OK"
else
  echo "⚠ Lint: warning あり (継続可能)"
fi

echo ""
echo "🔍 [3/3] Build check..."
if pnpm build 2>&1 | tail -30; then
  echo "✅ Build: OK"
else
  echo "❌ Build: 失敗"
  exit 1
fi

echo ""
echo "✅ All pre-deploy checks passed"
echo "次は: vercel --prod (本番) or vercel (プレビュー)"
