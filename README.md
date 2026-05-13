# FDE Claude Skills Marketplace

FDE人材プロジェクト向けの Claude Code Plugin Marketplace。
提案資料・PoC・モックアップ制作を加速するスキル群を、Plugin Marketplace 形式で配布する。

## インストール手順

Claude Code 上で以下のコマンドを実行すると、このマーケットプレイスが追加されます。

```
/plugin marketplace add naoyamiura85/claude-skills
```

追加後、`/plugin` コマンドから利用したいプラグインを選択してインストールしてください。

### image-gen プラグインのインストール例

```
/plugin install image-gen@fde-claude-skills
```

インストール後、Claude Code 上で以下のようなキーワードを使うと自動的にスキルが起動します。

- 「ペルソナ画像を作って」
- 「ヒーロー画像を生成」
- 「商品画像を差し替え」
- 「ピッチデック用のアイキャッチを作って」
- 「Nano Banana で画像を作って」

## 提供プラグイン

| プラグイン | 説明 |
| --- | --- |
| [`image-gen`](./plugins/image-gen) | Google Gemini 3 Pro Image Preview (Nano Banana Pro) を使った高リアリティ画像生成スキル。ペルソナ・ヒーロー・商品・提案資料用ビジュアルを、Web上の実在画像と見分けがつかないレベルで生成する。 |

## 前提条件

### 共通

- Claude Code が利用できる環境
- Plugin Marketplace 機能が有効化されていること

### `image-gen` プラグイン固有

- 環境変数 `GEMINI_API_KEY` が設定されていること
- ネットワーク: `*.googleapis.com` への接続が許可されていること
- Bash で `curl`, `jq`, `base64` が使えること
- 1枚あたり約 $0.10 のコストが発生することを許容できること

## ディレクトリ構成

```
claude-skills/
├── .claude-plugin/
│   └── marketplace.json
├── plugins/
│   └── image-gen/
│       ├── .claude-plugin/
│       │   └── plugin.json
│       └── skills/
│           └── image-gen/
│               └── SKILL.md
└── README.md
```

## 開発・コントリビュート

新しいスキル・プラグインを追加する場合は次の手順で進めてください。

1. `plugins/<plugin-name>/` ディレクトリを作成
2. `plugins/<plugin-name>/.claude-plugin/plugin.json` でプラグインのメタデータを宣言
3. `plugins/<plugin-name>/skills/<skill-name>/SKILL.md` を追加(フロントマターに `name` と `description` を記載)
4. ルートの `.claude-plugin/marketplace.json` の `plugins` 配列にエントリを追加
5. プルリクエストを作成

## ライセンス・利用範囲

- 本リポジトリのスキルは FDE 人材プロジェクト内部での利用を想定しています。
- `image-gen` プラグインで生成される画像は、社内資料・PoC・提案資料用途を主眼としています。本番サービス利用時は、商標・著作権・肖像権の確認、および実写素材の利用を推奨します。
