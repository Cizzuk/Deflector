//
//  LiveActivityIslandIconSettingsView.swift
//  Deflector
//
//  Created by Cizzuk on 2026/09/23.
//

import SwiftUI
import WidgetKit

struct LiveActivityIslandIconSettingsView: View {
    @StateObject private var userSettings = UserSettings.shared

    @State private var isOnCustomize = UserSettings.shared.liveActivityIslandIcons != nil
    @State private var previewType: DeviceInfo.DynamicIslandType = DeviceInfo.dynamicIslandType
    @State private var isShowingSymbolPicker = false
    @State private var symbolPickerText: String = defaultShortcutSymbol

    var body: some View {
        List {
            Section {
                Toggle(isOn: $isOnCustomize) {
                    Text("Customize Dynamic Island Icons")
                }
                .tint(.dropblue)
                .onChange(of: isOnCustomize) {
                    if isOnCustomize {
                        userSettings.liveActivityIslandIcons = .deviceDefault
                    } else {
                        userSettings.liveActivityIslandIcons = nil
                    }
                }
            }

            if isOnCustomize {
                Section {
                    ZStack(alignment: .center) {
                        DynamicIslandPreview(
                            compactLeading: .constant(userSettings.liveActivityIslandIcons?.compactLeading ?? false),
                            compactTrailing: .constant(userSettings.liveActivityIslandIcons?.compactTrailing ?? false),
                            minimal: .constant(userSettings.liveActivityIslandIcons?.minimal ?? false),
                            dynamicIslandType: $previewType,
                            symbol: userSettings.liveActivityIslandIcons?.symbol ?? deflectorSymbol,
                            color: ColorHelper.uInt32ToColor(userSettings.liveActivityIslandIcons?.symbolColor ?? 0x3366_FFFF)
                        )
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Dynamic Island Preview")
                    .accessibilityRemoveTraits(.isImage)
                    .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.clear)
                .contextMenu {
                    Picker("Preview Type", selection: $previewType) {
                        Text("Horizontal").tag(DeviceInfo.DynamicIslandType.horizontal)
                        Text("Smaller Horizontal").tag(DeviceInfo.DynamicIslandType.horizontalSmall)
                        Text("Vertical").tag(DeviceInfo.DynamicIslandType.vertical)
                    }
                }

                Section("Compact") {
                    Toggle(
                        isOn: Binding(
                            get: { userSettings.liveActivityIslandIcons?.compactLeading ?? false },
                            set: { value in userSettings.liveActivityIslandIcons?.compactLeading = value }
                        )
                    ) {
                        Text("Leading Icon")
                    }
                    .tint(.dropblue)

                    Toggle(
                        isOn: Binding(
                            get: { userSettings.liveActivityIslandIcons?.compactTrailing ?? false },
                            set: { value in userSettings.liveActivityIslandIcons?.compactTrailing = value }
                        )
                    ) {
                        Text("Trailing Icon")
                    }
                    .tint(.dropblue)
                }

                Section("Minimal") {
                    Toggle(
                        isOn: Binding(
                            get: { userSettings.liveActivityIslandIcons?.minimal ?? false },
                            set: { value in userSettings.liveActivityIslandIcons?.minimal = value }
                        )
                    ) {
                        Text("Minimal Icon")
                    }
                    .tint(.dropblue)
                }

                Section {
                    Toggle(
                        isOn: Binding(
                            get: { userSettings.liveActivityIslandIcons?.symbol != nil },
                            set: { isOn in
                                userSettings.liveActivityIslandIcons?.symbol = isOn ? defaultShortcutSymbol : nil
                                userSettings.liveActivityIslandIcons?.symbolColor = isOn ? 0xFFFF_FFFF : nil
                            }
                        )
                    ) {
                        Text("Change Icon")
                    }
                    .tint(.dropblue)

                    if let symbol = userSettings.liveActivityIslandIcons?.symbol {
                        HStack(spacing: 20) {
                            Text("Symbol")
                            Spacer()
                            UInt32ColorPicker(
                                "Color",
                                selection: Binding(
                                    get: { userSettings.liveActivityIslandIcons?.symbolColor ?? 0x3366_FFFF },
                                    set: { userSettings.liveActivityIslandIcons?.symbolColor = $0 }
                                )
                            )
                            .labelsHidden()
                            Button(action: {
                                symbolPickerText = symbol
                                isShowingSymbolPicker = true
                            }) {
                                Label {
                                    Text("Symbol")
                                } icon: {
                                    let symbolImage = SymbolHelper.getSymbolImage(symbol, allowCustom: false)
                                    symbolImage.image?
                                        .font(.system(size: 20, weight: .regular))
                                        .foregroundStyle(Color(uiColor: symbolImage.type == .none ? .placeholderText : .label))
                                }
                                .frame(width: 24, height: 24)
                                .labelStyle(.iconOnly)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityValue(symbol.isEmpty ? "Not Set" : symbol)
                        }
                    }
                }
            }
        }
        .animation(.default, value: isOnCustomize)
        .animation(.default, value: userSettings.liveActivityIslandIcons?.symbol)
        .sheet(isPresented: $isShowingSymbolPicker) {
            SymbolPicker(symbolPickerText, showCustomSymbols: false) { symbol in
                userSettings.liveActivityIslandIcons?.symbol = symbol
                isShowingSymbolPicker = false
            }
        }
        .navigationTitle("Dynamic Island Icons")
        .navigationBarTitleDisplayMode(.inline)
    }
}
