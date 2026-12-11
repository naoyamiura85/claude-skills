# Changelog

このリポジトリの変更履歴。フォーマットは [Keep a Changelog](https://keepachangelog.com/) 準拠、バージョン番号は [Semantic Versioning](https://semver.org/) 準拠。

## [Unreleased]

### Security

- `conventions/architecture.md` の Basic Auth ひな形を `proxy.ts` (Next.js 16) に置き換え: 資格情報の既定値を削除、環境変数が未設定のとき Vercel 上と本番ビルドでは 503、Host (`vercel.app` など) による迂回を削除、定数時間の比較、matcher を完全一致形に
- `conventions/env-vars.md` の `.env.example` の例から、そのまま使える Basic Auth の値を削除

## [1.0.0] - 2026-05-14

### Added

- 初回リリース
- `memory/MEMORY.md` — v0 Team Memory (新規プロジェクト立ち上げフロー Step 0〜4 + DDS準拠ルール)
- `conventions/` 5ファイル — architecture / visual-rules / documentation / env-vars / responsive
- `skills/` 9つの v0 Custom Skills:
  - **技術実装系**: multi-client-dashboard / ai-streaming-route / format-helpers / mojibake-guard / device-frame-preview
  - **思考・レビュー系**: fde-scaffold / mockdata-ja / fde-design-review / fde-pitch-review
- `settings/` — v0 設定 sample (Custom Instructions / Agent Permissions)
- `scripts/` — build-zips.sh / verify.sh
- `.github/workflows/` — verify CI / release CI
- PR / Issue テンプレート

### Notes

- Hard rules: MEMORY.md ≤ 200 行 / 文字化けゼロ / 固有名混入ゼロ
- 設計思想ドキュメントとの紐付け: 各 skill の冒頭で参照原則を明示
