//
//  PaymentCardRow.swift
//  SambaCartTracker
//

import SwiftUI

/// List row displaying a payment summary with method icon,
/// description, amount, status badge, and stale warning indicator.
///
/// Designed to be used inside a `List` for native iOS separators,
/// tap highlighting, and chevron disclosure indicators.
struct PaymentCardRow: View {

    let payment: Payment

    // MARK: - Body

    var body: some View {
        HStack(spacing: 12) {
            PaymentMethodIcon(method: payment.paymentMethod)

            VStack(alignment: .leading, spacing: 4) {
                Text(payment.description)
                    .font(.body)
                    .lineLimit(1)
                    .foregroundStyle(.primary)

                HStack(spacing: 4) {
                    Text(payment.orderId)
                    Text("·")
                    Text(payment.paymentMethod.displayName)
                        .foregroundStyle(payment.paymentMethod.brandColor)
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)

                Text(payment.updatedAt.relativeFormatted)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(payment.formattedAmount)
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.primary)

                HStack(spacing: 4) {
                    PaymentStatusBadge(status: payment.status)

                    if payment.isStale {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                            .accessibilityLabel("Atenção necessária")
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(payment.description), \(payment.formattedAmount), status: \(payment.status.displayName), \(payment.paymentMethod.displayName)")
        .accessibilityHint(payment.isStale ? "Este pagamento requer atenção" : "Toque para ver detalhes")
    }
}

#Preview {
    List {
        PaymentCardRow(payment: MockData.samplePayment)
        PaymentCardRow(payment: MockData.payment(method: .creditCard, status: .failed))
    }
    .listStyle(.plain)
}
