import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 1
    
    var body: some View {
        TabView(selection: $selectedTab) {
            StopwatchView()
                .tabItem {
                    Image(systemName: "stopwatch.fill")
                    Text("Stopwatch")
                }
                .tag(0)
            
            TimersMainView()
                .tabItem {
                    Image(systemName: "timer")
                    Text("Timers")
                }
                .tag(1)
        }
        .accentColor(.orange)
    }
}
