---
name: fde-init
description: FDE 標準スタック (Next.js 16 + Tailwind v4 + shadcn/ui + pnpm) で新規エンタープライズプロトを生成する。CLAUDE.md・SessionStart hook・extraKnownMarketplaces 連携も同時にセットアップ。
---

# /fde-init

電通 FDE 人材向けの新規プロト立ち上げを 1 コマンドで完結させる。
`fde-scaffold` スキルを起動し、`plugins/fde-scaffold/templates/` 配下のテンプレを
現在のディレクトリに展開する。

## 想定する起動シチュエーション

- 新規クライアントのピッチ用プロトを作り始めるとき
- ハッカソン的に数時間で初期動作を見せたいとき
- v0 で出した雛形をベースに、本格開発に移行するとき

## 動作手順

1. **ヒアリング**
   - プロジェクト名 (ケバブケース)
   - クライアント名 (任意、未定なら "internal")
   - プロダクト概要 (1〜2 文)
   - GitHub リポジトリ名 (任意)

2. **fde-scaffold スキルを起動**
   - 起動キーワード: 「fde-init」「scaffold」「プロト立ち上げ」など
   - 詳細は `plugins/fde-scaffold/skills/fde-scaffold/SKILL.md` 参照

3. **テンプレ展開とプレースホルダー置換**
   - 18 個の `.template` ファイルを所定の配置先に展開
   - `{{project_name}}` / `{{client_name}}` / `{{description}}` / `{{year}}` を置換

4. **依存インストール**
   - `pnpm install`
   - 必要なら `corepack enable && corepack prepare pnpm@latest --activate`

5. **shadcn 初期コンポーネント追加 (任意)**
   - `components.json` は配置済みなので `init` は実質スキップ
   - ユーザー同意のもと初期セットを追加:
     `pnpm dlx shadcn@latest add button card input label dialog sheet sidebar sonner`

6. **実行権限の付与**
   - `chmod +x .claude/hooks/session-start.sh`

7. **Git 初期化**
   - `git init`
   - `git add . && git commit -m "chore: scaffold FDE prototype via /fde-init"`

8. **次ステップの提示**
   - `pnpm dev` で起動確認
   - GitHub リポジトリ作成 / Vercel 連携の手順を README から提示
   - 関連 Plugin (`image-gen` / `shadcn-helper` / `mockdata-ja`) の install を推奨

## 完了基準

- `pnpm dev` で `localhost:3000` が立ち上がる
- ヒアリングで聞いた `project_name` / `client_name` / `description` が
  README.md / CLAUDE.md / package.json / layout.tsx の metadata に反映されている
- `.claude/settings.json` で `claude-skills` マーケットプレイスが自動認識される

## 注意事項

- 既に何かファイルがあるディレクトリで実行する場合は必ず確認を取る
- ユーザーが「現状のスタックではない」「別の構成にしたい」と言った場合は、
  どこをカスタマイズするか合意してからテンプレ展開する
- `package.json.template` のパッケージは FDE 標準セット。
  個別プロジェクトで不要なら、初回コミット後に剥がす
