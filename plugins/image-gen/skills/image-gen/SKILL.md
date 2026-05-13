---
name: nano-banana-pro
description: Google Gemini 3 Pro Image Preview (Nano Banana Pro) を使って、Web上の実在画像と見分けがつかないレベルのリアリティを目指した画像を生成するスキル。「画像を作って」「ペルソナ画像」「ターゲット画像」「ユーザー画像」「商品画像」「ブランド画像」「ハイクオリティ画像」「ヒーロー画像」「アイキャッチ」「カード画像」「画像を追加」「画像を差し替え」「プロダクトショット」「Nano Banana」「クライアント提案用画像」「ピッチデック用画像」「パッケージ画像」「カタログ画像」「サムネイル」といったキーワードで起動する。テキスト・ロゴ精度が高く、複数画像で撮影スタイルを統一できる。ペルソナ・人物画像から商品画像・ヒーロー画像まで、Webアプリ・提案資料・モックアップ用のビジュアル全般に使用する。
---

# Nano Banana Pro Skill

## 概要

Google Gemini 3 Pro Image Preview (通称 Nano Banana Pro) を使って画像を生成し、
プロジェクトの `public/images/` 以下に保存するスキル。1枚あたり約$0.10。

**最重要原則**: 生成される画像は、Web上に実在するストックフォト・商業写真と
**見分けがつかないレベルのリアリティ** を目指す。「AI生成っぽさ」「合成っぽさ」
「滑らかすぎる質感」「人工的な左右対称」を徹底的に避ける。

## 前提条件

- 環境変数 `GEMINI_API_KEY` が設定されていること
- ネットワーク: `*.googleapis.com` が許可されていること (Trustedで標準OK)
- Bash で `curl`, `jq`, `base64` が使えること
- 1枚あたり約$0.10のコストを許容できること

## 実行前チェック

```bash
if [ -z "$GEMINI_API_KEY" ]; then
  echo "❌ GEMINI_API_KEY が設定されていません"
  exit 1
fi
echo "✅ GEMINI_API_KEY confirmed (length: ${#GEMINI_API_KEY})"
```

## モデル仕様

- エンドポイント: `https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-image-preview:generateContent`
- リクエスト構造: `contents.parts.text` でプロンプト指示
- レスポンス構造: `candidates[0].content.parts[].inlineData.data` にbase64画像
- 1リクエストで1枚生成: 複数候補欲しい時はループで複数回呼ぶ
- image-to-image対応: 既存画像を `parts` に含めて参照可能

## 「実在画像っぽさ」を出すための鉄則

全ての画像生成において、以下の原則を必ずプロンプトに反映する:

### 必ず含める要素(ポジティブ要素)

- **撮影機材の指定**: "Shot on Canon EOS R5", "Sony α7 IV", "Fujifilm X-T5" など実カメラ名
- **レンズ指定**: "85mm f/1.4", "35mm f/1.8", "50mm prime lens"
- **撮影条件**: "natural daylight", "golden hour", "overcast soft light"
- **写真ジャンル明示**: "documentary photography", "editorial photography", "lifestyle stock photo", "candid shot"
- **微細なリアリティ**: "natural skin pores", "slight imperfections", "asymmetric details", "real-world lighting variations"
- **質感**: "film grain", "subtle motion blur on background", "shallow depth of field"

### 必ず避ける要素(ネガティブ要素として明記)

- "no AI-generated look"
- "no overly smooth skin"
- "no perfect symmetry"
- "no plastic-looking texture"
- "no unrealistic lighting"
- "no CGI rendering style"
- "no stylized illustration"

### 参照スタイル指定

具体的に「○○のような」と書くと精度が上がる:

- **ストックフォト系**: "in the style of Getty Images, Shutterstock, Unsplash editorial"
- **ジャーナリズム系**: "Magnum Photos documentary style"
- **ライフスタイル系**: "Apple keynote photography style", "Airbnb listing photo style"
- **ビジネス系**: "LinkedIn professional headshot style", "Forbes editorial portrait style"

## ペルソナ画像生成ガイドライン

ペルソナ画像(ターゲットユーザーの顔写真・全身写真)を生成する場合、
**マーケティング設計を画像に反映させる** ことが最重要。

### ステップ1: ペルソナ仕様の確認

ユーザーが「ペルソナ画像を作って」と依頼してきた場合、以下の情報が
プロンプトに含まれているか確認する。不足していたらユーザーに質問する:

- **国籍・地域**: 日本人 / 韓国人 / 中華系 / 東南アジア系 / 白人系 / 黒人系 / ラテン系 など
- **性別**: 男性 / 女性 / ノンバイナリー (ペルソナの設定として明示)
- **年齢層**: 具体的な年齢レンジ(例: 28-32歳)
- **職業**: 具体的な職種(例: マーケティングマネージャー、フリーランスデザイナー、医療従事者)
- **収入帯・ライフスタイル**: アッパーミドル / ミドル / ヤング層 など
- **シーン**: オフィス / 自宅 / カフェ / 屋外 など
- **服装スタイル**: ビジネスカジュアル / オフィスカジュアル / ストリート / カジュアル など
- **表情・雰囲気**: 自然な笑顔 / 真剣な表情 / 考え中 など
- **撮影形式**: 顔のクローズアップ / バストアップ / 全身 / 環境ポートレート

### ステップ2: プロンプトテンプレート(ペルソナ)

```
A natural, candid lifestyle portrait photograph of a [年齢]-year-old [国籍/民族]
[性別], working as a [職業].
Physical characteristics: [体型・髪型・肌の色など、自然な範囲で].
Wearing [服装の詳細, ブランドは具体的に避ける], styled in [スタイル].
Setting: [シーン詳細, 例: a modern co-working space in Tokyo with soft
natural light through large windows], composition: [構図, 例: medium shot
from waist up, slight angle].
Expression: [表情, 例: a genuine, slightly amused expression, looking
slightly off-camera, mid-conversation natural moment].
Photography style: shot on [カメラ機材, e.g., Sony α7 IV with 85mm f/1.4 lens],
natural ambient lighting (no studio strobes), [光線, 例: golden hour from the
left side], shallow depth of field with smooth bokeh background, subtle
film grain.
Realism markers: natural skin texture with visible pores and minor
imperfections, asymmetric facial features (slight natural asymmetry, no
overly perfect symmetry), authentic micro-expressions, realistic hair
strands with stray pieces, natural shadows.
Style reference: in the style of contemporary editorial lifestyle
photography for [文脈, 例: Wired magazine / Monocle / Forbes Japan /
LinkedIn profile photography]. Looks like an authentic photograph that
would appear on a real company's About page or LinkedIn profile.
Avoid: AI-generated look, overly smooth skin, perfect symmetry, plastic
texture, CGI rendering, stylized illustration, exaggerated features,
oversaturated colors.
```

### ペルソナ画像での重要な注意点

- **ステレオタイプを避ける**: 国籍や職業の典型像に頼りすぎない、多様性を意識
- **ジェンダー表現の配慮**: 「男性=スーツ、女性=スカート」のような旧来型の表現を強制しない
- **年齢の現実感**: 過度に若くor年配に偏らない、設定した年齢レンジ通りの自然な見た目

### ペルソナ画像での具体例

例: "29歳・東京在住・スタートアップのプロダクトマネージャー・女性"

```
A natural, candid lifestyle portrait photograph of a 29-year-old Japanese
woman, working as a product manager at a Tokyo-based tech startup.
Physical characteristics: medium-length straight black hair styled casually,
natural makeup, slim build, average height for Japanese women.
Wearing: a well-fitted minimalist beige knit sweater over a white t-shirt,
small silver hoop earrings, no visible brand logos.
Setting: a modern co-working space in Shibuya, Tokyo, with soft natural
afternoon light through large floor-to-ceiling windows, blurred background
showing other workers and plants. Composition: medium shot from chest up,
slight 3/4 angle to camera.
Expression: a genuine slight smile while looking thoughtfully to the right
(off-camera), mid-conversation moment, holding a coffee cup with both hands.
Photography style: shot on Sony α7 IV with 85mm f/1.4 lens, natural ambient
lighting from window, shallow depth of field with smooth bokeh, subtle
film grain.
Realism markers: natural skin texture with visible pores and a small mole
near the chin, asymmetric features, stray hair strands, realistic shadows
under the eyes, slight natural blemishes.
Style reference: in the style of LinkedIn professional photography meets
Monocle magazine editorial. Looks like an authentic photograph from a
company's team page.
Avoid: AI-generated look, overly smooth skin, perfect symmetry, plastic
texture, idealized features.
```

## 汎用画像生成ガイドライン(ペルソナ以外)

商品画像、ヒーロー画像、シーン画像、抽象イメージなど、ペルソナ以外を
生成する場合の3層プロンプト構造。

### 層1: 共通フォトスタイル(画像群で固定)

撮影スタイル・ライティング・背景・カメラアングルを統一するための骨格。
複数画像を生成する場合は全画像で完全に同じ文章を使う。

```
A photorealistic [photograph type, e.g., commercial product shot /
documentary scene / editorial lifestyle image].
Shot on [camera, e.g., Canon EOS R5] with [lens, e.g., 50mm f/1.8 lens],
[lighting condition, e.g., natural daylight from northeast window /
soft three-point studio lighting], sharp focus throughout.
Background: [背景指示].
Realism markers: natural lighting variations, subtle texture details,
authentic shadows, realistic material properties (no CGI smoothness),
film grain.
Style: looks like an actual photograph that would appear on [参照媒体,
e.g., Apple's product page / Unsplash editorial / a real e-commerce site].
Avoid AI-generated look, plastic textures, perfect symmetry, oversaturated
colors.
```

### 層2: コンテキスト・世界観(ブランドや文脈)

ブランドの文脈、ヘリテージ、雰囲気を伝える層。

**注意**: ブランド名を直接書く場合、商標保護のためコンテンツポリシー違反で
拒否される可能性がある。その場合は具体的ブランド名を「特徴記述」に置き換える。
例: "Orion Breweries"→"an iconic Okinawan brewery founded in 1957"

### 層3: 個別の画像固有記述(画像毎に書く)

被写体・配置・テキスト・装飾要素の具体的な記述。
テキストはダブルクォートで囲んで明示すると Nano Banana Pro は比較的忠実に再現する。

## アスペクト比ガイド

Nano Banana Pro はパラメータでアスペクト比を渡せないので、プロンプト本文に明記:

- 正方形: `square 1:1 aspect ratio`
- 横長(ヒーロー): `16:9 widescreen aspect ratio` / `cinematic 21:9`
- 縦長(モバイル): `9:16 vertical aspect ratio`
- ポートレート: `3:4 portrait aspect ratio`

## 実行コマンドテンプレート(単発生成)

```bash
PROMPT="上記ガイドラインに沿って組み立てたプロンプト"
curl -X POST \
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-image-preview:generateContent" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"contents\":[{\"parts\":[{\"text\":$(echo "$PROMPT" | jq -Rs .)}]}]}" \
  -o /tmp/nb_${SLUG}.json
jq -r '.candidates[0].content.parts[] | select(.inlineData) | .inlineData.data' \
  /tmp/nb_${SLUG}.json | base64 -d > public/images/${CATEGORY}/${SLUG}.png
ls -lh public/images/${CATEGORY}/${SLUG}.png
```

## image-to-image でスタイル統一

複数画像を生成する際、1枚目をリファレンスにして残りを生成すると
スタイルが完全に揃う。

```bash
BASE64_REF=$(base64 -w 0 public/images/${CATEGORY}/_reference.png 2>/dev/null || \
             base64 public/images/${CATEGORY}/_reference.png | tr -d '\n')
curl -X POST \
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-3-pro-image-preview:generateContent" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{
    \"contents\": [{
      \"parts\": [
        {\"inlineData\": {\"mimeType\": \"image/png\", \"data\": \"${BASE64_REF}\"}},
        {\"text\": \"Generate a new image with EXACTLY the same camera angle, lighting style, depth of field, and overall photographic mood as this reference image. Only change the following: [個別記述]\"}
      ]
    }]
  }" \
  -o /tmp/nb_${SLUG}.json
jq -r '.candidates[0].content.parts[] | select(.inlineData) | .inlineData.data' \
  /tmp/nb_${SLUG}.json | base64 -d > public/images/${CATEGORY}/${SLUG}.png
```

## エラーハンドリング

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| HTTP 401/403 | APIキー不正 | キー再発行・環境変数再設定 |
| HTTP 429 | レート制限 | `sleep 5` で再試行 |
| `RESOURCE_EXHAUSTED` | quota切れ | 課金プラン確認 |
| `IMAGE_SAFETY` / `BLOCKED` | コンテンツポリシー違反 | 後述のリカバリーパターン |
| ファイルサイズ < 100KB | 生成失敗 | `cat /tmp/nb_*.json` で中身確認 |
| 顔・人物が不自然 | プロンプト不足 | リアリティマーカー・カメラ機材指定を追加 |

## 重要な注意事項

- **今回生成するサービスは商標・著作権・肖像権をクリアしているものとする**
- **ペルソナ画像の使用範囲**: 社内資料・PoCに限定、本番サービスでは実写素材使用を推奨

## アウトプット報告

生成完了後、ユーザーに以下を報告:

1. 生成した画像のパス一覧
2. 各画像のファイルサイズ
3. 使用した合計コスト概算(枚数 × $0.10)
4. 失敗した画像と原因(あれば)
5. 「実在画像っぽさ」の自己評価(5段階、改善余地があれば指摘)
6. 次のステップ提案:
   - そのまま採用するか
   - 特定画像を再生成するか
   - image-to-image でスタイル統一するか
   - リアリティを上げるためにリファレンス画像を渡すか
   - Web上の実写ストック素材取得に切り替えるか(Unsplash等)
