//
//  ListRows.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Rows for the "+ Add" lists on Your Skills and step 4, plus the pill search field

import SwiftUI

struct AddRowButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(size: 20))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 21)
            .frame(maxWidth: .infinity, minHeight: 69, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.largeRadius).stroke(Theme.border, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct RemovableRow: View {
    let title: String
    let onRemove: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.icon)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(title)")
        }
        .padding(.leading, 21)
        .padding(.trailing, 10)
        .frame(minHeight: Theme.controlHeight)
        .background(Theme.secondaryFill, in: RoundedRectangle(cornerRadius: Theme.largeRadius))
    }
}

// A one-line field for typing a new item. Return adds it (if not blank); Cancel closes it.
// The screen decides what "add" means, for example rejecting duplicates
struct InlineAddField: View {
    let placeholder: String
    @Binding var text: String
    let onAdd: () -> Void
    let onCancel: () -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 10) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Theme.placeholder))
                .font(.system(size: 16))
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit(onAdd)
            Button("Cancel", action: onCancel)
                .font(.system(size: 16))
                .foregroundStyle(.black)
        }
        .padding(.horizontal, 21)
        .frame(minHeight: Theme.controlHeight)
        .background(.white, in: RoundedRectangle(cornerRadius: Theme.fieldRadius))
        .overlay(RoundedRectangle(cornerRadius: Theme.fieldRadius).stroke(Theme.border, lineWidth: 1))
        .onAppear { isFocused = true }
    }
}

// The white pill search field from Figma (step 4 Location): 40 tall, search icon on the right
struct PillSearchField: View {
    let placeholder: String
    @Binding var text: String
    let onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(Theme.placeholder))
                .font(.system(size: 16))
                .submitLabel(.done)
                .onSubmit(onSubmit)
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundStyle(Theme.icon)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .frame(height: 40)
        .background(.white, in: Capsule())
        .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
    }
}

#Preview {
    VStack(spacing: 12) {
        AddRowButton(title: "Add school") {}
        RemovableRow(title: "University of Texas at Austin") {}
        InlineAddField(placeholder: "Skill", text: .constant(""), onAdd: {}, onCancel: {})
        PillSearchField(placeholder: "Add a location", text: .constant(""), onSubmit: {})
    }
    .padding()
    .background(Theme.background)
}
