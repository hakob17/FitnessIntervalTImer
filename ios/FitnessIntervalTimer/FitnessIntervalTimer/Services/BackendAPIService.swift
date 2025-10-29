import Foundation
import UIKit

/// Service to communicate with the backend API for secure OpenAI operations
/// Uses request signing - NO hardcoded secrets in app
class BackendAPIService {
    private let baseURL: String
    private let requestSigner = RequestSigningService.shared
    
    /// Initialize with your deployed backend URL
    /// - Parameter baseURL: Your Vercel backend URL (no trailing slash)
    init(baseURL: String = "https://backend-8rfzjhmrg-hakobs-projects-a5735686.vercel.app") {
        self.baseURL = baseURL
    }
    
    /// Parse a timer command using the backend API
    /// - Parameter text: Natural language timer description
    /// - Returns: Parsed timer data
    /// - Throws: Network or parsing errors
    func parseTimerCommand(_ text: String) async throws -> ParsedTimerData {
        guard let url = URL(string: "\(baseURL)/api/parse-timer") else {
            throw BackendAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30 // OpenAI can take 5-10 seconds
        
        // Create request body
        let body = ["text": text]
        let bodyData = try JSONEncoder().encode(body)
        request.httpBody = bodyData
        
        // Add security headers (NO hardcoded secrets!)
        let timestamp = String(Int(Date().timeIntervalSince1970))
        let signature = requestSigner.signRequest(requestData: bodyData, timestamp: timestamp)
        let deviceInfo = requestSigner.getDeviceInfo()
        
        // Headers for backend verification
        request.setValue(timestamp, forHTTPHeaderField: "X-Request-Timestamp")
        request.setValue(signature, forHTTPHeaderField: "X-Request-Signature")
        request.setValue(deviceInfo["platform"], forHTTPHeaderField: "X-Device-Platform")
        request.setValue(deviceInfo["bundleID"], forHTTPHeaderField: "X-Bundle-ID")
        request.setValue(deviceInfo["appVersion"], forHTTPHeaderField: "X-App-Version")
        request.setValue(deviceInfo["vendorID"], forHTTPHeaderField: "X-Vendor-ID")
        
        // Make the request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Check response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw BackendAPIError.invalidResponse
        }
        
        // Handle different status codes
        switch httpResponse.statusCode {
        case 200:
            // Success - parse the response
            return try JSONDecoder().decode(ParsedTimerData.self, from: data)
            
        case 400:
            // Bad request
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw BackendAPIError.badRequest(errorResponse.error)
            }
            throw BackendAPIError.badRequest("Invalid request")
            
        case 429:
            // Rate limited
            throw BackendAPIError.rateLimited
            
        case 500:
            // Server error
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw BackendAPIError.serverError(errorResponse.error)
            }
            throw BackendAPIError.serverError("Server error occurred")
            
        default:
            throw BackendAPIError.httpError(httpResponse.statusCode)
        }
    }
    
    /// Check if the backend is healthy
    /// - Returns: True if backend is responding
    func healthCheck() async -> Bool {
        guard let url = URL(string: "\(baseURL)/health") else {
            return false
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                return false
            }
            
            let health = try JSONDecoder().decode(HealthResponse.self, from: data)
            return health.status == "ok"
        } catch {
            print("Health check failed: \(error)")
            return false
        }
    }
}

// MARK: - Error Types

enum BackendAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case badRequest(String)
    case rateLimited
    case serverError(String)
    case httpError(Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid backend URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .badRequest(let message):
            return "Invalid request: \(message)"
        case .rateLimited:
            return "Too many requests. Please try again in a moment."
        case .serverError(let message):
            return "Server error: \(message)"
        case .httpError(let code):
            return "HTTP error: \(code)"
        }
    }
}

// MARK: - Response Models

struct ErrorResponse: Codable {
    let error: String
    let message: String?
}

struct HealthResponse: Codable {
    let status: String
    let message: String?
}
