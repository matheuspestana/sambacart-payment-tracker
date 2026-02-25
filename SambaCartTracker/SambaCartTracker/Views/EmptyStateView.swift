//
//  EmptyStateView.swift
//  SambaCartTracker
//

import SwiftUI

/// Friendly placeholder shown when a list has no content to display.
struct EmptyStateView: View {

    // MARK: - Properties

    var iconName: String = "tray"
    var title: String = "Nenhum pagamento encontrado"
    var message: String = "Seus pagamentos aparecerão aqui quando disponíveis."
    var actionTitle: String?
    var action: (() -> Void)?

    // MARK: - Body

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: iconName)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 8)
            }
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    EmptyStateView(
        actionTitle: "Limpar filtros",
        action: {}
    )
}
