// xcode: set sdk=iOS

//
//  YourSkills.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  User either manually or automatically loads skills from resume (not sure if it needs to be 1 or 2 screens but 1 should be good)
//  This is the manual screen (Step 2 of 4). The lists themselves are in SkillsForm (shared with Profile > Resume)

import SwiftUI

struct YourSkills: View {
    let profile: UserProfile

    // Continue turns on once anything has been added in any section
    private var hasAnything: Bool {
        !(profile.experience.isEmpty && profile.education.isEmpty && profile.skills.isEmpty)
    }

    var body: some View {
        OnboardingScaffold(
            header: ProgressHeader(title: "Your Skills", subtitle: "Enter your skills and experiences.", currentStep: 2, totalSteps: 4)
        ) {
            SkillsForm(profile: profile)
        } footer: {
            // After the user adds anything, the button will activate and allow the user to move onto the next step
            NavigationLink(destination: YourInterests(profile: profile)) {
                Text("Continue →")
            }
            .buttonStyle(.primary)
            .disabled(!hasAnything)

            // Skipping goes to Your Interests, the next step (it used to jump ahead to step 4)
            NavigationLink(destination: YourInterests(profile: profile)) {
                SkipLabel()
            }
        }
    }
}

#Preview {
    NavigationStack {
        YourSkills(profile: UserProfile(firstName: "John"))
    }
}
