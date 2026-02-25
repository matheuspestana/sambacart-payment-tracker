# CLAUDE.md

## Project: SambaCart Payment Status Tracker
## Tech Stack: Swift 5.9+, SwiftUI, iOS 16+, MVVM architecture
## Language: All UI-facing strings in Brazilian Portuguese (pt-BR), code in English

## Architecture Rules
- MVVM with clear separation: Models, ViewModels, Views, Services, Extensions
- No external dependencies — pure SwiftUI + Foundation + UIKit (haptics only)
- All currency formatting via cached `NumberFormatter` with `Locale(identifier: "pt_BR")`, `currencyCode: "BRL"`
- All dates formatted via cached `DateFormatter`/`RelativeDateTimeFormatter` with pt_BR locale
- SF Symbols with `.symbolRenderingMode(.hierarchical)` for richer rendering
- All colors use semantic system values: `Color(.tertiaryLabel)`, `Color(.secondaryLabel)`, `.green`, `.orange`, `.blue`, `.red`, `.purple`
- Support Dynamic Type (SwiftUI text styles: `.body`, `.headline`, `.subheadline`, `.caption`, `.caption2`) and VoiceOver
- `ObservableObject` + `@Published` for ViewModel (iOS 16 compatible, not `@Observable`)
- `Decimal` for all monetary values — never `Double` or `Float`

## Domain Rules
- Payment methods: PIX, Boleto Bancário, Credit Card
- Each payment method has a distinct lifecycle and timing expectations
- PIX: instant (seconds), statuses: initiated → completed/failed (QR code can expire)
- Boleto: slow (days), statuses: initiated → pending → completed/expired
- Card: two-phase, statuses: initiated → authorized → captured/failed
- Refunded is a terminal state possible from completed/captured
- PIX should NEVER have "authorized" or "captured" status
- Boleto should NEVER have "authorized" or "captured" status
- Only Card uses the authorization → capture flow
- "Pending" PIX older than 5 minutes is suspicious (PIX is instant)
- "Pending" Boleto up to 5 days is normal; beyond 5 days warn about approaching expiry
- "Authorized" Card older than 2 days needs attention (capture should happen promptly)

## File Structure (19 Swift files)
```
SambaCartTracker/
├── App/
│   └── SambaCartTrackerApp.swift
├── Models/
│   ├── Payment.swift
│   ├── PaymentMethod.swift
│   └── PaymentStatus.swift
├── ViewModels/
│   └── PaymentListViewModel.swift
├── Views/
│   ├── PaymentListView.swift
│   ├── PaymentDetailView.swift
│   ├── PaymentTimelineView.swift
│   ├── PaymentCardRow.swift
│   ├── FilterChipView.swift
│   ├── PaymentStatusBadge.swift
│   ├── PaymentMethodIcon.swift
│   ├── EmptyStateView.swift
│   └── SplashScreenView.swift
├── Services/
│   ├── MockPaymentService.swift
│   └── PaymentMessageProvider.swift
├── Extensions/
│   ├── Color+Theme.swift
│   └── Date+Formatting.swift
├── Resources/
│   └── MockData.swift
└── Preview Content/
```

## SF Symbols Reference
Payment methods:
- PIX: `bolt.fill`
- Boleto: `doc.text.fill`
- Credit Card: `creditcard.fill`

Payment statuses:
- initiated: `circle.dashed`
- pending: `clock.fill`
- authorized: `lock.shield.fill`
- captured: `checkmark.seal.fill`
- completed: `checkmark.circle.fill`
- failed: `xmark.circle.fill`
- expired: `exclamationmark.triangle.fill`
- refunded: `arrow.uturn.left.circle.fill`

## Status Colors
- initiated: `Color(.tertiaryLabel)`
- pending: `.orange`
- authorized: `.blue`
- captured: `.green`
- completed: `.green`
- failed: `.red`
- expired: `Color(.secondaryLabel)`
- refunded: `.purple`

## Testing Data Requirements
- Exactly 20 transactions
- Mix of PIX (6), Boleto (6), Card (8)
- All statuses represented including refunded
- Edge cases: R$ 18.500,00 (large), R$ 7,50 (small), stale pending PIX (3 days), stale authorized Card (8 days)
- Timestamps spread from 60 seconds ago to 8 days ago

## Build Commands
```bash
# Ensure xcode-select points to Xcode.app (one-time setup)
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer

# Build via CLI
xcodebuild -project SambaCartTracker.xcodeproj -scheme SambaCartTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 17' build

# Or without changing xcode-select globally:
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild -project SambaCartTracker.xcodeproj -scheme SambaCartTracker -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 17' build

# Open in Xcode
open SambaCartTracker.xcodeproj
```
