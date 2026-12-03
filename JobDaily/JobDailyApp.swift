//
//  JobDailyApp.swift
//  JobDaily
//
//  Created by Jeremiah Franklin on 10/5/26.
//

import SwiftUI

@main
struct JobDailyApp: App {
    // The one AppSession for the whole app (accounts + who is signed in). It lives as long as
    // the app is open and is shared with every view through .environment
    @State private var session = AppSession()

    init() {
        Theme.registerFonts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(session)
        }
    }
}
// xcode: set sdk=iOS
