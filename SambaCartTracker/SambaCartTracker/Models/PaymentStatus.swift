//
//  PaymentStatus.swift
//  SambaCartTracker
//

import SwiftUI

/// Represents the lifecycle states of a payment, ordered by typical progression.
enum PaymentStatus: String, CaseIterable, Identifiable, Codable, Hashable {
    case initiated
    case pending
    case authorized
    case captured
    case completed
    case failed
    case expired
    case refunded

    // MARK: - Identity

    var id: String { rawValue }

    // MARK: - Display

    /// Customer-facing name in Portuguese.
    var displayName: String {
        switch self {
        case .initiated: return "Iniciado"
        case .pending: return "Pendente"
        case .authorized: return "Autorizado"
        case .captured: return "Capturado"
        case .completed: return "Concluído"
        case .failed: return "Falhou"
        case .expired: return "Expirado"
        case .refunded: return "Estornado"
        }
    }

    /// SF Symbol name representing this status.
    var iconName: String {
        switch self {
        case .initiated: return "circle.dashed"
        case .pending: return "clock.fill"
        case .authorized: return "lock.shield.fill"
        case .captured: return "checkmark.seal.fill"
        case .completed: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        case .expired: return "exclamationmark.triangle.fill"
        case .refunded: return "arrow.uturn.left.circle.fill"
        }
    }

    /// Semantic color for visual distinction in badges and indicators.
    var statusColor: Color {
        switch self {
        case .initiated: return Color(.tertiaryLabel)
        case .pending: return .orange
        case .authorized: return .blue
        case .captured: return .green
        case .completed: return .green
        case .failed: return .red
        case .expired: return Color(.secondaryLabel)
        case .refunded: return .purple
        }
    }

    // MARK: - State Classification

    /// Whether this status represents a final state with no further transitions.
    var isTerminal: Bool {
        switch self {
        case .completed, .failed, .refunded, .expired:
            return true
        case .initiated, .pending, .authorized, .captured:
            return false
        }
    }

    /// Whether this status requires customer or operator attention.
    var isActionRequired: Bool {
        switch self {
        case .initiated, .authorized:
            return true
        case .pending, .captured, .completed, .failed, .refunded, .expired:
            return false
        }
    }
}
