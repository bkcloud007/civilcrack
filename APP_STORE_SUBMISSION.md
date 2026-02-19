# App Store Submission Checklist

## Google Play Store - CivilAura

### 1. App Information ✅

**App Name:** CivilAura  
**Package Name:** `com.civilaura.app`  
**Category:** Education > Study  
**Content Rating:** Everyone

**Short Description (80 chars):**
```
Master GATE, ESE & PSU exams with AI tutor, battle mode & 1000+ questions
```

**Full Description (4000 chars):**
```
🚀 CivilAura - Your Ultimate Civil Engineering Exam Companion

Ace GATE, ESE, PSU, and state-level civil engineering exams with India's most comprehensive exam prep app!

✅ KEY FEATURES

📚 1000+ Practice Questions
• RCC, SOM, Surveying, Geotechnical, FM
• Topic-wise practice
• Detailed explanations
• Real exam pattern

🤖 AI Tutor (Gemma 2B)
• Conversational explanations
• Doubt clearing
• Step-by-step solutions
• Works offline!

⚡ Battle Mode (1v1)
• Challenge friends
• Real-time scoring
• 30-second timer
• Climb leaderboards

👥 Study Groups
• Collaborate with peers
• Subject-wise groups
• Chat & discuss
• Community support

📊 Advanced Analytics
• Performance tracking
• Weak topic identification
• Progress charts
• Peer comparison

🏆 Gamification
• Achievement system
• Streak tracking
• XP & levels
• Daily challenges

💎 Subscription Plans
• Pro: ₹299/month - Unlimited exams + analytics
• Premium: ₹999/month - All features + AI Tutor
• Practice Pack: ₹499/3 months - Subject bundles

🔒 Security & Privacy
• Offline support
• Encrypted data
• Screenshot protection
• No data selling

📱 Perfect For:
• GATE Civil Engineering
• ESE (Engineering Services Exam)
• PSUs (NTPC, ONGC, BHEL, etc.)
• State AE/JE exams
• College exams

🌟 Why CivilAura?
• Made by civil engineers, for civil engineers
• Regular content updates
• Active community
• Responsive support

Download now and start your exam prep journey! 🎯

Questions? support@civilaura.com
```

---

### 2. Graphics Assets 🎨

#### App Icon (Required)
- **512x512 PNG** (32-bit, no transparency)
- File: `app_icon_512.png`

#### Feature Graphic (Required)
- **1024x500 PNG/JPG**
- Showcase: "Master Civil Engineering Exams"
- File: `feature_graphic.png`

#### Screenshots (Required - Minimum 2, Maximum 8)

**Phone Screenshots (1080x1920 or 1440x2560):**
1. **Login/Signup** - Futuristic neon theme
2. **Dashboard** - Streak, progress rings
3. **Exam Screen** - Question with timer
4. **Results** - Score breakdown
5. **AI Tutor** - Chat interface
6. **Battle Mode** - 1v1 match
7. **Analytics** - Charts & graphs
8. **Achievements** - Unlocked badges

**Tablet Screenshots (Optional - 2560x1800):**
- Same as phone but optimized

**File Naming:**
```
phone_01_login.png
phone_02_dashboard.png
phone_03_exam.png
phone_04_results.png
phone_05_ai_tutor.png
phone_06_battle.png
phone_07_analytics.png
phone_08_achievements.png
```

---

### 3. Store Listing Localization 🌍

**Primary Language:** English (India)

**Additional Languages (Optional):**
- Hindi
- Tamil
- Telugu

---

### 4. Privacy Policy ✅

**URL:** `https://civilaura.com/privacy-policy`

**Key Points:**
- Data collection (phone, email, exam data)
- Third-party services (Supabase, Razorpay, Firebase)
- Data usage & retention
- User rights (access, deletion)
- Contact: privacy@civilaura.com

---

### 5. App Release 📦

#### Build APK/AAB
```bash
cd mobile

# Build App Bundle (Recommended)
flutter build appbundle --release

# Or build APK
flutter build apk --release --split-per-abi
```

**Output Files:**
- `build/app/outputs/bundle/release/app-release.aab` (Recommended)
- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- `build/app/outputs/flutter-apk/app-x86_64-release.apk`

#### Signing Config

**android/key.properties:**
```
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=civilaura-key
storeFile=../keystore.jks
```

**Generate Keystore:**
```bash
keytool -genkey -v -keystore keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias civilaura-key
```

**⚠️ CRITICAL:** Backup `keystore.jks` securely!

---

### 6. Content Rating 📋

**IARC Questionnaire:**
- Violence: No
- Sexual Content: No
- Language: None
- Controlled Substances: No
- In-App Purchases: Yes (Subscriptions)
- User Interaction: Yes (Study Groups, Chat)
- Shares User Location: No
- Personal Info Required: Yes (Phone Number)

**Expected Rating:** Everyone

---

### 7. Pricing & Distribution 💰

**Price:** Free (with in-app purchases)

**Countries:** All countries (200+)

**In-App Products:**
1. `com.civilaura.pro.monthly` - ₹299/month
2. `com.civilaura.premium.monthly` - ₹999/month
3. `com.civilaura.practice.pack` - ₹499 (3 months)

---

### 8. Release Notes 📝

**v1.0.0 - Initial Release**
```
Welcome to CivilAura! 🎉

• 1000+ practice questions
• AI tutor powered by Gemma 2B
• 1v1 Battle Mode
• Study Groups
• Advanced analytics
• Offline support
• Achievement system
• Daily challenges

Start your exam prep journey today!
```

---

### 9. Testing Track 🧪

#### Internal Testing
- Add 20-50 internal testers
- Email: beta@civilaura.com

#### Closed Testing (Beta)
- 100-500 beta testers
- Feedback form: forms.gle/xxxxx

#### Open Testing
- Public beta (optional)
- 1000+ testers

#### Production
- Full public release

---

### 10. App Bundle Explorer ✅

**Check before submission:**
- [ ] APK size < 150MB
- [ ] AAB size < 150MB
- [ ] No unused resources
- [ ] ProGuard enabled
- [ ] Permissions justified

---

### 11. Pre-Launch Report 🔍

**Google Play will test:**
- Crashes on 10+ devices
- Security vulnerabilities
- Policy violations
- Performance issues

**Wait 24-48 hours for report**

---

### 12. Submission Checklist ✅

- [x] App Bundle/APK built & signed
- [x] App icon (512x512)
- [x] Feature graphic (1024x500)
- [x] 8 screenshots
- [x] Privacy policy URL
- [x] Content rating completed
- [x] Store listing filled
- [x] In-app products configured
- [x] Beta testing completed
- [ ] Submit for review

---

## iOS App Store - CivilAura (Pending)

See: [IOS_SETUP.md](file:///c:/Users/bkishore/Documents/2026/civilcrack/mobile/IOS_SETUP.md)

---

## Marketing Materials 📱

### Social Media Graphics

**Instagram/Facebook Post (1080x1080):**
```
🚀 CivilAura - Master GATE Civil Engineering

✅ 1000+ Questions
✅ AI Tutor
✅ Battle Mode
✅ Study Groups

Download now! 📲
[Link to Play Store]
```

**YouTube Thumbnail (1280x720):**
```
"Best Civil Engineering Exam Prep App 2026"
- Feature walkthrough video
```

---

## Launch Strategy 🎯

### Day 1-7: Soft Launch
- Internal testing
- Friends & family
- Bug fixes

### Day 8-14: Beta Launch
- 100 beta testers
- Collect feedback
- Iterate

### Day 15: Public Launch
- Submit to Play Store
- Social media announcement
- Email campaign

### Day 16-30: Growth
- Content marketing
- YouTube tutorials
- College partnerships
- Influencer outreach

---

## Success Metrics 📊

**Week 1:**
- 100 downloads
- 50 active users
- 5-10 paid subscriptions

**Month 1:**
- 1000 downloads
- 500 active users
- 50-100 paid subscriptions

**Month 3:**
- 10,000 downloads
- 5,000 active users
- 500+ paid subscriptions

---

## Support & Updates 🛠️

**Support Email:** support@civilaura.com  
**Update Frequency:** Bi-weekly  
**Response Time:** < 24 hours

---

**Prepared by:** CivilAura Team  
**Date:** 2026-02-15  
**Status:** Ready for Submission 🚀
