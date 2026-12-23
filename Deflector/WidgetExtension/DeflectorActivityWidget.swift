//
//  WidgetExtension.swift
//  Deflector Widget Extension
//
//  Created by Cizzuk on 2026/08/14.
//

import AppIntents
import SwiftUI
import WidgetKit

struct DeflectorActivityWidget: Widget {
    let kind: String = "net.cizzuk.deflector.WidgetExtension.DeflectorActivityWidget"

    struct ShortcutButtons: View {
        @Environment(\.activityFamily) var activityFamily
        var buttons: [DeflectorActivityButton]
        var pressedButtonID: UUID? = nil
        var showLabel: Bool = true
        var isDynamicIsland: Bool = false

        var body: some View {
            let horizontalPadding: CGFloat = activityFamily == .small ? 0 : buttons.count > 4 ? 20 : 40
            let topPadding: CGFloat = isDynamicIsland ? 0 : 20
            let bottomPadding: CGFloat = isDynamicIsland ? (showLabel ? 15 : 18) : 20

            HStack(spacing: 0) {
                ForEach(buttons) { button in
                    let color = ColorHelper.uInt32ToColor(button.color)
                    let isFirst = button.id == buttons.first?.id
                    let isLast = button.id == buttons.last?.id
                    Button(intent: SendDeflectionNotificationIntent(shortcutName: button.shortcutName, buttonID: button.id)) {
                        VStack(spacing: 2) {
                            let symbolImage = {
                                if button.id == pressedButtonID {
                                    return SymbolHelper.getSymbolImage("checkmark")
                                } else {
                                    return SymbolHelper.getSymbolImage(button.symbol)
                                }
                            }()
                            let size: CGFloat = activityFamily == .small ? 26 : 38
                            if symbolImage.type != .none {
                                Label {
                                    Text(button.shortcutName)
                                } icon: {
                                    if symbolImage.type == .custom {
                                        symbolImage.image?
                                            .resizable()
                                            .scaledToFit()
                                    } else {
                                        symbolImage.image?
                                            .font(.system(size: size * 0.8, weight: .regular))
                                            .foregroundStyle(color)
                                    }
                                }
                                .frame(width: size, height: size)
                                .labelStyle(.iconOnly)

                                if showLabel && activityFamily != .small {
                                    Text(button.shortcutName)
                                        .lineLimit(1)
                                        .font(.caption)
                                        .foregroundStyle(color.opacity(0.75))
                                        .accessibilityHidden(true)
                                }
                            } else {
                                Text(button.shortcutName)
                                    .lineLimit(2)
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundStyle(color)
                            }
                        }
                        .padding(.leading, isFirst ? horizontalPadding : 0)
                        .padding(.trailing, isLast ? horizontalPadding : 0)
                        .padding(.top, topPadding)
                        .padding(.bottom, bottomPadding)
                        .containerRelativeFrame(.horizontal) { containerWidth, _ in
                            let count = CGFloat(max(buttons.count, 1))
                            let unitWidth = max((containerWidth - horizontalPadding * 2) / count, 0)
                            return unitWidth + (isFirst ? horizontalPadding : 0) + (isLast ? horizontalPadding : 0)
                        }
                        .frame(maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .tint(ColorHelper.uInt32ToColor(button.color))
                    .opacity(button.id == pressedButtonID ? 0.5 : 1.0)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    struct ActivityView: View {
        @Environment(\.activityFamily) var activityFamily
        var context: ActivityViewContext<DeflectorActivityAttributes>
        var dynamicIsland: DynamicIslandMode? = nil

        var body: some View {
            let isSmall = activityFamily == .small
            let showLabel = context.attributes.showShortcutNames
            let pressedButtonID = context.state.pressedButtonID

            if let dynamicIsland {
                let islandIcons = context.attributes.islandIcons ?? .deviceDefault
                let islandIconSymbol = islandIcons.symbol ?? deflectorSymbol
                let islandIconColor = ColorHelper.uInt32ToColor(islandIcons.symbolColor ?? 0x3366_FFFF)
                let buttons = {
                    if let islandButtons = context.state.islandButtons {
                        return islandButtons
                    } else {
                        return context.state.buttons
                    }
                }()

                switch dynamicIsland {
                case .expanded:
                    ShortcutButtons(buttons: buttons, pressedButtonID: pressedButtonID, showLabel: showLabel, isDynamicIsland: true)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .compactLeading:
                    if islandIcons.compactLeading {
                        Image(systemName: islandIconSymbol)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                            .fontWeight(.regular)
                            .foregroundStyle(islandIconColor)
                            .padding(.horizontal, 2)
                    } else {
                        EmptyView().frame(width: 0, height: 0)
                    }
                case .compactTrailing:
                    let compactTrailingSymbol = {
                        if islandIcons.compactTrailing {
                            if islandIcons.symbol == defaultShortcutSymbol {
                                return deflectorSymbol
                            } else {
                                return defaultShortcutSymbol
                            }
                        } else {
                            return islandIconSymbol
                        }
                    }()
                    if islandIcons.compactTrailing {
                        Image(systemName: compactTrailingSymbol)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                            .fontWeight(.regular)
                            .foregroundStyle(islandIconColor)
                            .padding(.horizontal, 2)
                    } else {
                        EmptyView().frame(width: 0, height: 0)
                    }
                case .minimal:
                    if islandIcons.minimal {
                        Image(systemName: islandIconSymbol)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18, height: 18)
                            .fontWeight(.regular)
                            .foregroundStyle(islandIconColor)
                            .padding(.horizontal, 2)
                    } else {
                        EmptyView().frame(width: 0, height: 0)
                    }
                default:
                    EmptyView().frame(width: 0, height: 0)
                }

            } else {
                let blackBackground = context.attributes.blackBackground
                let buttons = context.state.buttons

                ShortcutButtons(buttons: buttons, pressedButtonID: pressedButtonID, showLabel: showLabel, isDynamicIsland: false)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .activityBackgroundTint((blackBackground || isSmall) ? .black : .clear)
            }
        }
    }

    var body: some WidgetConfiguration {
        let widgetURL = URL(string: "net.cizzuk.deflector://widget/activity") ?? nil

        return ActivityConfiguration(for: DeflectorActivityAttributes.self) { context in
            ActivityView(context: context, dynamicIsland: nil)
                .widgetURL(widgetURL)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    ActivityView(context: context, dynamicIsland: .expanded)
                }
            } compactLeading: {
                ActivityView(context: context, dynamicIsland: .compactLeading)
            } compactTrailing: {
                ActivityView(context: context, dynamicIsland: .compactTrailing)
            } minimal: {
                ActivityView(context: context, dynamicIsland: .minimal)
            }
            .dynamicContentMargins(settings: context.attributes.islandIcons)
            .widgetURL(widgetURL)
        }
        .supplementalActivityFamilies([.small, .medium])
    }
}

extension DynamicIsland {
    func dynamicContentMargins(settings: DeflectorActivityIslandIcons?) -> DynamicIsland {
        let islandIcons = settings ?? .deviceDefault

        var modifiedIsland = self
        if !islandIcons.compactLeading {
            modifiedIsland = modifiedIsland.contentMargins(.all, 0, for: .compactLeading)
        }
        if !islandIcons.compactTrailing {
            modifiedIsland = modifiedIsland.contentMargins(.all, 0, for: .compactTrailing)
        }
        if !islandIcons.minimal {
            modifiedIsland = modifiedIsland.contentMargins(.all, 0, for: .minimal)
        }
        return modifiedIsland
    }
}
