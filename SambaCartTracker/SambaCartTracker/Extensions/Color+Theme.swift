//
//  Color+Theme.swift
//  SambaCartTracker
//

import SwiftUI

/// Semantic colors for the app's visual theme, supporting light and dark mode.
extension Color {

    // MARK: - Card Styling

    /// Background for card-style list rows.
    static let cardBackground = Color(.secondarySystemGroupedBackground)

    /// Subtle shadow beneath cards.
    static let cardShadow = Color.black.opacity(0.08)

    /// Warning tint for stale payment indicators.
    static let staleWarning = Color.orange
}
