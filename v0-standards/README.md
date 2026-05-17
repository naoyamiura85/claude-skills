# dentsu FDE Standards (v0 配布レイヤー)

> このディレクトリは **`naoyamiura85/claude-skills` リポジトリの v0 配布サブパッケージ**として配置されている。
> ルートの Claude Code Plugin Marketplace と並走する形で、同一リポジトリ内で v0 向け Custom Skills / Team Memory を管理する。
> CI ワークフローはルート `.github/workflows/` に統合済み (verify.yml が `v0-standards/` 配下を検査する)。

dentsu FDE (Frontend Dev for Enterprise) プログラムの**標準パッケージ**を一元管理するサブパッケージ。

含むもの：
- v0 用 **MEMORY.md** + **conventions/** (チーム共通の技術規約)
- v0 用 **Custom Skills** 9つ (技術実装系 / 思考レビュー系)
- v0 用 **設定 sample** (Custom Instructions / Agent Permissions)
- **配布スクリプト** (zip 生成・検証 CI)

設計思想：
- **II.1 暗黙知の形式知化** — 個人ノウハウをドキュメント・スキルとして外部化
- **II.4 配布の摩擦を最小化** — `pnpm install` 不要、1コマンドで全 zip 生成
- **V.4 標準を実装することは戦略インフラ** — このリポジトリ自体が FDE の戦略基盤

---

## ディレクトリ構造

```
.
├── memory/MEMORY.md                  # v0 Team Memory (200行以内)
├── conventions/                      # MEMORY.md から参照される詳細
├── skills/                           # 9つの v0 Custom Skills
├── settings/                         # v0 設定 sample
├── scripts/                          # 配布・検証スクリプト
└── (CI ルート `.github/workflows/` に統合済み)
```

---

## クイックスタート

### 既存メンバー（リポジトリを clone した直後）

```bash
git clone https://github.com/naoyamiura85/claude-skills
cd claude-skills/v0-standards

# 全 skill を dist/ に zip 化
bash scripts/build-zips.sh

# v0 設定画面でインポート:
# - memory/MEMORY.md → v0 Memories (Team タブ)
# - conventions/*.md → v0 Memories の同名サブフォルダ
# - dist/*.zip → v0 Custom Skills (Team タブ) で Import ZIP
# - settings/custom-instructions.md → v0 Custom Instructions (各自)
# - settings/agent-permissions.json → v0 Agent Permissions (Team タブ)
```

### 新規メンバー（オンボーディング）

1. このリポジトリの GitHub Release から最新の `dist.zip` をダウンロード
2. v0 設定画面で上記の手順に従ってインポート
3. `skills/fde-scaffold/SKILL.md` の手順に従って Hello World プロジェクトを試す

---

## 開発フロー (PR)

1. issue を立てる（improvement / bug / new-skill のテンプレあり）
2. ブランチを切る (`feature/<topic>`)
3. 変更を加える
4. **必ず**ローカルで検証:
   ```bash
   bash scripts/verify.sh
   ```
5. PR を出す（テンプレに従う）
6. CI が緑になることを確認
7. レビュー → merge

### Hard rules（破ったら CI が落ちる）

- `MEMORY.md` は **200行以下** (v0 のロード制限)
- 各 `SKILL.md` は **500行以下推奨**（強制ではないが警告）
- 全ファイルで **文字化け `\uFFFD` ゼロ**
- 全ファイルで **固有名（個人名）ゼロ**

---

## リリースフロー

新しい安定版がまとまったら：

```bash
# main にマージ済みの状態で
git tag v1.2.0
git push origin v1.2.0
```

GitHub Actions が自動で：
1. 全 skill を zip 化
2. `MEMORY.md` + `conventions/` + 全 zip を `dist.zip` にまとめる
3. GitHub Release として公開

新規メンバーはこの Release から最新版を1ファイルで取得できる。

---

## v0 で直接編集してはいけない理由

「真実のソース (single source of truth)」は **GitHub**。v0 の UI で直接スキルや MEMORY.md を編集すると、リポジトリとの乖離が発生する。

例外: 軽微な実験や個人レベルの調整は v0 で先に試して良い。ただし、それを「チーム標準」として採用する瞬間に、必ず PR を出してリポジトリ側に反映する。

これは設計思想 **II.1「暗黙知の形式知化」** の運用そのもの。

---

## 関連ドキュメント

- 設計思想ドキュメント（チーム共有ドライブ / Notion）
- 各 SKILL.md の冒頭フロントマター（description）にトリガーキーワードあり
- conventions/*.md は MEMORY.md からのリンクで自然にロードされる

---

## ライセンス / 機密区分

本サブパッケージは **dentsu FDE プログラム発の標準パッケージ**として作られているが、内容は汎用の Next.js / v0 開発ノウハウなので、リポジトリは Public でも利用可能。クライアント案件の実コードや実データ・社内固有名は**絶対に含めない**方針 (`skills/mockdata-ja/` の規約に従う)。

機密性が必要な project-specific な拡張や client-specific Skill は、各プロジェクトの Private repository 側で別管理する。

クライアント案件の実コードや実データは**絶対に含めない**。サンプル例も架空データのみ使う（`skills/mockdata-ja/` の規約に従う）。
