//
//  ContentView.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//

// Root of the app. Shows one of three things based on AppSession:
// signed out -> sign-in screens, signed in but not finished onboarding -> onboarding steps, otherwise -> tab bar.
// Each is its own NavigationStack, so signing up or logging in leaves no Back button to the sign-in screens

import SwiftUI

struct ContentView: View {
    @Environment(AppSession.self) private var session

    // Which of the three parts of the app to show
    private enum Screen {
        case signIn, onboarding, tabs
    }

    private var screen: Screen {
        guard let user = session.currentUser else { return .signIn }
        return user.hasCompletedOnboarding ? .tabs : .onboarding
    }

    var body: some View {
        Group {
            switch screen {
            case .signIn:
                // Welcome, Log In and Create an Account (step 1)
                NavigationStack {
                    WelcomePage()
                }
                .tint(.black) // Back chevrons are black, as in Figma
            case .onboarding:
                // Steps 2 to 4. Your Skills is the first screen of this stack, so it has no Back button
                if let user = session.currentUser {
                    NavigationStack {
                        ResumeUpload(profile: user)
                    }
                    .tint(.black)
                }
            case .tabs:
                if let user = session.currentUser {
                    TabControl(profile: user)
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: screen)
    }
}

#Preview("Signed out") {
    ContentView()
        .environment(AppSession())
}

#Preview("Signed in") {
    ContentView()
        .environment(AppSession.preview(completedOnboarding: true))
}
