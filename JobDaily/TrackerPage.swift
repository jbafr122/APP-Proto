//
//  TrackerPage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//  Allows the user to modify the status of each application, search for indivual entries and filter by category
//  The Job struct and JobStatus enum now live in Job.swift, as the old TODO here asked.
//  Figma 255:825: "+ Add job", search, a sideways-scrolling row of filter chips with counts, then one card per job.
//  The list is profile.trackedJobs (newest first), the same list the Jobs bookmarks and "Did you apply?" add to.
//  Tapping a card opens Application detail, where the status is changed and the job can be removed

import SwiftUI

struct TrackerPage: View {
    let profile: UserProfile
    @Binding var selectedTab: TabControl.Tab // The empty state's "Browse jobs" switches to the Jobs tab
    @State var searchText: String = ""
    @State private var selectedFilter: JobStatus? = nil // nil = All
    @State private var showAddJob = false

    // All, then every status, in order
    private let filterOptions: [JobStatus?] = [nil] + JobStatus.allCases

    // Dynamic array filtered by both search text and the selected chip
    var filteredJobs: [Job] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        return profile.trackedJobs.filter { job in
            let matchesSearch = query.isEmpty ||
                job.jobTitle.localizedCaseInsensitiveContains(query) ||
                job.company.localizedCaseInsensitiveContains(query)

            let matchesFilter = selectedFilter == nil || job.status == selectedFilter

            return matchesSearch && matchesFilter
        }
    }

    // The number on a filter chip, e.g. "Applied 2"
    private func count(for status: JobStatus?) -> Int {
        guard let status else { return profile.trackedJobs.count }
        return profile.trackedJobs.filter { $0.status == status }.count
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Tracker")
                        .font(.system(size: 24, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Button {
                        showAddJob = true
                    } label: {
                        Text("+ Add job")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Theme.primary, in: Capsule())
                    }
                }
                .padding(.horizontal, Theme.sideMargin)

                // Search Bar
                PillSearchField(placeholder: "Search roles or companies", text: $searchText, onSubmit: {})
                    .autocorrectionDisabled()
                    .padding(.horizontal, Theme.sideMargin)

                // Status filter chips. The row is wider than the screen, so it scrolls sideways
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(filterOptions, id: \.self) { option in
                            filterChip(option)
                        }
                    }
                    .padding(.horizontal, Theme.sideMargin)
                    .padding(.vertical, 1) // Keeps the chip borders from being clipped
                }

                List {
                    ForEach(filteredJobs) { job in
                        // The hidden NavigationLink makes the whole card tappable without List's grey chevron
                        ZStack {
                            NavigationLink(destination: ApplicationDetail(jobID: job.id, profile: profile)) {
                                EmptyView()
                            }
                            .opacity(0)
                            TrackerCard(job: job)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 5, leading: Theme.sideMargin, bottom: 5, trailing: Theme.sideMargin))
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .overlay {
                    if profile.trackedJobs.isEmpty {
                        // New accounts start here
                        VStack(spacing: 16) {
                            Text("Nothing tracked yet. Save or apply to a job to see it here.")
                                .font(.system(size: 16))
                                .foregroundStyle(Theme.mutedText)
                                .multilineTextAlignment(.center)
                            Button("Browse jobs") {
                                selectedTab = .jobs
                            }
                            .buttonStyle(.primary)
                            .frame(maxWidth: 220)
                        }
                        .padding(.horizontal, 32)
                    } else if filteredJobs.isEmpty {
                        Text("No jobs match.")
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.mutedText)
                            .padding()
                    }
                }
            }
            .foregroundStyle(.black)
            .padding(.top, 8)
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $showAddJob) {
            AddJobSheet(profile: profile)
        }
    }

    // One filter chip, e.g. "Applied 2". Selected = yellow with a border, others grey
    private func filterChip(_ option: JobStatus?) -> some View {
        let isSelected = option == selectedFilter
        return Button {
            selectedFilter = option
        } label: {
            Text("\(option?.rawValue ?? "All") \(count(for: option))")
                .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(.black)
                .padding(.horizontal, 14)
                .frame(height: 39)
                .background(isSelected ? Theme.chipYellow : Theme.neutralChip, in: Capsule())
                .overlay(Capsule().stroke(isSelected ? Theme.border : .clear, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// One Tracker card: logo, title, company and location, status pill, and the next step (orange when it's today)
struct TrackerCard: View {
    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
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
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let status = job.status {
                    StatusPill(status: status)
                }
            }
            if let nextStep = job.nextStepText {
                Label(nextStep, systemImage: "bell")
                    .font(.system(size: 14, weight: job.followUpIsToday ? .semibold : .regular))
                    .foregroundStyle(job.followUpIsToday ? Theme.accent : Theme.secondaryText)
                    .padding(.leading, 56) // Lines up with the title, past the logo
            }
        }
        .foregroundStyle(.black)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

// "+ Add job": for jobs found outside the app. Title and company are required
struct AddJobSheet: View {
    let profile: UserProfile
    @Environment(\.dismiss) private var dismiss

    @State private var jobTitle: String = ""
    @State private var company: String = ""
    @State private var location: String = ""
    @State private var status: JobStatus = .saved

    private var canAdd: Bool {
        !jobTitle.isBlank && !company.isBlank
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Add job")
                    .font(.system(size: 24, weight: .bold))
                    .accessibilityAddTraits(.isHeader)
                LabeledField(label: "Job title", text: $jobTitle)
                LabeledField(label: "Company", text: $company)
                LabeledField(label: "Location (optional)", text: $location)

                Text("Status")
                    .font(.system(size: 16))
                FlowLayout {
                    ForEach(JobStatus.allCases) { option in
                        Button {
                            status = option
                        } label: {
                            Chip(title: option.rawValue, style: option == status ? .yellow : .white)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(option == status ? .isSelected : [])
                    }
                }

                Button("Add to Tracker") {
                    addJob()
                }
                .buttonStyle(.primary)
                .disabled(!canAdd)
                .padding(.top, 8)
                Button("Cancel") {
                    dismiss()
                }
                .buttonStyle(.secondary)
            }
            .foregroundStyle(.black)
            .padding(.horizontal, Theme.sideMargin)
            .padding(.top, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
        .presentationBackground(Theme.background)
    }

    // New jobs go to the top of the Tracker, with today's date in their timeline
    private func addJob() {
        var job = Job(
            jobTitle: jobTitle.trimmingCharacters(in: .whitespaces),
            company: company.trimmingCharacters(in: .whitespaces),
            location: location.isBlank ? "Location not set" : location.trimmingCharacters(in: .whitespaces),
            postDate: "today"
        )
        job.setStatus(status)
        profile.trackedJobs.insert(job, at: 0)
        dismiss()
    }
}

#Preview("Sample entries") {
    let profile = UserProfile(firstName: "John")
    profile.trackedJobs = Job.sampleTracked()
    return TrackerPage(profile: profile, selectedTab: .constant(.tracker))
}

#Preview("Empty") {
    TrackerPage(profile: UserProfile(firstName: "John"), selectedTab: .constant(.tracker))
}
