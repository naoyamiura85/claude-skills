---
name: deployment-checklist
description: デプロイ前のチェックリストを実行するスキル。「デプロイ前確認」「リリースチェック」「fde-ship」「デプロイしていい?」「公開前確認」などのキーワードで起動する。TypeScript 型・ESLint・build・シークレット漏洩・ドキュメント更新・console.log 残存・TODO 棚卸し・画像アセット重複を順に確認し、致命的問題があればデプロイを止める。
---

# deployment-checklist Skill

## 概要

デプロイ前に確認すべき項目を網羅的にチェックする。
`/fde-ship` コマンドから自動起動される他、「デプロイしていい?」「リリースチェックして」のような依頼でも起動する。

## チェック項目 (順番に実行)

### 1. TypeScript 型チェック

```bash
pnpm tsc --noEmit
```

**致命的**: 型エラーが 1 件でもあればデプロイ停止
**例外**: `next.config.mjs` で `typescript.ignoreBuildErrors: true` の場合、警告として扱う (FDE プロト前提)

### 2. ESLint チェック

```bash
pnpm lint
```

**致命的**: error レベルのみ
**重要**: warning は提示するが停止はしない
**自動修正可能なら**: `pnpm lint --fix` を提案

### 3. Build

```bash
pnpm build
```

**致命的**: ビルド失敗で停止
**所要時間**: 1〜3 分が標準。5 分超なら何か異常 (依存膨張 / バンドル巨大化)

### 4. シークレット漏洩チェック

以下を確認:

- `.env` ファイルが `.gitignore` に入っているか
- コード内に hex 直書きの API キー / トークンがないか
- `console.log` で機密情報を出していないか
- README / CLAUDE.md に実 API キーが書かれていないか

```bash
# .env 系が gitignore されているか
git check-ignore .env .env.local .env.production || echo "⚠ .env が tracked"

# シークレット風文字列の検出 (heuristic)
git ls-files | xargs grep -E '(sk-[a-zA-Z0-9]{20,}|AIza[a-zA-Z0-9_-]{30,}|ghp_[a-zA-Z0-9]{30,})' 2>/dev/null
```

**致命的**: シークレットが tracked または hex 直書き

### 5. README / CLAUDE.md の鮮度

- 最終更新日が 1 ヶ月以内か
- 新規追加した機能が CLAUDE.md に反映されているか
- インストール手順が現在のスタックと整合しているか

**重要**: 1 ヶ月以上更新されていない場合、警告
**望ましい**: 最新コミットからの差分を README に反映

### 6. console.log の残存

```bash
git diff --name-only main | grep -E '\.(ts|tsx|js|jsx)$' | xargs grep -n 'console\.\(log\|debug\|trace\)' 2>/dev/null
```

**重要**: production ビルドに `console.log` が残ると Vercel ログに流入
**例外**: `console.error` `console.warn` は意図的なので OK

### 7. TODO コメントの棚卸し

```bash
grep -rn 'TODO\|FIXME\|XXX\|HACK' --include='*.ts' --include='*.tsx' --include='*.js' --include='*.jsx' .
```

**望ましい**: ピッチ前なら無視可、本番リリース前は対応
- 「TODO: 後で実装」 → クライアントピッチ前なら止める
- 「TODO: パフォーマンス改善」 → 中長期で OK

### 8. 画像アセットの重複・巨大化

```bash
# 5MB 以上の画像
find public/images -type f -size +5M 2>/dev/null

# 同名ファイル違いパス (重複の可能性)
find public -type f -name '*.png' -o -name '*.jpg' -o -name '*.webp' | xargs -I {} basename {} | sort | uniq -d
```

**重要**: 5MB 超は警告。Vercel の Image Optimization 経由で十分なはず
**望ましい**: WebP への変換 / 不要画像の削除

### 9. package.json と lockfile の整合

```bash
pnpm install --frozen-lockfile --dry-run
```

**致命的**: lockfile と package.json がズレているとデプロイで失敗

### 10. 環境変数の整合

```bash
# .env.example と .env.local の差分
diff <(grep -v '^#' .env.example | cut -d= -f1 | sort) \
     <(grep -v '^#' .env.local | cut -d= -f1 | sort)
```

**重要**: `.env.example` に書いてあるキーが `.env.local` に無い (or 逆)
**致命的**: Vercel 側の Production 環境変数が不足

```bash
vercel env ls production
```

## 出力フォーマット

```markdown
# デプロイ前チェックリスト結果

## ✅ 通過したチェック (N 件)
- TypeScript 型チェック
- ビルド成功
- ...

## ❌ 致命的な問題 (N 件) — デプロイ停止
1. [問題] — [修正方法]
2. [問題] — [修正方法]

## ⚠ 重要な警告 (N 件) — 確認推奨
1. [問題] — [対処]

## ℹ 望ましい改善 (N 件)
1. [問題] — [対処]

---

## 判定: [デプロイ可 / デプロイ停止]

[コメント]
```

## 緊急時の挙動

ユーザーが「ピッチ直前」「30 分後にプレゼン」のような緊急性を伝えた場合、以下の最小セットだけ実行:

1. TypeScript 型チェック (致命的)
2. ビルド (致命的)
3. シークレット漏洩 (致命的)

それ以外はスキップして「警告だけ提示してデプロイ続行」を許容する。

## 注意事項

- `pnpm` が無ければ corepack で有効化
- `next.config.mjs` で `ignoreBuildErrors: true` の場合、型エラーは警告レベルに下げる
- Vercel CLI が未認証の場合、`vercel login` を先に促す
- デプロイ先 (Preview / Production) を必ず明示
