//
//  StreakPage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//  Figma 257:1083: one big card with a back arrow, the streak, this week's dots, and "Back to home".
//  Pushed from Home's streak pill. The count comes from the profile, so Home and this page always match

import SwiftUI

struct StreakPage: View {
    let streakDays: Int
    @Environment(\.dismiss) private var dismiss // Back arrow and "Back to home" both go back to Home

    private let dayLetters = ["S", "M", "T", "W", "Th", "F", "S"]

    // Position of today in the week row, 0 = Sunday
    private var todayIndex: Int {
        Calendar.current.component(.weekday, from: .now) - 1
    }

    // A day's dot is orange if it's today or earlier this week and still inside the streak
    private func isFilled(_ index: Int) -> Bool {
        index <= todayIndex && todayIndex - index < streakDays
    }

    var body: some View {
        VStack(spacing: 16) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20))
                    .foregroundStyle(Theme.icon)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Back")

            Image(systemName: "flame.fill")
                .font(.system(size: 56))
                .foregroundStyle(Theme.accent)
                .frame(width: 106, height: 106)
                .background(Theme.neutralChip, in: Circle())
                .accessibilityHidden(true)

            Text("\(streakDays) day streak")
                .font(.system(size: 32, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            Text("Nice work showing up, your next tip unlocks tomorrow")
                .font(.system(size: 15))
                .multilineTextAlignment(.center)

            // This week, Sunday to Saturday
            HStack(spacing: 10) {
                ForEach(dayLetters.indices, id: \.self) { index in
                    VStack(spacing: 4) {
                        Circle()
                            .fill(isFilled(index) ? Theme.accent : .white)
                            .overlay(Circle().stroke(isFilled(index) ? .clear : Theme.border, lineWidth: 1))
                            .frame(width: 25, height: 25)
                        Text(dayLetters[index])
                            .font(.system(size: 13))
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(min(streakDays, todayIndex + 1)) days this week")

            Button {
                dismiss()
            } label: {
                Text("Back to home")
                    .font(.system(size: 16))
                    .foregroundStyle(.black)
                    .frame(width: 156, height: 36)
                    .background(.white, in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1)) // Was white on light gray, which was nearly invisible
            }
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
    }
}

#Preview {
    NavigationStack {
        StreakPage(streakDays: 12)
    }
}
