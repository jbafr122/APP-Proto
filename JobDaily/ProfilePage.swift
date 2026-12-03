//
//  ProfilePage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//  View for user profile (need more input on design)
//  Figma 257:949: name and school, "Your search" (Resume, Job interests, Location), Settings, and Sign out.
//  Resume and Job interests open the same forms as onboarding steps 2 and 3; Location opens Edit Preferences.
//  The Settings rows have no screens in this demo, so they say so

import SwiftUI

struct ProfilePage: View {
    @Environment(AppSession.self) private var session // For Sign out
    let profile: UserProfile
    @State private var showEdit = false // Location opens Edit Preferences, like Jobs > Edit
    @State private var unavailableSetting: String? = nil // Which Settings row was tapped, for the alert

    // Shown under the name: the first school from Your Skills, or the email if there isn't one
    private var subtitle: String {
        profile.education.first ?? profile.email
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Profile")
                        .font(.system(size: 24, weight: .bold))
                        .accessibilityAddTraits(.isHeader)

                    HStack(spacing: 12) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 48, weight: .light))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(profile.firstName) \(profile.lastName)")
                                .font(.system(size: 20, weight: .medium))
                            Text(subtitle)
                                .font(.system(size: 14))
                                .foregroundStyle(Theme.secondaryText)
                        }
                    }

                    groupTitle("Your search")
                    VStack(spacing: 0) {
                        NavigationLink(destination: ProfileFormScreen(title: "Resume") { SkillsForm(profile: profile) }) {
                            ProfileRow(title: "Resume", systemImage: "doc.text")
                        }
                        Divider()
                        NavigationLink(destination: ProfileFormScreen(title: "Job interests") { InterestsForm(profile: profile) }) {
                            ProfileRow(title: "Job interests", systemImage: "briefcase")
                        }
                        Divider()
                        Button {
                            showEdit = true
                        } label: {
                            ProfileRow(title: "Preferences", systemImage: "mappin.and.ellipse")
                        }
                    }
                    .buttonStyle(.plain)
                    .cardStyle()

                    groupTitle("Settings")
                    VStack(spacing: 0) {
                        settingsRow("Notifications", systemImage: "bell")
                        Divider()
                        settingsRow("Account", systemImage: "person")
                        Divider()
                        settingsRow("Privacy and data", systemImage: "lock")
                        Divider()
                        settingsRow("Help and support", systemImage: "questionmark.circle")
                    }
                    .buttonStyle(.plain)
                    .cardStyle()

                    // Signs out and goes back to Welcome. The account stays until the app is closed
                    Button {
                        session.logOut()
                    } label: {
                        Text("Sign out")
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.error)
                            .frame(maxWidth: .infinity)
                            .frame(height: 57)
                            .cardStyle()
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(.black)
                .padding(.horizontal, Theme.sideMargin)
                .padding(.vertical, 8)
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $showEdit) {
            PreferenceEdit(showingEditPage: $showEdit)
        }
        .alert(
            unavailableSetting ?? "",
            isPresented: Binding(get: { unavailableSetting != nil }, set: { if !$0 { unavailableSetting = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This isn't available in the demo yet.")
        }
    }

    private func groupTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .semibold))
            .accessibilityAddTraits(.isHeader)
            .padding(.bottom, -8)
    }

    private func settingsRow(_ title: String, systemImage: String) -> some View {
        Button {
            unavailableSetting = title
        } label: {
            ProfileRow(title: title, systemImage: systemImage)
        }
    }
}

// One row in a Profile card: icon, title, chevron
struct ProfileRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 20))
                .frame(width: 28)
                .accessibilityHidden(true)
            Text(title)
                .font(.system(size: 16))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.mutedText)
        }
        .foregroundStyle(.black)
        .padding(.horizontal, 16)
        .frame(height: 57)
        .contentShape(Rectangle())
    }
}

// A pushed screen that shows one of the onboarding forms (Your Skills or Your Interests) under a title.
// Changes save straight to the profile, so there is no Save button
struct ProfileFormScreen<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text(title)
                    .font(.system(size: 24, weight: .bold))
                    .accessibilityAddTraits(.isHeader)
                content
            }
            .padding(.horizontal, Theme.sideMargin)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    ProfilePage(profile: UserProfile(firstName: "John", lastName: "Doe", email: "johndoe@gmail.com"))
        .environment(AppSession.preview(completedOnboarding: true))
}
