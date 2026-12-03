//
//  Chip.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Rounded tag. Yellow = yours (an interest, a selected option), white = an action or unpicked option

import SwiftUI

struct Chip: View {
    enum Style {
        case yellow
        case white
    }

    let title: String
    var style: Style = .yellow
    // When set, an X appears after the title and calls this when tapped
    var onRemove: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 18))
                .foregroundStyle(.black)
                .lineLimit(1)
                .truncationMode(.tail)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.icon)
                        .frame(width: 24, height: 24) // Bigger tap target than the icon itself
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(title)")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, onRemove == nil ? 14 : 6)
        .frame(height: 39)
        .background(style == .yellow ? Theme.chipYellow : .white, in: Capsule())
        .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
    }
}

#Preview {
    HStack {
        Chip(title: "Music", onRemove: {})
        Chip(title: "+ Add", style: .white)
        Chip(title: "Part-time", style: .white)
    }
    .padding()
    .background(Theme.background)
}
