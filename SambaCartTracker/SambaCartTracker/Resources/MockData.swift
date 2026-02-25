//
//  MockData.swift
//  SambaCartTracker
//

import Foundation

/// Test data with 20 realistic Brazilian payment transactions.
///
/// Covers all payment methods (6 PIX, 6 Boleto, 8 Card), all statuses,
/// edge cases (stale PIX, old Card authorization, large and small amounts),
/// and timestamps spread from seconds to 8 days ago.
struct MockData {

    // MARK: - Convenience

    static let emptyPayments: [Payment] = []

    static let samplePayment: Payment = samplePayments[0]

    /// Factory for creating a single payment with a given method and status.
    /// Useful for SwiftUI previews of individual components.
    static func payment(method: PaymentMethod, status: PaymentStatus) -> Payment {
        Payment(
            id: UUID(),
            orderId: "ORD-2024-99999",
            amount: Decimal(string: "199.90") ?? 199.90,
            paymentMethod: method,
            status: status,
            createdAt: Date().addingTimeInterval(-3600),
            updatedAt: Date(),
            customerName: "Cliente Teste",
            description: "Pagamento de teste"
        )
    }

    // MARK: - Sample Data

    /// 20 transactions sorted by updatedAt descending.
    static let samplePayments: [Payment] = [
        // PIX — 6 transactions
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00001",
            amount: Decimal(string: "45.00") ?? 45,
            paymentMethod: .pix,
            status: .pending,
            createdAt: Date().addingTimeInterval(-90),
            updatedAt: Date().addingTimeInterval(-60),
            customerName: "Lucas Oliveira",
            description: "Lanche iFood"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00002",
            amount: Decimal(string: "89.90") ?? 0,
            paymentMethod: .pix,
            status: .completed,
            createdAt: Date().addingTimeInterval(-2 * 3600 - 300),
            updatedAt: Date().addingTimeInterval(-2 * 3600),
            customerName: "Mariana Costa",
            description: "Assinatura Spotify Premium"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00003",
            amount: Decimal(string: "1200.00") ?? 0,
            paymentMethod: .pix,
            status: .failed,
            createdAt: Date().addingTimeInterval(-5 * 3600 - 120),
            updatedAt: Date().addingTimeInterval(-5 * 3600),
            customerName: "Rafael Mendes",
            description: "Tênis Nike Air Max"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00004",
            amount: Decimal(string: "250.00") ?? 0,
            paymentMethod: .pix,
            status: .completed,
            createdAt: Date().addingTimeInterval(-1 * 86400 - 600),
            updatedAt: Date().addingTimeInterval(-1 * 86400),
            customerName: "Fernanda Lima",
            description: "Recarga Celular Vivo"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00005",
            amount: Decimal(string: "320.00") ?? 0,
            paymentMethod: .pix,
            status: .refunded,
            createdAt: Date().addingTimeInterval(-2 * 86400 - 3600),
            updatedAt: Date().addingTimeInterval(-2 * 86400),
            customerName: "Bruno Almeida",
            description: "Fone JBL Tune 520BT"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00006",
            amount: Decimal(string: "7.50") ?? 0,
            paymentMethod: .pix,
            status: .pending,
            createdAt: Date().addingTimeInterval(-3 * 86400 - 1800),
            updatedAt: Date().addingTimeInterval(-3 * 86400),
            customerName: "Ana Beatriz Santos",
            description: "Café Padaria Pão Quente"
        ),

        // Boleto — 6 transactions
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00007",
            amount: Decimal(string: "420.00") ?? 0,
            paymentMethod: .boleto,
            status: .initiated,
            createdAt: Date().addingTimeInterval(-1800),
            updatedAt: Date().addingTimeInterval(-1800),
            customerName: "Pedro Henrique Silva",
            description: "Smart TV Samsung 43\""
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00008",
            amount: Decimal(string: "3200.00") ?? 0,
            paymentMethod: .boleto,
            status: .pending,
            createdAt: Date().addingTimeInterval(-2 * 86400 - 7200),
            updatedAt: Date().addingTimeInterval(-2 * 86400),
            customerName: "Juliana Rocha",
            description: "Notebook Lenovo IdeaPad"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00009",
            amount: Decimal(string: "1850.00") ?? 0,
            paymentMethod: .boleto,
            status: .completed,
            createdAt: Date().addingTimeInterval(-3 * 86400 - 14400),
            updatedAt: Date().addingTimeInterval(-3 * 86400),
            customerName: "Thiago Nascimento",
            description: "Mensalidade Faculdade Estácio"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00010",
            amount: Decimal(string: "750.00") ?? 0,
            paymentMethod: .boleto,
            status: .pending,
            createdAt: Date().addingTimeInterval(-5 * 86400 - 3600),
            updatedAt: Date().addingTimeInterval(-5 * 86400),
            customerName: "Camila Ferreira",
            description: "Geladeira Consul Frost Free"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00011",
            amount: Decimal(string: "499.90") ?? 0,
            paymentMethod: .boleto,
            status: .completed,
            createdAt: Date().addingTimeInterval(-6 * 86400 - 7200),
            updatedAt: Date().addingTimeInterval(-6 * 86400),
            customerName: "Gabriel Martins",
            description: "Curso Alura Anual"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00012",
            amount: Decimal(string: "180.00") ?? 0,
            paymentMethod: .boleto,
            status: .expired,
            createdAt: Date().addingTimeInterval(-7 * 86400 - 10800),
            updatedAt: Date().addingTimeInterval(-7 * 86400),
            customerName: "Isabela Cardoso",
            description: "Kit Livros Saraiva"
        ),

        // Card — 8 transactions
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00013",
            amount: Decimal(string: "2300.00") ?? 0,
            paymentMethod: .creditCard,
            status: .authorized,
            createdAt: Date().addingTimeInterval(-3 * 3600 - 300),
            updatedAt: Date().addingTimeInterval(-3 * 3600),
            customerName: "Diego Souza",
            description: "PlayStation 5 Digital"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00014",
            amount: Decimal(string: "18500.00") ?? 0,
            paymentMethod: .creditCard,
            status: .captured,
            createdAt: Date().addingTimeInterval(-4 * 3600 - 600),
            updatedAt: Date().addingTimeInterval(-4 * 3600),
            customerName: "Carolina Ribeiro",
            description: "Smartphone Samsung Galaxy S24 Ultra"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00015",
            amount: Decimal(string: "12000.00") ?? 0,
            paymentMethod: .creditCard,
            status: .failed,
            createdAt: Date().addingTimeInterval(-6 * 3600 - 180),
            updatedAt: Date().addingTimeInterval(-6 * 3600),
            customerName: "Matheus Pereira",
            description: "iPhone 15 Pro Max"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00016",
            amount: Decimal(string: "67.90") ?? 0,
            paymentMethod: .creditCard,
            status: .initiated,
            createdAt: Date().addingTimeInterval(-600),
            updatedAt: Date().addingTimeInterval(-600),
            customerName: "Larissa Barbosa",
            description: "Mouse Logitech G203"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00017",
            amount: Decimal(string: "159.90") ?? 0,
            paymentMethod: .creditCard,
            status: .captured,
            createdAt: Date().addingTimeInterval(-1 * 86400 - 1800),
            updatedAt: Date().addingTimeInterval(-1 * 86400),
            customerName: "Felipe Araújo",
            description: "Camiseta Brasil Copa 2024"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00018",
            amount: Decimal(string: "945.00") ?? 0,
            paymentMethod: .creditCard,
            status: .refunded,
            createdAt: Date().addingTimeInterval(-3 * 86400 - 7200),
            updatedAt: Date().addingTimeInterval(-3 * 86400),
            customerName: "Amanda Gomes",
            description: "Cadeira Gamer ThunderX3"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00019",
            amount: Decimal(string: "87.50") ?? 0,
            paymentMethod: .creditCard,
            status: .completed,
            createdAt: Date().addingTimeInterval(-4 * 86400 - 3600),
            updatedAt: Date().addingTimeInterval(-4 * 86400),
            customerName: "Vinícius Castro",
            description: "Livro Clean Code"
        ),
        Payment(
            id: UUID(),
            orderId: "ORD-2024-00020",
            amount: Decimal(string: "5600.00") ?? 0,
            paymentMethod: .creditCard,
            status: .authorized,
            createdAt: Date().addingTimeInterval(-8 * 86400 - 14400),
            updatedAt: Date().addingTimeInterval(-8 * 86400),
            customerName: "Letícia Duarte",
            description: "MacBook Air M2"
        ),
    ]
    .sorted { $0.updatedAt > $1.updatedAt }
}
