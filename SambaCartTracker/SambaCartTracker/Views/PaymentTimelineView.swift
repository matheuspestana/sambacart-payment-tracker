//
//  PaymentTimelineView.swift
//  SambaCartTracker
//

import SwiftUI

/// Horizontal step indicator showing the payment lifecycle for a specific method.
///
/// Adapts the number of steps and labels per payment method:
/// - PIX: Iniciado → Concluído (2 steps)
/// - Boleto: Iniciado → Pendente → Concluído (3 steps)
/// - Card: Iniciado → Autorizado → Capturado (3 steps)
struct PaymentTimelineView: View {

    let payment: Payment

    @State private var currentPulse = false

    // MARK: - Body

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                if index > 0 {
                    Rectangle()
                        .fill(lineColor(at: index))
                        .frame(height: 2)
                }

                VStack(spacing: 8) {
                    ZStack {
                        // Pulse ring for current step
                        if index == currentIndex && !isFailed {
                            Circle()
                                .stroke(payment.paymentMethod.brandColor.opacity(0.3), lineWidth: 2)
                                .frame(width: 40, height: 40)
                                .scaleEffect(currentPulse ? 1.1 : 0.9)
                                .opacity(currentPulse ? 0 : 0.6)
                        }

                        Circle()
                            .fill(circleColor(at: index))
                            .frame(width: 32, height: 32)

                        // Hollow stroke for future steps
                        if index > currentIndex && !isFailed {
                            Circle()
                                .stroke(Color(.systemGray4), lineWidth: 2)
                                .frame(width: 32, height: 32)
                        }

                        circleIcon(at: index)
                    }

                    Text(step)
                        .font(.caption2)
                        .foregroundStyle(index <= currentIndex ? .primary : .secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
            }

            if isRefunded {
                Rectangle()
                    .fill(Color.purple)
                    .frame(height: 2)

                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(Color.purple)
                            .frame(width: 32, height: 32)
                        Image(systemName: "arrow.uturn.left")
                            .font(.system(size: 13, weight: .bold))
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white)
                    }
                    Text("Estornado")
                        .font(.caption2)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                currentPulse = true
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    // MARK: - State

    private var isFailed: Bool {
        payment.status == .failed || payment.status == .expired
    }

    private var isRefunded: Bool {
        payment.status == .refunded
    }

    // MARK: - Steps

    private var steps: [String] {
        switch payment.paymentMethod {
        case .pix: return ["Iniciado", "Concluído"]
        case .boleto: return ["Iniciado", "Pendente", "Concluído"]
        case .creditCard: return ["Iniciado", "Autorizado", "Capturado"]
        }
    }

    private var currentIndex: Int {
        switch (payment.paymentMethod, payment.status) {
        case (.pix, .initiated), (.pix, .pending): return 0
        case (.pix, .completed), (.pix, .refunded): return 1
        case (.pix, .failed), (.pix, .expired): return 0

        case (.boleto, .initiated): return 0
        case (.boleto, .pending): return 1
        case (.boleto, .completed), (.boleto, .refunded): return 2
        case (.boleto, .failed), (.boleto, .expired): return 1

        case (.creditCard, .initiated): return 0
        case (.creditCard, .authorized): return 1
        case (.creditCard, .captured), (.creditCard, .completed), (.creditCard, .refunded): return 2
        case (.creditCard, .failed): return 0

        default: return 0
        }
    }

    // MARK: - Visual Helpers

    private func circleColor(at index: Int) -> Color {
        if isFailed && index == currentIndex {
            return .red
        } else if index < currentIndex {
            return .green
        } else if index == currentIndex {
            return payment.paymentMethod.brandColor
        } else {
            return .clear
        }
    }

    private func lineColor(at index: Int) -> Color {
        if isFailed && index > currentIndex {
            return Color(.systemGray4)
        } else if index <= currentIndex {
            return .green
        } else {
            return Color(.systemGray4)
        }
    }

    @ViewBuilder
    private func circleIcon(at index: Int) -> some View {
        if isFailed && index == currentIndex {
            Image(systemName: "xmark")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
        } else if index < currentIndex {
            Image(systemName: "checkmark")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.white)
        } else if index == currentIndex && !isFailed {
            Circle()
                .fill(.white)
                .frame(width: 10, height: 10)
        } else {
            EmptyView()
        }
    }

    // MARK: - Accessibility

    private var accessibilityDescription: String {
        let descriptions = steps.enumerated().map { index, step in
            if isFailed && index == currentIndex {
                return "\(step): falhou"
            } else if index < currentIndex {
                return "\(step): concluído"
            } else if index == currentIndex {
                return "\(step): atual"
            } else {
                return "\(step): pendente"
            }
        }

        var label = "Progresso do pagamento: " + descriptions.joined(separator: ", ")
        if isRefunded {
            label += ", Estornado: concluído"
        }
        return label
    }
}

#Preview {
    VStack(spacing: 16) {
        PaymentTimelineView(payment: MockData.samplePayment)
        PaymentTimelineView(payment: MockData.payment(method: .creditCard, status: .authorized))
        PaymentTimelineView(payment: MockData.payment(method: .boleto, status: .pending))
    }
    .padding()
}
