//
//  YourInterests.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  What jobs the user is interested in. List multiple job titles that match up with the skills and allow the user to select them.
//  Redesign (Step 3 of 4): starts with prefilled interests as yellow chips, each removable with an X.
//  The white "+ Add" chip at the end turns into a text field for adding a custom interest.
//  The chips themselves are in InterestsForm (shared with Profile > Job interests), laid out with FlowLayout
//  (replaces the earlier LazyVGrid attempt)

import SwiftUI

// CategoryItem was removed: lists are now plain [String] on UserProfile, as the old comment here planned

struct YourInterests: View {
    let profile: UserProfile

    var body: some View {
        OnboardingScaffold(
            header: ProgressHeader(title: "Your Interests", subtitle: "Based on what you've told us. Remove anything that doesn't fit.", currentStep: 3, totalSteps: 4)
        ) {
            InterestsForm(profile: profile)
        } footer: {
            // Continue stays on as long as at least one interest is left
            NavigationLink(destination: JobSpec(profile: profile)) {
                Text("Continue →")
            }
            .buttonStyle(.primary)
            .disabled(profile.interests.isEmpty)

            NavigationLink(destination: JobSpec(profile: profile)) {
                SkipLabel()
            }
        }
    }
}

#Preview {
    NavigationStack {
        YourInterests(profile: UserProfile(firstName: "John"))
    }
}
