//
//  JobDetail.swift
//  JobDaily
//
//  Created for the Section 1 screens
//  Figma 416:430 (Job detail) and 416:494 (Did you apply? sheet). Opened from a job card on Home or Jobs.
//  "Apply on company site" doesn't leave the app (this is a demo). It goes straight to the "Did you apply?" sheet

import SwiftUI

struct JobDetail: View {
    let job: Job
    let profile: UserProfile // Bookmark and "Yes, add to Tracker" change profile.trackedJobs
    @State private var showApplySheet = false

    // True once the job is in the Tracker as Applied or further along. Then there's nothing to ask
    private var alreadyApplied: Bool {
        guard let status = profile.trackedJob(for: job)?.status else { return false }
        return status != .saved
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    CompanyLogo(company: job.company, size: 64)
                    Text(job.jobTitle)
                        .font(.system(size: 24, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    Text("\(job.company) · \(job.location)")
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.secondaryText)
                }
                FlowLayout {
                    ForEach(job.tags, id: \.self) { tag in
                        InfoTag(title: tag)
                    }
                    InfoTag(title: "Posted \(job.postDate)")
                }

                JobDescriptionCards(job: job)
            }
            .foregroundStyle(.black)
            .padding(.horizontal, Theme.sideMargin)
            .padding(.vertical, 8)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                BookmarkButton(job: job, profile: profile)
            }
        }
        .toolbar(.hidden, for: .tabBar) // No tab bar on detail screens, as in Figma
        .bottomBar {
            // Demo: no redirect to the company site, just ask whether they applied.
            // Once the Tracker shows they applied, there's nothing to ask, so the button is turned off
            Button(alreadyApplied ? "Already in your Tracker" : "Apply on company site ↗") {
                showApplySheet = true
            }
            .buttonStyle(.primary)
            .disabled(alreadyApplied)
        }
        .sheet(isPresented: $showApplySheet) {
            DidYouApplySheet(job: job, profile: profile)
        }
    }
}

// About the role / What you'll do / Requirements. Used on Job detail and in the Role details sheet on Application detail.
// Cards with nothing in them are left out (jobs added by hand have no description)
struct JobDescriptionCards: View {
    let job: Job

    var body: some View {
        if !job.about.isEmpty {
            DetailCard(title: "About the role") {
                Text(job.about)
            }
        }
        if !job.duties.isEmpty {
            DetailCard(title: "What you'll do") {
                BulletList(items: job.duties)
            }
        }
        if !job.requirements.isEmpty {
            DetailCard(title: "Requirements") {
                BulletList(items: job.requirements)
            }
        }
    }
}

// Bottom sheet: "Yes, add to Tracker" marks the job Applied (with a follow-up in a week); "Not yet" just closes it
struct DidYouApplySheet: View {
    let job: Job
    let profile: UserProfile
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Did you apply?")
                .font(.system(size: 24, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            Text("We'll add \(job.jobTitle) at \(job.company) to your Tracker so you can follow up.")
                .font(.system(size: 16))
                .fixedSize(horizontal: false, vertical: true)
            Button("Yes, add to Tracker") {
                profile.markApplied(job)
                dismiss()
            }
            .buttonStyle(.primary)
            Button("Not yet") {
                dismiss()
            }
            .buttonStyle(.secondary)
        }
        .foregroundStyle(.black)
        .padding(.horizontal, Theme.sideMargin)
        .padding(.top, 28)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(320), .large]) // Fits the Figma sheet; can be pulled up if text is large
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
        .presentationBackground(Theme.background)
    }
}

#Preview {
    NavigationStack {
        JobDetail(job: Job.samples[2], profile: UserProfile(firstName: "John"))
    }
}
