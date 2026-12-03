//
//  Theme.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Colors, sizes and fonts read off the Figma frames, in one place

import SwiftUI
import CoreText

enum Theme {
    // Colors
    static let background = Color(hex: 0xFFFCF5) // Screen background on every screen
    static let primary = Color(hex: 0x145308) // Brand green: primary buttons, active tab, links
    static let headerText = Color(hex: 0xFFEEC5) // Text on the green Log In header
    static let accent = Color(hex: 0xD57425) // Orange: progress bar, streak dots, "Follow up today"
    static let progressTrack = Color(hex: 0xFFE299) // Progress bar steps not reached yet
    static let yellow = Color(hex: 0xFFE299) // Yellow Home header panel
    static let chipYellow = Color(hex: 0xFFE299).opacity(0.57) // "Yours": interests, selected chips and options
    static let neutralChip = Color(hex: 0xEDEDED) // Grey chips and small buttons (tags, Read, streak pill)
    static let border = Color(hex: 0xD9D9D9) // Borders on fields, cards and white chips
    static let secondaryFill = Color(hex: 0xF8F8F8) // Salary boxes and list rows
    static let placeholder = Color(hex: 0xB3B3B3) // Placeholder text inside fields
    static let secondaryText = Color(hex: 0x5C5C5C) // Next-step lines on Tracker cards
    static let mutedText = Color(hex: 0x757575) // Labels and dates ("Status", "Nov 12, 2026")
    static let icon = Color(hex: 0x1E1E1E) // Icons (eye, search, X, file)
    static let error = Color(hex: 0xB3261E) // Error messages and the Remove Job button (not in Figma, agreed in the plan)

    // Sizes
    static let sideMargin: CGFloat = 16 // Left and right margin on every screen
    static let controlHeight: CGFloat = 55 // Primary buttons, text fields, Google/Apple buttons
    static let largeRadius: CGFloat = 20 // Buttons and chips
    static let fieldRadius: CGFloat = 15 // Text fields
    static let cardRadius: CGFloat = 15 // Cards in the main app (job cards, detail cards)

    // Fonts
    // Konkhmer Sleokchher (bundled, free Google Font) for the logo and onboarding headings; SF Pro for everything else
    private static let headingFontName = "KonkhmerSleokchher-Regular"

    // Konkhmer Sleokchher at the given size. Logo: 40. Screen headings: 32. Create an Account: 28
    static func headingFont(_ size: CGFloat) -> Font {
        .custom(headingFontName, size: size, relativeTo: .largeTitle)
    }

    // A heading in Konkhmer Sleokchher, except "?" which is drawn in SF Pro at the same size,
    // because Konkhmer's own question mark looks like it's from a different font
    static func headingText(_ string: String, size: CGFloat) -> Text {
        let parts = string.components(separatedBy: "?")
        var result = Text(parts[0]).font(headingFont(size))
        for part in parts.dropFirst() {
            let questionMark = Text("?").font(.system(size: size))
            let rest = Text(part).font(headingFont(size))
            result = Text("\(result)\(questionMark)\(rest)")
        }
        return result
    }

    // Makes the bundled font file available to the app. Called once from JobDailyApp.init.
    // Registering in code avoids editing the generated Info.plist. If the file were missing, text falls back to the system font
    static func registerFonts() {
        guard let url = Bundle.main.url(forResource: headingFontName, withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

extension Color {
    // Builds a color from a hex number, e.g. Color(hex: 0x145308)
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
