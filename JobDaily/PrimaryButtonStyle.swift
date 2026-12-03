//
//  PrimaryButtonStyle.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  The big green button (.buttonStyle(.primary)), the white one (.buttonStyle(.secondary)), the red one (.buttonStyle(.remove))
//  and the "Skip for now" label

import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.controlHeight)
            .background(Theme.primary, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.5)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    // .buttonStyle(.primary)
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

// White button with a grey border, e.g. "Not yet" and "View job posting"
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20))
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.controlHeight)
            .background(.white, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.largeRadius).stroke(Theme.border, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    // .buttonStyle(.secondary)
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

// Big red button, e.g. "Remove Job". Same shape as the primary button
struct RemoveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.controlHeight)
            .background(Theme.error, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == RemoveButtonStyle {
    // .buttonStyle(.remove)
    static var remove: RemoveButtonStyle { RemoveButtonStyle() }
}

// The underlined "Skip for now" text under the Continue button on steps 2 to 4.
// Used as the label of a NavigationLink (or a Button on step 4, which finishes onboarding)
struct SkipLabel: View {
    var body: some View {
        Text("Skip for now")
            .font(.system(size: 16))
            .underline()
            .foregroundStyle(.black)
    }
}

#Preview {
    VStack(spacing: 16) {
        Button("Continue →") {}.buttonStyle(.primary)
        Button("Continue →") {}.buttonStyle(.primary).disabled(true)
        Button("Not yet") {}.buttonStyle(.secondary)
        Button("Remove Job") {}.buttonStyle(.remove)
        SkipLabel()
    }
    .padding()
    .background(Theme.background)
}
