//
//  AuthService.swift
//  CalorimeterAI
//
//  Authentication and user session management
//

import Foundation
import Security

class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isAuthenticated: Bool = false
    @Published var currentUserId: Int64?
    
    private let keychainService = "com.calorimeter.ai"
    private let apiKeyKey = "api_key"
    private let userIdKey = "user_id"
    
    private init() {
        loadSession()
    }
    
    // MARK: - Session Management
    
    func loadSession() {
        // Check if we have a user ID stored
        if let userId = UserDefaults.standard.object(forKey: userIdKey) as? Int64 {
            currentUserId = userId
            isAuthenticated = true
        } else {
            isAuthenticated = false
        }
    }
    
    func login(userId: Int64) {
        currentUserId = userId
        UserDefaults.standard.set(userId, forKey: userIdKey)
        isAuthenticated = true
        AppState.shared.setUserId(userId)
    }
    
    func logout() {
        currentUserId = nil
        UserDefaults.standard.removeObject(forKey: userIdKey)
        isAuthenticated = false
    }
    
    // MARK: - Keychain (for future API key storage per user)
    
    func saveAPIKey(_ key: String) -> Bool {
        let data = key.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: apiKeyKey,
            kSecValueData as String: data
        ]
        
        // Delete old key if exists
        SecItemDelete(query as CFDictionary)
        
        // Add new key
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func getAPIKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: apiKeyKey,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let key = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return key
    }
    
    func deleteAPIKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: apiKeyKey
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}
