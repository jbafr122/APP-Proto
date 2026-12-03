//
//  ProgressHeader.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  Reusable bar and title ontop to illustrate what step the user is at during the onboarding

import SwiftUI

struct ProgressHeader: View {
    let title: String // Defines the title of the Step we are on
    let subtitle: String // Defines the subheading for each step
    let currentStep: Int // The step we are on (Determines how much of the status bar is filled)
    let totalSteps: Int // Total Steps in the onboarding process (can be deleted and hardcoded later)
    var titleSize: CGFloat = 32 // Figma uses 32 on most steps and 28 on Create an Account
    var centered: Bool = false // Figma centers the title only on Create an Account

    var body: some View {
        VStack(alignment: centered ? .center : .leading, spacing: 0) {
            Text("Step \(currentStep) of \(totalSteps)")
                .font(.system(size: 14))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityHidden(true) // The bar below reads out the same thing

            //  The Segmented Progress Bar that changes based on currentStep passed in
            //  Orange for steps reached, light yellow for the rest
            HStack(spacing: 6) {
                ForEach(0..<totalSteps, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(index < currentStep ? Theme.accent : Theme.progressTrack)
                        .frame(height: 6)
                }
            }
            .padding(.top, 13)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Step \(currentStep) of \(totalSteps)")

            // Title for Step
            Theme.headingText(title, size: titleSize)
                .multilineTextAlignment(centered ? .center : .leading)
                .padding(.top, 15)
                .accessibilityAddTraits(.isHeader)

            // Description or subheading for step
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 20))
                    .multilineTextAlignment(centered ? .center : .leading)
                    .padding(.top, 4)
            }
        }
        .foregroundStyle(.black)
        .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
        .padding(.horizontal, Theme.sideMargin)
    }
}

#Preview {
    ProgressHeader(title: "TEST STEP", subtitle: "this is a test step", currentStep: 1, totalSteps: 4)
}
