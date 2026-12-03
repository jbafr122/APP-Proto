//
//  OnboardingScaffold.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Page layout shared by steps 1 to 4: header and content scroll, Continue/Skip stay pinned at the bottom

import SwiftUI

struct OnboardingScaffold<Content: View, Footer: View>: View {
    let header: ProgressHeader
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                content
                    .padding(.horizontal, Theme.sideMargin)
                    .padding(.top, 28)
                    .padding(.bottom, 24)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 14) {
                footer
            }
            .padding(.horizontal, Theme.sideMargin)
            .padding(.top, 8)
            .padding(.bottom, 8)
            .background(Theme.background)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

// A small section title inside a step, e.g. "Work experience" or "Salary range"
struct SectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: 20))
            .foregroundStyle(.black)
            .accessibilityAddTraits(.isHeader)
    }
}
