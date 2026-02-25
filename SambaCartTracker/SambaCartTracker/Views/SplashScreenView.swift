//
//  SplashScreenView.swift
//  SambaCartTracker
//

import SwiftUI

/// Branded splash screen shown for 1.5 seconds before fading into the main content.
///
/// Displays a centered shield+checkmark icon in the brand green color
/// with the "SambaCart" name below, matching the app icon design language.
struct SplashScreenView<Content: View>: View {

    let content: () -> Content

    @State private var isActive = false
    @State private var logoOpacity: Double = 0
    @State private var logoScale: Double = 0.8

    // MARK: - Body

    var body: some View {
        ZStack {
            if isActive {
                content()
                    .transition(.opacity)
            } else {
                splashContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: isActive)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                logoOpacity = 1
                logoScale = 1
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                isActive = true
            }
        }
    }

    // MARK: - Splash Content

    private var splashContent: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 10/255, green: 123/255, blue: 62/255),
                                     Color(red: 0/255, green: 180/255, blue: 216/255)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Text("SambaCart")
                    .font(.title2.weight(.medium))
                    .foregroundStyle(.primary)
            }
            .scaleEffect(logoScale)
            .opacity(logoOpacity)
        }
    }
}

#Preview {
    SplashScreenView {
        Text("Main Content")
    }
}
