//
//  PaymentListView.swift
//  SambaCartTracker
//

import SwiftUI

/// Main screen displaying a filterable, searchable list of payment transactions.
struct PaymentListView: View {

    @StateObject private var viewModel = PaymentListViewModel()

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("Carregando pagamentos...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.filteredPayments.isEmpty {
                    emptyContent
                } else {
                    paymentList
                }
            }
            .navigationTitle("Meus Pagamentos")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $viewModel.searchText, prompt: "Buscar pagamentos...")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    EmptyView()
                }
                ToolbarItem(placement: .bottomBar) {
                    methodPicker
                }
            }
            .navigationDestination(for: UUID.self) { paymentId in
                if let payment = viewModel.payments.first(where: { $0.id == paymentId }) {
                    PaymentDetailView(payment: payment)
                        .environmentObject(viewModel)
                }
            }
            .task { await viewModel.loadPayments() }
            .overlay(alignment: .top) {
                if let message = viewModel.statusUpdateMessage {
                    statusToast(message)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .padding(.top, 8)
                }
            }
            .alert("Erro", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Method Picker

    private var methodPicker: some View {
        Picker("Método", selection: $viewModel.selectedMethodFilter) {
            Text("Todos").tag(PaymentMethod?.none)
            ForEach(PaymentMethod.allCases) { method in
                Text(method == .creditCard ? "Cartão" : method.displayName)
                    .tag(Optional(method))
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Payment List

    private var paymentList: some View {
        List {
            ForEach(viewModel.filteredPayments) { payment in
                NavigationLink(value: payment.id) {
                    PaymentCardRow(payment: payment)
                }
            }
        }
        .listStyle(.plain)
        .refreshable { await viewModel.refreshPayments() }
    }

    // MARK: - Empty State

    private var emptyContent: some View {
        Group {
            if let method = viewModel.selectedMethodFilter {
                EmptyStateView(
                    iconName: "magnifyingglass",
                    title: "Nenhum pagamento \(method.displayName) encontrado",
                    message: "Não há pagamentos via \(method.displayName) no momento.",
                    actionTitle: "Limpar filtros"
                ) {
                    viewModel.clearFilters()
                }
            } else if viewModel.hasActiveFilters {
                EmptyStateView(
                    iconName: "line.3.horizontal.decrease.circle",
                    title: "Nenhum resultado",
                    message: "Nenhum pagamento corresponde à sua busca.",
                    actionTitle: "Limpar filtros"
                ) {
                    viewModel.clearFilters()
                }
            } else {
                EmptyStateView()
            }
        }
    }

    // MARK: - Toast

    private func statusToast(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.white)
            Text(message)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.green.gradient)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
    }
}

#Preview {
    PaymentListView()
}
