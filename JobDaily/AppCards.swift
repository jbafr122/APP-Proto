//
//  AppCards.swift
//  JobDaily
//
//  Created for the Section 1 screens
//  Pieces shared by Home, Jobs, Tracker and the detail screens: the white card look, the company logo circle,
//  tags, status pills, the job card, detail cards, and the white bar pinned to the bottom of detail screens

import SwiftUI

extension View {
    // White card with a light grey border (#D9D9D9) and radius 15, used for every card in the main app
    func cardStyle() -> some View {
        self
            .background(.white, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.border, lineWidth: 1))
    }

    // Detail screens: a white bar with a top border pinned under the content, holding one full-width button
    func bottomBar<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        safeAreaInset(edge: .bottom) {
            content()
                .padding(.horizontal, Theme.sideMargin)
                .padding(.top, 16)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity)
                .background(.white)
                .overlay(alignment: .top) {
                    Rectangle().fill(Theme.border).frame(height: 1)
                }
        }
    }
}

// White circle with the company's first letter. There are no real logos in the demo
struct CompanyLogo: View {
    let company: String
    var size: CGFloat = 46

    var body: some View {
        Text(company.prefix(1).uppercased())
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundStyle(.black)
            .frame(width: size, height: size)
            .background(.white, in: Circle())
            .overlay(Circle().stroke(Theme.border, lineWidth: 1))
            .accessibilityHidden(true) // The company name is read right next to it
    }
}

// Small grey tag, e.g. "Internship" or "Posted today"
struct InfoTag: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 14))
            .foregroundStyle(.black)
            .lineLimit(1)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(Theme.neutralChip, in: Capsule())
    }
}

// Tracker status. Colors from Figma: Saved grey, Applied yellow, Interviewing light green, Offer solid green
struct StatusPill: View {
    let status: JobStatus

    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(textColor)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(fill, in: Capsule())
            .overlay {
                if status == .applied {
                    Capsule().stroke(Theme.border, lineWidth: 1)
                }
            }
    }

    private var fill: Color {
        switch status {
        case .saved, .notMovingForward: return Theme.neutralChip
        case .applied: return Theme.chipYellow
        case .interviewing: return Theme.primary.opacity(0.12)
        case .offer: return Theme.primary
        }
    }

    private var textColor: Color {
        switch status {
        case .interviewing: return Theme.primary
        case .offer: return .white
        default: return .black
        }
    }
}

// A job posting card, used on Home ("Today's picks") and Jobs.
// Tapping the card (or its Apply pill) opens Job detail, where the user applies on the company site.
// The bookmark sits on top of the card as its own button and saves the job to the Tracker
struct JobCard: View {
    let job: Job
    let profile: UserProfile

    var body: some View {
        NavigationLink(destination: JobDetail(job: job, profile: profile)) {
            HStack(alignment: .top, spacing: 10) {
                CompanyLogo(company: job.company)
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.jobTitle)
                        .font(.system(size: 20))
                        .lineLimit(1)
                    Text("\(job.company) · \(job.location)")
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.secondaryText)
                        .lineLimit(1)
                    HStack(alignment: .bottom) {
                        Text("Posted \(job.postDate)")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.mutedText)
                        Spacer()
                        // Looks like a button, but the whole card is the link
                        Text("Apply")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(.white, in: Capsule())
                            .overlay(Capsule().stroke(Theme.primary, lineWidth: 1))
                    }
                    .padding(.top, 8)
                }
                .padding(.trailing, 32) // Room for the bookmark on the title lines
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(.black)
            .padding(12)
            .cardStyle()
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            BookmarkButton(job: job, profile: profile)
                .padding(4)
        }
    }
}

// Bookmark icon. Filled (black) when the job is Saved in the Tracker. Tapping saves it or un-saves it.
// Hidden once the user has applied: the job has moved on to the Tracker and can't be un-saved from here
struct BookmarkButton: View {
    let job: Job
    let profile: UserProfile
    var size: CGFloat = 22

    var body: some View {
        let status = profile.trackedJob(for: job)?.status
        if status == nil || status == .saved {
            Button {
                profile.toggleSaved(job)
            } label: {
                Image(systemName: status == .saved ? "bookmark.fill" : "bookmark")
                    .font(.system(size: size))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44) // Comfortable tap target
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(status == .saved ? "Remove from Tracker" : "Save to Tracker")
        }
    }
}

// A titled white card on the detail screens, e.g. "About the role" or "Timeline"
struct DetailCard<Content: View>: View {
    let title: String
    var trailing: (label: String, action: () -> Void)? = nil // Optional green link on the right, e.g. "Edit"
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if let trailing {
                    Button(trailing.label, action: trailing.action)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                }
            }
            content
                .font(.system(size: 15))
        }
        .foregroundStyle(.black)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// "• Design flows and prototypes in Figma"
struct BulletList: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("•")
                    Text(item)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        VStack(spacing: 12) {
            JobCard(job: Job.samples[2], profile: UserProfile())
            HStack {
                ForEach(JobStatus.allCases) { StatusPill(status: $0) }
            }
            DetailCard(title: "About the role") {
                Text(Job.samples[0].about)
            }
        }
        .padding()
        .background(Theme.background)
    }
}
