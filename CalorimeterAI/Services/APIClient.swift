//
//  APIClient.swift
//  CalorimeterAI
//
//  Network service for backend API communication
//

import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(Int, String?)
    case networkError(Error)
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message ?? "Unknown error")"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unauthorized:
            return "Unauthorized - check API key"
        }
    }
}

class APIClient {
    static let shared = APIClient()
    
    private let session: URLSession
    private let baseURL: String
    private let apiKey: String
    
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()
    
    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = Config.requestTimeout
        config.timeoutIntervalForResource = Config.requestTimeout * 2
        self.session = URLSession(configuration: config)
        self.baseURL = Config.baseURL
        self.apiKey = Config.apiKey
    }
    
    // MARK: - Generic Request
    
    private func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Encodable? = nil,
        queryItems: [URLQueryItem]? = nil
    ) async throws -> T {
        guard var urlComponents = URLComponents(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }
        
        urlComponents.queryItems = queryItems
        
        guard let url = urlComponents.url else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add API key if configured
        if !apiKey.isEmpty {
            request.setValue(apiKey, forHTTPHeaderField: "X-API-KEY")
        }
        
        if let body = body {
            request.httpBody = try encoder.encode(body)
        }
        
        if Config.debugLoggingEnabled {
            print("🌐 API Request: \(method) \(url)")
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.noData
            }
            
            if Config.debugLoggingEnabled {
                print("📡 API Response: \(httpResponse.statusCode)")
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                if httpResponse.statusCode == 401 {
                    throw APIError.unauthorized
                }
                let errorMessage = String(data: data, encoding: .utf8)
                throw APIError.serverError(httpResponse.statusCode, errorMessage)
            }
            
            do {
                let decoded = try decoder.decode(T.self, from: data)
                return decoded
            } catch {
                throw APIError.decodingError(error)
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Health Check
    
    func healthCheck() async throws -> HealthResponse {
        try await request(endpoint: Config.Endpoint.health)
    }
    
    // MARK: - Meal Parsing
    
    func parseMeal(text: String) async throws -> ParseResponse {
        struct Request: Codable {
            let text: String
        }
        return try await request(
            endpoint: Config.Endpoint.mealParse,
            method: "POST",
            body: Request(text: text)
        )
    }
    
    // MARK: - Meal Save
    
    func saveMeal(request: MealRequest) async throws -> SaveMealResponse {
        try await self.request(
            endpoint: Config.Endpoint.mealSave,
            method: "POST",
            body: request
        )
    }
    
    // MARK: - Get User Meals
    
    func getUserMeals(
        userId: Int64,
        offset: Int = 0,
        limit: Int = 100,
        startDate: Date? = nil,
        endDate: Date? = nil
    ) async throws -> [FoodEntry] {
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "offset", value: String(offset)),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        
        let isoFormatter = ISO8601DateFormatter()
        
        if let startDate = startDate {
            queryItems.append(URLQueryItem(
                name: "start_date",
                value: isoFormatter.string(from: startDate)
            ))
        }
        
        if let endDate = endDate {
            queryItems.append(URLQueryItem(
                name: "end_date",
                value: isoFormatter.string(from: endDate)
            ))
        }
        
        return try await request(
            endpoint: Config.Endpoint.userMeals(userId: userId),
            queryItems: queryItems
        )
    }
    
    // MARK: - Profile
    
    func getProfile(userId: Int64) async throws -> Profile {
        try await request(endpoint: Config.Endpoint.profile(userId: userId))
    }
    
    func saveProfile(profile: Profile) async throws -> Profile {
        try await request(
            endpoint: Config.Endpoint.profileSave,
            method: "POST",
            body: profile
        )
    }
    
    // MARK: - Multipart Upload
    
    func uploadAudio(
        audioData: Data,
        language: String? = nil
    ) async throws -> ParseResponse {
        guard let url = URL(string: baseURL + Config.Endpoint.speechAnalyze) else {
            throw APIError.invalidURL
        }
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if !apiKey.isEmpty {
            request.setValue(apiKey, forHTTPHeaderField: "X-API-KEY")
        }
        
        var body = Data()
        
        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.m4a\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add language if specified
        if let language = language {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"language\"\r\n\r\n".data(using: .utf8)!)
            body.append(language.data(using: .utf8)!)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError((response as? HTTPURLResponse)?.statusCode ?? 0, nil)
        }
        
        return try decoder.decode(ParseResponse.self, from: data)
    }
    
    func uploadPhoto(imageData: Data) async throws -> ParseResponse {
        guard let url = URL(string: baseURL + Config.Endpoint.receiptAnalyze) else {
            throw APIError.invalidURL
        }
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if !apiKey.isEmpty {
            request.setValue(apiKey, forHTTPHeaderField: "X-API-KEY")
        }
        
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError((response as? HTTPURLResponse)?.statusCode ?? 0, nil)
        }
        
        return try decoder.decode(ParseResponse.self, from: data)
    }
}
