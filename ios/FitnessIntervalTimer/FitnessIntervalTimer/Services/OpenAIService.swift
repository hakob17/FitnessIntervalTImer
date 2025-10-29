import Foundation

struct OpenAIService {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    func parseTimerCommand(_ text: String) async throws -> ParsedTimerData {
        let systemPrompt = """
        You are a fitness timer assistant. Parse user voice commands to create workout timers.
        Extract the timer name, and all intervals with their names, durations, and types (workout or rest).
        
        Return ONLY valid JSON in this exact format:
        {
            "timerName": "string",
            "intervals": [
                {
                    "name": "string",
                    "durationInSeconds": number,
                    "type": "workout" or "rest"
                }
            ]
        }
        
        Rules:
        - Convert all time expressions to seconds (e.g., "10 minutes" = 600, "30 seconds" = 30, "1 min" = 60)
        - If no timer name is given, create a descriptive one based on the intervals
        - Default to "workout" type unless explicitly mentioned as "rest", "break", or "recovery"
        - If user says "workout for X and rest for Y", create 2 intervals
        - If user says "repeat" or "X times", create multiple intervals
        
        Examples:
        Input: "Create a timer to workout for 10 seconds and rest for 30 seconds"
        Output: {"timerName": "Quick HIIT", "intervals": [{"name": "Workout", "durationInSeconds": 10, "type": "workout"}, {"name": "Rest", "durationInSeconds": 30, "type": "rest"}]}
        
        Input: "Make a 5 minute workout timer with 30 second rest"
        Output: {"timerName": "5 Minute Workout", "intervals": [{"name": "Workout", "durationInSeconds": 300, "type": "workout"}, {"name": "Rest", "durationInSeconds": 30, "type": "rest"}]}
        """
        
        let messages: [[String: String]] = [
            ["role": "system", "content": systemPrompt],
            ["role": "user", "content": text]
        ]
        
        let requestBody: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": messages,
            "temperature": 0.3,
            "max_tokens": 500
        ]
        
        guard let url = URL(string: baseURL) else {
            throw OpenAIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenAIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw OpenAIError.apiError(statusCode: httpResponse.statusCode)
        }
        
        let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        
        guard let content = openAIResponse.choices.first?.message.content else {
            throw OpenAIError.noContent
        }
        
        // Parse the JSON response from OpenAI
        guard let jsonData = content.data(using: .utf8) else {
            throw OpenAIError.invalidJSON
        }
        
        let parsedData = try JSONDecoder().decode(ParsedTimerData.self, from: jsonData)
        return parsedData
    }
}

// MARK: - Models

struct ParsedTimerData: Codable {
    let timerName: String
    let intervals: [ParsedInterval]
}

struct ParsedInterval: Codable {
    let name: String
    let durationInSeconds: Int
    let type: String
    
    func toInterval() -> Interval {
        let intervalType: IntervalType = type.lowercased() == "rest" ? .rest : .workout
        return Interval(
            name: name,
            durationInSeconds: durationInSeconds,
            type: intervalType
        )
    }
}

struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
    }
    
    struct Message: Codable {
        let content: String
    }
}

enum OpenAIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int)
    case noContent
    case invalidJSON
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .apiError(let code):
            return "API error with status code: \(code)"
        case .noContent:
            return "No content in response"
        case .invalidJSON:
            return "Could not parse timer data"
        }
    }
}
