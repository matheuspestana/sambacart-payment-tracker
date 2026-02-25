//
//  MockPaymentService.swift
//  SambaCartTracker
//

import Foundation

/// Contract for fetching payment data, enabling dependency injection.
protocol PaymentServiceProtocol {
    func fetchPayments() async throws -> [Payment]
}

/// Mock implementation that returns sample data with simulated network latency.
final class MockPaymentService: PaymentServiceProtocol {

    private let payments: [Payment]

    init(payments: [Payment] = MockData.samplePayments) {
        self.payments = payments
    }

    func fetchPayments() async throws -> [Payment] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return payments.sorted { $0.updatedAt > $1.updatedAt }
    }
}
