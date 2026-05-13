# shadcn/ui コンポーネント一覧

★ = FDE 案件で頻出 (毎案件で 1 回以上使う)
☆ = 案件によって使う

## レイアウト・ナビゲーション

| コンポーネント | 説明 | FDE 頻度 |
| --- | --- | --- |
| `sidebar` | サイドバー (折りたたみ・ネスト対応) | ★ |
| `navigation-menu` | グローバルナビメニュー | ☆ |
| `breadcrumb` | パンくず | ★ |
| `tabs` | タブ切り替え | ★ |
| `separator` | 区切り線 | ★ |
| `scroll-area` | カスタムスクロール | ☆ |
| `resizable` | リサイズ可能ペイン | ☆ |
| `aspect-ratio` | アスペクト比保持コンテナ | ☆ |

## フォーム

| コンポーネント | 説明 | FDE 頻度 |
| --- | --- | --- |
| `form` | `react-hook-form` + `zod` 統合 | ★ |
| `input` | テキスト入力 | ★ |
| `textarea` | 複数行テキスト | ★ |
| `label` | ラベル | ★ |
| `select` | セレクトボックス | ★ |
| `checkbox` | チェックボックス | ★ |
| `radio-group` | ラジオボタン | ☆ |
| `switch` | トグル | ★ |
| `slider` | スライダー | ☆ |
| `combobox` | 検索可能セレクト | ★ |
| `date-picker` | 日付選択 (`react-day-picker` 連携) | ★ |
| `calendar` | カレンダー単体 | ☆ |
| `input-otp` | OTP 入力 | ☆ |

## データ表示

| コンポーネント | 説明 | FDE 頻度 |
| --- | --- | --- |
| `card` | カード (見出し+本文+フッタ) | ★ |
| `data-table` | ソート・フィルタ付きテーブル | ★ |
| `table` | プレーンテーブル | ☆ |
| `chart` | recharts ラッパー (線・棒・エリア・円) | ★ |
| `badge` | バッジ (ステータス表示) | ★ |
| `avatar` | アバター画像 | ★ |
| `progress` | プログレスバー | ☆ |
| `skeleton` | ローディングプレースホルダ | ★ |
| `pagination` | ページネーション | ★ |
| `accordion` | アコーディオン | ☆ |
| `collapsible` | 折りたたみ | ☆ |
| `carousel` | カルーセル | ☆ |

## オーバーレイ

| コンポーネント | 説明 | FDE 頻度 |
| --- | --- | --- |
| `dialog` | モーダルダイアログ | ★ |
| `sheet` | サイドシート (右/左/上/下) | ★ |
| `drawer` | モバイル用ボトムシート | ☆ |
| `popover` | ポップオーバー | ★ |
| `tooltip` | ツールチップ | ★ |
| `hover-card` | ホバー時カード | ☆ |
| `alert-dialog` | 確認ダイアログ | ★ |
| `sonner` | トースト (推奨) | ★ |
| `toast` | (旧) トースト。新規は `sonner` 推奨 | ✗ |
| `command` | コマンドパレット (cmd+K) | ★ |
| `context-menu` | 右クリックメニュー | ☆ |
| `dropdown-menu` | ドロップダウンメニュー | ★ |
| `menubar` | メニューバー (デスクトップ風) | ☆ |

## アクション

| コンポーネント | 説明 | FDE 頻度 |
| --- | --- | --- |
| `button` | ボタン (variant: default/secondary/outline/ghost/destructive/link) | ★ |
| `toggle` | トグルボタン | ☆ |
| `toggle-group` | トグルボタン群 | ☆ |

## ステータス・通知

| コンポーネント | 説明 | FDE 頻度 |
| --- | --- | --- |
| `alert` | インラインアラート | ★ |
| `badge` | バッジ (上記再掲) | ★ |
| `sonner` | トースト (上記再掲) | ★ |

## まとめ買いセット (FDE 標準)

新規プロジェクト立ち上げ直後、最低限揃えておくと作業が早い:

```bash
pnpm dlx shadcn@latest add \
  button card input label textarea select \
  badge avatar separator skeleton \
  dialog sheet popover tooltip sonner \
  form table tabs \
  sidebar dropdown-menu \
  --yes
```

20 個前後で、ほとんどの画面構築に対応できる。

## バージョン情報

- `style`: `new-york` (推奨)
- `baseColor`: `neutral` (FDE 標準。クライアントブランドカラーは CSS 変数で上書き)
- `RSC`: `true` (Next.js App Router 前提)
- `iconLibrary`: `lucide`
