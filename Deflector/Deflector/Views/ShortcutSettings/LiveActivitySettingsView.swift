//
//  LiveActivitySettingsView.swift
//  Deflector
//
//  Created by Cizzuk on 2026/08/16.
//

import SwiftUI

struct LiveActivitySettingsView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var userSettings = UserSettings.shared
    @StateObject private var vm = LiveActivitySettingsViewModel()
    @State private var symbolPickerID: UUID? = nil
    @State private var symbolPickerText: String = ""
    @State private var shortcutPickerID: UUID? = nil
    @State private var shortcutPickerText: String = ""

    struct ShortcutList: View {
        @Binding var buttons: [DeflectorActivityButton]
        @Binding var symbolPickerID: UUID?
        @Binding var symbolPickerText: String
        @Binding var shortcutPickerID: UUID?
        @Binding var shortcutPickerText: String

        var body: some View {
            ForEach($buttons) { $button in
                HStack(spacing: 18) {
                    UInt32ColorPicker("Color", selection: $button.color)
                        .labelsHidden()

                    Button(action: {
                        symbolPickerID = button.id
                        symbolPickerText = button.symbol
                    }) {
                        Label {
                            Text("Symbol")
                        } icon: {
                            let symbolImage = SymbolHelper.getSymbolImage(button.symbol)
                            if symbolImage.type == .custom {
                                symbolImage.image?
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                symbolImage.image?
                                    .font(.system(size: 20, weight: .regular))
                                    .foregroundStyle(Color(uiColor: symbolImage.type == .none ? .placeholderText : .label))
                            }
                        }
                        .frame(width: 24, height: 24)
                        .labelStyle(.iconOnly)
                    }
                    .buttonStyle(.borderless)
                    .accessibilityValue(button.symbol.isEmpty ? "Not Set" : button.symbol)

                    Button(action: {
                        shortcutPickerID = button.id
                        shortcutPickerText = button.shortcutName
                    }) {
                        Text(button.shortcutName.isEmpty ? String(localized: "Not Set") : button.shortcutName)
                            .lineLimit(1)
                            .foregroundStyle(button.shortcutName.isEmpty ? Color(uiColor: .placeholderText) : Color(uiColor: .label))
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(button.shortcutName.isEmpty ? "Not Set" : button.shortcutName)
            }
            .onMove { indices, newOffset in
                buttons.move(fromOffsets: indices, toOffset: newOffset)
            }
            .onDelete { indexSet in
                buttons.remove(atOffsets: indexSet)
            }
        }
    }

    // MARK: - View
    var body: some View {
        NavigationStack {
            List {
                Section {
                    if vm.isLiveActivityActive {
                        Button(action: { Task { await vm.endLiveActivity() } }) {
                            Label("End Activity", systemImage: "stop.fill")
                        }
                        .keyboardShortcut("s", modifiers: [.command])
                    } else {
                        Button(action: { Task { await vm.startLiveActivity() } }) {
                            Label("Start Activity", systemImage: "play.fill")
                        }
                        .keyboardShortcut("s", modifiers: [.command])
                    }
                } header: {
                    Text("Activity Control")
                } footer: {
                    Text("Activities appear on the Lock Screen and in the Dynamic Island. To use a shortcut from the Dynamic Island, touch and hold it after closing Deflector.")
                        .padding(.bottom, 10)
                }

                Section("Shortcuts") {
                    ShortcutList(
                        buttons: $userSettings.liveActivityButtons,
                        symbolPickerID: $symbolPickerID,
                        symbolPickerText: $symbolPickerText,
                        shortcutPickerID: $shortcutPickerID,
                        shortcutPickerText: $shortcutPickerText
                    )

                    if userSettings.liveActivityButtons.count < 4 {
                        Button(action: {
                            if shortcutPickerID == nil {
                                let newButton = DeflectorActivityButton(shortcutName: "")
                                userSettings.liveActivityButtons.append(newButton)
                                shortcutPickerID = newButton.id
                                shortcutPickerText = newButton.shortcutName
                            }
                        }) {
                            Label("Add Shortcut", systemImage: "plus")
                        }
                        .keyboardShortcut("n", modifiers: [.command])
                    }
                }

                Section {
                    Toggle(isOn: $userSettings.liveActivityUseDifferentOnIsland) {
                        Text("Use Different Shortcuts on Dynamic Island")
                    }
                    .tint(.dropblue)

                    if userSettings.liveActivityUseDifferentOnIsland {
                        ShortcutList(
                            buttons: $userSettings.liveActivityIslandButtons,
                            symbolPickerID: $symbolPickerID,
                            symbolPickerText: $symbolPickerText,
                            shortcutPickerID: $shortcutPickerID,
                            shortcutPickerText: $shortcutPickerText
                        )

                        if userSettings.liveActivityIslandButtons.count < 4 {
                            Button(action: {
                                if shortcutPickerID == nil {
                                    let newButton = DeflectorActivityButton(shortcutName: "")
                                    userSettings.liveActivityIslandButtons.append(newButton)
                                    shortcutPickerID = newButton.id
                                    shortcutPickerText = newButton.shortcutName
                                }
                            }) {
                                Label("Add Shortcut", systemImage: "plus")
                            }
                            .keyboardShortcut("n", modifiers: [.command, .shift])
                        }
                    }
                }

                Section("Styles") {
                    Toggle(isOn: $userSettings.liveActivityUseBlackBackground) {
                        Text("Use Black Background on Lock Screen")
                    }
                    .tint(.dropblue)
                    Toggle(isOn: $userSettings.liveActivityShowShortcutNames) {
                        Text("Show Shortcut Names")
                    }
                    .tint(.dropblue)
                    NavigationLink(destination: LiveActivityIslandIconSettingsView()) {
                        HStack {
                            Text("Dynamic Island Icons")
                            Spacer()
                            Text(UserSettings.shared.liveActivityIslandIcons == nil ? "Default" : "Customized")
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                }
            }
            .animation(.default, value: vm.isLiveActivityActive)
            .animation(.default, value: userSettings.liveActivityButtons)
            .animation(.default, value: userSettings.liveActivityIslandButtons)
            .animation(.default, value: userSettings.liveActivityUseDifferentOnIsland)
            .sheet(
                isPresented: Binding(
                    get: { symbolPickerID != nil },
                    set: { if !$0 { symbolPickerID = nil } }
                )
            ) {
                SymbolPicker(symbolPickerText, showCustomSymbols: true) { symbol in
                    if let symbolPickerID {
                        if let index = userSettings.liveActivityButtons
                            .firstIndex(where: { $0.id == symbolPickerID })
                        {
                            userSettings.liveActivityButtons[index].symbol = symbol
                        } else if let index = userSettings.liveActivityIslandButtons
                            .firstIndex(where: { $0.id == symbolPickerID })
                        {
                            userSettings.liveActivityIslandButtons[index].symbol = symbol
                        }
                    }
                    symbolPickerID = nil
                }
            }
            .sheet(
                isPresented: Binding(
                    get: { shortcutPickerID != nil },
                    set: { if !$0 { shortcutPickerID = nil } }
                )
            ) {
                ShortcutPicker(
                    shortcutPickerText,
                    prompt: "Please set the shortcut name to run from the Live Activity."
                ) { shortcutName in
                    if let shortcutPickerID {
                        if let index = userSettings.liveActivityButtons
                            .firstIndex(where: { $0.id == shortcutPickerID })
                        {
                            userSettings.liveActivityButtons[index].shortcutName = shortcutName
                        } else if let index = userSettings.liveActivityIslandButtons
                            .firstIndex(where: { $0.id == shortcutPickerID })
                        {
                            userSettings.liveActivityIslandButtons[index].shortcutName = shortcutName
                        }
                    }
                    shortcutPickerID = nil
                }
            }
            .navigationTitle("Live Activity")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: scenePhase) { vm.onChange(scenePhase: scenePhase) }
        .onReceive(NotificationCenter.default.publisher(for: .deflectorActivityToggled)) { _ in
            vm.refreshActivityState()
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { vm.errorMessage != nil },
                set: { if !$0 { vm.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .close) { vm.errorMessage = nil }
        } message: {
            Text(vm.errorMessage ?? "")
        }
    }
}
