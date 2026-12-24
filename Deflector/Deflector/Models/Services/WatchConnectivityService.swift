//
//  WatchConnectivityService.swift
//  Deflector
//
//  Created by Cizzuk on 2026/09/27.
//

import Combine
import WatchConnectivity

extension Notification.Name {
    static let watchConnectivityApplicationContextDidChange = Notification.Name("watchConnectivityApplicationContextDidChange")
}

final class WatchConnectivityService: NSObject, ObservableObject {
    static let shared = WatchConnectivityService()

    private let session = WCSession.default

    @Published private(set) var activationState: WCSessionActivationState = .notActivated
    @Published private(set) var isPaired = false
    @Published private(set) var isWatchAppInstalled = false

    override private init() {
        super.init()
        guard DeviceInfo.isWatchSupported else { return }

        session.delegate = self
        session.activate()
        updateSessionState()
    }

    func activateSessionIfDeactivated() {
        guard activationState != .activated else { return }
        session.activate()
    }

    private func updateSessionState() {
        Task { @MainActor in
            activationState = session.activationState
            isPaired = session.isPaired
            isWatchAppInstalled = session.isWatchAppInstalled
        }
    }

    // MARK: - Application Context

    var applicationContext: WCAppContext {
        if let context = try? WCAppContext(session.applicationContext) {
            return context
        }
        return WCAppContext()
    }

    func updateApplicationContext(_ context: WCAppContext) throws {
        guard context != applicationContext else { return }
        try session.updateApplicationContext(context.toDictionary())
        NotificationCenter.default.post(name: .watchConnectivityApplicationContextDidChange, object: nil)
    }

    private func resendApplicationContext() {
        let context = session.applicationContext
        try? session.updateApplicationContext([:])  // Refresh
        try? session.updateApplicationContext(context)
    }

    // MARK: - Message Handling

    private func handleReceivedMethod(_ method: WCMessage.Method) {
        switch method {
        case .requestApplicationContext:
            resendApplicationContext()

        case .deflection(let shortcutName):
            if let shortcut = applicationContext.favoriteShortcuts.first(where: { $0.shortcutName == shortcutName }) {
                guard (shortcut.requestType ?? .default) == .button else { return }
                Task {
                    await DeflectionService.shared.runShortcut(shortcutName: shortcutName, ignoreCooldown: true)
                }
            }

        case .deflectionWithInput(let shortcutName, let input):
            if let shortcut = applicationContext.favoriteShortcuts.first(where: { $0.shortcutName == shortcutName }) {
                guard (shortcut.requestType ?? .default) == .input else { return }
                Task {
                    await DeflectionService.shared.runShortcut(
                        shortcutName: shortcutName,
                        shortcutInput: input,
                        ignoreCooldown: true
                    )
                }
            }
        }
    }
}

// MARK: - WCSessionDelegate
extension WatchConnectivityService: WCSessionDelegate {
    func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        updateSessionState()
    }

    func sessionReachabilityDidChange(_ session: WCSession) {
        updateSessionState()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        updateSessionState()
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        updateSessionState()
    }

    func sessionDidDeactivate(_ session: WCSession) {
        updateSessionState()
        session.activate()
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        guard let wcMessage = try? WCMessage(message) else { return }
        handleReceivedMethod(wcMessage.method)
    }
}
