//
//  JobSpec.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
// The user specifies what type of jobs they want (Remote, In person, Hybrid) and what level (Full time, Intern, Part Time)
// Step 4 of 4. The form itself lives in PreferencesForm (shared with PreferenceEdit).
// Continue or Skip finishes onboarding, and ContentView switches to the tab bar

import SwiftUI

struct JobSpec: View {
    @Bindable var profile: UserProfile // @Bindable so the form can write straight into profile.preferences

    var body: some View {
        OnboardingScaffold(
            header: ProgressHeader(title: "What are you looking for?", subtitle: "", currentStep: 4, totalSteps: 4)
        ) {
            PreferencesForm(preferences: $profile.preferences)
        } footer: {
            // Enabled once anything is filled in, as long as the salary range makes sense
            Button("Continue →") {
                finishOnboarding()
            }
            .buttonStyle(.primary)
            .disabled(profile.preferences.isEmpty || !profile.preferences.salaryRangeIsValid)

            Button {
                finishOnboarding()
            } label: {
                SkipLabel()
            }
        }
    }

    // Marks onboarding done. ContentView is watching this and swaps to TabControl (Home with the tab bar)
    private func finishOnboarding() {
        profile.hasCompletedOnboarding = true
    }
}

#Preview {
    NavigationStack {
        JobSpec(profile: UserProfile(firstName: "John"))
    }
}
