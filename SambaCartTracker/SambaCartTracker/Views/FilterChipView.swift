//
//  FilterChipView.swift
//  SambaCartTracker
//

import SwiftUI

/// Capsule-shaped toggle button used for filtering the payment list.
struct FilterChipView: View {

    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(isSelected ? .white : color)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? color : color.opacity(0.12))
                .clipShape(Capsule())
        }
        .accessibilityLabel("Filtro: \(title)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        FilterChipView(title: "Todos", isSelected: true, color: .accentColor) {}
        FilterChipView(title: "PIX", isSelected: false, color: .green) {}
        FilterChipView(title: "Boleto", isSelected: false, color: .orange) {}
    }
    .padding()
}
