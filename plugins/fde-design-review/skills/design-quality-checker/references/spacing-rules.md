# 8px グリッド運用ルール

FDE エンタープライズプロトで採用する余白規約。
8px の倍数 (場合により 4px の倍数) で余白を統一する。

## 基本原則

### スケール

| 用途 | px | rem | Tailwind |
| --- | --- | --- | --- |
| Inline 内余白 | 4 | 0.25 | `gap-1` / `p-1` |
| 要素間 (密) | 8 | 0.5 | `gap-2` / `p-2` |
| 要素間 (標準) | 16 | 1.0 | `gap-4` / `p-4` |
| 要素間 (広) | 24 | 1.5 | `gap-6` / `p-6` |
| ブロック間 (近) | 32 | 2.0 | `gap-8` / `p-8` |
| ブロック間 (中) | 48 | 3.0 | `gap-12` |
| セクション間 | 64 | 4.0 | `gap-16` |
| 大セクション | 96 | 6.0 | `gap-24` |

### 「使ってはいけない」値

- 1px, 2px, 3px: ボーダー以外で使わない
- 5px, 7px, 9px, 10px, 11px, 13px, 15px: 8 の倍数でない値
- 18px, 20px (※ 16 か 24 に丸める)

## 余白の意味付け

### 1. グループを示す余白

要素同士が「同じグループ」と認識される距離: **8 〜 16px**

```tsx
// カード内の見出しと本文 (近い = 同じグループ)
<Card>
  <CardHeader className="space-y-1"> {/* 4px */}
    <CardTitle>タイトル</CardTitle>
    <CardDescription>サブ説明</CardDescription>
  </CardHeader>
</Card>
```

### 2. 区切りを示す余白

要素同士が「別のグループ」と認識される距離: **24 〜 48px**

```tsx
// カード間の余白 (24px = 別のグループ)
<div className="grid grid-cols-3 gap-6">
  <Card>...</Card>
  <Card>...</Card>
  <Card>...</Card>
</div>
```

### 3. 強調を示す余白

特に重要な要素を周囲から際立たせる: **48 〜 96px**

```tsx
// ヒーローセクションの上下余白
<section className="py-20">
  <h1>強調されたタイトル</h1>
</section>
```

## レイアウト規約

### ページレベル

```tsx
<div className="container mx-auto px-6 py-12 space-y-12">
  <section>...</section>
  <section>...</section>
</div>
```

- `container`: 最大幅制御 (Tailwind 標準 or `max-w-7xl`)
- `mx-auto`: 中央寄せ
- `px-6`: 左右余白 24px (mobile では `px-4` も可)
- `py-12`: 上下余白 48px
- `space-y-12`: セクション間 48px

### カードレベル

```tsx
<Card className="p-6">  {/* 全方向 24px */}
  <CardHeader className="space-y-2 pb-4"> {/* 8px / 16px */}
    <CardTitle>タイトル</CardTitle>
    <CardDescription>サブ</CardDescription>
  </CardHeader>
  <CardContent className="space-y-4"> {/* 16px */}
    {/* 本文 */}
  </CardContent>
</Card>
```

### フォームレベル

```tsx
<form className="space-y-6"> {/* フィールドグループ間 24px */}
  <FormField>
    <FormItem className="space-y-2"> {/* label と input の間 8px */}
      <FormLabel>名前</FormLabel>
      <FormControl><Input /></FormControl>
      <FormMessage /> {/* エラー文 */}
    </FormItem>
  </FormField>
  <Button type="submit" className="mt-8">送信</Button> {/* CTA は強調的に離す */}
</form>
```

## グリッドの一貫性

### ガター幅

| グリッド | gap | Tailwind |
| --- | --- | --- |
| 詰め (アバター並び) | 8px | `gap-2` |
| 標準 (カード並び) | 16-24px | `gap-4` / `gap-6` |
| 広 (フィーチャー並び) | 32-48px | `gap-8` / `gap-12` |

### 列数

| Breakpoint | 推奨列数 |
| --- | --- |
| 〜 640px | 1 |
| 640〜768px | 2 |
| 768〜1024px | 2-3 |
| 1024〜1440px | 3-4 |
| 1440px〜 | 4-6 |

```tsx
<div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
  {/* カード群 */}
</div>
```

## アライメント

### 横方向

- 左揃え: 本文・リスト・テーブルセル (text)
- 中央揃え: 見出し・空状態 (Empty State)・モーダル本文
- 右揃え: 数値・通貨・ボタン群

### 縦方向

- 上端揃え: カード内テキスト (高さが異なる場合)
- 中央揃え: アイコン + テキストのインライン
- 下端揃え: 価格表示 (大きいフォントと小フォントの混在)

```tsx
// アイコン + テキストの中央揃え
<div className="flex items-center gap-2">
  <Icon className="w-4 h-4" />
  <span>ラベル</span>
</div>

// 価格表示の下端揃え
<div className="flex items-baseline gap-1">
  <span className="text-3xl font-bold">1,234</span>
  <span className="text-sm text-muted-foreground">円</span>
</div>
```

## モバイル特有の余白

### Safe Area

iPhone のノッチ / ホームインジケータ対策:

```tsx
<header className="pt-[env(safe-area-inset-top)]">...</header>
<footer className="pb-[env(safe-area-inset-bottom)]">...</footer>
```

### タッチターゲット

- 操作可能要素は **最低 44 × 44 px**
- Tailwind: `min-h-11 min-w-11`

```tsx
<button className="p-2 min-h-11 min-w-11">
  <Icon />
</button>
```

## よくある違反

### 1. 余白を勘で決める

```tsx
// ❌ なぜ 13px なのか分からない
<div style={{ marginTop: '13px' }}>

// ✅ 8 の倍数
<div className="mt-4"> {/* 16px */}
```

### 2. 余白の意味が混在

```tsx
// ❌ カード間 16px、カードと見出しの間 16px → 階層が崩れる
<div className="space-y-4">
  <h2>セクションタイトル</h2>
  <Card>...</Card>
  <Card>...</Card>
</div>

// ✅ 見出しとカード群の間は広く、カード間は標準
<div>
  <h2 className="mb-6">セクションタイトル</h2>
  <div className="grid gap-4">
    <Card>...</Card>
    <Card>...</Card>
  </div>
</div>
```

### 3. パディングがコンポーネントごとに違う

```tsx
// ❌ ばらつき
<Card className="p-3">A</Card>
<Card className="p-5">B</Card>
<Card className="p-6">C</Card>

// ✅ 統一 (FDE 標準は p-6)
<Card className="p-6">A</Card>
<Card className="p-6">B</Card>
<Card className="p-6">C</Card>
```

## チェックリスト

レビュー時に確認:

- [ ] 余白は 4, 8, 16, 24, 32, 48, 64, 96 のいずれか
- [ ] グループ内 8〜16px / グループ間 24〜48px / セクション間 64〜96px
- [ ] カード / フォーム / ボタン群のパディングが画面内で統一
- [ ] グリッドのガター幅が同じ画面内で統一
- [ ] レスポンシブで列数が適切に変わる
- [ ] タッチターゲットが 44 × 44 px 以上
- [ ] Safe Area が考慮されている (モバイル)
