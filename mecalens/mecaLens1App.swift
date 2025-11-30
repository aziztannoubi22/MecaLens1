//
//  mecaLens1App.swift
//  mecaLens1
//
//  Created by mac01L04 on 12/11/2025.
//

import SwiftUI

@main
struct mecaLens1App: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var theme = ThemeManager.shared

    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(theme)
                .preferredColorScheme(theme.isDarkMode ? .dark : .light)
        }
    }
}
