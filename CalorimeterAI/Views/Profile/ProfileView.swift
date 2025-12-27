//
//  ProfileView.swift
//  CalorimeterAI
//
//  User profile and settings
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                // User Info Section
                Section("User Information") {
                    if let userId = authService.currentUserId {
                        HStack {
                            Text("User ID")
                            Spacer()
                            Text("\(userId)")
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                // Profile Section
                Section("Profile") {
                    NavigationLink(destination: Text("Profile Editor")) {
                        Label("Edit Profile", systemImage: "person.fill")
                    }
                    
                    NavigationLink(destination: Text("Calorie Calculator")) {
                        Label("Calorie Calculator", systemImage: "calculator")
                    }
                }
                
                // Settings Section
                Section("Settings") {
                    NavigationLink(destination: Text("Language Settings")) {
                        Label("Language", systemImage: "globe")
                    }
                    
                    NavigationLink(destination: Text("Timezone Settings")) {
                        Label("Timezone", systemImage: "clock")
                    }
                }
                
                // About Section
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Config.appVersion)
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Backend URL")
                        Spacer()
                        Text(Config.baseURL)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                }
                
                // Logout Button
                Section {
                    Button(action: {
                        authService.logout()
                        AppState.shared.currentScreen = .onboarding
                    }) {
                        HStack {
                            Spacer()
                            Text("Logout")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthService.shared)
}
