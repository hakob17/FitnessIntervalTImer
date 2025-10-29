import SwiftUI

struct TimerDetailView: View {
    @EnvironmentObject var timerManager: TimerManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.editMode) var editMode
    
    let workoutTimer: WorkoutTimer
    
    @State private var showingEdit = false
    @State private var showingTimer = false
    @State private var showingDeleteAlert = false
    @State private var showingVolumeControl = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Summary Card
                VStack(spacing: 20) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total Duration")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text(workoutTimer.formattedDuration)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Intervals")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text("\(workoutTimer.intervals.count)")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    Button(action: {
                        timerManager.setCurrentTimer(workoutTimer)
                        showingTimer = true
                    }) {
                        Text("Start Workout")
                            .font(.system(size: 18))
                            .foregroundColor(.green)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.green.opacity(0.3))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    // Sound Settings Button
                    Button(action: { showingVolumeControl.toggle() }) {
                        HStack {
                            Image(systemName: "speaker.wave.3.fill")
                            Text("Sound Settings")
                        }
                        .font(.system(size: 16))
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Color.orange.opacity(0.2))
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 20)
                
                // Intervals List
                List {
                    ForEach(Array(workoutTimer.intervals.enumerated()), id: \.element.id) { index, interval in
                        IntervalDetailRow(interval: interval, index: index)
                            .listRowBackground(Color(.systemGray6).opacity(0.3))
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle(workoutTimer.name)
        .navigationBarTitleDisplayMode(.large)
        .preferredColorScheme(.dark)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEdit = true }) {
                        Label("Edit Timer", systemImage: "pencil")
                    }
                    
                    Button(role: .destructive, action: { showingDeleteAlert = true }) {
                        Label("Delete Timer", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.orange)
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            CreateTimerView(existingTimer: workoutTimer)
        }
        .fullScreenCover(isPresented: $showingTimer) {
            TimerView()
        }
        .alert("Delete Timer?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let index = timerManager.workoutTimers.firstIndex(where: { $0.id == workoutTimer.id }) {
                    timerManager.deleteTimer(at: index)
                    dismiss()
                }
            }
        } message: {
            Text("This will permanently delete '\(workoutTimer.name)' and all its intervals.")
        }
        .sheet(isPresented: $showingVolumeControl) {
            SoundSettingsView()
        }
    }
}

struct IntervalDetailRow: View {
    let interval: Interval
    let index: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(interval.type == .workout ? Color.green.opacity(0.2) : Color.blue.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: interval.type.icon)
                    .foregroundColor(interval.type == .workout ? .green : .blue)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(interval.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 4) {
                    Text(interval.type.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text(interval.formattedDuration)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Text("#\(index + 1)")
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(.systemGray5).opacity(0.3))
                .cornerRadius(8)
        }
        .padding(.vertical, 8)
    }
}
