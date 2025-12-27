//
//  DailyReportView.swift
//  CalorimeterAI
//
//  Today's meals summary
//

import SwiftUI

struct DailyReportView: View {
    @StateObject private var viewModel = DailyReportViewModel()
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView("Loading today's meals...")
                } else if viewModel.meals.isEmpty {
                    EmptyMealsView()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Daily Totals Card
                            DailyTotalsCard(totals: viewModel.dailyTotals)
                            
                            // Meals List
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Today's Meals")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.meals) { meal in
                                    MealCard(meal: meal)
                                }
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { Task { await viewModel.refresh() }}) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .task {
                await viewModel.loadTodaysMeals()
            }
        }
    }
}

// MARK: - Daily Totals Card
struct DailyTotalsCard: View {
    let totals: MealTotal
    
    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                Text("Today's Total")
                    .font(.headline)
                Spacer()
                Text("\(Int(totals.kcal)) kcal")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
            }
            
            Divider()
            
            HStack(spacing: 20) {
                MacroProgress(label: "Protein", value: totals.proteinG, goal: 150, color: .blue)
                MacroProgress(label: "Fat", value: totals.fatG, goal: 65, color: .red)
                MacroProgress(label: "Carbs", value: totals.carbsG, goal: 250, color: .green)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct MacroProgress: View {
    let label: String
    let value: Double
    let goal: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 5) {
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
            Text("\(Int(value))g")
                .font(.headline)
                .foregroundColor(color)
            Text("/ \(Int(goal))g")
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Meal Card
struct MealCard: View {
    let meal: FoodEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let text = meal.inputText {
                        Text(text)
                            .font(.headline)
                            .lineLimit(2)
                    }
                    
                    if let createdAt = meal.createdAt {
                        Text(createdAt, style: .time)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                if let calories = meal.calories {
                    Text("\(Int(calories)) kcal")
                        .font(.headline)
                        .foregroundColor(.orange)
                }
            }
            
            // Macros
            HStack(spacing: 15) {
                if let protein = meal.proteinG {
                    MacroLabel(name: "P", value: protein, color: .blue)
                }
                if let fat = meal.fatG {
                    MacroLabel(name: "F", value: fat, color: .red)
                }
                if let carbs = meal.carbsG {
                    MacroLabel(name: "C", value: carbs, color: .green)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

// MARK: - Empty State
struct EmptyMealsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "fork.knife")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(.gray)
            
            Text("No meals logged today")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("Start tracking by adding your first meal!")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    DailyReportView()
}
