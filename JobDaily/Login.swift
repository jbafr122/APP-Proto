//
//  Login.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  User inputs their credentials and skips onboarding to reach the app home page
//  Only works for an account made with Sign Up since the app opened (no backend, see AppSession)

import SwiftUI

struct Login: View {
    @Environment(AppSession.self) private var session

    @State private var email = ""
    @State private var password = ""
    // Becomes true once the user leaves the email field, so the format error doesn't flash
    // while they're still typing
    @State private var emailTouched = false
    // The result of the last Log In tap, cleared as soon as the user edits a field
    @State private var failure: AppSession.LogInResult?
    @State private var showForgotPassword = false

    private var canLogIn: Bool {
        Validation.isValidEmail(email) && !password.isEmpty
    }

    private var emailError: String? {
        if emailTouched && !email.isEmpty && !Validation.isValidEmail(email) {
            return "Enter a valid email address."
        }
        if failure == .noAccount {
            return "No account found for this email."
        }
        return nil
    }

    private var passwordError: String? {
        failure == .wrongPassword ? "Email or password is incorrect." : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header

                VStack(alignment: .leading, spacing: 25) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Log In")
                            .font(Theme.headingFont(32))
                            .accessibilityAddTraits(.isHeader)
                        Text("Welcome Back")
                            .font(.system(size: 20))
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        // Figma's label is "Username or Email", but usernames are emails here,
                        // so the label just says Email
                        LabeledField(label: "Email", text: $email, kind: .email, error: emailError) {
                            emailTouched = true
                        }
                        if failure == .noAccount {
                            NavigationLink(destination: CreateAccount()) {
                                Text("Sign up first →")
                                    .font(.system(size: 14, weight: .bold))
                            }
                        }
                    }

                    VStack(alignment: .trailing, spacing: 8) {
                        LabeledField(label: "Password", text: $password, kind: .password(isNew: false), error: passwordError)
                        Button("Forgot password?") {
                            showForgotPassword = true
                        }
                        .font(.system(size: 12, weight: .bold))
                    }
                }
                .padding(.horizontal, Theme.sideMargin)
                .padding(.bottom, 24)
            }
        }
        .ignoresSafeArea(.container, edges: .top) // Let the green header reach the top of the screen
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { footer }
        .foregroundStyle(.black)
        .background(Theme.background.ignoresSafeArea())
        .onChange(of: email) { failure = nil }
        .onChange(of: password) { failure = nil }
        .alert("Password reset isn't available in this demo.", isPresented: $showForgotPassword) {
            Button("OK", role: .cancel) {}
        }
    }

    // Pieces

    // The large green circle in the top-left with the logo text, and the check badge on the right
    private var header: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            // Drawn as backgrounds so the oversized circle can't widen the layout; .clipped()
            // trims what falls off-screen
            .background(alignment: .topLeading) {
                Circle()
                    .fill(Theme.primary)
                    .frame(width: 600, height: 600)
                    .offset(x: -140, y: -330)
            }
            // Overlay (not background) so the badge sits in front of the green circle
            .overlay(alignment: .topTrailing) {
                Image("CheckBadge")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
                    .padding(.top, 110)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("JobDaily")
                        .font(Theme.headingFont(40))
                    Text("Progress starts here.")
                        .font(.system(size: 28))
                }
                .foregroundStyle(Theme.headerText)
                .padding(.leading, 24)
                .padding(.top, 100)
            }
            .clipped()
    }

    private var footer: some View {
        VStack(spacing: 14) {
            Button("Log In") {
                attemptLogIn()
            }
            .buttonStyle(.primary)
            .disabled(!canLogIn)

            HStack(spacing: 4) {
                Text("Don't have an account?")
                NavigationLink(destination: CreateAccount()) {
                    Text("Sign Up")
                        .fontWeight(.bold)
                }
            }
            .font(.system(size: 16))
        }
        .padding(.horizontal, Theme.sideMargin)
        .padding(.vertical, 8)
        .background(Theme.background)
    }

    // Actions

    private func attemptLogIn() {
        emailTouched = true
        let result = session.logIn(email: email, password: password)
        if result != .success {
            failure = result
        }
        // On success there's nothing to do here: ContentView sees the signed-in user and switches screens
    }
}

#Preview {
    NavigationStack {
        Login()
    }
    .environment(AppSession())
}
