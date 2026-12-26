//
//  SendDeflectionNotificationIntent.swift
//  Deflector
//
//  Created by Cizzuk on 2026/08/12.
//

import ActivityKit
import AppIntents

struct SendDeflectionNotificationIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Send Deflection Notification"
    static let isDiscoverable = false
    static var supportedModes: IntentModes = .background

    @Parameter(title: "Shortcut Name")
    var shortcutName: String

    @Parameter(default: "")
    var buttonID: String

    init() {}
    init(shortcutName: String, buttonID: UUID) {
        self.shortcutName = shortcutName
        self.buttonID = buttonID.uuidString
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let pressedButtonID = UUID(uuidString: buttonID)

        if let pressedButtonID {
            for activity in Activity<DeflectorActivityAttributes>.activities {
                var state = activity.content.state
                state.pressedButtonID = pressedButtonID
                await activity.update(.init(state: state, staleDate: nil))
            }
        }

        if shortcutName.isEmpty {
            await DeflectionService.shared.sendErrorNotification(reason: "Shortcut name is not set.")
        } else {
            await DeflectionService.shared.runShortcut(shortcutName: shortcutName)
        }

        if let pressedButtonID {
            try? await Task.sleep(for: .seconds(1))
            for activity in Activity<DeflectorActivityAttributes>.activities {
                var state = activity.content.state
                if state.pressedButtonID == pressedButtonID {
                    state.pressedButtonID = nil
                    await activity.update(.init(state: state, staleDate: nil))
                }
            }
        }

        return .result()
    }
}
