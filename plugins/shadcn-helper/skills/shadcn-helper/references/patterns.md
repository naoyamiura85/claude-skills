# FDE 頻出パターン

クライアントピッチ用エンタープライズプロトで頻出するコンポーネント組み合わせ。
「ダッシュボード組んで」「AI チャット作って」のような要望が来たら、
ここから該当パターンを選んで一括追加する。

## パターン 1: エンタープライズダッシュボード起点

**ユースケース**: 経営者・部門長向け管理画面の初期構成。
**FDE 案件例**: Aflac LTV ダッシュボード、AEON FS 顧客 360 ビュー、Toyota セールス分析

```bash
pnpm dlx shadcn@latest add \
  sidebar breadcrumb separator \
  card chart data-table badge \
  button dropdown-menu avatar \
  --yes
```

**最小レイアウト例**:

```tsx
import { SidebarProvider, Sidebar, SidebarContent } from '@/components/ui/sidebar'
import { Card, CardHeader, CardTitle, CardContent } from '@/components/ui/card'

export default function Page() {
  return (
    <SidebarProvider>
      <Sidebar>
        <SidebarContent>{/* nav items */}</SidebarContent>
      </Sidebar>
      <main className="flex-1 p-6 space-y-6">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
          {[1,2,3,4].map(i => (
            <Card key={i}>
              <CardHeader>
                <CardTitle>KPI {i}</CardTitle>
              </CardHeader>
              <CardContent>{/* metric */}</CardContent>
            </Card>
          ))}
        </div>
        {/* chart + data-table 等 */}
      </main>
    </SidebarProvider>
  )
}
```

## パターン 2: AI 対話 UI

**ユースケース**: チャット型 AI アシスタント。
**FDE 案件例**: Aflac AI 営業支援、AEON FS Open Money for Kids AI 提案、Fuji TV CX Compass

```bash
pnpm dlx shadcn@latest add \
  command dialog sheet scroll-area \
  avatar input button \
  separator badge \
  --yes
```

**メッセージ表示の基本構造**:

```tsx
import { Avatar, AvatarFallback } from '@/components/ui/avatar'
import { ScrollArea } from '@/components/ui/scroll-area'
import { Input } from '@/components/ui/input'
import { Button } from '@/components/ui/button'

export function ChatPane({ messages }: { messages: { role: 'user' | 'assistant'; content: string }[] }) {
  return (
    <div className="flex flex-col h-full">
      <ScrollArea className="flex-1 p-4">
        {messages.map((m, i) => (
          <div key={i} className="flex gap-3 mb-4">
            <Avatar><AvatarFallback>{m.role === 'user' ? 'U' : 'AI'}</AvatarFallback></Avatar>
            <div className="flex-1">{m.content}</div>
          </div>
        ))}
      </ScrollArea>
      <div className="flex gap-2 p-3 border-t">
        <Input placeholder="メッセージを入力" />
        <Button>送信</Button>
      </div>
    </div>
  )
}
```

`@ai-sdk/react` の `useChat` フック連携も `fde-scaffold` の `package.json` で同梱済み。

## パターン 3: 分析画面

**ユースケース**: 多面的なデータ可視化、ドリルダウン。
**FDE 案件例**: Suntory Digital Twin、Fuji TV People Model、Seven-Eleven 来店分析

```bash
pnpm dlx shadcn@latest add \
  tabs card chart data-table \
  select calendar date-picker \
  badge separator button \
  --yes
```

**タブ切り替え + チャート + テーブルの基本構造**:

```tsx
import { Tabs, TabsList, TabsTrigger, TabsContent } from '@/components/ui/tabs'
import { Card, CardContent } from '@/components/ui/card'

export default function AnalyticsPage() {
  return (
    <div className="space-y-6 p-6">
      <Tabs defaultValue="overview">
        <TabsList>
          <TabsTrigger value="overview">概要</TabsTrigger>
          <TabsTrigger value="segments">セグメント別</TabsTrigger>
          <TabsTrigger value="cohorts">コホート分析</TabsTrigger>
        </TabsList>
        <TabsContent value="overview">
          <Card><CardContent>{/* チャート群 */}</CardContent></Card>
        </TabsContent>
        {/* 他タブ */}
      </Tabs>
    </div>
  )
}
```

## パターン 4: 設定画面

**ユースケース**: ユーザー設定、組織設定、機能ON/OFF。

```bash
pnpm dlx shadcn@latest add \
  form input textarea select \
  switch checkbox radio-group \
  card label separator \
  button alert-dialog \
  --yes
```

**フォーム検証パターン (`zod` + `react-hook-form`)**:

```tsx
'use client'

import { z } from 'zod'
import { useForm } from 'react-hook-form'
import { zodResolver } from '@hookform/resolvers/zod'
import { Form, FormField, FormItem, FormLabel, FormControl, FormMessage } from '@/components/ui/form'
import { Input } from '@/components/ui/input'
import { Button } from '@/components/ui/button'

const schema = z.object({
  email: z.string().email('メール形式で入力してください'),
  name: z.string().min(2, '2 文字以上'),
})

export function SettingsForm() {
  const form = useForm<z.infer<typeof schema>>({
    resolver: zodResolver(schema),
    defaultValues: { email: '', name: '' },
  })

  function onSubmit(values: z.infer<typeof schema>) {
    console.log(values)
  }

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-4">
        <FormField
          control={form.control}
          name="email"
          render={({ field }) => (
            <FormItem>
              <FormLabel>メール</FormLabel>
              <FormControl><Input {...field} /></FormControl>
              <FormMessage />
            </FormItem>
          )}
        />
        <Button type="submit">保存</Button>
      </form>
    </Form>
  )
}
```

## パターン 5: テーブル中心画面 (CRM/受発注)

**ユースケース**: 大量データの一覧、絞り込み、編集。
**FDE 案件例**: McDonald's 来店履歴、Honda ディーラー受注、SMBC 顧客リスト

```bash
pnpm dlx shadcn@latest add \
  data-table table pagination \
  select date-picker input \
  badge dropdown-menu \
  dialog sheet \
  card button \
  --yes
```

`@tanstack/react-table` ベースで sorting/filtering/pagination を実装。
編集は `sheet` で右ペインを出すパターンが FDE 標準。

## パターン 6: ピッチデック風 1 枚絵

**ユースケース**: クライアント提案資料に貼り付ける UI スクショ用。

```bash
pnpm dlx shadcn@latest add \
  card badge separator avatar \
  button progress \
  --yes
```

`framer-motion` でフェードイン演出を入れると見栄えが上がる。

## 組み合わせの優先順位

最初の 1 時間で揃えたいベースセット (これだけあれば 8 割の画面が組める):

```bash
pnpm dlx shadcn@latest add \
  button card input label textarea select \
  badge avatar separator skeleton \
  dialog sheet popover tooltip sonner \
  form table tabs sidebar dropdown-menu \
  --yes
```

その後、案件に応じて `data-table`、`chart`、`command`、`calendar` 等を足す。
