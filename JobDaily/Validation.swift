//
//  Validation.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  Email and password rules, shared by Log In and Create an Account

import Foundation

enum Validation {
    // "something@something.something", with no spaces. Surrounding spaces are ignored
    static func isValidEmail(_ email: String) -> Bool {
        let pattern = #"^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$"#
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.range(of: pattern, options: .regularExpression) != nil
    }

    // One password requirement, shown as a line in the checklist under the Password field
    struct PasswordRule: Identifiable {
        let description: String
        let isMet: (String) -> Bool
        var id: String { description }
    }

    // The rules agreed in the plan. Add or remove a line here and the checklist updates itself
    static let passwordRules: [PasswordRule] = [
        PasswordRule(description: "At least 8 characters") { $0.count >= 8 },
        PasswordRule(description: "An uppercase letter") { $0.contains(where: \.isUppercase) },
        PasswordRule(description: "A lowercase letter") { $0.contains(where: \.isLowercase) },
        PasswordRule(description: "A number") { $0.contains(where: \.isNumber) },
        PasswordRule(description: "A symbol, like ! or #") { password in
            password.contains { !$0.isLetter && !$0.isNumber && !$0.isWhitespace }
        },
    ]

    static func isValidPassword(_ password: String) -> Bool {
        passwordRules.allSatisfy { $0.isMet(password) }
    }
}
