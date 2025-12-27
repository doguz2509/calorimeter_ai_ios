//
//  AppState.swift
//  CalorimeterAI
//
//  Global application state
//

import Foundation
import Combine

enum Screen {
    case onboarding
    case main
}

class AppState: ObservableObject {
    static let shared = AppState()
    
    @Published var currentScreen: Screen = .onboarding
    @Published var selectedLanguage: String = Config.defaultLanguage
    @Published var timeZone: TimeZone = .current
    @Published var userId: Int64?
    
    private let defaults = UserDefaults.standard
    
    private init() {}
    
    // MARK: - Preferences
    
    func loadPreferences() {
        if let savedUserId = defaults.object(forKey: "userId") as? Int64 {
            userId = savedUserId
        }
        
        if let savedLanguage = defaults.string(forKey: "selectedLanguage") {
            selectedLanguage = savedLanguage
        }
        
        if let savedTimeZoneId = defaults.string(forKey: "timeZone"),
           let tz = TimeZone(identifier: savedTimeZoneId) {
            timeZone = tz
        }
    }
    
    func savePreferences() {
        if let userId = userId {
            defaults.set(userId, forKey: "userId")
        }
        defaults.set(selectedLanguage, forKey: "selectedLanguage")
        defaults.set(timeZone.identifier, forKey: "timeZone")
    }
    
    func setUserId(_ id: Int64) {
        self.userId = id
        defaults.set(id, forKey: "userId")
    }
    
    func setLanguage(_ lang: String) {
        self.selectedLanguage = lang
        defaults.set(lang, forKey: "selectedLanguage")
    }
}
