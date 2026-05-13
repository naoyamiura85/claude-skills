# shadcn/ui ブロックカタログ

ブロックは複数のコンポーネントを組み合わせた「画面の塊」。
`pnpm dlx shadcn@latest add <block-id>` で components/ 直下に丸ごと展開される。

## ダッシュボード系

### `dashboard-01`
- 概要: サイドバー + 統計カード + チャート + データテーブルの王道構成
- 依存: `sidebar, card, chart, table, badge, separator`
- FDE 用途: エンタープライズ管理画面のひな型として最強
- コマンド: `pnpm dlx shadcn@latest add dashboard-01 --yes`

### `dashboard-02`
- 概要: AI チャット風 UI 同梱のダッシュボード
- 依存: `sidebar, command, dialog, chart, scroll-area`
- FDE 用途: AI 機能を打ち出すクライアント (Aflac, AEON FS の AI 提案系) で起点に

### `dashboard-03`
- 概要: モバイル意識のレスポンシブダッシュボード
- 依存: `drawer, sheet, card, chart`

### `dashboard-04` ~ `dashboard-07`
- 各種バリエーション。`dashboard-01` を基準に必要に応じて切り替え。

## サイドバー系

### `sidebar-01` ~ `sidebar-03`
- シンプルなサイドバー (アイコン+ラベル)
- 階層なし、フラット

### `sidebar-07`
- ネスト可能、折りたたみ対応のサイドバー
- 依存: `sidebar, dropdown-menu, breadcrumb, separator`
- FDE 用途: 機能数が多いエンタープライズ案件で必須

### `sidebar-08` ~ `sidebar-16`
- ユーザー切り替え、チーム切り替え、検索同梱 などのバリエーション
- 検索付きを使う場合は `sidebar-13`

## 認証系

### `login-01`
- メール+パスワード基本フォーム
- 依存: `card, form, input, button, label`

### `login-02`
- ソーシャルログインボタン付き

### `login-03`
- 2 カラム (左フォーム、右ビジュアル) のしゃれた構成
- 依存: `card, form, input, button, label`
- FDE 用途: クライアント向けピッチで「サインアップ画面サンプル」として強い

### `signup-01` / `signup-02`
- 新規登録フォーム

## チャート系

### `chart-area-01` ~ `chart-area-08`
- エリアチャートのバリエーション (積み上げ・線形・凹凸)

### `chart-bar-01` ~ `chart-bar-08`
- 棒グラフ (横・縦・グループ・積み上げ)

### `chart-line-01` ~ `chart-line-08`
- 線グラフ

### `chart-pie-01` ~ `chart-pie-08`
- 円グラフ (ドーナツ含む)

### `chart-radar-01` ~ `chart-radar-08`
- レーダーチャート

### `chart-radial-01` ~ `chart-radial-08`
- ラジアル/ゲージ系

### `chart-tooltip-*`
- カスタムツールチップサンプル

## 入力系

### `combobox-01`
- 検索可能セレクト

### `date-picker-01` ~ `date-picker-04`
- 日付・日付範囲・複数日付・年/月選択

## カレンダー系

### `calendar-01` ~ `calendar-32`
- 月表示・週表示・複数月並列・タイムスロット付きなど豊富

## マーケティング系

### `cta-*`, `feature-*`, `hero-*`, `pricing-*`
- LP 系の各セクション (FDE 用途は少なめ。クライアントピッチページで使う場合あり)

## FDE 起点パターン

| クライアント文脈 | 推奨起点ブロック |
| --- | --- |
| エンタープライズ管理画面 | `dashboard-01` + `sidebar-07` |
| AI/LLM 提案系 | `dashboard-02` + `command` |
| 営業向け分析ツール | `dashboard-01` + `chart-bar-04` + `chart-line-05` |
| 顧客サポート系 | `sidebar-13` + `dashboard-01` + `data-table` |
| 設定・管理コンソール | `sidebar-07` + `card` + `form` |
| BI/レポート系 | `chart-area-03` + `chart-bar-04` + `data-table` |

## 実行のコツ

- ブロックを `add` すると `app/dashboard/page.tsx` などサンプルページも一緒に生成される場合がある。
  既存ファイルと衝突するので、事前に `git status` で状態確認 → 必要に応じて手動マージ。
- 大型ブロック (`dashboard-01` 等) は `lucide-react`, `recharts`, `date-fns` 等の依存も増える。
  `package.json` に未追加なら自動で `pnpm add` が走る。
- `style` (`new-york` / `default`) を変えたい場合は `components.json` を編集してから `add` する。
