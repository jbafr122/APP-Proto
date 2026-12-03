//
//  StringListHelpers.swift
//  JobDaily
//
//  Created for the hi-fi onboarding redesign
//  One rule for every add-to-list field: trim spaces, ignore blanks, and skip duplicates
//  in any case (so "Art" and " art" can't both be added)

import Foundation

extension Array where Element == String {
    // The typed text, cleaned up and ready to add, or nil if it's blank or already in the list
    func cleanedNewItem(_ raw: String) -> String? {
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        guard !contains(where: { $0.caseInsensitiveCompare(cleaned) == .orderedSame }) else { return nil }
        return cleaned
    }
}

extension String {
    // True if the text is only spaces (or empty)
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
