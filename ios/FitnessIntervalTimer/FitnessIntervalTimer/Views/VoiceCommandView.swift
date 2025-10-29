import SwiftUI
import Combine

struct VoiceCommandView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var timerManager: TimerManager
    @StateObject private var speechService = SpeechRecognitionService()
    
    var onTimerCreated: ((WorkoutTimer) -> Void)?
    
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var parsedTimer: WorkoutTimer?
    @State private var showPreview = false
    
    // SECURITY: Using backend API for secure OpenAI access
    // Backend deployed at: https://backend-8rfzjhmrg-hakobs-projects-a5735686.vercel.app
    private let useBackendAPI = true
    private let backendAPI = BackendAPIService()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Spacer()
                    
                    // Microphone Animation
                    ZStack {
                        if speechService.isRecording {
                            Circle()
                                .fill(Color.orange.opacity(0.3))
                                .frame(width: 200, height: 200)
                                .scaleEffect(speechService.isRecording ? 1.2 : 1.0)
                                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: speechService.isRecording)
                        }
                        
                        Circle()
                            .fill(speechService.isRecording ? Color.orange : Color.gray.opacity(0.3))
                            .frame(width: 150, height: 150)
                        
                        Image(systemName: speechService.isRecording ? "mic.fill" : "mic.slash.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                    }
                    
                    // Status Text
                    VStack(spacing: 12) {
                        if isProcessing {
                            ProgressView()
                                .tint(.orange)
                            Text("Processing...")
                                .foregroundColor(.gray)
                        } else if speechService.isRecording {
                            Text("Listening...")
                                .font(.title2)
                                .foregroundColor(.orange)
                            
                            Text("Try: 'Create a timer to workout for 30 seconds and rest for 10 seconds'")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        } else {
                            Text("Tap to speak")
                                .font(.title2)
                                .foregroundColor(.gray)
                            
                            Text("Create timers with your voice")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    // Recognized Text
                    if !speechService.recognizedText.isEmpty {
                        ScrollView {
                            Text(speechService.recognizedText)
                                .font(.body)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color(.systemGray6).opacity(0.3))
                                .cornerRadius(12)
                                .padding(.horizontal)
                        }
                        .frame(maxHeight: 150)
                    }
                    
                    Spacer()
                    
                    // Record Button
                    Button(action: toggleRecording) {
                        Text(speechService.isRecording ? "Stop" : "Start Recording")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(speechService.isRecording ? Color.red : Color.orange)
                            .cornerRadius(25)
                    }
                    .disabled(isProcessing || !speechService.isAuthorized)
                    
                    if !speechService.isAuthorized {
                        Text("Please enable microphone access in Settings")
                            .font(.caption)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Voice Command")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        if speechService.isRecording {
                            speechService.stopRecording()
                        }
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage ?? "An error occurred")
            }
            .sheet(isPresented: $showPreview) {
                if let timer = parsedTimer {
                    TimerPreviewView(
                        workoutTimer: timer,
                        onSave: { savedTimer in
                            dismiss()
                            onTimerCreated?(savedTimer)
                        }
                    )
                }
            }
        }
    }
    
    private func toggleRecording() {
        if speechService.isRecording {
            speechService.stopRecording()
            processCommand()
        } else {
            do {
                try speechService.startRecording()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
    
    private func processCommand() {
        guard !speechService.recognizedText.isEmpty else { return }
        
        isProcessing = true
        
        Task {
            do {
                // Use backend API for secure OpenAI access
                let parsedData = try await backendAPI.parseTimerCommand(speechService.recognizedText)
                
                // Convert to WorkoutTimer
                let intervals = parsedData.intervals.map { $0.toInterval() }
                let timer = WorkoutTimer(
                    name: parsedData.timerName,
                    intervals: intervals
                )
                
                await MainActor.run {
                    self.parsedTimer = timer
                    self.isProcessing = false
                    self.showPreview = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    self.isProcessing = false
                }
            }
        }
    }
}

struct TimerPreviewView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var timerManager: TimerManager
    
    let workoutTimer: WorkoutTimer
    var onSave: ((WorkoutTimer) -> Void)?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Success Icon
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                        .padding(.top, 40)
                    
                    Text("Timer Created!")
                        .font(.title)
                        .foregroundColor(.white)
                    
                    // Timer Details
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Name:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(workoutTimer.name)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                        
                        HStack {
                            Text("Intervals:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text("\(workoutTimer.intervals.count)")
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                        
                        HStack {
                            Text("Total Duration:")
                                .foregroundColor(.gray)
                            Spacer()
                            Text(workoutTimer.formattedDuration)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6).opacity(0.3))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    
                    // Intervals List
                    List {
                        ForEach(Array(workoutTimer.intervals.enumerated()), id: \.element.id) { index, interval in
                            HStack {
                                Image(systemName: interval.type.icon)
                                    .foregroundColor(interval.type == .workout ? .green : .blue)
                                
                                VStack(alignment: .leading) {
                                    Text(interval.name)
                                        .foregroundColor(.white)
                                    Text(interval.formattedDuration)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                
                                Text("#\(index + 1)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .listRowBackground(Color(.systemGray6).opacity(0.3))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    
                    // Save Button
                    Button(action: saveTimer) {
                        Text("Save Timer")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.orange)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
        }
    }
    
    private func saveTimer() {
        timerManager.addTimer(workoutTimer)
        if let onSave = onSave {
            onSave(workoutTimer)
        }
        dismiss()
    }
}
