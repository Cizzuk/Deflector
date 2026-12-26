//
//  DeflectorActivity.swift
//  Deflector
//
//  Created by Cizzuk on 2026/08/14.
//

import ActivityKit
import Foundation
import SwiftUI
import WidgetKit

nonisolated struct DeflectorActivityButton: Codable, Equatable, Hashable, Identifiable {
    var id: UUID = UUID()
    var shortcutName: String
    var symbol: String = defaultShortcutSymbolFill
    var color: UInt32 = 0xFFFF_FFFF
}

struct DeflectorActivityIslandIcons: Codable, Equatable, Hashable {
    var compactLeading: Bool
    var compactTrailing: Bool
    var minimal: Bool
    var symbol: String? = nil
    var symbolColor: UInt32? = nil

    static let deviceDefault: DeflectorActivityIslandIcons = {
        let placementForModel: [DynamicIslandMode] = {
            switch DeviceInfo.dynamicIslandType {
            case .vertical:
                // return [.compactLeading, .compactTrailing, .minimal] // iOS 27 SDK
                return [.compactLeading, .minimal]  // iOS 26 SDK
            case .horizontal:
                return [.minimal]
            default:
                // return [.compactLeading, .minimal] // iOS 27 SDK
                return [.minimal]  // iOS 26 SDK
            }
        }()

        return DeflectorActivityIslandIcons(
            compactLeading: placementForModel.contains(.compactLeading),
            compactTrailing: placementForModel.contains(.compactTrailing),
            minimal: placementForModel.contains(.minimal)
        )
    }()
}

nonisolated struct DeflectorActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var buttons: [DeflectorActivityButton]
        var islandButtons: [DeflectorActivityButton]?
        var pressedButtonID: UUID? = nil
    }

    var blackBackground: Bool
    var showShortcutNames: Bool
    var islandIcons: DeflectorActivityIslandIcons?
}
