import SwiftUI
import Combine

struct TimersMainView: View {
    @EnvironmentObject var timerManager: TimerManager
    @State private var showingCreateTimer = false
    @State private var showingVoiceCommand = false
    @State private var editMode: EditMode = .inactive
    @State private var navigateToTimer: WorkoutTimer?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    if timerManager.workoutTimers.isEmpty {
                        EmptyTimersView(showingCreateTimer: $showingCreateTimer, showingVoiceCommand: $showingVoiceCommand)
                    } else {
                        SavedTimersList(showingCreateTimer: $showingCreateTimer, editMode: $editMode)
                    }
                }
            }
            .navigationTitle("Timers")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !timerManager.workoutTimers.isEmpty {
                        EditButton()
                            .foregroundColor(.orange)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: { showingVoiceCommand = true }) {
                            Image(systemName: "mic.fill")
                                .foregroundColor(.orange)
                        }
                        
                        Button(action: { showingCreateTimer = true }) {
                            Image(systemName: "plus")
                                .foregroundColor(.orange)
                        }
                    }
                }
            }
            .environment(\.editMode, $editMode)
            .sheet(isPresented: $showingCreateTimer) {
                CreateTimerView()
            }
            .sheet(isPresented: $showingVoiceCommand) {
                VoiceCommandView(onTimerCreated: { timer in
                    navigateToTimer = timer
                })
            }
            .background(
                NavigationLink(
                    destination: navigateToTimer.map { TimerDetailView(workoutTimer: $0) },
                    isActive: Binding(
                        get: { navigateToTimer != nil },
                        set: { if !$0 { navigateToTimer = nil } }
                    )
                ) {
                    EmptyView()
                }
                .hidden()
            )
        }
    }
}

struct EmptyTimersView: View {
    @Binding var showingCreateTimer: Bool
    @Binding var showingVoiceCommand: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Image(systemName: "timer")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No Timers")
                .font(.title2)
                .foregroundColor(.white)
            
            Text("Create a timer with custom intervals")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            HStack(spacing: 40) {
                VStack(spacing: 12) {
                    Button(action: { showingVoiceCommand = true }) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .frame(width: 90, height: 90)
                            .background(Color.orange.opacity(0.3))
                            .clipShape(Circle())
                    }
                    Text("Voice")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                VStack(spacing: 12) {
                    Button(action: { showingCreateTimer = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 30))
                            .foregroundColor(.white)
                            .frame(width: 90, height: 90)
                            .background(Color.green.opacity(0.3))
                            .clipShape(Circle())
                    }
                    Text("Manual")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.bottom, 60)
            
            Spacer()
        }
    }
}

struct SavedTimersList: View {
    @EnvironmentObject var timerManager: TimerManager
    @Binding var showingCreateTimer: Bool
    @Binding var editMode: EditMode
    
    var body: some View {
        List {
            ForEach(Array(timerManager.workoutTimers.enumerated()), id: \.element.id) { index, timer in
                NavigationLink(destination: TimerDetailView(workoutTimer: timer)) {
                    TimerRowView(workoutTimer: timer)
                }
                .listRowBackground(Color(.systemGray6).opacity(0.3))
            }
            .onDelete { indexSet in
                indexSet.forEach { timerManager.deleteTimer(at: $0) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}

struct TimerRowView: View {
    let workoutTimer: WorkoutTimer
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "timer")
                    .foregroundColor(.orange)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(workoutTimer.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 4) {
                    Text("\(workoutTimer.intervals.count) intervals")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text(workoutTimer.formattedDuration)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.caption)
        }
        .padding(.vertical, 8)
    }
}
