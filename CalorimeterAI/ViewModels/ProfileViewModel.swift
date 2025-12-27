//
//  ProfileViewModel.swift
//  CalorimeterAI
//
//  View model for profile management
//

import Foundation

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var profile: Profile?
    @Published var isLoading = false
    
    private let apiClient = APIClient.shared
    
    func loadProfile() async {
        guard let userId = AuthService.shared.currentUserId else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            profile = try await apiClient.getProfile(userId: userId)
        } catch {
            print("Error loading profile: \(error)")
        }
    }
    
    func saveProfile(_ profile: Profile) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        
        do {
            self.profile = try await apiClient.saveProfile(profile: profile)
            return true
        } catch {
            print("Error saving profile: \(error)")
            return false
        }
    }
}
