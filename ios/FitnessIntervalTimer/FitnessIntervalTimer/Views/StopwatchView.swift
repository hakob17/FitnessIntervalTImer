import SwiftUI
import Combine

struct StopwatchView: View {
    @StateObject private var stopwatch = StopwatchManager()
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Time Display
                Text(stopwatch.formattedTime)
                    .font(.system(size: 80, weight: .thin, design: .default))
                    .foregroundColor(.white)
                    .monospacedDigit()
                
                Spacer()
                
                // Control Buttons
                HStack(spacing: 80) {
                    // Left Button (Reset/Lap)
                    Button(action: {
                        if stopwatch.isRunning {
                            stopwatch.recordLap()
                        } else {
                            stopwatch.reset()
                        }
                    }) {
                        Text(stopwatch.isRunning ? "Lap" : "Reset")
                            .font(.system(size: 18))
                            .foregroundColor(.white)
                            .frame(width: 90, height: 90)
                            .background(Color(.darkGray))
                            .clipShape(Circle())
                    }
                    .disabled(!stopwatch.isRunning && stopwatch.elapsedTime == 0)
                    
                    // Right Button (Start/Stop)
                    Button(action: {
                        if stopwatch.isRunning {
                            stopwatch.stop()
                        } else {
                            stopwatch.start()
                        }
                    }) {
                        Text(stopwatch.isRunning ? "Stop" : "Start")
                            .font(.system(size: 18))
                            .foregroundColor(stopwatch.isRunning ? .red : .green)
                            .frame(width: 90, height: 90)
                            .background(stopwatch.isRunning ? Color.red.opacity(0.3) : Color.green.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
                .padding(.bottom, 60)
                
                // Laps List
                if !stopwatch.laps.isEmpty {
                    List {
                        ForEach(Array(stopwatch.laps.enumerated().reversed()), id: \.offset) { index, lap in
                            HStack {
                                Text("Lap \(stopwatch.laps.count - index)")
                                    .foregroundColor(.white)
                                Spacer()
                                Text(formatTime(lap))
                                    .foregroundColor(.white)
                                    .monospacedDigit()
                            }
                            .listRowBackground(Color.black)
                        }
                    }
                    .listStyle(.plain)
                    .frame(height: 200)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let milliseconds = Int((time.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
}

class StopwatchManager: ObservableObject {
    @Published var elapsedTime: TimeInterval = 0
    @Published var isRunning = false
    @Published var laps: [TimeInterval] = []
    
    private var timer: Timer?
    private var startTime: Date?
    private var accumulatedTime: TimeInterval = 0
    
    var formattedTime: String {
        let minutes = Int(elapsedTime) / 60
        let seconds = Int(elapsedTime) % 60
        let milliseconds = Int((elapsedTime.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
    
    func start() {
        isRunning = true
        startTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.startTime else { return }
            self.elapsedTime = self.accumulatedTime + Date().timeIntervalSince(startTime)
        }
    }
    
    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        accumulatedTime = elapsedTime
    }
    
    func reset() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        elapsedTime = 0
        accumulatedTime = 0
        startTime = nil
        laps.removeAll()
    }
    
    func recordLap() {
        laps.append(elapsedTime)
    }
}
