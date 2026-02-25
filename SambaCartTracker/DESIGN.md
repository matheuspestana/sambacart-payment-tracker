# UI Design: Differentiating Payment Methods and Statuses

This document explains how the UI was designed to help customers instantly identify their payment method, understand their current status, and know what to do next.

## 1. Payment Method Visual Differentiation

### Brand Colors

Each payment method has a dedicated brand color used consistently across the entire app — in icons, the segmented picker, action buttons, and next-step callout boxes:

| Method | Color | SF Symbol | Rationale |
|--------|-------|-----------|-----------|
| PIX | `.green` | `bolt.fill` | Matches PIX branding; bolt conveys instant speed |
| Boleto | `.orange` | `doc.text.fill` | Warm, attention-drawing; document conveys the payment slip |
| Credit Card | `.blue` | `creditcard.fill` | Trustworthy, institutional; directly recognizable |

Colors are defined in `PaymentMethod.brandColor` and icons in `PaymentMethod.iconName`.

### Method Icons

`PaymentMethodIcon` renders each method as a 40pt circle (default) with the SF Symbol centered at 45% of the circle size. The circle background uses the method's brand color at 12% opacity, and the icon itself uses the brand color at full saturation. `.symbolRenderingMode(.hierarchical)` adds depth to the filled symbols.

In the list, each row's left-most element is this icon — making the payment method identifiable at a glance without reading any text.

### Segmented Picker

The payment method filter uses a native `Picker` with `.pickerStyle(.segmented)` placed in the bottom toolbar. Labels are "Todos", "PIX", "Boleto Bancário", and "Cartão". This follows Apple's design language for tab-like filtering and provides native accessibility support automatically.

## 2. Status Visual Differentiation

### Status Badge

`PaymentStatusBadge` is a capsule-shaped pill with:
- An SF Symbol icon + the status display name in Portuguese
- White text on a colored background
- Font: `.caption2.bold()` for compact readability
- Padding: 10pt horizontal, 5pt vertical

### Status Colors and Icons

Each status has a unique color and SF Symbol, using semantic system colors for dark mode support:

| Status | Color | SF Symbol | Visual Meaning |
|--------|-------|-----------|----------------|
| Iniciado | `Color(.tertiaryLabel)` | `circle.dashed` | Subtle, just started |
| Pendente | `.orange` | `clock.fill` | Waiting — action needed |
| Autorizado | `.blue` | `lock.shield.fill` | Bank approved, not yet charged |
| Capturado | `.green` | `checkmark.seal.fill` | Money charged to card |
| Concluído | `.green` | `checkmark.circle.fill` | Done — success |
| Falhou | `.red` | `xmark.circle.fill` | Error — requires attention |
| Expirado | `Color(.secondaryLabel)` | `exclamationmark.triangle.fill` | Timed out |
| Estornado | `.purple` | `arrow.uturn.left.circle.fill` | Money returned |

### Pulse Animation

Non-terminal statuses (initiated, pending, authorized) use a subtle pulsing opacity animation: 1.0→0.7 over 1.5 seconds, repeating with `.easeInOut` easing. This signals to the customer that the payment is still in progress — a static badge might look like a final state. Terminal and captured statuses do not pulse.

### Stale Payment Indicators

When a payment exceeds its expected time in a status (`Payment.isStale`), an orange warning triangle (`exclamationmark.triangle.fill`) appears next to the badge in the list row. VoiceOver reads "Atenção necessária" and the row's hint changes to "Este pagamento requer atenção".

## 3. Status Timeline Component

### Purpose

Customers need to answer: "Where is my payment in the process?" `PaymentTimelineView` renders a horizontal step indicator that shows the complete lifecycle at a glance.

### Method-Specific Steps

```
PIX (2 steps):         ● Iniciado ─── ● Concluído
Boleto (3 steps):      ● Iniciado ─── ● Pendente ─── ● Concluído
Credit Card (3 steps): ● Iniciado ─── ● Autorizado ─── ● Capturado
```

### Visual States

Each step circle (32pt diameter) can be in one of four visual states:

1. **Completed** — Green filled circle with white checkmark. Connecting line to this step is green.
2. **Current** — Circle filled with the payment method's brand color (green/orange/blue) with a white dot in the center. An outer 40pt ring pulses (`.easeInOut`, 1.5s, repeat forever) at 60% opacity to draw attention.
3. **Future** — Hollow circle with `Color(.systemGray4)` stroke (2pt line width). No fill, no icon. Connecting line is gray.
4. **Failed/Expired** — Red filled circle with white X. No further steps are shown as active.

### Refund Handling

Refunds are not a step in the normal flow — they're a reversal after completion. The timeline shows all normal steps as completed (green), then appends a purple "Estornado" node with a return-arrow icon (`arrow.uturn.left`). This communicates that the payment succeeded before being reversed.

## 4. Information Hierarchy

### List Row Layout

Each payment row in the native `List` has a clear scanning hierarchy:

```
[40pt Icon]  Description (.body)                 R$ 1.250,00 (.headline.monospacedDigit)
             ORD-2024-00008 · Boleto (.subheadline)    [Pendente badge] [⚠️]
             há 2 dias (.caption, .tertiary)
```

- **Left:** 40pt payment method icon — identifiable without reading text
- **Center:** Description (primary), order ID + method name (secondary), relative timestamp (tertiary)
- **Right:** Amount in bold monospaced digits (most scannable financial info), status badge directly below (immediate status comprehension)
- **Warning:** Orange triangle only appears on stale payments

Native `List` with `.plain` style provides separators, tap highlighting, and chevron disclosure indicators automatically.

### Detail View Layout

The detail view uses `List` with `.insetGrouped` style, organized into native sections:

1. **Header** (transparent background) — centered: 56pt method icon, large amount (`.system(size: 34, rounded, bold)`), status badge, copyable order ID
2. **Timeline** (transparent background) — `PaymentTimelineView` with full padding
3. **Status** (section header: "Status") — status title (`.headline`), description (`.subheadline`, `.secondary`), next-step callout with method-colored icon, expected timeline with clock icon
4. **Alert** (conditional, orange-tinted background) — warning icon + message for stale payments
5. **Action** (conditional, transparent background) — full-width `.borderedProminent` button tinted with method brand color. Copy actions show inline "Copiado ✓" confirmation for 1.5s with green tint
6. **Details** (section header: "Detalhes") — `LabeledContent` rows: método, tempo de processamento, cliente, criado em, atualizado em (with relative time)
7. **Help** (section footer) — "Precisa de ajuda?" link in `.accentColor`

## 5. Dark Mode & Accessibility

### Semantic Color System

All colors use system semantic values that adapt automatically:
- Backgrounds: `Color(.systemBackground)`, `Color(.systemGroupedBackground)`, `Color(.secondarySystemGroupedBackground)`
- Text: `Color(.label)`, `Color(.secondaryLabel)`, `Color(.tertiaryLabel)` via `.foregroundStyle(.primary/.secondary/.tertiary)`
- Status colors: `.green`, `.orange`, `.blue`, `.red`, `.purple` — all system colors
- No hardcoded `Color.black` or `Color.white` (except inside `.opacity()` for shadows/overlays)

### Dynamic Type

All text uses SwiftUI text styles (`.body`, `.headline`, `.subheadline`, `.caption`, `.caption2`, `.title`, `.title2`, `.title3`) which scale automatically with the user's preferred text size.

### VoiceOver

- **Status badges:** "Status: Concluído" (not just the color)
- **Method icons:** "Método: PIX"
- **List rows:** Combined label: "Lanche iFood, R$ 45,00, status: Pendente, PIX"
- **Timeline:** Step-by-step description: "Progresso do pagamento: Iniciado concluído, Autorizado atual, Capturado pendente"
- **Action buttons:** Descriptive hints: "Copia o código PIX para a área de transferência"
- **Stale payments:** Hint: "Este pagamento requer atenção"
- **Filter picker:** Native segmented control accessibility

## 6. Apple Design Patterns Used

| Pattern | Where | Implementation |
|---------|-------|----------------|
| `NavigationStack` with large title | Payment list | `.navigationBarTitleDisplayMode(.large)` — collapses on scroll |
| Inline navigation title | Detail view | `.navigationBarTitleDisplayMode(.inline)` with order description |
| Native `List` + `NavigationLink` | Payment list | `.listStyle(.plain)` — provides separators, tap highlight, chevron |
| Inset grouped `List` | Detail view | `.listStyle(.insetGrouped)` — automatic section styling |
| Segmented `Picker` | Method filter | `.pickerStyle(.segmented)` in bottom toolbar |
| `.refreshable` | Payment list | Native pull-to-refresh spinner |
| `.searchable` | Payment list | Native search bar with "Buscar pagamentos..." prompt |
| `.borderedProminent` | Action buttons | System button style with brand color tint |
| `LabeledContent` | Detail rows | Native label:value alignment (Settings-style) |
| `.alert` | Error handling | Native alert dialog for service failures |
| Branded splash screen | App launch | `SplashScreenView` with 1.5s fade into content |
| App icon + display name | Home screen | Custom 1024x1024 icon, "SambaCart" via `CFBundleDisplayName` |
