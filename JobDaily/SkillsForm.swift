//
//  SkillsForm.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  The Work experience / Education / Skills lists, shared by onboarding step 2 (YourSkills)
//  and Profile > Resume. Each "+ Add" row stays at the top of its section and new items appear right under it

import SwiftUI

struct SkillsForm: View {
    let profile: UserProfile // Experience, education and skills are saved here so later screens can use them

    // The three sections on this screen
    enum SkillSection {
        case experience, education, skills
    }

    @State private var adding: SkillSection? = nil // Which "+ Add" is open right now (only one at a time)
    @State private var searchText: String = "" // Text typed for a new school or skill
    @State private var showDuplicateAlert = false
    @State private var duplicateText: String = "" // What the user tried to add again

    // Fields for a new work experience
    @State private var newTitle: String = ""
    @State private var newCompany: String = ""
    @State private var newLocation: String = ""
    @State private var newDetails: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            // Work experience
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Work experience")
                if adding == .experience {
                    experienceForm
                } else {
                    AddRowButton(title: "Add experience") { startAdding(.experience) }
                }
                ForEach(profile.experience) { job in
                    ExperienceCard(experience: job) {
                        profile.experience.removeAll { $0.id == job.id }
                    }
                }
            }

            // Education
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Education")
                if adding == .education {
                    InlineAddField(placeholder: "School name", text: $searchText, onAdd: { addItem(to: .education) }, onCancel: { adding = nil })
                } else {
                    AddRowButton(title: "Add school") { startAdding(.education) }
                }
                ForEach(profile.education, id: \.self) { school in
                    RemovableRow(title: school) {
                        profile.education.removeAll { $0 == school }
                    }
                }
            }

            // Skills
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel("Skills")
                if adding == .skills {
                    InlineAddField(placeholder: "Skill", text: $searchText, onAdd: { addItem(to: .skills) }, onCancel: { adding = nil })
                } else {
                    AddRowButton(title: "Add skills") { startAdding(.skills) }
                }
                ForEach(profile.skills, id: \.self) { skill in
                    RemovableRow(title: skill) {
                        profile.skills.removeAll { $0 == skill }
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: adding)
        // raises alert if there are duplicates attempted to be entered
        .alert("Duplicate Text", isPresented: $showDuplicateAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("'\(duplicateText)' is already added.")
        }
    }

    // Inline form for a new work experience, matching the fields on Figma's filled card
    private var experienceForm: some View {
        VStack(alignment: .leading, spacing: 16) {
            LabeledField(label: "Title*", text: $newTitle)
            LabeledField(label: "Company", text: $newCompany)
            LabeledField(label: "Location", text: $newLocation)
            LabeledField(label: "Details", text: $newDetails)
            HStack {
                Button("Cancel") { adding = nil }
                Spacer()
                Button("Add") { addExperience() }
                    .fontWeight(.bold)
                    .disabled(newTitle.isBlank)
            }
            .font(.system(size: 16))
            .foregroundStyle(.black)
        }
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.largeRadius).stroke(Theme.border, lineWidth: 1))
    }

    // Opens one "+ Add" and clears anything left over from the last one
    private func startAdding(_ section: SkillSection) {
        searchText = ""
        newTitle = ""
        newCompany = ""
        newLocation = ""
        newDetails = ""
        adding = section
    }

    // Helps with adding a school or skill to the top of its list and prevents duplicates
    private func addItem(to section: SkillSection) {
        let list = section == .education ? profile.education : profile.skills
        if let item = list.cleanedNewItem(searchText) {
            if section == .education {
                profile.education.insert(item, at: 0)
            } else {
                profile.skills.insert(item, at: 0)
            }
            searchText = ""
            adding = nil
        } else if searchText.isBlank {
            adding = nil // Nothing typed: just close the field
        } else {
            duplicateText = searchText.trimmingCharacters(in: .whitespaces)
            showDuplicateAlert = true
        }
    }

    // Adds the new work experience to the top of the list
    private func addExperience() {
        let trimmed = { (text: String) in text.trimmingCharacters(in: .whitespacesAndNewlines) }
        let job = WorkExperience(
            title: trimmed(newTitle),
            company: trimmed(newCompany),
            location: trimmed(newLocation),
            details: trimmed(newDetails)
        )
        guard !job.title.isEmpty else { return }
        profile.experience.insert(job, at: 0)
        adding = nil
    }
}

// One work experience, like Figma's "UI/UX Design Intern / Google / Mountain View..." card
struct ExperienceCard: View {
    let experience: WorkExperience
    let onRemove: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(experience.title)
                    .font(.system(size: 18, weight: .semibold))
                if !experience.company.isEmpty {
                    Text(experience.company)
                        .font(.system(size: 16))
                }
                if !experience.location.isEmpty {
                    Text(experience.location)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                if !experience.details.isEmpty {
                    Text(experience.details)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.icon)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(experience.title)")
        }
        .foregroundStyle(.black)
        .padding(.vertical, 17)
        .padding(.leading, 20)
        .padding(.trailing, 10)
        .background(Theme.secondaryFill, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
    }
}

#Preview {
    ScrollView {
        SkillsForm(profile: UserProfile(firstName: "John"))
            .padding()
    }
    .background(Theme.background)
}
