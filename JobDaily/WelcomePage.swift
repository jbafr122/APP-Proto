//
//  WelcomePage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  The first screen seen by the user. Asks if the user wants to either log in or create an account

import SwiftUI

struct WelcomePage: View {
    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Image("SunLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 204)
                .accessibilityHidden(true)

            Text("JobDaily")
                .font(Theme.headingFont(40))
                .padding(.top, 12)
                .accessibilityAddTraits(.isHeader)

            Text("Progress starts here.")
                .font(.system(size: 24))

            Spacer()

            // User decides to press create account
            NavigationLink(destination: CreateAccount()) {
                Text("Get Started →")
            }
            .buttonStyle(.primary)

            HStack(spacing: 4) {
                Text("Already have an account?")
                NavigationLink(destination: Login()) {
                    Text("Log In")
                        .fontWeight(.bold)
                }
            }
            .font(.system(size: 16))
            .foregroundStyle(.black)
            .padding(.top, 16)
        }
        .foregroundStyle(.black)
        .padding(.horizontal, Theme.sideMargin)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        WelcomePage()
    }
    .environment(AppSession())
}
