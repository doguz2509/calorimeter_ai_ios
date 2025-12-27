//
//  DailyReportViewModel.swift
//  CalorimeterAI
//
//  View model for daily report
//

import Foundation

@MainActor
class DailyReportViewModel: ObservableObject {
    @Published var meals: [FoodEntry] = []
    @Published var isLoading = false
    @Published var dailyTotals = MealTotal(kcal: 0, proteinG: 0, fatG: 0, carbsG: 0)
    
    private let apiClient = APIClient.shared
    
    func loadTodaysMeals() async {
        guard let userId = AuthService.shared.currentUserId else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        // Calculate today's date range
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        do {
            meals = try await apiClient.getUserMeals(
                userId: userId,
                offset: 0,
                limit: 100,
                startDate: startOfDay,
                endDate: endOfDay
            )
            calculateTotals()
        } catch {
            print("Error loading meals: \(error)")
        }
    }
    
    func refresh() async {
        await loadTodaysMeals()
    }
    
    private func calculateTotals() {
        var totalKcal = 0.0
        var totalProtein = 0.0
        var totalFat = 0.0
        var totalCarbs = 0.0
        
        for meal in meals {
            totalKcal += meal.calories ?? 0
            totalProtein += meal.proteinG ?? 0
            totalFat += meal.fatG ?? 0
            totalCarbs += meal.carbsG ?? 0
        }
        
        dailyTotals = MealTotal(
            kcal: totalKcal,
            proteinG: totalProtein,
            fatG: totalFat,
            carbsG: totalCarbs
        )
    }
}
