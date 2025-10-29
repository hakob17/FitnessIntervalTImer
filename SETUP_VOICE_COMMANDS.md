# Voice Commands Setup Guide

## ✅ What's Been Added

### 1. **OpenAI Integration**
- `OpenAIService.swift` - Parses voice commands using GPT-4o-mini
- Converts natural language to structured timer data
- Smart parsing of durations, interval types, and names

### 2. **Speech Recognition**
- `SpeechRecognitionService.swift` - Native iOS Speech-to-Text
- Real-time transcription
- Automatic authorization handling

### 3. **Voice Command UI**
- `VoiceCommandView.swift` - Beautiful voice interface
- Animated microphone
- Real-time transcription display
- Timer preview before saving

### 4. **Updated Timers Screen**
- Microphone button in toolbar
- Voice and Manual options in empty state

## 🔑 Setup Instructions

### Step 1: Get OpenAI API Key

1. Go to https://platform.openai.com/api-keys
2. Sign in or create an account
3. Click "Create new secret key"
4. Copy the key (starts with `sk-`)
5. **Important**: Keep this key secret!

### Step 2: Add API Key to Code

Open `VoiceCommandView.swift` and replace:

```swift
private let openAIAPIKey = "YOUR_OPENAI_API_KEY_HERE"
```

With your actual key:

```swift
private let openAIAPIKey = "sk-your-actual-key-here"
```

### Step 3: Add Permissions to Info.plist

In Xcode:
1. Open `Info.plist`
2. Add these keys:

```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>We need access to speech recognition to create timers with voice commands</string>

<key>NSMicrophoneUsageDescription</key>
<string>We need microphone access to listen to your voice commands</string>
```

Or in Xcode's Info.plist editor:
- **Privacy - Speech Recognition Usage Description**: "We need access to speech recognition to create timers with voice commands"
- **Privacy - Microphone Usage Description**: "We need microphone access to listen to your voice commands"

### Step 4: Build and Run!

```bash
# Clean build
⇧⌘K

# Build and run
⌘R
```

## 🎤 How to Use

### Voice Command Examples:

1. **Simple Timer**:
   - "Create a timer to workout for 30 seconds and rest for 10 seconds"
   - "Make a 5 minute workout with 30 second rest"

2. **Named Timer**:
   - "Create a HIIT timer with 20 seconds workout and 10 seconds rest"
   - "Make a Tabata timer, 20 seconds on, 10 seconds off"

3. **Multiple Intervals**:
   - "Create a timer with 1 minute warmup, 30 seconds workout, and 15 seconds rest"
   - "Make a timer: 2 minutes workout, 1 minute rest, repeat"

4. **Complex Commands**:
   - "Create a circuit training timer: 45 seconds push-ups, 15 seconds rest, 45 seconds squats, 15 seconds rest"

## 🧠 How It Works

1. **User taps microphone** → Speech recognition starts
2. **User speaks** → Real-time transcription
3. **User stops** → Text sent to OpenAI
4. **OpenAI parses** → Extracts timer name, intervals, durations, types
5. **Preview shown** → User can review before saving
6. **User saves** → Timer added to list

## 💰 Pricing

### OpenAI API Costs (GPT-4o-mini):
- **Input**: $0.150 per 1M tokens (~$0.0001 per request)
- **Output**: $0.600 per 1M tokens (~$0.0002 per request)
- **Average cost per voice command**: ~$0.0003 (less than a penny!)

### Speech Recognition:
- **FREE** - Uses Apple's native Speech framework
- No API costs
- Works offline after initial setup

## 🔒 Security Best Practices

### **DO NOT** commit API key to Git!

Add to `.gitignore`:
```
# API Keys
**/VoiceCommandView.swift
```

### Better Approach: Use Environment Variables

1. Create `Config.swift`:
```swift
struct Config {
    static let openAIAPIKey: String = {
        guard let key = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] else {
            fatalError("OPENAI_API_KEY not set")
        }
        return key
    }()
}
```

2. In Xcode:
   - Edit Scheme → Run → Arguments → Environment Variables
   - Add: `OPENAI_API_KEY` = `your-key-here`

3. Use in code:
```swift
private let openAIAPIKey = Config.openAIAPIKey
```

## 🐛 Troubleshooting

### "Speech recognition not authorized"
- Go to Settings → Privacy & Security → Speech Recognition
- Enable for your app

### "Microphone access denied"
- Go to Settings → Privacy & Security → Microphone
- Enable for your app

### "API error 401"
- Check your API key is correct
- Verify it's active on OpenAI platform

### "API error 429"
- You've hit rate limits
- Wait a few seconds and try again
- Consider upgrading your OpenAI plan

### "Invalid JSON"
- OpenAI occasionally returns malformed JSON
- The app will show an error
- User can try again

## 🚀 Future Enhancements

- [ ] Add support for more languages
- [ ] Offline mode with local LLM
- [ ] Voice feedback (text-to-speech)
- [ ] Edit timers with voice
- [ ] Start timers with voice
- [ ] Custom wake word

## 📚 Resources

- OpenAI API Docs: https://platform.openai.com/docs
- Apple Speech Framework: https://developer.apple.com/documentation/speech
- GPT-4o-mini Pricing: https://openai.com/api/pricing/

---

**You're all set! 🎉 Try saying: "Create a timer to workout for 30 seconds and rest for 10 seconds"**
