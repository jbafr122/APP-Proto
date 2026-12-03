//
//  Job.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  The Job struct and JobStatus enum, moved out of JobsPage and TrackerPage into their own file
//  (both files had a TODO asking for this). One Job type is used for job postings and for Tracker entries:
//  a job with a status is in the Tracker, a job without one is just a posting

import Foundation

// Where an application stands. Saved = bookmarked but not applied yet
enum JobStatus: String, CaseIterable, Identifiable {
    case saved = "Saved"
    case applied = "Applied"
    case interviewing = "Interviewing"
    case offer = "Offer"
    case notMovingForward = "Not moving forward"

    var id: String { self.rawValue }

    // The start of the next-step line on a Tracker card, e.g. "Follow up today" or "Apply by Mon, Dec 1"
    var nextStepPrefix: String? {
        switch self {
        case .saved: return "Apply by"
        case .applied: return "Follow up"
        case .interviewing: return "Interview"
        case .offer: return "Respond by"
        case .notMovingForward: return nil
        }
    }
}

// One line in the Application detail timeline, e.g. "Applied · Nov 12, 2026"
struct StatusChange: Identifiable, Hashable {
    let id = UUID()
    let status: JobStatus
    let date: Date
}

// The reminder on a Tracker entry, e.g. "Nov 19 · Message the recruiter to check in"
struct FollowUp: Hashable {
    var date: Date
    var note: String
}

struct Job: Identifiable {
    let id = UUID()
    var jobTitle: String
    var company: String
    var location: String
    var postDate: String // e.g. "today", shown as "Posted today"
    var tags: [String] = [] // e.g. "Internship", "Hybrid"

    // Job detail screen
    var about: String = ""
    var duties: [String] = [] // "What you'll do"
    var requirements: [String] = []

    // Tracker info. status == nil means the job is not in the Tracker
    var status: JobStatus? = nil
    var timeline: [StatusChange] = [] // Newest first
    var followUp: FollowUp? = nil
    var notes: String = ""

    // Changes the status and records it in the timeline with today's date
    mutating func setStatus(_ newStatus: JobStatus) {
        guard newStatus != status else { return }
        status = newStatus
        timeline.insert(StatusChange(status: newStatus, date: .now), at: 0)
    }

    // True when the follow-up date is today (shown in orange on the Tracker card)
    var followUpIsToday: Bool {
        guard let followUp else { return false }
        return Calendar.current.isDateInToday(followUp.date)
    }

    // The line under a Tracker card, e.g. "Follow up today" or "Interview Thu, Nov 21". nil hides the line
    var nextStepText: String? {
        guard let followUp, let prefix = status?.nextStepPrefix else { return nil }
        if followUpIsToday { return "\(prefix) today" }
        return "\(prefix) \(followUp.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))"
    }
}

// Demo data. There is no backend, so the Jobs list and the starting Tracker are made up here
extension Job {
    // Postings shown on Jobs and in Home's "Today's picks". static let so each job keeps the same id while the app is open
    static let samples: [Job] = [
        Job(jobTitle: "UX Design Intern", company: "Google", location: "Mountain View, CA", postDate: "today",
            tags: ["Internship", "Hybrid"],
            about: "Join Google's design team for a 12 week summer internship. You'll work with senior designers on features used by millions of people.",
            duties: ["Design flows and prototypes in Figma", "Run usability tests with real users"],
            requirements: ["Studying design, HCI, or a related field", "A portfolio that shows your process"]),
        Job(jobTitle: "Product Design Intern", company: "Figma", location: "Remote", postDate: "yesterday",
            tags: ["Internship", "Remote"],
            about: "Help shape the tools designers use every day, working alongside the editor team.",
            duties: ["Explore and prototype new editor features", "Share work in weekly design critiques"],
            requirements: ["Studying design or a related field", "Comfortable presenting your work"]),
        Job(jobTitle: "Design Research Intern", company: "Adobe", location: "San Jose, CA", postDate: "2 days ago",
            tags: ["Internship", "On-site"],
            about: "Learn how creative professionals work and turn what you find into product decisions.",
            duties: ["Plan and run interviews with customers", "Summarize findings for product teams"],
            requirements: ["Studying HCI, psychology, or a related field", "Clear writing"]),
        Job(jobTitle: "Software Engineering Intern", company: "Apple", location: "Austin, TX", postDate: "today",
            tags: ["Internship", "On-site"],
            about: "Build and ship features with an engineering team in Austin.",
            duties: ["Write, test, and review Swift code", "Fix bugs reported by users"],
            requirements: ["Studying computer science or a related field", "Experience with any programming language"]),
        Job(jobTitle: "Marketing Associate", company: "TikTok", location: "Austin, TX", postDate: "3 days ago",
            tags: ["Full Time", "Hybrid"],
            about: "Plan campaigns that help small businesses grow on the platform.",
            duties: ["Plan and launch campaigns", "Track results and share what worked"],
            requirements: ["A degree in marketing or a related field", "Strong communication skills"]),
        Job(jobTitle: "Data Analyst Intern", company: "Indeed", location: "Austin, TX", postDate: "today",
            tags: ["Internship", "Hybrid"],
            about: "Use data to help job seekers find the right roles faster, working with the search team.",
            duties: ["Build dashboards in SQL and Tableau", "Answer product questions with data"],
            requirements: ["Studying statistics, computer science, or a related field", "Some experience with SQL or Python"]),
        Job(jobTitle: "iOS Developer Intern", company: "Duolingo", location: "Pittsburgh, PA", postDate: "yesterday",
            tags: ["Summer Internship", "On-site"],
            about: "Ship features in the Duolingo iOS app alongside a product team for 12 weeks.",
            duties: ["Build screens in SwiftUI", "Write tests and fix bugs"],
            requirements: ["Studying computer science or a related field", "Built at least one app, in class or on your own"]),
        Job(jobTitle: "Product Manager Intern", company: "Microsoft", location: "Redmond, WA", postDate: "2 days ago",
            tags: ["Internship", "Hybrid"],
            about: "Own a small feature from idea to launch with an engineering and design team.",
            duties: ["Write specs and talk to customers", "Track launch results and share what you learned"],
            requirements: ["Any major, with an interest in technology", "Clear writing and speaking"]),
        Job(jobTitle: "Financial Analyst", company: "Charles Schwab", location: "Westlake, TX", postDate: "3 days ago",
            tags: ["Full Time", "On-site"],
            about: "Join the finance rotation program and help plan budgets for a business unit.",
            duties: ["Build forecasts in Excel", "Prepare monthly reports for leaders"],
            requirements: ["A degree in finance, accounting, or economics", "Strong Excel skills"]),
        Job(jobTitle: "Social Media Assistant", company: "Whole Foods Market", location: "Austin, TX", postDate: "today",
            tags: ["Part-time", "Hybrid"],
            about: "Help run Whole Foods' local social accounts and plan posts with the marketing team.",
            duties: ["Shoot and edit short videos", "Plan the weekly post calendar"],
            requirements: ["Studying marketing, communications, or a related field", "Comfortable on camera and with editing apps"]),
        Job(jobTitle: "Research Assistant", company: "Dell Medical School", location: "Austin, TX", postDate: "last week",
            tags: ["Part-time", "On-site"],
            about: "Support a health research study, from collecting data to organizing results.",
            duties: ["Help run study sessions with participants", "Enter and check data"],
            requirements: ["Studying biology, public health, or a related field", "Careful attention to detail"]),
    ]

    // Demo Tracker entries matching the Figma Tracker. Not used by default (new accounts start with an empty Tracker),
    // but used by previews and handy for screenshots: see UserProfile.trackedJobs. Dates are relative to today so the demo always looks current.
    // The Figma and Google entries are copies of postings in samples (same id), so their bookmarks on Jobs show as already tracked
    static func sampleTracked() -> [Job] {
        func daysFromNow(_ days: Int) -> Date {
            Calendar.current.date(byAdding: .day, value: days, to: .now) ?? .now
        }

        var figma = samples[1]
        figma.status = .interviewing
        figma.timeline = [StatusChange(status: .interviewing, date: daysFromNow(-2)), StatusChange(status: .applied, date: daysFromNow(-14))]
        figma.followUp = FollowUp(date: daysFromNow(2), note: "Prepare portfolio walkthrough")

        var google = samples[0]
        google.status = .applied
        google.timeline = [StatusChange(status: .applied, date: daysFromNow(-7)), StatusChange(status: .saved, date: daysFromNow(-9))]
        google.followUp = FollowUp(date: .now, note: "Message the recruiter to check in")
        google.notes = "Met Sarah at the career fair. Mention the portfolio review she offered."

        return [
            figma,
            google,
            Job(jobTitle: "UX Research Intern", company: "Spotify", location: "New York, NY", postDate: "last week",
                tags: ["Internship"],
                about: "Help the research team understand how people discover and listen to music and podcasts.",
                duties: ["Run interviews and diary studies", "Share findings with design and product teams"],
                requirements: ["Studying HCI, psychology, or a related field", "Curious about how people use audio apps"],
                status: .applied,
                timeline: [StatusChange(status: .applied, date: daysFromNow(-4))],
                followUp: FollowUp(date: daysFromNow(3), note: "Check the application portal")),
            Job(jobTitle: "Design Intern", company: "Dell", location: "Round Rock, TX", postDate: "2 weeks ago",
                tags: ["Internship"],
                about: "Design for Dell's online store alongside the e-commerce design team.",
                duties: ["Design and test checkout improvements", "Keep screens consistent with the design system"],
                requirements: ["Studying design or a related field", "A portfolio with at least one app or web project"],
                status: .offer,
                timeline: [StatusChange(status: .offer, date: daysFromNow(-1)), StatusChange(status: .applied, date: daysFromNow(-20))],
                followUp: FollowUp(date: daysFromNow(5), note: "Decide on the offer")),
            Job(jobTitle: "Visual Design Intern", company: "H-E-B", location: "San Antonio, TX", postDate: "today",
                tags: ["Internship"],
                about: "Create in-store and digital graphics with H-E-B's brand team.",
                duties: ["Design signs, social posts, and web banners", "Prepare files for print and the web"],
                requirements: ["Studying graphic or visual design", "Comfortable with Figma or Adobe tools"],
                status: .saved,
                timeline: [StatusChange(status: .saved, date: daysFromNow(-1))],
                followUp: FollowUp(date: daysFromNow(10), note: "Finish the application")),
        ]
    }
}
