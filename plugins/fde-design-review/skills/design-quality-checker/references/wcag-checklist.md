# WCAG 2.2 AA 最小チェックリスト

FDE エンタープライズプロトで最低限満たすべき WCAG 2.2 Level AA の項目。
完全な WCAG 達成を目指すのではなく、「クライアントピッチで突っ込まれない」「本番リリース前のレビューで赤旗が立たない」レベルを目標にする。

## 知覚可能 (Perceivable)

### コントラスト

- **1.4.3 Contrast (AA)**: テキスト / 背景のコントラスト比 4.5:1 以上
  - 例外: 18pt 以上 or 14pt 太字なら 3:1 で OK
  - チェックツール: ブラウザ DevTools の Lighthouse / axe DevTools
- **1.4.11 Non-text Contrast (AA)**: UI コンポーネント (ボーダー / アイコン) のコントラスト 3:1 以上

#### 修正例

```css
/* ❌ 薄すぎる本文 */
color: #999; background: #fff; /* 比 2.85:1 */

/* ✅ */
color: var(--muted-foreground); /* oklch(0.556 0 0) ≈ #888 → 比 4.6:1 */
```

### 代替テキスト

- **1.1.1 Non-text Content (A)**: 画像に意味のある `alt`
  - 装飾画像: `alt=""` (空文字、属性自体は残す)
  - 機能的画像 (アイコンボタン): `aria-label` で説明

```tsx
// ❌
<img src="/logo.png" />

// ✅
<img src="/logo.png" alt="" /> {/* 装飾 */}
<img src="/chart.png" alt="2026 Q2 売上推移" /> {/* 意味あり */}
<button aria-label="閉じる"><XIcon /></button> {/* アイコンボタン */}
```

### 色だけで情報を伝えない

- **1.4.1 Use of Color (A)**: 色だけが情報手段になっていない

```tsx
// ❌ エラーが赤文字だけ
<div className="text-red-500">エラー</div>

// ✅ アイコン + テキスト + 色
<div className="text-destructive flex items-center gap-2">
  <AlertCircle className="w-4 h-4" />
  <span>入力エラー: メールアドレスを正しく入力してください</span>
</div>
```

## 操作可能 (Operable)

### キーボード操作

- **2.1.1 Keyboard (A)**: すべての機能がキーボードのみで操作可能
- **2.1.2 No Keyboard Trap (A)**: フォーカスが一箇所に固定されない (モーダル等は閉じられる)

#### よくある違反

```tsx
// ❌ div をボタンとして使う
<div onClick={handleClick}>クリック</div>

// ✅ button タグ
<button onClick={handleClick}>クリック</button>

// もし div を使う必要があるなら
<div
  role="button"
  tabIndex={0}
  onClick={handleClick}
  onKeyDown={e => (e.key === 'Enter' || e.key === ' ') && handleClick()}
>
  クリック
</div>
```

### フォーカス可視

- **2.4.7 Focus Visible (AA)**: キーボード操作時、フォーカス位置が視認可能
- **2.4.11 Focus Not Obscured Minimum (AA, WCAG 2.2)**: フォーカス要素が完全に隠されない

```css
/* ❌ outline 全消し */
*:focus { outline: none; }

/* ✅ カスタムリング (キーボードフォーカスのみ) */
*:focus-visible {
  outline: 2px solid var(--ring);
  outline-offset: 2px;
}
```

### タッチターゲット

- **2.5.8 Target Size Minimum (AA, WCAG 2.2)**: タッチ操作可能要素は 24 × 24 px 以上 (推奨 44 × 44)

```tsx
// ❌ アイコンサイズが小さすぎる
<button><X className="w-3 h-3" /></button>

// ✅
<button className="p-2 min-h-11 min-w-11">
  <X className="w-4 h-4" />
</button>
```

## 理解可能 (Understandable)

### 言語属性

- **3.1.1 Language of Page (A)**: ページの主言語が `lang` 属性で指定
- **3.1.2 Language of Parts (AA)**: 異なる言語部分は要素に `lang`

```html
<html lang="ja">
  <body>
    本日は <span lang="en">Black Friday</span> です。
  </body>
</html>
```

### フォーム

- **3.3.1 Error Identification (A)**: エラーがどこにあるか明示
- **3.3.2 Labels or Instructions (A)**: フォーム入力に label
- **3.3.3 Error Suggestion (AA)**: エラーに対する修正提案
- **3.3.4 Error Prevention (AA)**: 決定的な操作 (送信 / 削除) に確認ステップ

```tsx
// ❌ placeholder だけ
<input type="email" placeholder="メールアドレス" />

// ✅ label + placeholder + エラーメッセージ
<label htmlFor="email">メールアドレス</label>
<input id="email" type="email" placeholder="user@example.jp" aria-describedby="email-error" />
{error && <p id="email-error" className="text-destructive text-sm">{error}</p>}
```

## 堅牢 (Robust)

### ARIA の正しい使用

- **4.1.2 Name, Role, Value (A)**: カスタムウィジェットに適切な `role` / `aria-label`

```tsx
// ❌ role と要素のミスマッチ
<div role="button" aria-pressed="true">トグル</div> {/* button タグを使えばいい */}

// ✅
<button aria-pressed={isOn} onClick={toggle}>
  {isOn ? 'オン' : 'オフ'}
</button>
```

### 動的更新

- **4.1.3 Status Messages (AA)**: 状態変更を支援技術に通知

```tsx
// ✅ トースト通知に aria-live
<div role="status" aria-live="polite">
  保存しました
</div>
```

## WCAG 2.2 で追加された項目

### 2.4.11 Focus Not Obscured (Minimum) (AA)
フォーカスを受けた要素が他の要素 (固定ヘッダ等) に完全に隠されないこと。

```css
/* 固定ヘッダがあるなら */
:focus-visible {
  scroll-margin-top: 80px; /* ヘッダ高さ分のオフセット */
}
```

### 2.5.7 Dragging Movements (AA)
ドラッグ操作に代替手段 (タップ等) を提供。

### 2.5.8 Target Size (Minimum) (AA)
タッチターゲット 24 × 24 px 以上。

## クライアントピッチでよく聞かれる質問

- 「障害者対応はどうですか?」 → このチェックリストを通したことを答える
- 「色覚多様性は?」 → 「色だけで情報を伝えない」原則を例示
- 「読み上げソフト対応は?」 → VoiceOver / NVDA で実機テスト済みなら明言、未テストなら正直に
- 「公的機関にも納品できますか?」 → WCAG 2.2 AA レベルで設計と明言

## 検査ツール

実機 / プロト検査に使える:

- **axe DevTools** (Chrome 拡張): 自動検査の定番
- **Lighthouse** (Chrome 標準): Accessibility スコア
- **WAVE** (WebAIM): Web 上で URL を検査
- **Color Contrast Analyzer** (TPGi): コントラスト測定
- VoiceOver (macOS) / NVDA (Windows): スクリーンリーダー実機テスト
