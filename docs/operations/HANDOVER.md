# HANDOVER.md - 他プロジェクトへの展開ガイド

`claude-skills` マーケットプレイスを採用している v0 + Vercel + Claude Code プロジェクトを、別のクライアント案件に**移植 / 横展開**するための引き継ぎ資料。

「ゼロから始める」流れは [`README.md`](../../README.md) に集約してあります。本ドキュメントは **「すでに動いているこの仕組みを別の repo に持っていきたい人」** 向けです。

> ℹ️ **このドキュメントについて**
>
> 既に動いている v0 + Claude Code 環境を **別のクライアント案件 / 別 repo に横展開** する手順テンプレート。
> 本リポジトリの `claude-skills` マーケットプレイスを採用しているプロジェクト同士で、運用フローを揃えるための引き継ぎ資料として使う。
>
> プロジェクト個別の Skill (`.claude/skills/apply-toolbar-fix` 等) を移植する場合の手順を中心に書かれているが、`claude-skills` マーケットプレイスの 9 Plugin を使う場合は、`.claude/settings.json` の `extraKnownMarketplaces` + `enabledPlugins` を運ぶだけで済むので、本ドキュメント §4.2 は大幅に簡略化できる。

---

## 1. このドキュメントの目的と読み方

| 想定読者 | 読むべき場所 |
|---|---|
| 別の v0 プロジェクトを**新規**で立ち上げる人 | §3 + [`README.md`](../../README.md) |
| 既存の v0 プロジェクトに**この仕組みを後付け**したい人 | §4 + §5 |
| この仕組み自体を**理解**したい人 | §2 + [`README.md`](../../README.md) Part 2 |
| トラブルシュート | §6 + [`README.md`](../../README.md) §12 |

---

## 2. 何を移植するのか (全体マップ)

```
┌────────────────────────────────────────────────────────┐
│ 完成形 = 以下 4 つが揃っている状態                       │
├────────────────────────────────────────────────────────┤
│ ① ドキュメント                                          │
│    ・docs/SETUP.md                                     │
│    ・docs/SKILLS.md                                    │
│    ・CLAUDE.md (プロジェクト固有)                       │
│                                                        │
│ ② CI/Lint/Type 設定                                    │
│    ・.github/workflows/ci.yml                          │
│    ・eslint.config.mjs                                 │
│    ・tsconfig.json (大体そのまま)                       │
│    ・package.json scripts + packageManager             │
│                                                        │
│ ③ Skills                                                │
│    ・.claude/skills/apply-toolbar-fix/                 │
│    ・.claude/skills/audit-mojibake/                    │
│    ・.claude/skills/triage-ts-errors/                  │
│    ・.claude/skills/preflight-commit/                  │
│                                                        │
│ ④ MCP server 設定                                       │
│    ・.mcp.json (GitHub + Vercel など)                   │
└────────────────────────────────────────────────────────┘
```

これらが揃うと、**Toolbar コメント → Claude が自動修正 PR → 人がマージ** のループが回り始めます。

---

## 3. Path A: 新規プロジェクトの場合

新規であれば [`README.md`](../../README.md) Part 1 をそのまま頭から実行すれば完了します。

**最短ルート (慣れた人向け)**:

1. v0 で UI を生成 → **Sync with a repo** で GitHub に push
2. Vercel に Import → Toolbar Comments を Enabled
3. Claude Code Web で repo を Connect、新規セッション起動
4. このリポジトリの **`.claude/skills/`、`.github/workflows/ci.yml`、`eslint.config.mjs`、`CLAUDE.md`** を**そのままコピー**してから、§5 の「初回プロンプト」を投入

→ 30〜60 分で動作確認まで到達するはずです。

---

## 4. Path B: 既存 v0 プロジェクトへの後付け移植

既に動いている v0 製 Next.js repo を持っていて、後からこの運用に乗せる手順。

### 4.1 前提確認 (5 分)

```bash
# 移植先 repo に移動
cd /path/to/target-repo

# Node.js / pnpm が入っているか
node -v        # 20+ を推奨
pnpm -v        # 10+ を推奨

# 既存の状態を把握
ls -la .github/workflows .claude .mcp.json eslint.config.* CLAUDE.md 2>/dev/null
cat package.json | grep -E '"scripts"|packageManager' -A 5
```

確認ポイント:
- 既に `.claude/` や `CLAUDE.md` がある場合は**上書き前に内容確認**
- `eslint.config.*` が存在する場合は、本リポジトリのものとマージ判断が必要
- Vercel に既にデプロイ済みであることを前提とする

### 4.2 移植: 持っていくファイル

**そのままコピーして OK (project-agnostic):**

```bash
# 移植元 (動いている運用 repo) を別の場所に clone してから
SRC=/path/to/source-repo
DST=/path/to/target-repo

# CI
cp $SRC/.github/workflows/ci.yml $DST/.github/workflows/

# Skills (4 つすべて)
mkdir -p $DST/.claude/skills
cp -r $SRC/.claude/skills/apply-toolbar-fix $DST/.claude/skills/
cp -r $SRC/.claude/skills/audit-mojibake $DST/.claude/skills/
cp -r $SRC/.claude/skills/triage-ts-errors $DST/.claude/skills/
cp -r $SRC/.claude/skills/preflight-commit $DST/.claude/skills/

# 運用ドキュメント (参照用)
mkdir -p $DST/docs
cp $SRC/README.md $DST/docs/SETUP.md
cp $SRC/docs/SKILLS.md $DST/docs/
cp $SRC/docs/HANDOVER.md $DST/docs/   # 本ファイル

# ESLint config (確認後にコピー)
cp $SRC/eslint.config.mjs $DST/        # 既存があれば内容マージ
```

> 💡 **`claude-skills` マーケットプレイス採用のショートカット**
>
> 上記の `.claude/skills/` を個別コピーする代わりに、ターゲット repo の `.claude/settings.json` に以下を入れるだけで `fde-vercel-toolbar-loop` Plugin が同等機能を提供する:
> ```json
> {
>   "extraKnownMarketplaces": {
>     "claude-skills": {"source": "github", "owner": "naoyamiura85", "repo": "claude-skills"}
>   },
>   "enabledPlugins": {"fde-vercel-toolbar-loop@claude-skills": true}
> }
> ```
> Plugin 同梱なので skill のメンテも上流リポジトリ側 (`claude-skills`) で一元化される。

**カスタマイズが必要 (project-specific):**

- `CLAUDE.md` (repo root) — **必ず書き直す**。テンプレは §4.4
- `.mcp.json` — トークンとプロジェクト ID 差し替え (§4.5)
- `package.json` scripts — `typecheck` / `lint` の追加 (§4.6)
- `types/*.d.ts` — 使っている lib に応じて (§4.7)

### 4.3 ファイル別: 移植可否表

| ファイル | 持っていき方 | 要修正点 |
|---|---|---|
| `.github/workflows/ci.yml` | そのままコピー | node version / job 並列度のみ調整可 |
| `.claude/skills/*/SKILL.md` | 全 4 つそのまま | 不要 |
| `docs/SETUP.md` | そのままコピー | リポジトリ依存の例だけ調整 |
| `docs/SKILLS.md` | そのままコピー | §A の Skill 一覧は同じものを使うなら不要 |
| `docs/HANDOVER.md` | 持参 | 各プロジェクトの引き継ぎ事情を加筆 |
| `CLAUDE.md` | **テンプレ参照 + 書き直し** | 既知の地雷リストはプロジェクトごとに違う |
| `.mcp.json` | テンプレ参照 + 認証情報差し替え | GitHub PAT / project IDs |
| `eslint.config.mjs` | コピー + 既存ルールとマージ | 既にカスタマイズしてる場合は内容比較 |
| `tsconfig.json` | 既存維持で OK | `strict: true` は推奨 |
| `next.config.mjs` | 既存維持 | `typescript.ignoreBuildErrors: true` だけ確認 |
| `types/react-simple-maps.d.ts` | 該当 lib を使う場合のみ | 不使用なら不要 |

### 4.4 CLAUDE.md のテンプレ (移植先で必ず書く)

```markdown
# CLAUDE.md

このリポジトリで Claude Code セッションが共通して守るべき注意点。

新規セットアップから日常運用までの詳細は `docs/SETUP.md`
(Part 1 = セットアップ / Part 2 = 日常運用) を参照。

---

## 概要

- v0 で生成された **Next.js XX / React XX / TypeScript / Tailwind vX** プロジェクト
- Vercel にデプロイ、Vercel Toolbar コメントを起点に Claude が修正 PR を返す運用
- パッケージマネージャ: **pnpm XX**
- 主な検証: `pnpm typecheck` / `pnpm lint` / `pnpm build`

---

## ブランチ運用

- **main は触らない**。必ず `claude/<topic>-XXX` 形式の作業ブランチで PR を作る
- push の前に `pnpm typecheck` と `pnpm lint` がエラー 0 で通ることを確認

---

## 既知の地雷 (このプロジェクト固有)

<!-- ↓ プロジェクトごとに違う部分。最低でも以下のセクションを書く -->

### TypeScript

- (例) ◯◯ ファイルの型が data に追いついていない箇所がある
- (例) 「ignoreBuildErrors: true」は意図的に残している

### ESLint

- (例) v0 由来の noisy rule は warn に格下げしてある

### コンポーネント側の罠

- (例) shadcn の Button に cursor-pointer を追加済み

---

## このプロジェクトの Skills

`.claude/skills/` にコミット済み:

| 場面 | Skill |
|---|---|
| Toolbar コメント対応 | `/apply-toolbar-fix` |
| `���` (U+FFFD) を見つけた | `/audit-mojibake` |
| TS エラーが 20+ 件 | `/triage-ts-errors` |
| push 前の最終チェック | `/preflight-commit` |
```

「既知の地雷」セクションは、移植後の最初の数日〜数週で踏んだトラップを**そのつど追記していく**。これが資産化のキモです。

### 4.5 `.mcp.json` のテンプレ

```jsonc
// repo root に置いて commit する
{
  "mcpServers": {
    "github": {
      "transport": "http",
      "url": "https://api.githubcopilot.com/mcp/",
      "headers": {
        "Authorization": "Bearer ${GITHUB_TOKEN}"
      }
    },
    "vercel": {
      "transport": "http",
      "url": "https://mcp.vercel.com"
    }
  }
}
```

- `GITHUB_TOKEN` はローカルで `~/.zshrc` / `~/.bashrc` に export
- Web セッションでは **Workspace Secrets** に登録
- Vercel MCP は OAuth (初回 `/mcp` で `Authenticate`)

### 4.6 package.json の scripts 追加

```json
{
  "packageManager": "pnpm@10.33.0",
  "scripts": {
    "build": "next build",
    "dev": "next dev",
    "lint": "eslint .",
    "start": "next start",
    "typecheck": "tsc --noEmit"
  }
}
```

### 4.7 types/*.d.ts (使う lib のみ)

例えば `react-simple-maps` の型が無い場合は `types/react-simple-maps.d.ts` を追加。地図系を使うなら持参。

---

## 5. 移植後の動作確認チェックリスト

1. [ ] `pnpm install --frozen-lockfile` が通る
2. [ ] `pnpm typecheck` がエラー 0 で通る (大量に出るなら `/triage-ts-errors` で潰す)
3. [ ] `pnpm lint` がエラー 0 で通る (warning は OK)
4. [ ] `LC_ALL=C grep -rlnP $'\xef\xbf\xbd' .` で mojibake が 0 件
5. [ ] PR を 1 つ出して GitHub Actions の `typecheck` / `lint` / `build` が緑
6. [ ] Vercel Preview Deploy が READY
7. [ ] プレビューURL の右下に💬が見える
8. [ ] Claude Code セッション内で `/` を打って 4 つの Skill が候補に出る
9. [ ] `/mcp` で GitHub / Vercel が Connected
10. [ ] Toolbar に試しコメント → 1〜2 分以内に Claude セッションが自動再開して fix が来る (Web の場合)

---

## 6. 今回の学び (移植先で必ず効くもの)

実際の運用で踏んだ落とし穴を一覧化。**移植先でも高い確率で再発する**ので先に潰しておくとよい。

| 学び | 対処 / 参照 |
|---|---|
| v0 生成コードは **型エラーが大量**にあるのが普通 | `next.config.mjs` の `ignoreBuildErrors: true` は残す。`/triage-ts-errors` Skill 参照 |
| v0 生成 ESLint も **noisy** | `eslint.config.mjs` で `react/no-unescaped-entities` 等を warn 化 |
| **`pnpm/action-setup`** と **`packageManager`** が競合する | CI は `corepack enable` を使う (`.github/workflows/ci.yml` 参照) |
| **データに型が追いつかない**ことが日常 | 型を optional に広げる方向で吸収する。データ書き換えは別 PR |
| **U+FFFD `���` 文字化け** が copy/paste 経由で混入 | `/audit-mojibake` Skill で定期チェック (本マーケットプレイスでは `mojibake-guard` v0 Skill / v0-standards 配下も参照) |
| `recharts` の `<text>` に **同名 attribute 2 個書くと TS17001** | レビュー時に注意 |
| shadcn の **Button に cursor-pointer がない** | デフォルトは指カーソルが出ない仕様 |
| Toolbar → Claude は **直接 webhook ではない** | Vercel "Preview Comments" check → GitHub CI failure → Auto-fix の間接ルート |
| Webhook 通知は **エコー (中間状態)** で重複到着する | 毎回 `list_toolbar_threads(unresolved)` で再確認してから動く |
| **main で session を作らない** | GitHub Branch Protection で main への直接 push を禁止 |
| Local font fetch がオフラインで落ちる | local build 検証は当てにせず、Vercel / GH Actions で検証 |

---

## 7. FAQ

**Q. 既存の repo にすでに別の CI / ESLint 設定がある場合は?**

A. **マージ判断が必要**。本リポジトリの `ci.yml` は typecheck / lint / build の最小構成なので、既存に他のジョブがあるなら**追加**で入れる形にする。ESLint は基底ルールを残しつつ、v0 noise を warn 化するパッチだけ持っていくのが安全。

**Q. ローカルで Web セッションを使うのと CLI を使うのはどっちがいい?**

A. 個人で完結する作業 → **CLI**、運用ループ (Toolbar の自動修正) → **Web**。両方使うのが現実解。両者は `~/.claude/` を共有するので認証は 1 回で済む (Web のみ別)。

**Q. Skill を書き換えたら全プロジェクトに波及させたい**

A. プロジェクト固有 Skill (`.claude/skills/`) を個別コピーしている場合は手動コピーが必要。**`claude-skills` マーケットプレイス経由**で配布している Plugin (`fde-vercel-toolbar-loop` 等) は、上流の `claude-skills` リポジトリで変更すると全採用プロジェクトに波及する。**新案件ほど Plugin 方式に倒すのを推奨**。

**Q. CI が遅い**

A. typecheck / lint / build を **並列ジョブ**にしてあるので、最も遅い build (~3-5 min) でほぼ律速。直列にすると倍以上かかるので必ず並列を維持する。

**Q. Vercel Toolbar は無料プランで使える?**

A. **Vercel Hobby (無料)** でも Toolbar Comments は使える。Production 機能を組織で使うなら Pro。Claude Code Web 側は **Anthropic Pro 以上** が必要。

**Q. GitHub Branch Protection を入れると Claude が動かなくならない?**

A. **Claude は PR ブランチに push するだけ**なので影響なし。main への直接 push だけを禁止する。Auto-merge も基本オフなのでマージは人間。

---

## 8. 関連リンク

### このリポジトリ内

- [`README.md`](../../README.md) - セットアップ〜日常運用の総合ガイド
- [`SKILLS.md`](./SKILLS.md) - Claude Code Skills + MCP の汎用セットアップ

### 公式

- Claude Code: https://code.claude.com/docs/
- Vercel Toolbar: https://vercel.com/docs/workflow-collaboration/comments
- v0 → GitHub: https://v0.app/docs/integrations#github
- Anthropic プラン: https://claude.com/pricing
