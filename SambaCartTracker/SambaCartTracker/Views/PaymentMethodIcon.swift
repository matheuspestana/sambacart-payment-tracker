//
//  PaymentMethodIcon.swift
//  SambaCartTracker
//

import SwiftUI

/// Circular icon representing a payment method, colored with the method's brand tint.
struct PaymentMethodIcon: View {

    let method: PaymentMethod
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: method.iconName)
            .font(.system(size: size * 0.45))
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(method.brandColor)
            .frame(width: size, height: size)
            .background(method.brandColor.opacity(0.12))
            .clipShape(Circle())
            .accessibilityLabel("Método: \(method.displayName)")
    }
}

#Preview {
    HStack(spacing: 16) {
        ForEach(PaymentMethod.allCases) { method in
            PaymentMethodIcon(method: method, size: 44)
        }
    }
}
