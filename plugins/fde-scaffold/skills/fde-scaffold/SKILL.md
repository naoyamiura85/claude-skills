---
name: fde-scaffold
description: FDE 人材が新規エンタープライズプロト立ち上げを 1 コマンド `/fde-init` で完結させるためのスキャフォールドスキル。「新規プロジェクト」「プロジェクト初期化」「scaffold」「ベース構築」「fde-init」「テンプレで始めて」「プロト立ち上げ」「Next.js プロトタイプ」「クライアントピッチ用プロト」「v0 風の雛形」といったキーワードで起動する。Next.js 16 + Tailwind v4 + shadcn/ui (new-york / neutral) + pnpm を採用し、CLAUDE.md・SessionStart hook・extraKnownMarketplaces などの FDE 共通規約を自動配置する。
---

# fde-scaffold Skill

## 概要

FDE 人材(FDEグループの Field Deployed Engineer)が、新しいエンタープライズプロト(クライアントピッチ前提のフロント主体プロト)を立ち上げるときの「最初の 1 コマンド」を担うスキル。
`/fde-init` コマンドからこのスキルが起動し、`plugins/fde-scaffold/templates/` 配下のテンプレートを展開してプロジェクトを構築する。

**目指す状態**: コマンド実行から 5 分以内に、`pnpm dev` で立ち上がり、Vercel にもそのままデプロイできる FDE 標準スタックのプロジェクトが手元にある。

## 採用スタック

| 要素 | バージョン / 規約 |
| --- | --- |
| Next.js | 16.x (App Router、Turbopack) |
| React | 19.x |
| TypeScript | 5.7+ (strict) |
| Tailwind CSS | v4 (`@tailwindcss/postcss`、`@import 'tailwindcss'` 方式) |
| shadcn/ui | style: `new-york`、baseColor: `neutral`、RSC: `true` |
| パッケージマネージャ | pnpm (corepack 経由) |
| デプロイ | Vercel |

## 起動フロー

ユーザーから「新規プロジェクト立ち上げ」相当のキーワードを受け取ったら、以下の順で進める。

### Step 1: 事前確認

```bash
# 現在のディレクトリが空かどうか
if [ -n "$(ls -A 2>/dev/null)" ]; then
  echo "⚠️ 現在のディレクトリにファイルがあります。"
  echo "別のディレクトリで実行するか、上書きで進めるか確認してください。"
fi

# pnpm が使えるか
if ! command -v pnpm &> /dev/null; then
  echo "⚠️ pnpm が無いため corepack で有効化します"
  corepack enable
  corepack prepare pnpm@latest --activate
fi
```

### Step 2: ヒアリング

ユーザーに以下を必ず確認する(指定済みなら skip):

1. **プロジェクト名** (必須、ケバブケース推奨)
   - 例: `aflac-insight-dashboard`、`suntory-digital-twin`
2. **クライアント名** (任意、ピッチ未定なら "internal")
   - 例: `aflac`、`suntory`、`fuji-tv`
3. **プロダクト概要** (1〜2 文、必須)
   - 例: "Aflac 営業担当向けの保険契約 LTV 可視化ダッシュボードのプロト"
4. **GitHub リポジトリ名** (任意、空ならローカルのみ)

### Step 3: テンプレ展開

`plugins/fde-scaffold/templates/` 配下の各 `.template` ファイルを、以下のマッピングで現プロジェクトに配置する:

| テンプレート | 配置先 |
| --- | --- |
| `package.json.template` | `package.json` |
| `tsconfig.json.template` | `tsconfig.json` |
| `next.config.mjs.template` | `next.config.mjs` |
| `postcss.config.mjs.template` | `postcss.config.mjs` |
| `components.json.template` | `components.json` |
| `globals.css.template` | `app/globals.css` |
| `layout.tsx.template` | `app/layout.tsx` |
| `page.tsx.template` | `app/page.tsx` |
| `utils.ts.template` | `lib/utils.ts` |
| `mock-index.ts.template` | `lib/mock/index.ts` |
| `gitignore.template` | `.gitignore` |
| `npmrc.template` | `.npmrc` |
| `nvmrc.template` | `.nvmrc` |
| `vercel.json.template` | `vercel.json` |
| `README.md.template` | `README.md` |
| `CLAUDE.md.template` | `CLAUDE.md` |
| `claude-settings.json.template` | `.claude/settings.json` |
| `session-start.sh.template` | `.claude/hooks/session-start.sh` (実行権限 755) |

### Step 4: プレースホルダー置換

各テンプレ内の以下のプレースホルダーを Step 2 の回答で置換する:

| プレースホルダー | 置換内容 |
| --- | --- |
| `{{project_name}}` | プロジェクト名 (ケバブケース) |
| `{{project_name_kebab}}` | プロジェクト名 (ケバブケース、明示用) |
| `{{client_name}}` | クライアント名 |
| `{{description}}` | プロダクト概要 |
| `{{year}}` | 現在の西暦 |

置換例 (bash):

```bash
PROJECT_NAME="aflac-insight-dashboard"
CLIENT_NAME="aflac"
DESCRIPTION="Aflac 営業担当向けの保険契約 LTV 可視化ダッシュボードのプロト"
YEAR=$(date +%Y)

for file in package.json tsconfig.json README.md CLAUDE.md app/layout.tsx app/page.tsx; do
  sed -i.bak \
    -e "s|{{project_name}}|${PROJECT_NAME}|g" \
    -e "s|{{client_name}}|${CLIENT_NAME}|g" \
    -e "s|{{description}}|${DESCRIPTION}|g" \
    -e "s|{{year}}|${YEAR}|g" \
    "${file}"
  rm -f "${file}.bak"
done
```

macOS / Linux の sed 互換のため、`-i.bak` を必ず付け、後で `.bak` を削除する。

### Step 5: 依存インストール

```bash
pnpm install
```

`package.json.template` で固定したパッケージ群が解決される。

### Step 6: shadcn/ui 初期化

`components.json.template` を `components.json` に配置済みなら、`pnpm dlx shadcn@latest init` は実質スキップ(既に初期化済み扱い)。
ベースコンポーネント一式を追加する場合のみ:

```bash
pnpm dlx shadcn@latest add button card input label dialog sheet sidebar sonner --yes
```

### Step 7: 実行権限の付与

hooks スクリプトに実行権限を立てる。

```bash
chmod +x .claude/hooks/session-start.sh
```

### Step 8: Git 初期化と初回コミット

```bash
git init
git add .
git commit -m "chore: scaffold FDE prototype via /fde-init"
```

### Step 9: 完了報告と次ステップ提示

完了したらユーザーに以下を提示する:

```
✅ FDE プロトタイプ雛形を生成しました。

📁 生成物の主要ファイル:
- package.json / tsconfig.json / next.config.mjs
- app/layout.tsx / app/page.tsx / app/globals.css
- components.json (shadcn)
- CLAUDE.md (FDE 規約 + 3 原則)
- .claude/settings.json (extraKnownMarketplaces で claude-skills 自動認識)
- .claude/hooks/session-start.sh (pnpm install を自動実行)

🚀 次のステップ:
1. 開発サーバー起動:
     pnpm dev
2. GitHub リポジトリ作成 (gh CLI がある場合):
     gh repo create {{client_name}}/{{project_name}} --private --source=. --push
3. Vercel 連携:
     vercel link
     vercel --prod
4. 関連 Plugin の install を推奨:
     /plugin install image-gen@claude-skills
     /plugin install shadcn-helper@claude-skills
     /plugin install mockdata-ja@claude-skills
```

## エラーハンドリング

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| `pnpm install` で peer dep エラー | Next.js / React のバージョン不整合 | `.npmrc` の `auto-install-peers=true` を確認 |
| `pnpm dlx shadcn@latest init` で対話プロンプトが出る | components.json が無い | 先に `components.json` をテンプレから配置 |
| `app/globals.css` が認識されない | Tailwind v4 の import 形式違い | `@import 'tailwindcss';` 形式が含まれているか確認 |
| Vercel デプロイで build エラー | `typescript.ignoreBuildErrors` が無い | `next.config.mjs` の設定を再確認 |
| Hook が動かない | `session-start.sh` に実行権限なし | `chmod +x .claude/hooks/session-start.sh` |

## アウトプット報告

生成完了後、必ず以下をユーザーに報告:

1. 生成したファイルの一覧 (主要なもの)
2. 配置先パスとサイズ
3. プレースホルダー置換結果 (project_name / client_name / description)
4. `pnpm install` の結果サマリ (success/fail)
5. shadcn 初期コンポーネント追加リスト (実行した場合)
6. 次のステップ提案 (`pnpm dev` / GitHub / Vercel)
