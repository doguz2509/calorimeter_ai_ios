//
//  CalorimeterAIApp.swift
//  CalorimeterAI
//
//  Main application entry point
//

import SwiftUI

@main
struct CalorimeterAIApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var appState = AppState.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(appState)
                .onAppear {
                    setupApp()
                }
        }
    }
    
    private func setupApp() {
        // Load saved user preferences
        appState.loadPreferences()
        
        // Check for existing auth
        if authService.isAuthenticated {
            appState.currentScreen = .main
        } else {
            appState.currentScreen = .onboarding
        }
    }
}
