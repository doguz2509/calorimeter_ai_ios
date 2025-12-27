//
//  MealConfirmationView.swift
//  CalorimeterAI
//
//  Meal preview and confirmation screen
//

import SwiftUI

struct MealConfirmationView: View {
    let parseResponse: ParseResponse
    @ObservedObject var viewModel: MealInputViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var isSaving = false
    private let draftId = UUID().uuidString
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Original Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Original Input")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text(parseResponse.inputText)
                            .font(.body)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                    
                    // Parsed Items
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Parsed Items")
                            .font(.headline)
                        
                        ForEach(parseResponse.items) { item in
                            MealItemRow(item: item)
                        }
                    }
                    
                    // Totals
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Totals")
                            .font(.headline)
                        
                        TotalsMacroView(total: parseResponse.total)
                    }
                    
                    // Action Buttons
                    HStack(spacing: 15) {
                        Button(action: {
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Cancel")
                                .font(.headline)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                        }
                        
                        Button(action: saveMeal) {
                            HStack {
                                if isSaving {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                }
                                Text(isSaving ? "Saving..." : "Save Meal")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.green)
                            .cornerRadius(10)
                        }
                        .disabled(isSaving)
                    }
                }
                .padding()
            }
            .navigationTitle("Confirm Meal")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func saveMeal() {
        isSaving = true
        Task {
            let success = await viewModel.saveMeal(draftId: draftId)
            isSaving = false
            if success {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}

// MARK: - Meal Item Row
struct MealItemRow: View {
    let item: MealItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.headline)
                    
                    if let category = item.category {
                        Text(category)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    if let amount = item.amount {
                        Text("\(String(format: "%.1f", amount.value)) \(amount.unit)")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                if let kcal = item.kcal {
                    Text("\(Int(kcal)) kcal")
                        .font(.headline)
                        .foregroundColor(.orange)
                }
            }
            
            // Macros
            if item.proteinG != nil || item.fatG != nil || item.carbsG != nil {
                HStack(spacing: 15) {
                    if let protein = item.proteinG {
                        MacroLabel(name: "P", value: protein, color: .blue)
                    }
                    if let fat = item.fatG {
                        MacroLabel(name: "F", value: fat, color: .red)
                    }
                    if let carbs = item.carbsG {
                        MacroLabel(name: "C", value: carbs, color: .green)
                    }
                }
            }
            
            // Confidence indicator
            if let confidence = item.confidence {
                HStack(spacing: 5) {
                    Image(systemName: confidenceIcon(confidence))
                        .foregroundColor(confidenceColor(confidence))
                    Text("\(Int(confidence * 100))% confident")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func confidenceIcon(_ confidence: Double) -> String {
        if confidence >= 0.8 { return "checkmark.circle.fill" }
        if confidence >= 0.5 { return "checkmark.circle" }
        return "questionmark.circle"
    }
    
    private func confidenceColor(_ confidence: Double) -> Color {
        if confidence >= 0.8 { return .green }
        if confidence >= 0.5 { return .orange }
        return .red
    }
}

// MARK: - Macro Label
struct MacroLabel: View {
    let name: String
    let value: Double
    let color: Color
    
    var body: some View {
        HStack(spacing: 3) {
            Text(name)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(String(format: "%.1fg", value))
                .font(.caption2)
                .foregroundColor(.gray)
        }
    }
}

// MARK: - Totals Macro View
struct TotalsMacroView: View {
    let total: MealTotal
    
    var body: some View {
        VStack(spacing: 15) {
            // Calories (prominent)
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                Text("Total Calories")
                    .font(.headline)
                Spacer()
                Text("\(Int(total.kcal)) kcal")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
            }
            
            Divider()
            
            // Macros Grid
            HStack(spacing: 20) {
                MacroBox(
                    label: "Protein",
                    value: total.proteinG,
                    color: .blue,
                    icon: "p.circle.fill"
                )
                
                MacroBox(
                    label: "Fat",
                    value: total.fatG,
                    color: .red,
                    icon: "f.circle.fill"
                )
                
                MacroBox(
                    label: "Carbs",
                    value: total.carbsG,
                    color: .green,
                    icon: "c.circle.fill"
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// MARK: - Macro Box
struct MacroBox: View {
    let label: String
    let value: Double
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(String(format: "%.1fg", value))
                .font(.headline)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    MealConfirmationView(
        parseResponse: ParseResponse(
            type: "meal_parse",
            inputText: "2 eggs with butter, toast",
            items: [
                MealItem(
                    name: "Eggs",
                    category: "protein",
                    amount: Amount(value: 2, unit: "piece"),
                    estimatedMassG: 100,
                    kcal: 155,
                    proteinG: 13,
                    fatG: 11,
                    carbsG: 1.1,
                    confidence: 0.9
                )
            ],
            total: MealTotal(kcal: 450, proteinG: 20, fatG: 22, carbsG: 35)
        ),
        viewModel: MealInputViewModel()
    )
}
