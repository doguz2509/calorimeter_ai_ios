//
//  OnboardingView.swift
//  CalorimeterAI
//
//  Welcome and initial setup screen
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var appState: AppState
    @State private var userId: String = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // App Icon/Logo
                Image(systemName: "flame.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.orange)
                
                // Welcome Text
                VStack(spacing: 10) {
                    Text("Welcome to Calorimeter AI")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("Track your meals with AI-powered nutrition analysis")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                // Features List
                VStack(alignment: .leading, spacing: 15) {
                    FeatureRow(
                        icon: "text.bubble.fill",
                        title: "Text Input",
                        description: "Just type what you ate"
                    )
                    
                    FeatureRow(
                        icon: "mic.fill",
                        title: "Voice Recording",
                        description: "Speak your meal description"
                    )
                    
                    FeatureRow(
                        icon: "camera.fill",
                        title: "Photo Scanning",
                        description: "Scan receipts and food photos"
                    )
                    
                    FeatureRow(
                        icon: "chart.bar.fill",
                        title: "Daily Reports",
                        description: "Track calories and macros"
                    )
                }
                .padding()
                
                Spacer()
                
                // User ID Input
                VStack(spacing: 15) {
                    TextField("Enter your User ID", text: $userId)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                        .padding(.horizontal)
                    
                    Text("Use your Telegram user ID or create a new one")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Button(action: handleGetStarted) {
                        Text("Get Started")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                    .disabled(userId.isEmpty)
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func handleGetStarted() {
        guard let userIdInt = Int64(userId) else {
            errorMessage = "Please enter a valid user ID"
            showError = true
            return
        }
        
        // Login and navigate to main screen
        authService.login(userId: userIdInt)
        appState.currentScreen = .main
    }
}

// MARK: - Feature Row Component
struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AuthService.shared)
        .environmentObject(AppState.shared)
}
