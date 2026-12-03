//
//  PreferenceEdit.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//  Job Specification screen for the edit button on the JobPage view
//  Opens with the preferences saved during onboarding. Edits go to a draft copy and are only
//  written back to the profile when the user taps Save (Cancel throws them away)

import SwiftUI

struct PreferenceEdit: View {
    @Binding var showingEditPage: Bool
    @Environment(AppSession.self) private var session
    @State private var draft = JobPreferences() // Copy of the saved preferences while editing

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Edit Preferences")
                    .font(Theme.headingFont(32))
                    .accessibilityAddTraits(.isHeader)
                PreferencesForm(preferences: $draft)
            }
            .padding(.horizontal, Theme.sideMargin)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top) {
            HStack {
                Button("Cancel") {
                    showingEditPage = false
                }
                .font(.system(size: 16))
                .foregroundStyle(.black)
                Spacer()
            }
            .padding(.horizontal, Theme.sideMargin)
            .padding(.vertical, 8)
            .background(Theme.background)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Save") {
                session.currentUser?.preferences = draft
                showingEditPage = false
            }
            .buttonStyle(.primary)
            .disabled(!draft.salaryRangeIsValid)
            .padding(.horizontal, Theme.sideMargin)
            .padding(.vertical, 8)
            .background(Theme.background)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear {
            draft = session.currentUser?.preferences ?? JobPreferences()
        }
    }
}

#Preview {
    PreferenceEdit(showingEditPage: .constant(true))
        .environment(AppSession.preview(completedOnboarding: true))
}
