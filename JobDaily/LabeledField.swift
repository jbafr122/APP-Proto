//
//  LabeledField.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Label + text field + optional red error message, styled like Figma

import SwiftUI

struct LabeledField: View {
    enum Kind {
        case plain
        case email
        // isNew tells iOS whether to offer a strong-password suggestion (sign up) or the saved
        // password (log in)
        case password(isNew: Bool)
    }

    let label: String
    @Binding var text: String
    var kind: Kind = .plain
    // Shown in red under the field. nil means no error
    var error: String? = nil
    var onEndEditing: (() -> Void)? = nil

    @State private var isHidden = true
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 16))
                .foregroundStyle(.black)

            HStack(spacing: 8) {
                field
                    .font(.system(size: 16))
                    .focused($isFocused)

                if case .password = kind {
                    Button {
                        isHidden.toggle()
                    } label: {
                        Image(systemName: isHidden ? "eye.slash" : "eye")
                            .foregroundStyle(Theme.icon)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isHidden ? "Show password" : "Hide password")
                }
            }
            .padding(.horizontal, 21)
            .frame(height: Theme.controlHeight)
            .background(.white, in: RoundedRectangle(cornerRadius: Theme.fieldRadius))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.fieldRadius)
                    .stroke(error == nil ? Theme.border : Theme.error, lineWidth: 1)
            )

            if let error {
                Text(error)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.error)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: isFocused) { _, focused in
            if !focused { onEndEditing?() }
        }
    }

    @ViewBuilder
    private var field: some View {
        switch kind {
        case .plain:
            TextField("", text: $text)
        case .email:
            TextField("", text: $text)
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        case .password(let isNew):
            Group {
                if isHidden {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                }
            }
            .textContentType(isNew ? .newPassword : .password)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
        }
    }
}

#Preview {
    VStack(spacing: 25) {
        LabeledField(label: "First Name*", text: .constant("John"))
        LabeledField(label: "Email*", text: .constant("john@"), kind: .email, error: "Enter a valid email address.")
        LabeledField(label: "Password*", text: .constant("secret"), kind: .password(isNew: true))
    }
    .padding()
    .background(Theme.background)
}
