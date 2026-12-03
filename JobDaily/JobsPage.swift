//
//  JobsPage.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/20/26.
//

import SwiftUI
// Loaded job postings. Allows the user to save them and apply
// The Job struct now lives in Job.swift (shared with the Tracker), as the old TODO here asked.
// Figma 255:658: search, "Based on your preferences" with Edit, the user's preferences as grey tags, then job cards

struct JobsPage: View {
    let profile: UserProfile // Preferences for the tags, and the Tracker for bookmarks
    // For the navigation to edit page
    @State private var showEdit = false

    @State var searchText: String = ""

    // Dynamically filter jobs by title or company name based on search text
    var filteredJobs: [Job] {
        // Jobs the user already applied to are left out (see UserProfile.openPostings)
        if searchText.isBlank {
            return profile.openPostings
        } else {
            let query = searchText.trimmingCharacters(in: .whitespaces)
            return profile.openPostings.filter { job in
                job.jobTitle.localizedCaseInsensitiveContains(query) ||
                job.company.localizedCaseInsensitiveContains(query)
            }
        }
    }

    // What the user picked on step 4 (or Edit), shown as tags: job titles, then work types, then locations
    private var preferenceTags: [String] {
        let preferences = profile.preferences
        let workTypes = WorkType.allCases.filter { preferences.workTypes.contains($0) }.map { $0.rawValue }
        var seen = Set<String>()
        // Drops repeats (e.g. "Remote" as both a title and a location), since each tag needs a unique name
        return (preferences.jobTitles + workTypes + preferences.locations).filter { seen.insert($0).inserted }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Jobs")
                        .font(.system(size: 24, weight: .bold))
                        .accessibilityAddTraits(.isHeader)

                    // Search Bar
                    PillSearchField(placeholder: "Search roles or companies", text: $searchText, onSubmit: {})
                        .autocorrectionDisabled()

                    HStack {
                        Text("Based on your preferences")
                            .font(.system(size: 16))
                        Spacer()
                        Button {
                            showEdit = true
                        } label: {
                            Text("Edit")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(Theme.primary)
                        }
                    }
                    .padding(.top, 8)

                    if !preferenceTags.isEmpty {
                        FlowLayout {
                            ForEach(preferenceTags, id: \.self) { tag in
                                InfoTag(title: tag)
                            }
                        }
                    }

                    if filteredJobs.isEmpty {
                        Text(searchText.isBlank ? "You've applied to every job here. Check the Tracker." : "No jobs match \"\(searchText)\".")
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.mutedText)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 24)
                    }
                    ForEach(filteredJobs) { job in
                        JobCard(job: job, profile: profile)
                    }
                }
                .foregroundStyle(.black)
                .padding(.horizontal, Theme.sideMargin)
                .padding(.vertical, 8)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .fullScreenCover(isPresented: $showEdit) {
            PreferenceEdit(showingEditPage: $showEdit)
        }
    }
}

#Preview {
    JobsPage(profile: UserProfile(firstName: "John"))
        .environment(AppSession.preview(completedOnboarding: true)) // Needed by PreferenceEdit
}
