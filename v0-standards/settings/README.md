# settings/

v0 設定画面の sample。リポジトリには **テンプレ** だけ置き、各メンバーが自分の v0 アカウントに反映する。

| ファイル | v0 のどこに貼るか | スコープ |
|---|---|---|
| `custom-instructions.md` | Custom Instructions | **個人**（各自） |
| `agent-permissions.json` | Agent Permissions (Team タブ) | **チーム共通** |

## Custom Instructions の運用

- このリポジトリの `custom-instructions.md` は**サンプル**
- 各メンバーは自分の役割（リード / PM / デザイナー / エンジニア）に合わせて編集
- 個人カスタマイズ部分は repo に PR しない（個人領域）
- 共通部分（about FDE program / 文字化け禁止 / 固有名 NG 等）の改定は PR で

## Agent Permissions の運用

- このリポジトリの `agent-permissions.json` は **Team 標準**
- v0 → 設定 → Agent Permissions → **Team タブ** → このJSONを貼る → Save
- 変更したい場合は PR を出す
- 個人で一時的に厳しくしたいときは **User タブ** で上書き（repo には影響なし）

## Sandbox Network Policy

現状の標準は `"allow-all"`。

- 機密案件 (クライアントの実データを扱うデモ等) のときだけ、各自 User タブで個別ホワイトリスト化を検討
- ホワイトリスト案は `multi-client-dashboard` スキルや過去議論を参照
