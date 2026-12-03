//
//  AppSession.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Stand-in for a backend: every account made since the app opened, and who is signed in.
//  All in memory, so closing the app erases it

import Foundation
import Observation

@Observable
final class AppSession {
    // Every account created this session, keyed by AppSession.key(for:) (trimmed, lowercased email)
    private(set) var accounts: [String: UserProfile] = [:]

    // The signed-in user, or nil when signed out. ContentView watches this to decide which screens to show
    var currentUser: UserProfile?

    // True right after signing up or logging in: Home shows its yellow header until "Read tip" is tapped
    var showTipHighlight = false

    enum LogInResult {
        case success
        case noAccount
        case wrongPassword
    }

    // Called by Create an Account's Continue button. Returns false if another account already uses this email.
    // On success the new user is signed in, and ContentView moves on to the onboarding steps
    func createAccount(firstName: String, lastName: String, email: String, password: String) -> Bool {
        let key = Self.key(for: email)
        guard accounts[key] == nil else { return false }

        let profile = UserProfile(
            firstName: firstName.trimmingCharacters(in: .whitespaces),
            lastName: lastName.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces),
            password: password
        )
        accounts[key] = profile
        currentUser = profile
        showTipHighlight = true
        return true
    }

    // Called by the Log In screen. On success, currentUser is set
    func logIn(email: String, password: String) -> LogInResult {
        guard let profile = accounts[Self.key(for: email)] else { return .noAccount }
        guard profile.password == password else { return .wrongPassword }
        currentUser = profile
        showTipHighlight = true
        return .success
    }

    // Called by Sign out on the Profile tab. The account stays in accounts, so the user can log back in until the app is closed
    func logOut() {
        currentUser = nil
    }

    // Emails are matched ignoring case and surrounding spaces: "John@Gmail.com " == "john@gmail.com"
    static func key(for email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

extension AppSession {
    // A session with one signed-in user, for SwiftUI previews only
    static func preview(completedOnboarding: Bool = false) -> AppSession {
        let session = AppSession()
        _ = session.createAccount(firstName: "John", lastName: "Doe", email: "johndoe@gmail.com", password: "Password1!")
        session.currentUser?.hasCompletedOnboarding = completedOnboarding
        return session
    }
}
