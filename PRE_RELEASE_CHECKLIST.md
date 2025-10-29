# 📋 Pre-Release Checklist - Fitness Interval Timer

Use this checklist before submitting to the App Store.

## 🔐 Security & Privacy

- [ ] **Remove hardcoded API keys** from `VoiceCommandView.swift`
  - Current: OpenAI API key is hardcoded
  - Action: Remove or implement secure storage/backend
  
- [ ] **Add Privacy Descriptions** in Info.plist
  - [ ] Privacy - Microphone Usage Description
  - [ ] Privacy - Speech Recognition Usage Description

## 📱 App Configuration

- [ ] **Bundle Identifier** set (must be unique)
  - Example: `com.yourname.fitnessintervaltimer`
  
- [ ] **Version Number** set
  - Version: 1.0.0
  - Build: 1

- [ ] **Deployment Target** set
  - Recommended: iOS 15.0 or iOS 16.0

- [ ] **Display Name** configured
  - Example: "Fitness Interval Timer" or "Interval Timer"

## 🎨 Assets

- [ ] **App Icon** complete
  - All required sizes in `AppIcon.appiconset`
  - 1024x1024 App Store icon (no transparency)
  - Test: No missing icon sizes in Xcode

- [ ] **Accent Color** configured
  - Currently set to orange ✅

## 📸 App Store Materials

- [ ] **Screenshots** prepared (at least 3-5 per device size)
  - [ ] 6.7" display (iPhone 15 Pro Max) - 1290 x 2796
  - [ ] 6.5" display (iPhone 11 Pro Max) - 1284 x 2778
  - [ ] 5.5" display (iPhone 8 Plus) - 1242 x 2208

- [ ] **App Description** written
  - Short description (170 chars)
  - Full description
  - Keywords (100 chars max)

- [ ] **Support URL** ready
  - Website, GitHub, or email

- [ ] **Privacy Policy URL** (if needed)
  - Required if: collecting user data, using analytics, ads, etc.

## 🧪 Testing

- [ ] **Test on Real Device** (not just simulator)
  - [ ] Timer functionality works
  - [ ] Voice commands work (if keeping feature)
  - [ ] Sound volume control works
  - [ ] Navigation works correctly
  - [ ] App doesn't crash on launch
  - [ ] Dark mode looks good
  - [ ] Rotation handling (if supported)

- [ ] **Test Edge Cases**
  - [ ] No timers created (empty state)
  - [ ] Maximum timers
  - [ ] Very long interval durations
  - [ ] Very short interval durations
  - [ ] Background/foreground transitions
  - [ ] Low battery mode
  - [ ] Interruptions (phone calls, notifications)

- [ ] **Test Permissions**
  - [ ] Microphone permission request shows correct message
  - [ ] Speech recognition permission works
  - [ ] App works if permissions denied

## 🔧 Build Settings

- [ ] **Signing & Capabilities**
  - [ ] Team selected
  - [ ] Automatically manage signing enabled
  - [ ] Provisioning profile created

- [ ] **Required Capabilities**
  - [ ] Background Modes (if using audio in background)
  - [ ] Speech Recognition capability added

- [ ] **Build Configuration**
  - [ ] Release configuration for Archive
  - [ ] Optimization enabled
  - [ ] Debug symbols included

## 📦 Archive & Validate

- [ ] **Clean Build**
  - Product → Clean Build Folder

- [ ] **Create Archive**
  - Select "Any iOS Device (arm64)"
  - Product → Archive
  - Wait for success

- [ ] **Validate Archive**
  - Open Organizer
  - Select archive → Validate App
  - Fix any validation errors/warnings

## 🏪 App Store Connect

- [ ] **Apple Developer Account** enrolled ($99/year)

- [ ] **App Created** in App Store Connect
  - [ ] Bundle ID matches
  - [ ] SKU assigned
  - [ ] App name chosen

- [ ] **App Information Complete**
  - [ ] Category: Health & Fitness
  - [ ] Age rating completed
  - [ ] Content rights confirmed

- [ ] **Pricing & Availability**
  - [ ] Price selected (Free or Paid)
  - [ ] Countries selected

- [ ] **Version Information**
  - [ ] Screenshots uploaded
  - [ ] Description added
  - [ ] Keywords added
  - [ ] Support URL added
  - [ ] Privacy policy URL (if required)
  - [ ] What's New text
  - [ ] Promotional text (optional)

- [ ] **Build Selected**
  - [ ] Build uploaded from Xcode
  - [ ] Build processed (wait 10-20 min)
  - [ ] Build added to version

## 🚨 Critical Issues to Fix Before Release

### 1. API Key Security
**File**: `VoiceCommandView.swift` line 18

```swift
// ⚠️ REMOVE THIS:
private let openAIAPIKey = "sk-proj-YOUR-OPENAI-KEY-HERE"
```

**Options**:
1. **Remove voice command feature** (simplest)
2. **Move to backend server** (most secure)
3. **Use user's own key** (store in Keychain)
4. **Use environment variables** (still not production-safe)

### 2. Error Handling
Add proper error handling for:
- Network failures
- Permission denials
- Invalid timer configurations
- App state restoration

### 3. Testing Requirements
Must test on:
- At least 2 different physical devices
- Different iOS versions (if supporting multiple)
- Poor network conditions
- Airplane mode (offline functionality)

## 📝 Review Guidelines Compliance

- [ ] **App is complete** - All features functional
- [ ] **No placeholder content** - All text/images final
- [ ] **No test data visible** - No "Test Timer" etc.
- [ ] **Accurate description** - Screenshots match app
- [ ] **Age appropriate** - Content suitable for rating
- [ ] **No private APIs used** - Only public iOS APIs
- [ ] **Performance** - No crashes, hangs, or freezes
- [ ] **Privacy compliant** - All data collection disclosed

## 🎯 Optional Enhancements (Pre-Launch)

Consider adding before release:
- [ ] Onboarding tutorial
- [ ] App rating prompt (after successful workouts)
- [ ] Share workout results
- [ ] Export/import timers
- [ ] Cloud sync (iCloud)
- [ ] Apple Watch companion
- [ ] Widgets
- [ ] Siri shortcuts

## 📊 Post-Launch Monitoring

Set up (after approval):
- [ ] App Store Connect analytics
- [ ] Crash reporting monitoring
- [ ] User review monitoring
- [ ] Update planning

---

## 🚀 Ready to Submit?

When all items are checked:
1. Create archive in Xcode
2. Validate archive
3. Upload to App Store Connect
4. Complete all metadata
5. Submit for review
6. Wait 24-48 hours
7. 🎉 Launch!

---

**Current Status**: ⚠️ Not ready - API key must be secured before release

**Estimated Time to Release**: 
- With API fix: 2-3 days (including review)
- Without voice feature: 1-2 days (including review)
