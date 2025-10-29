import Foundation
import SwiftUI
import Combine
import AVFoundation
import UIKit

class TimerManager: ObservableObject {
    @Published var workoutTimers: [WorkoutTimer] = []
    @Published var currentTimer: WorkoutTimer?
    @Published var currentIntervalIndex: Int = 0
    @Published var remainingSeconds: Int = 0
    @Published var isRunning: Bool = false
    @Published var isPaused: Bool = false
    @Published var soundVolume: Float = 0.8 {
        didSet {
            UserDefaults.standard.set(soundVolume, forKey: soundVolumeKey)
        }
    }
    
    private var timer: Timer?
    private var audioPlayer: AVAudioPlayer?
    private let soundGenerator = SoundGenerator()
    private let userDefaultsKey = "savedWorkoutTimers"
    private let soundVolumeKey = "soundVolume"
    
    var intervals: [Interval] {
        currentTimer?.intervals ?? []
    }
    
    var currentInterval: Interval? {
        guard !intervals.isEmpty && currentIntervalIndex < intervals.count else {
            return nil
        }
        return intervals[currentIntervalIndex]
    }
    
    var totalDuration: Int {
        intervals.reduce(0) { $0 + $1.durationInSeconds }
    }
    
    var progress: Double {
        guard let current = currentInterval else { return 0 }
        return Double(current.durationInSeconds - remainingSeconds) / Double(current.durationInSeconds)
    }
    
    init() {
        loadTimers()
        loadVolume()
        setupAudioSession()
    }
    
    // MARK: - Timer Management
    
    func addTimer(_ workoutTimer: WorkoutTimer) {
        workoutTimers.append(workoutTimer)
        saveTimers()
    }
    
    func updateTimer(_ workoutTimer: WorkoutTimer) {
        if let index = workoutTimers.firstIndex(where: { $0.id == workoutTimer.id }) {
            workoutTimers[index] = workoutTimer
            saveTimers()
        }
    }
    
    func deleteTimer(at index: Int) {
        guard index < workoutTimers.count else { return }
        workoutTimers.remove(at: index)
        saveTimers()
    }
    
    func setCurrentTimer(_ workoutTimer: WorkoutTimer) {
        currentTimer = workoutTimer
    }
    
    // MARK: - Timer Control
    
    func startTimer() {
        guard !intervals.isEmpty else { return }
        
        isRunning = true
        isPaused = false
        
        if remainingSeconds == 0 {
            currentIntervalIndex = 0
            remainingSeconds = intervals[currentIntervalIndex].durationInSeconds
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.timerTick()
        }
    }
    
    func pauseTimer() {
        isPaused = true
        timer?.invalidate()
        timer = nil
    }
    
    func resumeTimer() {
        isPaused = false
        startTimer()
    }
    
    func stopTimer() {
        isRunning = false
        isPaused = false
        timer?.invalidate()
        timer = nil
        currentIntervalIndex = 0
        remainingSeconds = 0
    }
    
    private func timerTick() {
        guard remainingSeconds > 0 else {
            nextInterval()
            return
        }
        
        remainingSeconds -= 1
        
        // Play countdown sounds for last 5 seconds
        if remainingSeconds <= 5 && remainingSeconds > 0 {
            playCountdownBeep()
            vibrate()
        } else if remainingSeconds == 0 {
            playLongBeep()
            vibrate()
        }
    }
    
    private func nextInterval() {
        playBeep()
        vibrate()
        
        if currentIntervalIndex < intervals.count - 1 {
            currentIntervalIndex += 1
            remainingSeconds = intervals[currentIntervalIndex].durationInSeconds
        } else {
            // All intervals completed
            stopTimer()
            playCompletionSound()
        }
    }
    
    // MARK: - Persistence
    
    private func saveTimers() {
        if let encoded = try? JSONEncoder().encode(workoutTimers) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadTimers() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([WorkoutTimer].self, from: data) {
            workoutTimers = decoded
        }
    }
    
    private func loadVolume() {
        if UserDefaults.standard.object(forKey: soundVolumeKey) != nil {
            soundVolume = UserDefaults.standard.float(forKey: soundVolumeKey)
        } else {
            soundVolume = 0.8 // Default volume
        }
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
    }
    
    // MARK: - Audio & Haptics
    
    private func playBeep() {
        soundGenerator.playBeep(frequency: 800, duration: 0.1, volume: soundVolume)
    }
    
    private func playCountdownBeep() {
        soundGenerator.playBeep(frequency: 1000, duration: 0.15, volume: soundVolume)
    }
    
    private func playLongBeep() {
        soundGenerator.playLongBeep(frequency: 1200, duration: 0.4, volume: soundVolume)
    }
    
    private func playCompletionSound() {
        soundGenerator.playCompletionSound(volume: soundVolume)
    }
    
    private func vibrate() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
    
    // MARK: - Volume Control
    
    func setSoundVolume(_ volume: Float) {
        soundVolume = min(max(volume, 0.0), 1.0)
    }
}
