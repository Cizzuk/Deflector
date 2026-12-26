//
//  LiveActivitySettingsViewModel.swift
//  Deflector
//
//  Created by Cizzuk on 2026/08/16.
//

import ActivityKit
import Combine
import SwiftUI

class LiveActivitySettingsViewModel: ObservableObject {
    @Published var errorMessage: LocalizedStringResource? = nil
    @Published var isLiveActivityActive: Bool = DeflectorActivitySupport.isActive()

    // MARK: - Lifecycle

    func onChange(scenePhase: ScenePhase) {
        switch scenePhase {
        case .active:
            refreshActivityState()
        case .inactive:
            break
        case .background:
            break
        @unknown default:
            break
        }
    }

    func refreshActivityState() {
        Task { @MainActor in
            isLiveActivityActive = DeflectorActivitySupport.isActive()
        }
    }

    // MARK: - Live Activity Management

    func startLiveActivity() async {
        let settings = await UserNotificationSupport.notificationSettings()
        if !UserNotificationSupport.isAlertAvailable(settings: settings) {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            errorMessage = "Notifications are not allowed. Please complete the first setup."
            return
        }

        do {
            try await DeflectorActivitySupport.start()
            isLiveActivityActive = true
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch let error as ActivityAuthorizationError {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            switch error {
            case .attributesTooLarge:
                errorMessage = "Unable to start the activity because the data of the shortcuts are too large. Please reduce the number of shortcuts."
            case .denied:
                errorMessage = "Unable to start the activity because Live Activities are disabled in Settings."
            case .globalMaximumExceeded:
                errorMessage = "Unable to start the activity because the device has reached its maximum limit of activities."
            case .targetMaximumExceeded:
                errorMessage = "Unable to start the activity because Deflector has reached its maximum limit of activities."
            default:
                errorMessage = "Failed to start Live Activity: \(error.localizedDescription)"
            }
        } catch {
            UINotificationFeedbackGenerator().notificationOccurred(.error)

            let nsError = error as NSError
            if nsError.domain == "ActivityKit.ActivityPayloadError" && nsError.code == 0 {
                errorMessage = "Unable to start the activity because the data of the shortcuts are too large. Please reduce the number of shortcuts."
            } else {
                errorMessage = "Failed to start Live Activity: \(error.localizedDescription)"
            }
        }
    }

    func endLiveActivity() async {
        await DeflectorActivitySupport.endAll()
        isLiveActivityActive = false
        UIImpactFeedbackGenerator().impactOccurred()
    }
}
