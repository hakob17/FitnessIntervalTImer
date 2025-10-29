import SwiftUI

struct TimerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var timerManager: TimerManager
    @State private var showingExitAlert = false
    @State private var showingVolumeControl = false
    
    var body: some View {
        ZStack {
            // Background color based on interval type
            (timerManager.currentInterval?.type == .workout ? Color.green : Color.blue)
                .opacity(0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header - Fixed at top
                HStack {
                    Button(action: { showingExitAlert = true }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    Text("Interval \(timerManager.currentIntervalIndex + 1)/\(timerManager.intervals.count)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Button(action: { showingVolumeControl.toggle() }) {
                        Image(systemName: timerManager.soundVolume > 0.5 ? "speaker.wave.3.fill" : (timerManager.soundVolume > 0 ? "speaker.wave.2.fill" : "speaker.fill"))
                            .font(.title2)
                            .foregroundColor(.primary)
                    }
                }
                .padding()
                
                // Main Content - Scrollable
                ScrollView {
                    VStack(spacing: 32) {
                        Spacer()
                            .frame(height: 20)
                        
                        // Current Interval Info
                        if let current = timerManager.currentInterval {
                            VStack(spacing: 16) {
                                Image(systemName: current.type.icon)
                                    .font(.system(size: 80))
                                    .foregroundColor(current.type == .workout ? .green : .blue)
                                
                                Text(current.name)
                                    .font(.title)
                                    .fontWeight(.bold)
                                
                                Text(current.type.rawValue)
                                    .font(.title3)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        // Timer Display
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                                .frame(width: 280, height: 280)
                            
                            Circle()
                                .trim(from: 0, to: timerManager.progress)
                                .stroke(
                                    timerManager.currentInterval?.type == .workout ? Color.green : Color.blue,
                                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                                )
                                .frame(width: 280, height: 280)
                                .rotationEffect(.degrees(-90))
                                .animation(.linear(duration: 1), value: timerManager.progress)
                            
                            Text(formatTime(timerManager.remainingSeconds))
                                .font(.system(size: 64, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }
                        
                        // Controls
                        HStack(spacing: 32) {
                            if !timerManager.isRunning {
                                Button(action: { timerManager.startTimer() }) {
                                    Image(systemName: "play.fill")
                                        .font(.title)
                                        .foregroundColor(.white)
                                        .frame(width: 70, height: 70)
                                        .background(Color.orange)
                                        .clipShape(Circle())
                                }
                            } else if timerManager.isPaused {
                                Button(action: { timerManager.resumeTimer() }) {
                                    Image(systemName: "play.fill")
                                        .font(.title)
                                        .foregroundColor(.white)
                                        .frame(width: 70, height: 70)
                                        .background(Color.orange)
                                        .clipShape(Circle())
                                }
                            } else {
                                Button(action: { timerManager.pauseTimer() }) {
                                    Image(systemName: "pause.fill")
                                        .font(.title)
                                        .foregroundColor(.white)
                                        .frame(width: 70, height: 70)
                                        .background(Color.orange)
                                        .clipShape(Circle())
                                }
                            }
                            
                            Button(action: {
                                timerManager.stopTimer()
                                dismiss()
                            }) {
                                Image(systemName: "stop.fill")
                                    .font(.title)
                                    .foregroundColor(.white)
                                    .frame(width: 70, height: 70)
                                    .background(Color.red)
                                    .clipShape(Circle())
                            }
                        }
                        
                        // Next Intervals Preview - Scrollable
                        if timerManager.currentIntervalIndex < timerManager.intervals.count - 1 {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Up Next")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal)
                                
                                VStack(spacing: 8) {
                                    ForEach(timerManager.intervals[(timerManager.currentIntervalIndex + 1)...]) { interval in
                                        HStack {
                                            Image(systemName: interval.type.icon)
                                                .foregroundColor(interval.type == .workout ? .green : .blue)
                                            Text(interval.name)
                                            Spacer()
                                            Text(interval.formattedDuration)
                                                .foregroundColor(.secondary)
                                        }
                                        .font(.subheadline)
                                        .padding(.vertical, 8)
                                        .padding(.horizontal)
                                        .background(Color(.systemGray6))
                                        .cornerRadius(8)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .padding(.top, 20)
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            
            // Volume Control Overlay
            if showingVolumeControl {
                VStack {
                    VolumeControlView(volume: $timerManager.soundVolume, isShowing: $showingVolumeControl)
                        .padding()
                        .background(Color(.systemBackground).opacity(0.95))
                        .cornerRadius(16)
                        .shadow(radius: 20)
                        .padding()
                    
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(), value: showingVolumeControl)
            }
        }
        .alert("Exit Workout?", isPresented: $showingExitAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Exit", role: .destructive) {
                timerManager.stopTimer()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to stop the workout?")
        }
        .onAppear {
            if !timerManager.isRunning {
                timerManager.startTimer()
            }
        }
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

struct VolumeControlView: View {
    @Binding var volume: Float
    @Binding var isShowing: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Sound Volume")
                    .font(.headline)
                
                Spacer()
                
                Button(action: { isShowing = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
            
            HStack(spacing: 16) {
                Image(systemName: "speaker.fill")
                    .foregroundColor(.gray)
                
                Slider(value: $volume, in: 0...1)
                    .accentColor(.orange)
                
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.orange)
            }
            
            Text("\(Int(volume * 100))%")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
