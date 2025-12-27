//
//  Config.swift
//  CalorimeterAI
//
//  Application configuration
//

import Foundation

struct Config {
    // MARK: - Backend Configuration
    
    /// Backend base URL - CHANGE THIS to your backend URL
    static let baseURL = "http://localhost:8000"
    
    /// API Key for backend authentication
    /// Options:
    /// 1. Use shared key (same as Telegram bot) - Recommended for MVP
    /// 2. Leave empty and implement user registration in backend
    static let apiKey = "your-api-key-here"
    
    // MARK: - App Configuration
    
    /// App version
    static let appVersion = "1.0.0"
    
    /// Build number
    static let buildNumber = "1"
    
    /// Supported languages
    static let supportedLanguages = ["en", "ru", "uk", "he", "es"]
    
    /// Default language
    static let defaultLanguage = "en"
    
    /// Request timeout in seconds
    static let requestTimeout: TimeInterval = 30
    
    /// Maximum audio recording duration (seconds)
    static let maxRecordingDuration: TimeInterval = 120
    
    /// Maximum image size for upload (bytes)
    static let maxImageSize: Int = 10 * 1024 * 1024  // 10 MB
    
    // MARK: - Feature Flags
    
    /// Enable voice input
    static let voiceInputEnabled = true
    
    /// Enable photo input
    static let photoInputEnabled = true
    
    /// Enable offline mode (future feature)
    static let offlineModeEnabled = false
    
    /// Enable debug logging
    #if DEBUG
    static let debugLoggingEnabled = true
    #else
    static let debugLoggingEnabled = false
    #endif
    
    // MARK: - API Endpoints
    
    enum Endpoint {
        static let health = "/health"
        static let mealParse = "/meal/parse"
        static let speechAnalyze = "/speech/analyze"
        static let receiptAnalyze = "/receipt/analyze"
        static let mealSave = "/meal/save"
        static func userMeals(userId: Int64) -> String {
            "/meal/user/\(userId)"
        }
        static func profile(userId: Int64) -> String {
            "/profile/\(userId)"
        }
        static let profileSave = "/profile/save"
    }
}
