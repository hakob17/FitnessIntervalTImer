# ✅ Quick App Store Submission Checklist

## 📋 Before You Start

- [ ] Apple Developer Account ($99/year) - [developer.apple.com](https://developer.apple.com/programs/)
- [ ] App tested and working perfectly
- [ ] Backend deployed and working
- [ ] App icon ready (1024x1024px PNG)

---

## 🔧 In Xcode (15 min)

### Set App Info
- [ ] Open project → Select target → General tab
- [ ] Display Name: `Fitness Interval Timer`
- [ ] Version: `1.0`
- [ ] Build: `1`

### Add App Icon
- [ ] Assets.xcassets → AppIcon → Drag 1024x1024 PNG

### Configure Signing
- [ ] General → Signing & Capabilities
- [ ] ✅ Automatically manage signing
- [ ] Select your Team

### Update Info.plist
- [ ] Add `NSMicrophoneUsageDescription`
- [ ] Add `NSSpeechRecognitionUsageDescription`

---

## 📦 Archive & Upload (10 min)

- [ ] Select **Any iOS Device (arm64)** in toolbar
- [ ] Product → Clean Build Folder (⇧⌘K)
- [ ] Product → Archive
- [ ] Wait for build to complete
- [ ] In Organizer → Distribute App → App Store Connect
- [ ] Upload → Next → Next → Upload
- [ ] Wait for "Upload Successful"

---

## 🌐 App Store Connect (30 min)

### Create App
- [ ] Go to [appstoreconnect.apple.com](https://appstoreconnect.apple.com)
- [ ] My Apps → ➕ → iOS
- [ ] Name: Your app name
- [ ] Bundle ID: `com.fitness.FitnessIntervalTimer`
- [ ] SKU: `fitness-interval-timer-001`
- [ ] Create

### Pricing
- [ ] Pricing and Availability → Free (or select price)
- [ ] Save

### App Information
- [ ] Category: Health & Fitness
- [ ] Save

### Prepare for Submission

**Screenshots (Required):**
- [ ] Run app in iPhone 15 Pro Max simulator
- [ ] Take 3-10 screenshots (⌘S):
  * Main screen
  * Voice command recording
  * Timer running
  * Timer detail
  * Settings
- [ ] Upload to App Store Connect (6.7" Display section)

**Text Fields:**
- [ ] Description (see full guide for template)
- [ ] Keywords: `interval,timer,workout,hiit,tabata,fitness,training`
- [ ] Support URL: Your website or GitHub page
- [ ] Privacy Policy URL (if needed)

**Build:**
- [ ] Wait 10-30 min for build to process
- [ ] Scroll to Build section → ➕ → Select build → Done

**App Review Info:**
- [ ] Contact info (name, email, phone)
- [ ] Notes for reviewer (see full guide)

---

## 🚀 Submit (2 min)

- [ ] Verify all sections have ✅ green checkmarks
- [ ] Top right → **Add for Review**
- [ ] Answer content questions
- [ ] **Submit for Review**

---

## ⏱️ Wait for Review

**Timeline:** 24-48 hours (typically)

**Track Status:**
- App Store Connect → My Apps → Your App
- Check email for updates

**Possible Outcomes:**
- ✅ **Approved** → You can release!
- ❌ **Rejected** → Fix issues and resubmit (normal, don't worry!)

---

## 🎉 After Approval

- [ ] Release app (if manual release)
- [ ] Wait 24 hours for App Store listing
- [ ] Download your own app and test
- [ ] Share App Store link
- [ ] Monitor reviews

---

## 📊 Quick Reference

**Account:** [appstoreconnect.apple.com](https://appstoreconnect.apple.com)  
**Full Guide:** See `APP_STORE_SUBMISSION.md`  
**Apple Guidelines:** [developer.apple.com/app-store/review/guidelines](https://developer.apple.com/app-store/review/guidelines/)

---

## 🆘 Need Help?

**Build errors:** Clean build (⇧⌘K) and try again  
**Upload fails:** Check signing and internet  
**Missing metadata:** Fill in all required fields  
**Rejected:** Read email carefully, fix issues, resubmit  

---

**Total Time:** ~1 hour for first submission  
**Cost:** $99/year Apple Developer membership  
**Review Time:** 24-48 hours typically  

**You've got this! 🚀**
