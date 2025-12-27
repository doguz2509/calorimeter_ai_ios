//
//  Models.swift
//  CalorimeterAI
//
//  Data models matching backend API
//

import Foundation

// MARK: - Amount
struct Amount: Codable, Equatable {
    let value: Double
    let unit: String
}

// MARK: - MealItem
struct MealItem: Codable, Identifiable, Equatable {
    let id = UUID()
    let name: String
    let category: String?
    let amount: Amount?
    let estimatedMassG: Double?
    let kcal: Double?
    let proteinG: Double?
    let fatG: Double?
    let carbsG: Double?
    let confidence: Double?
    
    enum CodingKeys: String, CodingKey {
        case name, category, amount
        case estimatedMassG = "estimated_mass_g"
        case kcal
        case proteinG = "protein_g"
        case fatG = "fat_g"
        case carbsG = "carbs_g"
        case confidence
    }
}

// MARK: - MealTotal
struct MealTotal: Codable, Equatable {
    let kcal: Double
    let proteinG: Double
    let fatG: Double
    let carbsG: Double
    
    enum CodingKeys: String, CodingKey {
        case kcal
        case proteinG = "protein_g"
        case fatG = "fat_g"
        case carbsG = "carbs_g"
    }
}

// MARK: - ParseResponse
struct ParseResponse: Codable {
    let type: String
    let inputText: String
    let items: [MealItem]
    let total: MealTotal
    
    enum CodingKeys: String, CodingKey {
        case type
        case inputText = "input_text"
        case items, total
    }
}

// MARK: - MealRequest
struct MealRequest: Codable {
    let userId: Int64?
    let chatId: Int64?
    let source: String?
    let inputText: String?
    let parsed: [String: AnyCodable]?
    let metadata: [String: AnyCodable]?
    let draftId: String?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case chatId = "chat_id"
        case source
        case inputText = "input_text"
        case parsed, metadata
        case draftId = "draft_id"
    }
}

// MARK: - FoodEntry (saved meal)
struct FoodEntry: Codable, Identifiable {
    let id: Int
    let userId: Int64?
    let chatId: Int64?
    let inputText: String?
    let calories: Double?
    let proteinG: Double?
    let fatG: Double?
    let carbsG: Double?
    let parsed: [String: AnyCodable]?
    let source: String?
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case chatId = "chat_id"
        case inputText = "input_text"
        case calories
        case proteinG = "protein_g"
        case fatG = "fat_g"
        case carbsG = "carbs_g"
        case parsed, source
        case createdAt = "created_at"
    }
}

// MARK: - Profile
struct Profile: Codable {
    let userId: Int64
    let sex: String?
    let birthday: String?  // YYYY-MM-DD format
    let weightKg: Double?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case sex, birthday
        case weightKg = "weight_kg"
    }
}

// MARK: - SaveMealResponse
struct SaveMealResponse: Codable {
    let id: Int
    let message: String?
}

// MARK: - Health Response
struct HealthResponse: Codable {
    let status: String
}

// MARK: - AnyCodable for JSON handling
struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            value = NSNull()
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case let array as [Any]:
            try container.encode(array.map { AnyCodable($0) })
        case let dictionary as [String: Any]:
            try container.encode(dictionary.mapValues { AnyCodable($0) })
        default:
            try container.encodeNil()
        }
    }
}
