//
//  Payment.swift
//  SambaCartTracker
//

import Foundation

/// Core domain model representing a payment transaction.
///
/// Uses `Decimal` for monetary precision and computes BRL-formatted
/// amounts via a cached `NumberFormatter`.
struct Payment: Identifiable, Hashable {

    // MARK: - Properties

    let id: UUID
    let orderId: String
    let amount: Decimal
    let paymentMethod: PaymentMethod
    var status: PaymentStatus
    let createdAt: Date
    var updatedAt: Date
    let customerName: String
    let description: String

    // MARK: - Currency Formatting

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.currencyCode = "BRL"
        return formatter
    }()

    /// Amount formatted as Brazilian Real (e.g., "R$ 1.250,00").
    var formattedAmount: String {
        Self.currencyFormatter.string(from: amount as NSDecimalNumber) ?? "R$ 0,00"
    }

    // MARK: - Staleness Detection

    /// Whether this payment has been in its current status longer than expected.
    ///
    /// Rules based on domain knowledge:
    /// - PIX pending > 5 minutes: instant payments shouldn't take this long
    /// - Boleto pending > 5 days: approaching typical expiry window
    /// - Card authorized > 2 days: capture should happen sooner
    var isStale: Bool {
        let elapsed = Date().timeIntervalSince(updatedAt)
        switch (paymentMethod, status) {
        case (.pix, .pending):
            return elapsed > 5 * 60
        case (.boleto, .pending):
            return elapsed > 5 * 24 * 60 * 60
        case (.creditCard, .authorized):
            return elapsed > 2 * 24 * 60 * 60
        default:
            return false
        }
    }

    /// Number of full days since the last status update.
    var daysSinceUpdate: Int {
        Int(Date().timeIntervalSince(updatedAt) / 86400)
    }

    /// Number of full minutes since the last status update.
    var minutesSinceUpdate: Int {
        Int(Date().timeIntervalSince(updatedAt) / 60)
    }
}
