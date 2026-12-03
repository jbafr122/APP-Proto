//
//  TipPage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//  Displays the daily tip
//  Figma 257:1007: one big card with a back arrow, the tip, and "Got it". Pushed from Home, so the tab bar stays.
//  Opening it also turns Home's yellow header back to normal (session.showTipHighlight = false)

import SwiftUI

struct TipPage: View {
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss // Back arrow and "Got it" both go back to Home

    // Today's tip. Home shows the same title on its tip card
    static let title = "Message one person before you apply"
    private let message = "A short note to someone at the company can move you out of the pile. Recruiters see hundreds of applications, but a real message from a student or recent grad stands out.\n\nKeep it simple: say who you are, mention the role, and ask one specific question about the team or the work."

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20))
                    .foregroundStyle(Theme.icon)
            }
            .accessibilityLabel("Back")

            Image(systemName: "lightbulb")
                .font(.system(size: 30))
                .foregroundStyle(Theme.accent)
                .frame(width: 64, height: 64)
                .background(Theme.neutralChip, in: Circle())
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)

            Text(Self.title)
                .font(.system(size: 24, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .font(.system(size: 15))

            Button {
                dismiss()
            } label: {
                Text("Got it")
                    .font(.system(size: 16))
                    .foregroundStyle(.black)
                    .frame(width: 156, height: 36)
                    .background(.white, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1)) // Was white on light gray, which was nearly invisible
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
        }
        .foregroundStyle(.black)
        .padding(20)
        .cardStyle()
        .padding(.horizontal, Theme.sideMargin)
        .frame(maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .navigationBarBackButtonHidden() // The card has its own back arrow, as in Figma
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            // The user has seen today's tip, so Home goes back to its normal header
            session.showTipHighlight = false
        }
    }
}

#Preview {
    NavigationStack {
        TipPage()
    }
    .environment(AppSession.preview(completedOnboarding: true))
}
