//
//  TabControl.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//

import SwiftUI
// Tab Manager for Home Screen
// Each tab gets the signed-in user's profile, so Home, Jobs, Tracker and Profile all read and change the same data
struct TabControl: View {
    let profile: UserProfile

    // The four tabs. Kept in @State so Home's "See all picks" can switch to Jobs
    enum Tab {
        case home, jobs, tracker, profile
    }
    @State private var selectedTab: Tab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomePage(profile: profile, selectedTab: $selectedTab)
            .tabItem {
                Label("Home", systemImage: "house")
            }
            .tag(Tab.home)
            JobsPage(profile: profile)
            .tabItem {
                Label("Jobs", systemImage: "suitcase")
            }
            .tag(Tab.jobs)
            TrackerPage(profile: profile, selectedTab: $selectedTab)
            .tabItem {
                Label("Tracker", systemImage: "list.bullet.clipboard")
            }
            .tag(Tab.tracker)
            ProfilePage(profile: profile)
            .tabItem {
                Label("Profile", systemImage: "person")
            }
            .tag(Tab.profile)
        }
        .tint(Theme.primary) // Selected tab uses the brand green
    }
}

#Preview {
    TabControl(profile: UserProfile(firstName: "John"))
        .environment(AppSession.preview(completedOnboarding: true))
}
