//
//  SambaCartTrackerApp.swift
//  SambaCartTracker
//

import SwiftUI

/// Entry point for the SambaCart Payment Status Tracker.
@main
struct SambaCartTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            SplashScreenView {
                PaymentListView()
            }
        }
    }
}
