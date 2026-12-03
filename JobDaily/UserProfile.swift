//
//  UserProfile.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Everything one user enters during onboarding. Every screen shares the same UserProfile,
//  so the first name typed on step 1 can greet the user on Home

import Foundation
import Observation

@Observable
final class UserProfile {
    // Step 1, Create an Account
    var firstName: String
    var lastName: String
    var email: String
    // Demo only: kept in plain text, in memory, so Log In can check it during this session.
    // It is never written to disk. A real app would send this to a server instead
    var password: String

    // Step 2, Your Skills
    // The resume upload is simulated, so this only records that the user "uploaded" one
    var resumeUploaded = false
    // Newest first: new entries are inserted at index 0 so they appear at the top of the list
    var experience: [WorkExperience] = []
    var education: [String] = []
    var skills: [String] = []

    // Step 3, Your Interests
    // Starts prefilled with UserProfile.defaultInterests. The user removes what doesn't fit
    // and adds their own
    var interests: [String] = UserProfile.defaultInterests

    // Step 4, What are you looking for?
    // Also edited later from Jobs > Edit
    var preferences = JobPreferences()

    // Progress
    // Set to true when the user finishes (or skips) step 4. ContentView then shows the tab bar
    var hasCompletedOnboarding = false

    // Tracker
    // Every job the user saved or applied to, newest first. Jobs, Home and Tracker all read this one list,
    // so applying on a job's page shows up in the Tracker. Starts empty: a new account fills it by saving and applying.
    // To start with demo entries instead (e.g. for screenshots), use = Job.sampleTracked()
    var trackedJobs: [Job] = []

    // Demo streak shown on Home and the Streak page (one value, so the two can't disagree)
    let streakDays = 12

    init(firstName: String = "", lastName: String = "", email: String = "", password: String = "") {
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.password = password
    }

    // Tracker helpers

    // The Tracker entry for a job, if the user saved or applied to it
    func trackedJob(for job: Job) -> Job? {
        trackedJobs.first { $0.id == job.id }
    }

    // Bookmark button: adds the job to the Tracker as Saved, or removes it if it is only Saved.
    // A job the user already applied to stays in the Tracker (remove it there with Remove Job)
    func toggleSaved(_ job: Job) {
        if let index = trackedJobs.firstIndex(where: { $0.id == job.id }) {
            if trackedJobs[index].status == .saved {
                trackedJobs.remove(at: index)
            }
        } else {
            var saved = job
            saved.setStatus(.saved)
            trackedJobs.insert(saved, at: 0)
        }
    }

    // Postings for Jobs and Home's "Today's picks". Jobs the user already applied to (or got further with) are left out,
    // because they live in the Tracker now. Saved jobs stay, so they can still be applied to. Moving a job back to
    // Saved in the Tracker brings it back here
    var openPostings: [Job] {
        Job.samples.filter { posting in
            let status = trackedJob(for: posting)?.status
            return status == nil || status == .saved
        }
    }

    // "Yes, add to Tracker": marks the job Applied (adding it if needed) with a follow-up reminder a week out
    func markApplied(_ job: Job) {
        let followUp = FollowUp(
            date: Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now,
            note: "Message the recruiter to check in"
        )
        if let index = trackedJobs.firstIndex(where: { $0.id == job.id }) {
            trackedJobs[index].setStatus(.applied)
            trackedJobs[index].followUp = followUp
            trackedJobs.insert(trackedJobs.remove(at: index), at: 0) // Move to the top, like a newly added job
        } else {
            var applied = job
            applied.setStatus(.applied)
            applied.followUp = followUp
            trackedJobs.insert(applied, at: 0)
        }
    }

    // The next follow-up that's due today or later, for the reminder row on Home
    var nextFollowUp: Job? {
        let startOfToday = Calendar.current.startOfDay(for: .now)
        return trackedJobs
            .filter { ($0.followUp?.date ?? .distantPast) >= startOfToday && $0.status != .notMovingForward }
            .min { ($0.followUp?.date ?? .distantFuture) < ($1.followUp?.date ?? .distantFuture) }
    }

    // The interests the Your Interests screen starts with. In the real product these would be
    // suggested from the user's skills; in the demo they are fixed and cover a range of fields
    static let defaultInterests = [
        "Software Engineering",
        "Data Science",
        "UI/UX Design",
        "Marketing",
        "Finance",
        "Healthcare",
        "Environment",
        "Music",
    ]
}

// One entry in the Work experience section of Your Skills
struct WorkExperience: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var company: String
    var location: String
    var details: String
}

// Answers from step 4. A struct (a value, not a shared object) so the Edit Preferences screen
// can work on a copy and only write it back when the user taps Save
struct JobPreferences: Equatable {
    var locations: [String] = []
    var workTypes: Set<WorkType> = []
    // Whole dollars per year. nil means the user left the box empty
    var salaryMin: Int?
    var salaryMax: Int?
    // Newest first, like the lists on Your Skills
    var jobTitles: [String] = []

    // False only when both salaries are filled in and the minimum is above the maximum
    var salaryRangeIsValid: Bool {
        guard let salaryMin, let salaryMax else { return true }
        return salaryMin <= salaryMax
    }

    // True when nothing on the screen has been filled in
    var isEmpty: Bool {
        locations.isEmpty && workTypes.isEmpty && salaryMin == nil && salaryMax == nil && jobTitles.isEmpty
    }
}

// The Work Type chips on step 4, in the order they appear on screen
enum WorkType: String, CaseIterable, Identifiable {
    case partTime = "Part-time"
    case internship = "Internships"
    case summerInternship = "Summer Internships"
    case fullTime = "Full Time"

    var id: String { rawValue }
}
