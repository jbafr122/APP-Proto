//
//  ResumeUpload.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//  User has the option of automatically uploading their resume to have the ai automatically pull key words and define skills to narrow down the job search
//  Prototype: no real file is picked. Upload shows a short loading screen, then the success card

import SwiftUI

struct ResumeUpload: View {
    let profile: UserProfile // resumeUploaded is saved on the profile so it survives going Back from step 3
    @State private var isLoading = false // Shows LoadingOverlay while the fake upload runs

    var body: some View {
        OnboardingScaffold(
            header: ProgressHeader(title: "Your Skills", subtitle: "Upload your resume to automatically fill in your skills.", currentStep: 2, totalSteps: 4)
        ) {
            // if/else instead of stacking both states with .opacity, so the hidden state
            // doesn't take up space or get read by VoiceOver
            if !profile.resumeUploaded {
                /// Resume not uploaded
                VStack(alignment: .leading, spacing: 16) {
                    dropZone

                    // If the user decides to manually build their resume
                    NavigationLink(destination: YourSkills(profile: profile)) {
                        Text("Manually build resume instead")
                            .font(.system(size: 16))
                            .underline()
                            .foregroundStyle(.black)
                    }
                }
            } else {
                /// Resume uploaded
                uploadedCard
            }
        } footer: {
            // Once the resume is uploaded then activate button
            NavigationLink(destination: YourInterests(profile: profile)) {
                Text("Continue →")
            }
            .buttonStyle(.primary)
            .disabled(!profile.resumeUploaded)

            // User skips this step and goes to YourInterests
            NavigationLink(destination: YourInterests(profile: profile)) {
                SkipLabel()
            }
        }
        .overlay {
            if isLoading {
                LoadingOverlay()
            }
        }
        .animation(.easeInOut(duration: 0.2), value: profile.resumeUploaded)
    }

    // Dashed upload area from Figma (77:405): placeholder avatar and lines, then the Upload Resume button
    private var dropZone: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 5, bottomLeadingRadius: 5, bottomTrailingRadius: 5, topTrailingRadius: 116)
        return VStack(spacing: 14) {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 64, weight: .light))
                .foregroundStyle(Color(hex: 0xB3B3B3))
            // Grey bars standing in for resume text
            VStack(alignment: .leading, spacing: 10) {
                ForEach([1.0, 0.8, 0.9, 0.6], id: \.self) { fraction in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: 0xE8E8E8))
                        .frame(height: 10)
                        .scaleEffect(x: fraction, anchor: .leading)
                }
            }
            .padding(.horizontal, 24)

            Button {
                simulateUpload()
            } label: {
                Text("Upload Resume")
                    .font(.system(size: 16))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 24)
                    .frame(height: 44)
                    .background(Color(hex: 0xE8E8E8), in: RoundedRectangle(cornerRadius: Theme.largeRadius))
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 353)
        .background(Theme.secondaryFill.opacity(0.41), in: shape)
        .overlay(shape.stroke(Color(hex: 0x808080), style: StrokeStyle(lineWidth: 1, dash: [6, 4])))
    }

    // File card from Figma (77:477). The file name is the same sample every time since nothing is really uploaded
    private var uploadedCard: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    Image(systemName: "doc")
                        .font(.title)
                    VStack(alignment: .leading) {
                        Text("My_resume2026.pdf")
                            .font(.system(size: 20))
                        Text("PDF 50 KB")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                }
                Text("Uploaded successfully")
                    .font(.system(size: 12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .foregroundStyle(Color(hex: 0x343434))
                    .background(Color(hex: 0xD2D2D2).opacity(0.36), in: Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Removes the upload so the user can start over
            Button {
                profile.resumeUploaded = false
            } label: {
                Image(systemName: "xmark")
                    .foregroundStyle(Theme.icon)
                    .font(.title2)
            }
            .accessibilityLabel("Remove resume")
        }
        .foregroundStyle(.black)
        .padding(16)
        .background(.white, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.largeRadius).stroke(Theme.border, lineWidth: 1))
    }

    // Fake upload: show the loading screen for 1.5 seconds, then mark the resume as uploaded
    private func simulateUpload() {
        isLoading = true
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            isLoading = false
            profile.resumeUploaded = true
        }
    }
}

#Preview {
    NavigationStack {
        ResumeUpload(profile: UserProfile(firstName: "John"))
    }
}
