//
//  PaymentMethod.swift
//  SambaCartTracker
//

import SwiftUI

/// Represents the available payment methods in the Brazilian payment ecosystem.
enum PaymentMethod: String, CaseIterable, Identifiable, Codable, Hashable {
    case pix
    case boleto
    case creditCard

    // MARK: - Identity

    var id: String { rawValue }

    // MARK: - Display

    /// Customer-facing name in Portuguese.
    var displayName: String {
        switch self {
        case .pix: return "PIX"
        case .boleto: return "Boleto Bancário"
        case .creditCard: return "Cartão de Crédito"
        }
    }

    /// SF Symbol name for this payment method.
    var iconName: String {
        switch self {
        case .pix: return "bolt.fill"
        case .boleto: return "doc.text.fill"
        case .creditCard: return "creditcard.fill"
        }
    }

    /// Brand color associated with this method.
    var brandColor: Color {
        switch self {
        case .pix: return .green
        case .boleto: return .orange
        case .creditCard: return .blue
        }
    }

    /// Expected processing time description in Portuguese.
    var processingTimeDescription: String {
        switch self {
        case .pix: return "Instantâneo (segundos)"
        case .boleto: return "1 a 3 dias úteis"
        case .creditCard: return "Aprovação imediata, captura em até 7 dias"
        }
    }
}
