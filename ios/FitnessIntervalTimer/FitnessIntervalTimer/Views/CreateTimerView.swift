import SwiftUI

struct CreateTimerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var timerManager: TimerManager
    
    let existingTimer: WorkoutTimer?
    
    @State private var timerName: String
    @State private var intervals: [Interval]
    @State private var showingAddInterval = false
    
    init(existingTimer: WorkoutTimer? = nil) {
        self.existingTimer = existingTimer
        _timerName = State(wrappedValue: existingTimer?.name ?? "")
        _intervals = State(wrappedValue: existingTimer?.intervals ?? [])
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                Form {
                    Section(header: Text("Timer Name").foregroundColor(.gray)) {
                        TextField("e.g., HIIT Workout, Morning Routine", text: $timerName)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.3))
                    
                    Section(header: HStack {
                        Text("Intervals (\(intervals.count))")
                            .foregroundColor(.gray)
                        Spacer()
                        Button(action: { showingAddInterval = true }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.orange)
                        }
                    }) {
                        if intervals.isEmpty {
                            Text("No intervals yet. Tap + to add.")
                                .foregroundColor(.gray)
                                .italic()
                        } else {
                            ForEach(Array(intervals.enumerated()), id: \.element.id) { index, interval in
                                IntervalRowSimple(interval: interval, index: index)
                            }
                            .onDelete { indexSet in
                                intervals.remove(atOffsets: indexSet)
                            }
                            .onMove { source, destination in
                                intervals.move(fromOffsets: source, toOffset: destination)
                            }
                        }
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.3))
                    
                    if !intervals.isEmpty {
                        Section {
                            HStack {
                                Text("Total Duration")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(formatTotalDuration())
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                            }
                        }
                        .listRowBackground(Color(.systemGray6).opacity(0.3))
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(existingTimer == nil ? "New Timer" : "Edit Timer")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTimer()
                    }
                    .foregroundColor(.orange)
                    .disabled(timerName.isEmpty || intervals.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddInterval) {
                AddIntervalToTimerView(intervals: $intervals)
            }
        }
    }
    
    private func saveTimer() {
        let timer = WorkoutTimer(
            id: existingTimer?.id ?? UUID(),
            name: timerName,
            intervals: intervals
        )
        
        if existingTimer != nil {
            timerManager.updateTimer(timer)
        } else {
            timerManager.addTimer(timer)
        }
        
        dismiss()
    }
    
    private func formatTotalDuration() -> String {
        let total = intervals.reduce(0) { $0 + $1.durationInSeconds }
        let minutes = total / 60
        let seconds = total % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        }
        return "\(seconds)s"
    }
}

struct IntervalRowSimple: View {
    let interval: Interval
    let index: Int
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: interval.type.icon)
                .foregroundColor(interval.type == .workout ? .green : .blue)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(interval.name)
                    .foregroundColor(.white)
                    .font(.body)
                
                Text(interval.formattedDuration)
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            
            Spacer()
            
            Text("#\(index + 1)")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }
}

struct AddIntervalToTimerView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var intervals: [Interval]
    
    @State private var name: String = ""
    @State private var minutes: Int = 1
    @State private var seconds: Int = 0
    @State private var type: IntervalType = .workout
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                Form {
                    Section(header: Text("Interval Type").foregroundColor(.gray)) {
                        Picker("Type", selection: $type) {
                            ForEach(IntervalType.allCases, id: \.self) { intervalType in
                                Image(systemName: intervalType.icon)
                                    .font(.title2)
                                    .tag(intervalType)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.3))
                    
                    Section(header: Text("Name").foregroundColor(.gray)) {
                        TextField("e.g., Push-ups, Rest", text: $name)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.3))
                    
                    Section(header: Text("Duration").foregroundColor(.gray)) {
                        HStack {
                            Text("Minutes")
                                .foregroundColor(.white)
                            Spacer()
                            Picker("Minutes", selection: $minutes) {
                                ForEach(0..<60) { min in
                                    Text("\(min)").tag(min)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 100, height: 120)
                            .clipped()
                        }
                        
                        HStack {
                            Text("Seconds")
                                .foregroundColor(.white)
                            Spacer()
                            Picker("Seconds", selection: $seconds) {
                                ForEach(0..<60) { sec in
                                    Text("\(sec)").tag(sec)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(width: 100, height: 120)
                            .clipped()
                        }
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.3))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add Interval")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.orange)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addInterval()
                    }
                    .foregroundColor(.orange)
                    .disabled(name.isEmpty || (minutes == 0 && seconds == 0))
                }
            }
        }
    }
    
    private func addInterval() {
        let totalSeconds = (minutes * 60) + seconds
        let interval = Interval(
            name: name,
            durationInSeconds: totalSeconds,
            type: type
        )
        intervals.append(interval)
        dismiss()
    }
}
