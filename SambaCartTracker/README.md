# SambaCart Payment Status Tracker

A SwiftUI iOS app that tracks payment statuses across three Brazilian payment methods — PIX, Boleto Bancário, and Credit Card — with method-specific messaging, visual status timelines, and real-time simulation. All customer-facing text in Brazilian Portuguese (pt-BR).

## How to Run

1. Open `SambaCartTracker.xcodeproj` in Xcode 15.0 or later
2. Select a simulator running iOS 16.0+ (tested on iPhone 15 Pro)
3. Press `Cmd+R` to build and run
4. No external dependencies — pure SwiftUI project

The app opens with a branded splash screen (shield + checkmark logo), loads 20 mock transactions, then displays them in a native List. After 5 seconds, watch a PIX payment transition to "Concluído" in real time. After 15 seconds, a Card payment transitions to "Autorizado".

## Minimum Requirements

- Xcode 15.0+
- iOS 16.0+ deployment target
- No third-party dependencies (no CocoaPods, SPM, or Carthage)

## Architecture & Approach

**MVVM (Model-View-ViewModel)** with strict separation of concerns:

```
SambaCartTracker/
├── App/
│   └── SambaCartTrackerApp.swift            # @main entry point, wraps content in SplashScreenView
├── Models/
│   ├── Payment.swift                        # Core model: Decimal amounts, BRL formatting, staleness
│   ├── PaymentMethod.swift                  # PIX, Boleto, Credit Card with icons and colors
│   └── PaymentStatus.swift                  # 8 lifecycle states with colors and classification
├── ViewModels/
│   └── PaymentListViewModel.swift           # Filtering, search, sort, real-time simulation
├── Views/
│   ├── PaymentListView.swift                # Native List with segmented Picker filter and search
│   ├── PaymentDetailView.swift              # Inset grouped List with messages, actions, timeline
│   ├── PaymentTimelineView.swift            # Horizontal step indicator per payment method
│   ├── PaymentCardRow.swift                 # List row component
│   ├── FilterChipView.swift                 # Capsule toggle (available for reuse)
│   ├── PaymentStatusBadge.swift             # Animated color-coded status capsule
│   ├── PaymentMethodIcon.swift              # 40pt circle with SF Symbol and brand color
│   ├── EmptyStateView.swift                 # Friendly placeholder for empty/filtered lists
│   └── SplashScreenView.swift               # Branded launch screen with fade transition
├── Services/
│   ├── MockPaymentService.swift             # Protocol + mock with 0.5s simulated latency
│   └── PaymentMessageProvider.swift         # 7 static methods, 21 method×status message combos
├── Extensions/
│   ├── Color+Theme.swift                    # Semantic colors for cards, shadows, warnings
│   └── Date+Formatting.swift                # pt-BR formatters (cached) for dates and relative time
└── Resources/
    └── MockData.swift                       # 20 realistic transactions with edge cases
```

**Key architectural decisions:**

- **SwiftUI + MVVM** — declarative UI with reactive state via `ObservableObject`/`@Published`. Chose this over `@Observable` (iOS 17+) to meet the iOS 16 deployment target.
- **PaymentMessageProvider as a separate service** — all customer-facing messages centralized in one stateless struct with 7 static methods (`statusTitle`, `statusDescription`, `nextStepMessage`, `expectedTimeline`, `actionTitle`, `actionIcon`, `alertMessage`). Each switches on the exact `(PaymentMethod, PaymentStatus)` tuple. This makes messaging testable independently of UI and ensures no message strings leak into View files.
- **Protocol-based service layer** — `PaymentServiceProtocol` enables swapping `MockPaymentService` for a real API client without touching the ViewModel.
- **Decimal for currency** — never `Double` or `Float`. Cached `NumberFormatter` with `Locale(identifier: "pt_BR")` and `currencyCode: "BRL"`.
- **Native iOS patterns** — `List` with `.plain` and `.insetGrouped` styles, `Picker` with `.segmented` style, `NavigationStack` with large/inline titles, `.refreshable` for pull-to-refresh, `.searchable` for search, `.borderedProminent` button style.
- **Branded splash screen** — `SplashScreenView` wrapping `PaymentListView`, showing a gradient shield+checkmark icon with "SambaCart" text for 1.5 seconds, then fading into the main content. Uses `Color(.systemBackground)` for seamless transition from the system launch screen.

## Payment Methods & Domain

### PIX — Instant Payment

Brazil's central bank instant payment system. Settles in seconds, operates 24/7.

- **Lifecycle:** Iniciado → Concluído (2 steps — no authorization phase)
- **Timeline:** The simplest flow. Either it completes in seconds or it fails.
- **Staleness:** PIX pending for >5 minutes triggers a warning — this is abnormal for an instant system.
- **Refund:** Nearly instantaneous. The messaging says "devolvido à sua conta em instantes."
- **Example messages:**
  - Pending: *"Aguardando confirmação do PIX. Se você já aprovou no app do banco, a confirmação chega em segundos."*
  - Stale: *"Seu pagamento PIX ainda não foi confirmado após X minutos. O PIX é instantâneo — se já realizou o pagamento, entre em contato com o suporte."*

### Boleto Bancário — Payment Slip

A barcode-based voucher payable at banks, lottery houses (lotéricas), or via online banking. Settlement takes 1-3 business days.

- **Lifecycle:** Iniciado → Pendente → Concluído (3 steps — includes a waiting period)
- **Staleness:** Only flagged after 5+ days pending (approaching typical expiry window). Under 5 days, the messaging is calm and reassuring: *"isso é normal para boletos."*
- **Expiry:** Boletos have a validity period. Expired boletos get a "Gerar novo boleto" action button.

### Credit Card — Two-Phase Processing

Authorization (bank reserves funds) followed by capture (merchant charges).

- **Lifecycle:** Iniciado → Autorizado → Capturado (3 steps — authorization and capture are distinct)
- **Staleness:** Authorization pending for >2 days without capture triggers a warning.
- **Statement hold:** The messaging explains a temporary hold is normal: *"Você pode ver uma reserva temporária na fatura do cartão — isso é normal."*

### Key Domain Rules

- PIX never enters "authorized" or "captured" states
- Boleto never enters "authorized" or "captured" states
- Only Credit Card uses the authorization → capture two-phase flow
- Refund is a terminal state reachable from completed (PIX/Boleto) or captured (Card)

## UI Design Decisions

See [DESIGN.md](DESIGN.md) for the full design rationale. Key highlights:

- **Color coding:** Green (PIX), Orange (Boleto), Blue (Card) for methods. Semantic system colors for statuses: `Color(.tertiaryLabel)` for initiated, `.orange` for pending, `.blue` for authorized, `.green` for success, `.red` for failed, `Color(.secondaryLabel)` for expired, `.purple` for refunded.
- **Status timeline:** A horizontal step indicator in the detail view that adapts per payment method (2 steps for PIX, 3 for Boleto/Card). Completed steps: green circles with checkmarks. Current step: brand-colored circle with pulsing ring. Future steps: hollow stroke circles. Failed: red circle with X. Refunded: purple "Estornado" node appended.
- **Native iOS list** — `List` with `.plain` style for the payment list and `.insetGrouped` for the detail view. Native segmented `Picker` for method filtering.
- **Visual hierarchy:** Left 40pt method icon → description + order ID → amount (bold, `.headline.monospacedDigit()`) → status badge. The two most scannable elements are the amount and the status.

## Features

**Core**
- Payment list with 20 mock transactions (6 PIX, 6 Boleto, 8 Card)
- Native segmented Picker filter: Todos, PIX, Boleto Bancário, Cartão
- Full-text search across description, customer name, order ID, and formatted amount
- Detail view with visual status timeline per payment method
- NavigationStack with large title (list) and inline title (detail, showing order description)
- Branded splash screen with gradient shield+checkmark icon and "SambaCart" text

**Method-Specific Messaging**
- `PaymentMessageProvider` with 7 static methods per payment: statusTitle, statusDescription, nextStepMessage, expectedTimeline, actionTitle, actionIcon, alertMessage
- 21 distinct method×status combinations — no generic messages across methods
- Stale-aware messages with dynamic time values (minutes for PIX, days for Boleto/Card)
- All text in Brazilian Portuguese

**Real-Time Simulation**
- PIX pending → completed at 5 seconds
- Card initiated → authorized at 15 seconds
- Animated list updates via `withAnimation(.easeInOut)`
- "Pagamento atualizado!" green toast notification slides in from top
- Detail view updates live via `@EnvironmentObject`
- Haptic feedback (`UIImpactFeedbackGenerator`) on transitions

**Actions**
- Pending PIX: "Copiar código PIX" — copies to clipboard, button changes to "Copiado ✓" (green) for 1.5s
- Pending Boleto: "Copiar código de barras" — same inline confirmation
- Expired Boleto: "Gerar novo boleto"
- Failed Card: "Tentar novamente"
- All buttons: full-width `.borderedProminent` style, tinted with method brand color

**UX Polish**
- Pull-to-refresh with `.refreshable` and haptic feedback
- 0.5s simulated loading state with `ProgressView`
- Method-specific empty states ("Nenhum pagamento PIX encontrado" with magnifyingglass icon)
- Pulsing opacity animation (1.0→0.7 over 1.5s) on non-terminal status badges
- Haptic feedback on filter selection, action buttons, and status transitions
- Error handling via `.alert` for service failures
- App icon: green-to-teal gradient with white shield+checkmark. Display name: "SambaCart"

**Accessibility**
- VoiceOver labels on all interactive elements (badges: "Status: Concluído", icons: "Método: PIX")
- Timeline accessibility description: step-by-step state listing ("Iniciado: concluído, Autorizado: atual, Capturado: pendente")
- Segmented picker: native accessibility support
- Action buttons with `.accessibilityHint` explaining the action
- Stale payment hints: "Este pagamento requer atenção"
- Dark mode: all colors use semantic system values (`Color(.tertiaryLabel)`, `Color(.secondaryLabel)`, etc.)
- Dynamic Type: SwiftUI text styles (`.body`, `.headline`, `.subheadline`, `.caption`) throughout
- `.symbolRenderingMode(.hierarchical)` for richer SF Symbol rendering

## What I'd Improve With More Time

- **WebSocket/SSE connection** for real push-based status updates instead of simulated transitions
- **Core Data or SwiftData persistence** for offline access and cross-launch data retention
- **Unit tests** for `PaymentMessageProvider` (verify all 21 method×status combinations) and `PaymentListViewModel` (filtering, search, staleness detection)
- **UI tests** for critical flows: list → detail navigation, filter toggling, pull-to-refresh, clipboard behavior
- **Push notifications** for status changes when the app is backgrounded ("Seu PIX foi confirmado!")
- **Additional payment methods** — Débito, Apple Pay, Google Pay as the Brazilian market evolves
- **Analytics** to identify which statuses generate the most support contacts and optimize messaging
- **Localization** for Spanish to cover other LATAM markets (Argentina, Mexico, Colombia)

## Screenshots

Screenshots can be captured from the iOS Simulator:
- Splash screen with branded logo
- Main list view with segmented filter and payment rows
- Detail view showing the status timeline for each payment method
- Stale payment with orange warning banner
- Dark mode appearance
- Method-specific empty state
- Real-time toast notification on status change
