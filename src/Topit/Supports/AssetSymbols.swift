//
//  AssetSymbols.swift
//  Topit
//
//  Manual asset symbols for CLI builds without actool/Xcode asset catalogs.
//

import AppKit
import SwiftUI

extension NSImage {
    static var unknowScreen: NSImage {
        if let img = NSImage(named: "unknowScreen") { return img }
        // Bundle resource fallback
        if let url = Bundle.main.url(forResource: "unknowScreen", withExtension: "png"),
           let img = NSImage(contentsOf: url) {
            return img
        }
        return NSImage(systemSymbolName: "macwindow", accessibilityDescription: nil) ?? NSImage()
    }
}

extension Color {
    static var blackWhite: Color { TopitPalette.blackWhite }
    static var buttonBlue: Color { TopitPalette.buttonBlue }
    static var buttonBlueDark: Color { TopitPalette.buttonBlueDark }
    static var buttonRed: Color { TopitPalette.buttonRed }
    static var buttonRedDark: Color { TopitPalette.buttonRedDark }
    static var buttonYellow: Color { TopitPalette.buttonYellow }
    static var buttonYellowDark: Color { TopitPalette.buttonYellowDark }
    static var buttonGreen: Color { TopitPalette.buttonGreen }
    static var buttonGreenDark: Color { TopitPalette.buttonGreenDark }
}

extension ShapeStyle where Self == Color {
    static var blackWhite: Color { .blackWhite }
    static var buttonBlue: Color { .buttonBlue }
    static var buttonBlueDark: Color { .buttonBlueDark }
    static var buttonRed: Color { .buttonRed }
    static var buttonRedDark: Color { .buttonRedDark }
    static var buttonYellow: Color { .buttonYellow }
    static var buttonYellowDark: Color { .buttonYellowDark }
    static var buttonGreen: Color { .buttonGreen }
    static var buttonGreenDark: Color { .buttonGreenDark }
}
