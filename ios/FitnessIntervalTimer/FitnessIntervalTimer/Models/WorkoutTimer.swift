import Foundation

struct WorkoutTimer: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var intervals: [Interval]
    
    init(id: UUID = UUID(), name: String, intervals: [Interval] = []) {
        self.id = id
        self.name = name
        self.intervals = intervals
    }
    
    var totalDuration: Int {
        intervals.reduce(0) { $0 + $1.durationInSeconds }
    }
    
    var formattedDuration: String {
        let minutes = totalDuration / 60
        let seconds = totalDuration % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        }
        return "\(seconds)s"
    }
}
