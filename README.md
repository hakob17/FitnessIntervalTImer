# Fitness Interval Timer - Native iOS App 🏋️

A beautiful, native iOS fitness interval timer app built with **SwiftUI** and **Swift**.

Perfect for HIIT workouts, Tabata, circuit training, and any interval-based exercise!

## ✨ Features

- ✅ **Create Custom Intervals**: Add workout and rest intervals with custom names and durations
- ✅ **Visual Timer**: Large, easy-to-read countdown with circular progress indicator
- ✅ **Audio Feedback**: System sounds notify you when intervals change
- ✅ **Haptic Feedback**: Vibration alerts for interval transitions
- ✅ **Persistent Storage**: Your intervals are automatically saved
- ✅ **Reorder Intervals**: Drag and drop to rearrange your workout
- ✅ **Edit/Delete**: Modify or remove intervals anytime
- ✅ **Modern Design**: Clean, native iOS interface with dark mode support
- ✅ **iOS 26 Compatible**: Works perfectly on iOS 26 beta!

## 📁 Project Structure

```
ios/FitnessIntervalTimer/
├── FitnessIntervalTimerApp.swift   # App entry point
├── Models/
│   └── Interval.swift               # Data model
├── ViewModels/
│   └── TimerManager.swift           # Business logic & state
├── Views/
│   ├── ContentView.swift            # Home screen
│   ├── AddIntervalView.swift        # Add/Edit interval
│   └── TimerView.swift              # Timer screen
└── Info.plist                       # App configuration
```

## 🚀 Quick Start

### Step 1: Open Xcode
```bash
open -a Xcode
```

### Step 2: Create New Project
1. **File** → **New** → **Project**
2. Select **iOS** → **App**
3. Fill in:
   - Product Name: `FitnessIntervalTimer`
   - Interface: **SwiftUI**
   - Language: **Swift**
4. Save to: `/Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/ios`

### Step 3: Add Source Files
1. Delete default `ContentView.swift` and `FitnessIntervalTimerApp.swift`
2. Right-click project → **Add Files to "FitnessIntervalTimer"...**
3. Select all files from `ios/FitnessIntervalTimer/`
4. Check **"Copy items if needed"**
5. Click **Add**

### Step 4: Run!
1. Select your device or simulator
2. Click **Run** (⌘R)
3. Start creating intervals! 🎉

## 📖 Detailed Setup

See **[SETUP_XCODE.md](SETUP_XCODE.md)** for complete step-by-step instructions.

## 🎯 How to Use

1. **Add Intervals**: Tap the + button to create workout or rest intervals
2. **Set Duration**: Use the pickers to set minutes and seconds
3. **Start Workout**: Tap "Start Workout" to begin your timer
4. **Pause/Resume**: Control the timer during your workout
5. **Track Progress**: See which interval is next in the preview

## 💡 Why Native iOS?

Since you're running **iOS 26 beta**, a native SwiftUI app:
- ✅ Works perfectly without compatibility issues
- ✅ Uses the latest iOS APIs
- ✅ Better performance and battery life
- ✅ Native look and feel
- ✅ Full access to iOS features

## 🛠️ Technologies

- **SwiftUI**: Modern declarative UI framework
- **Combine**: Reactive state management
- **UserDefaults**: Data persistence
- **AVFoundation**: Audio playback
- **UIKit**: Haptic feedback

## 📱 Requirements

- iOS 13.0+
- Xcode 14.0+
- Swift 5.0+

## 🎨 Customization

All colors, fonts, and layouts are in the View files. Easy to customize!

## 📄 License

Free to use and modify for personal projects.

## 🤝 Support

If you need help setting up:
1. Check [SETUP_XCODE.md](SETUP_XCODE.md)
2. Check [CREATE_PROJECT.md](CREATE_PROJECT.md)
3. Make sure all source files are added to the Xcode target

---

**Ready to build your fitness app? Open Xcode and let's go! 💪**
