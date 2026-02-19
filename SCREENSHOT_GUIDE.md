# App Store Screenshots Guide

## Screenshot Specifications

### Google Play Store
- **Phone:** 1080 x 1920 pixels (16:9) or 1440 x 2560 pixels
- **Tablet:** 2560 x 1800 pixels
- **Format:** PNG or JPG
- **Minimum:** 2 screenshots
- **Maximum:** 8 screenshots

### Apple App Store
- **6.7" display (iPhone 15 Pro Max):** 1290 x 2796 pixels
- **6.5" display (iPhone 14 Plus):** 1284 x 2778 pixels
- **5.5" display (iPhone 8 Plus):** 1242 x 2208 pixels
- **Format:** PNG or JPG
- **Minimum:** 1 per device size
- **Maximum:** 10 per device size

---

## To Capture Screenshots

### Method 1: Use Flutter DevTools

```bash
cd mobile

# Run app in debug mode
flutter run

# In another terminal, capture screenshots
flutter screenshot --out=screenshots/01_dashboard.png
```

###Method 2: Use Real Device/Emulator

**Android:**
1. Press **Power + Volume Down** simultaneously
2. Screenshots saved in `/Pictures/Screenshots/`

**iOS Simulator:**
1. **CMD + S** in simulator
2. Saves to Desktop

### Method 3: Professional Tool (Recommended)

Use **Fastlane Screenshot** for automated capture:

```bash
# Install fastlane
gem install fastlane

# Setup
fastlane snapshot init

# Configure Snapfile with devices & languages
# Run
fastlane snapshot
```

---

## Required Screenshots (8 total)

### 1. **Login/Welcome Screen**
**Highlights:**
- CivilAura logo and branding
- "Login with Phone" button
- Futuristic neon design
- Tagline: "Master Civil Engineering Exams"

**Annotations:**
- "Secure OTP Login" badge
- "No spam, promise!" callout

---

### 2. **Dashboard**
**Highlights:**
- Welcome message with user name
- 🔥 7-day streak indicator
- 3 progress rings (Exams, Rank, XP)
- "Start Quiz" CTA button
- Bottom navigation visible

**Annotations:**
- "Track your progress" arrow
- "Daily streak rewards" callout

---

### 3. **Exam Screen (Active)**
**Highlights:**
- Question with timer (countdown)
- 4 MCQ options (A, B, C, D)
- Progress bar showing Q 3/10
- "Next" and "Previous" buttons
- "Mark for Review" functionality

**Annotations:**
- "Real exam simulation" badge
- "30min timer" callout

---

### 4. **Results Screen**
**Highlights:**
- Large score percentage (85%)
- Breakdown: 8 correct, 2 wrong, 0 unanswered
- Accuracy meter
- "Review Answers" button
- Performance summary

**Annotations:**
- "Detailed analysis" badge
- "Learn from mistakes" callout

---

### 5. **AI Tutor**
**Highlights:**
- Chat interface (WhatsApp-style)
- User question + AI response visible
- "Ask AI Tutor" input field
- Gemma 2B branding

**Annotations:**
- "Powered by AI" badge
- "Works offline" callout
- "Conversational explanations"

---

### 6. **Battle Mode (1v1)**
**Highlights:**
- "VS" text in center
- Your score vs Opponent score
- Live countdown timer (25s)
- Lightning bolt effects
- Competitive design

**Annotations:**
- "Challenge friends" callout
- "Real-time battles" badge
- "Climb leaderboards"

---

### 7. **Analytics Dashboard**
**Highlights:**
- Weekly progress line chart (trending up)
- Subject-wise performance bars
- Weak topics section (orange warnings)
- Key metrics cards

**Annotations:**
- "Track improvement" badge
- "Identify weak areas" callout
- "Data-driven prep"

---

### 8. **Achievements & Gamification**
**Highlights:**
- Grid of achievement badges
- Unlocked (colorful) vs Locked (grayscale)
- Total XP: 1,250
- Progress stats

**Annotations:**
- "Unlock rewards" badge
- "Stay motivated" callout
- "50+ achievements"

---

## Screenshot Annotation Tools

**Recommended Tools:**
1. **Canva** (https://canva.com)
   - Templates for app screenshots
   - Easy drag-and-drop
   - Add badges, arrows, text

2. **Figma** (https://figma.com)
   - Professional design tool
   - Mockup templates
   - Device frames

3. **Previewed** (https://previewed.app)
   - Automated screenshot generation
   - Device mockups
   - Annotations & effects

4. **Screenshot Maker** (https://screenshot.rocks)
   - Free online tool
   - Add device frames
   - Backgrounds & gradients

---

## Design Guidelines

### Colors
- **Background:** Dark blue gradient (#0B1120)
- **Accent 1:** Neon Emerald (#00D9A3)
- **Accent 2:** Electric Purple (#8B5CF6)
- **Text:** White (#FFFFFF)

### Typography
- **Headings:** Outfit (Bold)
- **Body:** DM Sans (Regular)
- **Code/Numbers:** JetBrains Mono

### Effects
- Glassmorphism cards
- Subtle glow effects
- Gradient overlays
- Floating elements (sparkles, stars)

---

## Caption Examples

**Screenshot 1 (Login):**
```
🔐 Secure OTP login
No passwords, no hassle. Just your phone number.
```

**Screenshot 2 (Dashboard):**
```
📊 Track your progress
Stay motivated with streaks, XP, and achievements
```

**Screenshot 3 (Exam):**
```
📝 Real exam simulation
30-minute timed tests with instant feedback
```

**Screenshot 4 (Results):**
```
✅ Detailed analysis
See exactly where you went wrong
```

**Screenshot 5 (AI Tutor):**
```
🤖 AI-powered explanations
Get instant doubt clearing, anytime
```

**Screenshot 6 (Battle Mode):**
```
⚡ 1v1 Battles
Challenge friends and top the leaderboard
```

**Screenshot 7 (Analytics):**
```
📈 Smart analytics
Identify weak topics and improve faster
```

**Screenshot 8 (Achievements):**
```
🏆 Unlock achievements
Earn XP, climb levels, stay motivated
```

---

## Final Deliverables

**Upload to:**
- Google Play Console: Min 2, Max 8 screenshots
- App Store Connect: Min 1 per device size

**Organize as:**
```
screenshots/
├── google-play/
│   ├── phone/
│   │   ├── 01_login.png
│   │   ├── 02_dashboard.png
│   │   ├── 03_exam.png
│   │   ├── 04_results.png
│   │   ├── 05_ai_tutor.png
│   │   ├── 06_battle.png
│   │   ├── 07_analytics.png
│   │   └── 08_achievements.png
│   └── tablet/ (optional)
└── app-store/
    ├── 6.7-inch/
    ├── 6.5-inch/
    └── 5.5-inch/
```

---

## Quick Win: Use App  Mockup

If manually creating screenshots is time-consuming:

1. Record screen while using app
2. Extract frames from video
3. Use mockup tool to add device frame
4. Add captions & effects in Canva

---

**Timeline:**
- Capture screenshots: 2 hours
- Design & annotate: 3 hours
- Review & iterate: 1 hour
- **Total: 6 hours** (1 day)

---

**Tools Needed:**
- Flutter app running
- Screen capture tool
- Canva/Figma account
- Device mockup templates

---

*Ready to create stunning app store visuals! 📱✨*
