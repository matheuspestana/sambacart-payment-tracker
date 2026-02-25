//
//  PaymentDetailView.swift
//  SambaCartTracker
//

import SwiftUI

/// Detail screen showing full payment information, status timeline,
/// contextual messages, action buttons, and transaction details.
struct PaymentDetailView: View {

    let payment: Payment
    @EnvironmentObject private var viewModel: PaymentListViewModel
    @State private var showCopiedInline = false

    /// Live-updated payment from the ViewModel, falling back to the initial value.
    private var currentPayment: Payment {
        viewModel.payments.first { $0.id == payment.id } ?? payment
    }

    // MARK: - Body

    var body: some View {
        List {
            headerSection
            timelineSection
            statusSection

            if let alert = PaymentMessageProvider.alertMessage(for: currentPayment) {
                alertSection(alert)
            }

            if let actionTitle = PaymentMessageProvider.actionTitle(for: currentPayment),
               let actionIcon = PaymentMessageProvider.actionIcon(for: currentPayment) {
                actionSection(title: actionTitle, icon: actionIcon)
            }

            detailsSection
            helpSection
        }
        .listStyle(.insetGrouped)
        .navigationTitle(currentPayment.description)
        .navigationBarTitleDisplayMode(.inline)
        .animation(.spring(duration: 0.3), value: showCopiedInline)
    }

    // MARK: - Header

    private var headerSection: some View {
        Section {
            VStack(spacing: 16) {
                PaymentMethodIcon(method: currentPayment.paymentMethod, size: 56)

                Text(currentPayment.formattedAmount)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .monospacedDigit()

                PaymentStatusBadge(status: currentPayment.status)

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    UIPasteboard.general.string = currentPayment.orderId
                    showCopiedConfirmation()
                } label: {
                    HStack(spacing: 4) {
                        Text(currentPayment.orderId)
                            .font(.subheadline.monospaced())
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                    }
                    .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Copiar pedido \(currentPayment.orderId)")
                .accessibilityHint("Toque para copiar o número do pedido")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(currentPayment.description), \(currentPayment.formattedAmount), pedido \(currentPayment.orderId)")
        }
        .listRowBackground(Color.clear)
    }

    // MARK: - Timeline

    private var timelineSection: some View {
        Section {
            PaymentTimelineView(payment: currentPayment)
        }
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
    }

    // MARK: - Status

    private var statusSection: some View {
        Section("Status") {
            VStack(alignment: .leading, spacing: 8) {
                Text(PaymentMessageProvider.statusTitle(for: currentPayment))
                    .font(.headline)
                Text(PaymentMessageProvider.statusDescription(for: currentPayment))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            if let nextStep = PaymentMessageProvider.nextStepMessage(for: currentPayment) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "arrow.right.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(currentPayment.paymentMethod.brandColor)
                    Text(nextStep)
                        .font(.subheadline)
                }
            }

            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .foregroundStyle(.secondary)
                Text(PaymentMessageProvider.expectedTimeline(for: currentPayment))
                    .foregroundStyle(.secondary)
            }
            .font(.caption)
        }
    }

    // MARK: - Alert

    private func alertSection(_ message: String) -> some View {
        Section {
            Label {
                Text(message)
                    .font(.subheadline)
            } icon: {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Alerta: \(message)")
        }
        .listRowBackground(Color.orange.opacity(0.08))
    }

    // MARK: - Action

    private func actionSection(title: String, icon: String) -> some View {
        Section {
            Button {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                handleAction()
            } label: {
                HStack {
                    Spacer()
                    if showCopiedInline {
                        Image(systemName: "checkmark")
                        Text("Copiado")
                            .fontWeight(.semibold)
                    } else {
                        Image(systemName: icon)
                        Text(title)
                            .fontWeight(.semibold)
                    }
                    Spacer()
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(showCopiedInline ? .green : currentPayment.paymentMethod.brandColor)
            .controlSize(.large)
            .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            .listRowBackground(Color.clear)
            .accessibilityLabel(showCopiedInline ? "Copiado" : title)
            .accessibilityHint(actionHint)
        }
    }

    private var actionHint: String {
        switch (currentPayment.paymentMethod, currentPayment.status) {
        case (.pix, .initiated), (.pix, .pending):
            return "Copia o código PIX para a área de transferência"
        case (.boleto, .pending):
            return "Copia o código de barras para a área de transferência"
        case (.boleto, .expired):
            return "Gera um novo boleto para pagamento"
        case (.creditCard, .failed):
            return "Inicia uma nova tentativa de pagamento"
        default:
            return ""
        }
    }

    private func handleAction() {
        switch (currentPayment.paymentMethod, currentPayment.status) {
        case (.pix, .initiated), (.pix, .pending):
            UIPasteboard.general.string = "PIX-\(currentPayment.orderId)"
            showCopiedConfirmation()
        case (.boleto, .pending):
            UIPasteboard.general.string = "23793.38128 60000.000003 00000.000408 1 \(currentPayment.orderId)"
            showCopiedConfirmation()
        default:
            break
        }
    }

    private func showCopiedConfirmation() {
        withAnimation { showCopiedInline = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { showCopiedInline = false }
        }
    }

    // MARK: - Details

    private var detailsSection: some View {
        Section("Detalhes") {
            LabeledContent("Método") {
                HStack(spacing: 8) {
                    PaymentMethodIcon(method: currentPayment.paymentMethod, size: 20)
                    Text(currentPayment.paymentMethod.displayName)
                        .font(.subheadline)
                }
            }

            LabeledContent("Tempo de processamento") {
                Text(currentPayment.paymentMethod.processingTimeDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            LabeledContent("Cliente", value: currentPayment.customerName)

            LabeledContent("Criado em", value: currentPayment.createdAt.formattedDateTime)

            LabeledContent("Atualizado em") {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(currentPayment.updatedAt.formattedDateTime)
                    Text(currentPayment.updatedAt.relativeFormatted)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Help

    private var helpSection: some View {
        Section {
            EmptyView()
        } footer: {
            Button {} label: {
                HStack(spacing: 4) {
                    Image(systemName: "questionmark.circle")
                    Text("Precisa de ajuda?")
                }
                .font(.caption)
                .foregroundStyle(Color.accentColor)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            .accessibilityLabel("Precisa de ajuda? Entrar em contato com o suporte")
        }
    }

}

#Preview {
    NavigationStack {
        PaymentDetailView(payment: MockData.samplePayment)
            .environmentObject(PaymentListViewModel())
    }
}
