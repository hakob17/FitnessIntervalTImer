import SwiftUI

struct SoundSettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var timerManager: TimerManager
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Volume Control Section
                    VStack(spacing: 20) {
                        HStack {
                            Image(systemName: "speaker.fill")
                                .font(.title2)
                                .foregroundColor(.gray)
                            
                            Slider(value: $timerManager.soundVolume, in: 0...1)
                                .accentColor(.orange)
                            
                            Image(systemName: "speaker.wave.3.fill")
                                .font(.title2)
                                .foregroundColor(.orange)
                        }
                        .padding()
                        .background(Color(.systemGray6).opacity(0.3))
                        .cornerRadius(12)
                        
                        Text("Volume: \(Int(timerManager.soundVolume * 100))%")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // Test Sounds Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Test Sounds")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        VStack(spacing: 12) {
                            SoundTestButton(
                                title: "Countdown Beep",
                                description: "Plays during last 5 seconds",
                                icon: "5.circle.fill",
                                color: .blue
                            ) {
                                testCountdownBeep()
                            }
                            
                            SoundTestButton(
                                title: "Interval Complete",
                                description: "Plays when interval ends",
                                icon: "checkmark.circle.fill",
                                color: .green
                            ) {
                                testLongBeep()
                            }
                            
                            SoundTestButton(
                                title: "Workout Complete",
                                description: "Plays when all intervals finish",
                                icon: "star.circle.fill",
                                color: .orange
                            ) {
                                testCompletionSound()
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer()
                    
                    // Info Text
                    Text("Adjust the volume slider above to control sound alerts during your workout")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                }
            }
            .navigationTitle("Sound Settings")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
            }
        }
    }
    
    private func testCountdownBeep() {
        let soundGenerator = SoundGenerator()
        soundGenerator.playBeep(frequency: 1000, duration: 0.15, volume: timerManager.soundVolume)
    }
    
    private func testLongBeep() {
        let soundGenerator = SoundGenerator()
        soundGenerator.playLongBeep(frequency: 1200, duration: 0.4, volume: timerManager.soundVolume)
    }
    
    private func testCompletionSound() {
        let soundGenerator = SoundGenerator()
        soundGenerator.playCompletionSound(volume: timerManager.soundVolume)
    }
}

struct SoundTestButton: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 44, height: 44)
                    .background(color.opacity(0.2))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
            }
            .padding()
            .background(Color(.systemGray6).opacity(0.3))
            .cornerRadius(12)
        }
    }
}
