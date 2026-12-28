//
//  AppFonts.swift
//  pythonsta
//
//  Created by 茂木史明 on 2026/06/05.
//

import SwiftUI

enum AppFonts {
    static let largeTitle = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let title      = Font.system(.title2, design: .rounded).weight(.bold)
    static let headline   = Font.system(.headline, design: .rounded)
    static let body       = Font.system(.body, design: .rounded)
    static let caption    = Font.system(.caption, design: .rounded).weight(.medium)
    static let code       = Font.system(.body, design: .monospaced)
}
