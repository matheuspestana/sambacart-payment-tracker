//
//  PaymentStatusBadge.swift
//  SambaCartTracker
//

import SwiftUI

/// Capsule-shaped badge displaying a payment status with color-coded background
/// and subtle pulsing animation for non-terminal states.
struct PaymentStatusBadge: View {

    let status: PaymentStatus

    @State private var isPulsing = false

    // MARK: - Body

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.iconName)
                .font(.caption2)
            Text(status.displayName)
                .font(.caption2.bold())
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(status.statusColor)
        .clipShape(Capsule())
        .opacity(isPulsing ? 0.7 : 1.0)
        .onAppear {
            guard shouldPulse else { return }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
        .accessibilityLabel("Status: \(status.displayName)")
    }

    // MARK: - Private

    /// Non-terminal, non-captured statuses pulse to indicate activity.
    private var shouldPulse: Bool {
        !status.isTerminal && status != .captured
    }
}

#Preview {
    VStack(spacing: 8) {
        ForEach(PaymentStatus.allCases) { status in
            PaymentStatusBadge(status: status)
        }
    }
    .padding()
}
