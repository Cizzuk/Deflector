//
//  DynamicIslandPreview.swift
//  Deflector
//
//  Created by Cizzuk on 2026/09/26.
//

import SwiftUI
import WidgetKit

struct DynamicIslandPreview: View {
    @Environment(\.colorScheme) var colorScheme

    @Binding var compactLeading: Bool
    @Binding var compactTrailing: Bool
    @Binding var minimal: Bool
    @Binding var dynamicIslandType: DeviceInfo.DynamicIslandType
    var symbol: String = deflectorSymbol
    var color: Color = .dropblue

    init(
        compactLeading: Binding<Bool>,
        compactTrailing: Binding<Bool>,
        minimal: Binding<Bool>,
        dynamicIslandType: Binding<DeviceInfo.DynamicIslandType> = .constant(DeviceInfo.dynamicIslandType),
        symbol: String = deflectorSymbol,
        color: Color = .dropblue
    ) {
        self._compactLeading = compactLeading
        self._compactTrailing = compactTrailing
        self._minimal = minimal
        self._dynamicIslandType = dynamicIslandType
        self.symbol = symbol
        self.color = color
    }

    private func makeHorizontalIsland(
        leading: Bool,
        trailing: Bool,
        centerMargin: CGFloat,
    ) -> some View {
        let totalWidth: CGFloat = {
            var w: CGFloat = 0
            if leading { w += 29 } else if trailing { w += 21 } else { w += 5 }
            if trailing { w += 29 } else if leading { w += 21 } else { w += 5 }
            return w + centerMargin
        }()

        return ZStack {
            Capsule()
                .fill(Color.black)
                .stroke(Color(red: 0.16, green: 0.16, blue: 0.16), lineWidth: colorScheme == .dark ? 1.5 : 0)
                .frame(width: totalWidth, height: 38)

            HStack(alignment: .center, spacing: 0) {
                if leading {
                    Image(systemName: symbol)
                        .resizable()
                        .scaledToFit()
                        .padding(.trailing, 2)
                        .frame(width: 18, height: 18)
                        .padding(.leading, 11)
                        .foregroundStyle(color)
                        .transition(.blurReplace)
                } else if trailing {
                    Spacer().frame(width: 21)
                } else {
                    Spacer().frame(width: 5)
                }

                Spacer().frame(width: centerMargin)

                if trailing {
                    let trailingSymbol = {
                        if leading {
                            if symbol == defaultShortcutSymbol {
                                return deflectorSymbol
                            } else {
                                return defaultShortcutSymbol
                            }
                        } else {
                            return symbol
                        }
                    }()
                    Image(systemName: trailingSymbol)
                        .resizable()
                        .scaledToFit()
                        .id(trailingSymbol)
                        .padding(.leading, 2)
                        .frame(width: 18, height: 18)
                        .padding(.trailing, 11)
                        .foregroundStyle(color)
                        .transition(.blurReplace)
                } else if leading {
                    Spacer().frame(width: 21)
                } else {
                    Spacer().frame(width: 5)
                }
            }
        }
        .padding(.leading, (leading && !trailing) ? 0 : 8)
        .padding(.trailing, (trailing && !leading) ? 0 : 8)
        .animation(.bouncy, value: compactLeading)
        .animation(.bouncy, value: compactTrailing)
    }

    private func makeVerticalIsland(
        leading: Bool,
        trailing: Bool,
        topMargin: CGFloat,
    ) -> some View {
        // let totalHeight: CGFloat = topMargin + 80 // iOS 27 SDK
        let totalHeight: CGFloat = topMargin + 38  // iOS 26 SDK
        return ZStack {
            Capsule()
                .fill(Color.black)
                .stroke(Color(red: 0.16, green: 0.16, blue: 0.16), lineWidth: colorScheme == .dark ? 1.5 : 0)
                .frame(width: 38, height: totalHeight)

            VStack(alignment: .center, spacing: 0) {
                Spacer().frame(height: topMargin)

                if leading {
                    Image(systemName: symbol)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18)
                        .padding(.vertical, 8)
                        .foregroundStyle(color)
                        .transition(.blurReplace)
                } else {
                    Spacer().frame(width: 38, height: 34)
                }

                if trailing {
                    let trailingSymbol = {
                        if leading {
                            if symbol == defaultShortcutSymbol {
                                return deflectorSymbol
                            } else {
                                return defaultShortcutSymbol
                            }
                        } else {
                            return symbol
                        }
                    }()
                    Image(systemName: trailingSymbol)
                        .resizable()
                        .scaledToFit()
                        .id(trailingSymbol)
                        .frame(width: 18, height: 18)
                        .padding(.vertical, 8)
                        .foregroundStyle(color)
                        .transition(.blurReplace)
                } else {
                    // Spacer().frame(width: 38, height: 34) // iOS 27 SDK
                }
            }
        }
        .animation(.bouncy, value: compactLeading)
        .animation(.bouncy, value: compactTrailing)
        .animation(.bouncy, value: minimal)
    }

    var body: some View {
        switch dynamicIslandType {
        case .horizontal:
            makeHorizontalIsland(
                leading: compactLeading,
                trailing: compactTrailing,
                centerMargin: 127
            )
        case .horizontalSmall:
            makeHorizontalIsland(
                leading: compactLeading,
                trailing: compactTrailing,
                centerMargin: 97
            )
        case .vertical:
            HStack(alignment: .center, spacing: 0) {
                // iOS 27 SDK
                // makeVerticalIsland(
                //     leading: compactLeading,
                //     trailing: compactTrailing,
                //     topMargin: 40
                // )
                // Spacer().frame(maxWidth: 50)
                // makeVerticalIsland(
                //     leading: compactLeading,
                //     trailing: compactTrailing,
                //     topMargin: 0
                // )

                // iOS 26 SDK
                makeVerticalIsland(
                    leading: minimal,
                    trailing: false,
                    topMargin: 40
                )
                Spacer().frame(maxWidth: 50)
                makeVerticalIsland(
                    leading: minimal,
                    trailing: false,
                    topMargin: 0
                )
            }
        default:
            makeHorizontalIsland(
                leading: compactLeading,
                trailing: compactTrailing,
                centerMargin: 97
            )
        }
    }
}
