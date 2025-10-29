# Setup Native iOS App in Xcode

## Quick Start

### Step 1: Create Xcode Project
1. Open **Xcode**
2. Click **File** → **New** → **Project**
3. Select **iOS** → **App**
4. Fill in:
   - Product Name: `FitnessIntervalTimer`
   - Team: Select your Apple Developer account
   - Organization Identifier: `com.fitness` (or your own)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None**
5. Save to: `/Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/ios`

### Step 2: Add Source Files
1. In Xcode, **delete** the default `ContentView.swift` and `FitnessIntervalTimerApp.swift`
2. Right-click on `FitnessIntervalTimer` folder → **Add Files to "FitnessIntervalTimer"...**
3. Navigate to `/Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/ios/FitnessIntervalTimer`
4. Select all the Swift files and folders:
   - `FitnessIntervalTimerApp.swift`
   - `Models/` folder
   - `Views/` folder
   - `ViewModels/` folder
5. Make sure **"Copy items if needed"** is checked
6. Click **Add**

### Step 3: Update Info.plist
1. In Xcode, find `Info.plist` in the project navigator
2. Replace it with the one from `/Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/ios/FitnessIntervalTimer/Info.plist`

### Step 4: Run the App
1. Select your device or simulator from the device menu
2. Click the **Play** button (⌘R) or **Product** → **Run**
3. The app should build and run!

## Alternative: Open Existing Project

If you've already created the Xcode project:

```bash
open /Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/ios/FitnessIntervalTimer.xcodeproj
```

## Project Structure

```
FitnessIntervalTimer/
├── FitnessIntervalTimerApp.swift   # App entry point
├── Models/
│   └── Interval.swift               # Data model
├── ViewModels/
│   └── TimerManager.swift           # Business logic & state
└── Views/
    ├── ContentView.swift            # Main screen
    ├── AddIntervalView.swift        # Add/Edit interval
    └── TimerView.swift              # Timer screen
```

## Features

✅ **Add Intervals**: Create custom workout and rest intervals
✅ **Edit/Delete**: Modify or remove intervals
✅ **Reorder**: Drag to reorder intervals
✅ **Timer**: Full-screen timer with progress indicator
✅ **Audio**: System sounds for interval changes
✅ **Haptics**: Vibration feedback
✅ **Persistence**: Intervals saved automatically
✅ **Modern UI**: Native SwiftUI design

## Troubleshooting

### Build Errors
- Make sure all files are added to the target
- Check that the bundle identifier is unique
- Verify your signing certificate is valid

### iOS 26 Beta
The native iOS app should work fine on iOS 26 beta since it uses standard SwiftUI APIs.

### Simulator Not Showing
- Go to **Xcode** → **Settings** → **Platforms**
- Download iOS simulators if needed

## Running on Device

1. Connect your iPhone via USB or WiFi
2. Select it from the device menu in Xcode
3. Click Run
4. If you see "Untrusted Developer":
   - Go to **Settings** → **General** → **VPN & Device Management**
   - Trust your developer certificate

## Next Steps

- Customize colors in the View files
- Add more interval types
- Add workout templates
- Add statistics tracking
