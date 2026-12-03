//
//  HomePage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  The landing page for once the user logs in or completes the onboarding
//  Two headers (Figma 253:469 and 425:789): right after signing up or logging in, the header is yellow with the
//  logo and a compact tip card, until the user opens today's tip. Everything under the header is the same

import SwiftUI

struct HomePage: View {
    @Environment(AppSession.self) private var session // showTipHighlight decides which header to show
    let profile: UserProfile // For the first name, streak, follow-up reminder and bookmarks
    @Binding var selectedTab: TabControl.Tab // "See all picks" switches to the Jobs tab

    var body: some View {
        NavigationStack() {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if session.showTipHighlight {
                        yellowHeader
                    } else {
                        normalHeader
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        // The next follow-up from the Tracker, if there is one. Opens that application
                        if let job = profile.nextFollowUp {
                            reminderRow(for: job)
                        }

                        Text("Today's picks")
                            .font(.system(size: 20))
                            .padding(.top, 8)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(profile.openPostings.prefix(3)) { job in
                            JobCard(job: job, profile: profile)
                        }

                        Button {
                            selectedTab = .jobs
                        } label: {
                            Text("See all picks \(Image(systemName: "arrow.right"))")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Theme.primary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                    .padding(.horizontal, Theme.sideMargin)
                }
                .foregroundStyle(.black)
                .padding(.bottom, 16)
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .animation(.easeInOut(duration: 0.25), value: session.showTipHighlight)
        }
    }

    // "Tuesday" over "Hello, John"
    private var greeting: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Today's weekday, e.g. "Tuesday"
            Text(Date.now, format: .dateTime.weekday(.wide))
                .font(.system(size: 16))
            // Greets the user with the first name they entered on Create an Account
            Text("Hello, \(profile.firstName.isEmpty ? "there" : profile.firstName)")
                .font(.system(size: 24, weight: .bold))
                .accessibilityAddTraits(.isHeader)
        }
    }

    // Normal header (253:469): greeting, grey streak pill, and the tip card with a Read button
    private var normalHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                greeting
                Spacer()
                NavigationLink(destination: StreakPage(streakDays: profile.streakDays)) {
                    Label("\(profile.streakDays) days", systemImage: "flame")
                        .font(.system(size: 14))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Theme.neutralChip, in: RoundedRectangle(cornerRadius: 15))
                }
            }

            NavigationLink(destination: TipPage()) {
                HStack(spacing: 12) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 22))
                        .frame(width: 46, height: 46)
                        .background(Theme.neutralChip, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Today's tip")
                            .font(.system(size: 16))
                        Text(TipPage.title)
                            .font(.system(size: 20))
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text("Read")
                        .font(.system(size: 14, weight: .semibold))
                        .padding(.horizontal, 16)
                        .frame(height: 32)
                        .background(Theme.neutralChip, in: RoundedRectangle(cornerRadius: 10))
                }
                .foregroundStyle(.black)
                .padding(16)
                .cardStyle()
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.sideMargin)
        .padding(.top, 8)
    }

    // Yellow header (425:789): yellow panel with rounded bottom corners, logo, green streak pill,
    // and a compact tip card whose "Read tip" link opens the tip (which turns this header back to normal)
    private var yellowHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image("SunLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 68, height: 44)
                .accessibilityHidden(true)

            HStack(alignment: .center) {
                greeting
                Spacer()
                NavigationLink(destination: StreakPage(streakDays: profile.streakDays)) {
                    Label("\(profile.streakDays) days", systemImage: "flame.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7)
                        .background(Theme.primary, in: Capsule())
                }
            }

            NavigationLink(destination: TipPage()) {
                HStack(spacing: 14) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: 30))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 36)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Today's tip")
                            .font(.system(size: 11))
                        Text(TipPage.title)
                            .font(.system(size: 15))
                            .multilineTextAlignment(.leading)
                        Text("Read tip →")
                            .font(.system(size: 11, weight: .semibold))
                            .underline()
                            .foregroundStyle(Theme.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 15)
                .padding(.vertical, 10)
                .background(.white, in: RoundedRectangle(cornerRadius: 21))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.sideMargin + 4)
        .padding(.top, 8)
        .padding(.bottom, 24)
        .background(
            UnevenRoundedRectangle(bottomLeadingRadius: 39, bottomTrailingRadius: 39)
                .fill(Theme.yellow)
                .ignoresSafeArea(edges: .top) // Runs up behind the status bar, so only the bottom corners look rounded
        )
    }

    // Bell row, e.g. "Follow up today · Google". Opens that job's Application detail
    private func reminderRow(for job: Job) -> some View {
        NavigationLink(destination: ApplicationDetail(jobID: job.id, profile: profile)) {
            HStack(spacing: 12) {
                Image(systemName: "bell")
                    .font(.system(size: 18))
                    .foregroundStyle(job.followUpIsToday ? Theme.accent : Theme.icon)
                Text("\(job.nextStepText ?? "Follow up") · \(job.company)")
                    .font(.system(size: 15))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "arrow.right")
                    .font(.system(size: 16))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 16)
            .frame(minHeight: 51)
            .cardStyle()
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HomePage(profile: UserProfile(firstName: "John"), selectedTab: .constant(.home))
        .environment(AppSession.preview(completedOnboarding: true))
}
