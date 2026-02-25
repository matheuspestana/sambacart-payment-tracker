//
//  PaymentListViewModel.swift
//  SambaCartTracker
//

import SwiftUI
import UIKit

/// Manages payment list state including filtering, search, and real-time simulation.
///
/// Uses `ObservableObject` with `@Published` for iOS 16 compatibility.
/// Injected with a `PaymentServiceProtocol` for testability.
@MainActor
final class PaymentListViewModel: ObservableObject {

    // MARK: - Published State

    @Published var payments: [Payment] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedMethodFilter: PaymentMethod?
    @Published var selectedStatusFilter: PaymentStatus?
    @Published var sortNewestFirst = true
    @Published var statusUpdateMessage: String?

    // MARK: - Dependencies

    private let service: PaymentServiceProtocol
    private var simulationTask: Task<Void, Never>?

    // MARK: - Computed Properties

    /// Payments filtered by method, status, and search text, then sorted by date.
    var filteredPayments: [Payment] {
        var result = payments

        if let method = selectedMethodFilter {
            result = result.filter { $0.paymentMethod == method }
        }
        if let status = selectedStatusFilter {
            result = result.filter { $0.status == status }
        }
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.description.lowercased().contains(query)
                || $0.customerName.lowercased().contains(query)
                || $0.orderId.lowercased().contains(query)
                || $0.formattedAmount.lowercased().contains(query)
            }
        }

        result.sort { a, b in
            sortNewestFirst ? a.updatedAt > b.updatedAt : a.updatedAt < b.updatedAt
        }
        return result
    }

    /// Payments that have exceeded their expected time in the current status.
    var stalePayments: [Payment] {
        payments.filter { $0.isStale }
    }

    /// Whether any filter or search is currently active.
    var hasActiveFilters: Bool {
        selectedMethodFilter != nil || selectedStatusFilter != nil || !searchText.isEmpty
    }

    // MARK: - Init

    init(service: PaymentServiceProtocol = MockPaymentService()) {
        self.service = service
    }

    // MARK: - Actions

    /// Loads payments from the service with loading state management.
    func loadPayments() async {
        isLoading = true
        errorMessage = nil
        do {
            payments = try await service.fetchPayments()
            startSimulation()
        } catch {
            errorMessage = "Erro ao carregar pagamentos: \(error.localizedDescription)"
        }
        isLoading = false
    }

    /// Reloads payments and provides haptic feedback on completion.
    func refreshPayments() async {
        simulationTask?.cancel()
        await loadPayments()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    /// Resets all filters and search text to show all payments.
    func clearFilters() {
        selectedMethodFilter = nil
        selectedStatusFilter = nil
        searchText = ""
    }

    // MARK: - Real-Time Simulation

    /// Schedules deterministic status transitions to demonstrate live updates.
    private func startSimulation() {
        simulationTask?.cancel()
        simulationTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            guard !Task.isCancelled else { return }
            self?.transitionFirstMatch(method: .pix, from: .pending, to: .completed)

            try? await Task.sleep(nanoseconds: 10_000_000_000)
            guard !Task.isCancelled else { return }
            self?.transitionFirstMatch(method: .creditCard, from: .initiated, to: .authorized)
        }
    }

    private func transitionFirstMatch(method: PaymentMethod, from: PaymentStatus, to: PaymentStatus) {
        guard let index = payments.firstIndex(where: { $0.paymentMethod == method && $0.status == from }) else { return }

        withAnimation(.easeInOut(duration: 0.4)) {
            payments[index].status = to
            payments[index].updatedAt = Date()
        }

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        showStatusUpdate()
    }

    private func showStatusUpdate() {
        withAnimation(.easeInOut(duration: 0.3)) {
            statusUpdateMessage = "Pagamento atualizado!"
        }
        Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation(.easeInOut(duration: 0.3)) {
                statusUpdateMessage = nil
            }
        }
    }
}
