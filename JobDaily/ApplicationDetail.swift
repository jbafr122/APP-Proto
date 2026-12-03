//
//  ApplicationDetail.swift
//  JobDaily
//
//  Created for the Section 1 screens
//  Figma 416:459 (Application detail) and 416:533 (Update status sheet). Opened from a Tracker card or Home's reminder row.
//  Shows one tracked job: its status (Update opens the sheet), the timeline of status changes, the follow-up reminder
//  (Edit opens a small sheet), and notes the user can type into. Every change is saved straight to profile.trackedJobs.
//  "Role details" pops up the job's description (the same cards as Job detail), e.g. to reread before an interview.
//  "View job posting ↗" doesn't leave the app (this is a demo). For a job that's only Saved, it asks "Did you apply?"
//  like Job detail does; otherwise it shows a short note that the real app would open the posting
//  "Remove Job" at the bottom asks first, then goes back to the Tracker and removes the job

import SwiftUI

struct ApplicationDetail: View {
    let jobID: UUID // Looked up by id each time, so the screen always shows the latest copy in the Tracker
    @Bindable var profile: UserProfile // @Bindable so the notes field can write straight into the tracked job
    @State private var showStatusSheet = false
    @State private var showFollowUpSheet = false
    @State private var showRoleDetails = false
    @State private var showApplySheet = false // "Did you apply?" from View job posting, for Saved jobs
    @State private var showPostingNote = false // "Opens the company's site in the full app" note
    @State private var showRemoveAlert = false // "Remove Job?" alert
    @State private var removeOnExit = false // Set by the alert's Remove button. The job is removed once this screen is gone
    @Environment(\.dismiss) private var dismiss // Goes back to the Tracker list after Remove

    // Where this job is in profile.trackedJobs. nil if it was deleted
    private var index: Int? {
        profile.trackedJobs.firstIndex { $0.id == jobID }
    }

    var body: some View {
        Group {
            if let index {
                content(index: index)
            } else {
                Text("This job is no longer in your Tracker.")
                    .foregroundStyle(Theme.mutedText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar) // No tab bar on detail screens, as in Figma
        .onDisappear {
            if removeOnExit {
                profile.trackedJobs.removeAll { $0.id == jobID }
            }
        }
    }

    private func content(index: Int) -> some View {
        let job = profile.trackedJobs[index]
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    CompanyLogo(company: job.company, size: 64)
                    Text(job.jobTitle)
                        .font(.system(size: 24, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    Text("\(job.company) · \(job.location)")
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.secondaryText)
                    Button {
                        showRoleDetails = true
                    } label: {
                        Label("Role details", systemImage: "info.circle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Theme.neutralChip, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }

                // Status, with "Update" on the right
                HStack {
                    Text("Status")
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.mutedText)
                    if let status = job.status {
                        StatusPill(status: status)
                    }
                    Spacer()
                    Button("Update") {
                        showStatusSheet = true
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.primary)
                }
                .padding(16)
                .cardStyle()

                // Newest change first. The newest dot is orange, older ones grey
                if !job.timeline.isEmpty {
                    DetailCard(title: "Timeline") {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(job.timeline) { change in
                                HStack(spacing: 10) {
                                    Circle()
                                        .fill(change.id == job.timeline.first?.id ? Theme.accent : Theme.border)
                                        .frame(width: 10, height: 10)
                                    Text(change.status.rawValue)
                                    Spacer()
                                    Text(change.date.formatted(.dateTime.month(.abbreviated).day().year()))
                                        .foregroundStyle(Theme.mutedText)
                                }
                            }
                        }
                    }
                }

                DetailCard(title: "Follow-up reminder", trailing: (label: job.followUp == nil ? "Add" : "Edit", action: { showFollowUpSheet = true })) {
                    if let followUp = job.followUp {
                        Text("\(followUp.date.formatted(.dateTime.month(.abbreviated).day())) · \(followUp.note)")
                            .foregroundStyle(job.followUpIsToday ? Theme.accent : .black)
                    } else {
                        Text("No reminder set")
                            .foregroundStyle(Theme.mutedText)
                    }
                }

                // Typed notes are saved as the user types
                DetailCard(title: "Notes") {
                    TextField("", text: $profile.trackedJobs[index].notes,
                              prompt: Text("Add notes, e.g. who you talked to").foregroundStyle(Theme.placeholder),
                              axis: .vertical)
                        .lineLimit(3...)
                }

                // Removes the job from the Tracker. A demo posting goes back to the Jobs list
                Button("Remove Job") {
                    showRemoveAlert = true
                }
                .buttonStyle(.remove)
                .padding(.top, 8)
            }
            .foregroundStyle(.black)
            .padding(.horizontal, Theme.sideMargin)
            .padding(.vertical, 8)
        }
        .scrollDismissesKeyboard(.interactively)
        .bottomBar {
            Button("View job posting ↗") {
                if job.status == .saved {
                    showApplySheet = true
                } else {
                    showPostingNote = true
                }
            }
            .buttonStyle(.secondary)
        }
        .sheet(isPresented: $showRoleDetails) {
            RoleDetailsSheet(job: job)
        }
        .sheet(isPresented: $showApplySheet) {
            DidYouApplySheet(job: job, profile: profile)
        }
        .alert("Remove Job?", isPresented: $showRemoveAlert) {
            Button("Remove", role: .destructive) {
                // Go back first and remove the job when this screen is gone, so it never shows
                // "no longer in your Tracker" while sliding away
                removeOnExit = true
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("\(job.jobTitle) at \(job.company) will be removed from your Tracker.")
        }
        .alert("Job posting", isPresented: $showPostingNote) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("In the full app, this opens the posting on \(job.company)'s website.")
        }
        .sheet(isPresented: $showStatusSheet) {
            UpdateStatusSheet(current: job.status) { newStatus in
                if let index = self.index {
                    profile.trackedJobs[index].setStatus(newStatus)
                }
            }
        }
        .sheet(isPresented: $showFollowUpSheet) {
            FollowUpSheet(current: job.followUp) { newFollowUp in
                if let index = self.index {
                    profile.trackedJobs[index].followUp = newFollowUp
                }
            }
        }
    }
}

// Pop-up with the job's description, so the user can reread it from the Tracker
struct RoleDetailsSheet: View {
    let job: Job

    private var hasDescription: Bool {
        !(job.about.isEmpty && job.duties.isEmpty && job.requirements.isEmpty)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.jobTitle)
                        .font(.system(size: 24, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    Text("\(job.company) · \(job.location)")
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.secondaryText)
                }
                if hasDescription {
                    JobDescriptionCards(job: job)
                } else {
                    // Jobs added with "+ Add job" only have a title, company and location
                    Text("No description was saved for this job.")
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.mutedText)
                }
            }
            .foregroundStyle(.black)
            .padding(.horizontal, Theme.sideMargin)
            .padding(.top, 28)
            .padding(.bottom, 16)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
        .presentationBackground(Theme.background)
    }
}

// Bottom sheet with one row per status. The selected row is yellow with a green check. Save applies it
struct UpdateStatusSheet: View {
    let current: JobStatus?
    let onSave: (JobStatus) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selected: JobStatus = .saved

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Update status")
                .font(.system(size: 24, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 8) {
                ForEach(JobStatus.allCases) { option in
                    let isSelected = option == selected
                    Button {
                        selected = option
                    } label: {
                        HStack {
                            Text(option.rawValue)
                                .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                            Spacer()
                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(Theme.primary)
                            }
                        }
                        .foregroundStyle(.black)
                        .padding(.horizontal, 16)
                        .frame(height: 49)
                        .background(isSelected ? Theme.chipYellow : .white, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
                        .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.border, lineWidth: 1))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            Button("Save") {
                onSave(selected)
                dismiss()
            }
            .buttonStyle(.primary)
        }
        .padding(.horizontal, Theme.sideMargin)
        .padding(.top, 28)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(500), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
        .presentationBackground(Theme.background)
        .onAppear {
            selected = current ?? .saved
        }
    }
}

// Small sheet for the follow-up reminder: a date and a short note. Remove clears the reminder
struct FollowUpSheet: View {
    let current: FollowUp?
    let onSave: (FollowUp?) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var note: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Follow-up reminder")
                .font(.system(size: 24, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            DatePicker("Date", selection: $date, displayedComponents: .date)
                .font(.system(size: 16))
            LabeledField(label: "Note", text: $note)
            Button("Save") {
                let trimmed = note.trimmingCharacters(in: .whitespaces)
                onSave(FollowUp(date: date, note: trimmed.isEmpty ? "Follow up" : trimmed))
                dismiss()
            }
            .buttonStyle(.primary)
            if current != nil {
                Button("Remove reminder") {
                    onSave(nil)
                    dismiss()
                }
                .buttonStyle(.secondary)
            }
        }
        .foregroundStyle(.black)
        .tint(Theme.primary)
        .padding(.horizontal, Theme.sideMargin)
        .padding(.top, 28)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationDetents([.height(current == nil ? 340 : 410), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(24)
        .presentationBackground(Theme.background)
        .onAppear {
            date = current?.date ?? .now
            note = current?.note ?? ""
        }
    }
}

#Preview {
    let profile = UserProfile(firstName: "John")
    profile.trackedJobs = Job.sampleTracked()
    return NavigationStack {
        ApplicationDetail(jobID: profile.trackedJobs[1].id, profile: profile)
    }
}
