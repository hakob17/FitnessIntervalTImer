import Foundation

enum IntervalType: String, Codable, CaseIterable {
    case workout = "Workout"
    case rest = "Rest"
    
    var color: String {
        switch self {
        case .workout: return "green"
        case .rest: return "blue"
        }
    }
    
    var icon: String {
        switch self {
        case .workout: return "figure.strengthtraining.traditional"
        case .rest: return "figure.mind.and.body"
        }
    }
}

struct Interval: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var durationInSeconds: Int
    var type: IntervalType
    
    init(id: UUID = UUID(), name: String, durationInSeconds: Int, type: IntervalType) {
        self.id = id
        self.name = name
        self.durationInSeconds = durationInSeconds
        self.type = type
    }
    
    var formattedDuration: String {
        let minutes = durationInSeconds / 60
        let seconds = durationInSeconds % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        }
        return "\(seconds)s"
    }
}
