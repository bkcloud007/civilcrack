# Beta Testing Setup Guide

## TestFlight Configuration (iOS)

### 1. App Store Connect Setup

**Create Beta Group:**
1. Go to https://appstoreconnect.apple.com
2. Select CivilAura app
3. Navigate to TestFlight tab
4. Create internal testing group:
   - Name: "Internal Beta Testers"
   - Add team members (up to 100)

5. Create external testing group:
   - Name: "Public Beta"
   - Add beta build
   - Submit for review (2-3 days)

**Add Testers:**
```
Email invites:
- beta1@civilaura.com
- beta2@civilaura.com
... (up to 10,000 external testers)
```

---

## Google Play Internal Testing (Android)

### 1. Create Testing Track

**Play Console > Testing > Internal Testing:**
1. Create new release
2. Upload AAB file
3. Add release notes:
```
CivilAura Beta v1.0.0

We're excited to have you test our app!

What to test:
- Login/signup flow
- Take practice exams
- Try Battle Mode
- Explore AI Tutor
- Check analytics

Please report bugs via the feedback form.
```

4. Add testers via email list:
```
beta-testers@civilaura.com
```

**Create Email List:**
- Max 100 testers for internal track
- Max 1000 for closed track

---

## Feedback Collection

### Google Form for Feedback

**Create Form:** https://forms.google.com/

**Questions:**

1. **Overall Experience (1-5 stars)**
   - How would you rate your overall experience?

2. **Found any bugs? (Text)**
   - Please describe any bugs or issues

3. **Which feature did you like most?**
   - [ ] Exam Engine
   - [ ] AI Tutor
   - [ ] Battle Mode
   - [ ] Study Groups
   - [ ] Analytics
   - [ ] Other

4. **What needs improvement? (Text)**
   
5. **Would you recommend to friends? (Yes/No)**

6. **Subscription interest (Text)**
   - Would you pay for premium features? If yes, what price is fair?

**Form Link:** `https://forms.gle/CivilAuraBeta`

**Embed in App:**
```dart
// In ProfileScreen
TextButton(
  onPressed: () async {
    const url = 'https://forms.gle/CivilAuraBeta';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  },
  child: Text('📝 Beta Feedback Form'),
);
```

---

## Beta Tester Recruitment

### 1. Engineering Colleges

**Email Template:**
```
Subject: Join CivilAura Beta - Exclusive Early Access 🚀

Dear [College Name] Students,

We're building CivilAura - India's best civil engineering exam prep app,
and we want YOU to be among the first to try it!

✅ Free beta access
✅ All premium features unlocked
✅ Direct line to developers
✅ Shape the final product

What we're looking for:
- GATE/ESE aspirants
- Civil engineering students
- Honest feedback

Sign up: https://civilaura.com/beta
Limited spots: 50 testers only

Best regards,
CivilAura Team
```

**Target Colleges:**
- IIT Delhi, Bombay, Madras, Kanpur
- NIT Trichy, Surathkal, Warangal
- BITS Pilani
- Top state engineering colleges

### 2. Social Media

**LinkedIn Post:**
```
🚀 Calling all #GATE & #ESE aspirants!

Join the CivilAura beta program:
✅ AI-powered tutor
✅ 1v1 battle mode
✅ 1000+ questions
✅ Free for beta testers

Limited to 50 spots. Sign up: [link]

#CivilEngineering #ExamPrep #BetaTesting
```

**Instagram/Facebook:**
```
📱 NEW APP ALERT!

CivilAura - Your GATE Civil companion

🎁 Beta tester perks:
• Free premium for 6 months
• Direct access to developers
• Exclusive features first
• Your feedback matters!

DM "BETA" to join 👇
```

### 3. WhatsApp Groups

**Message:**
```
Hey everyone! 👋

We've built an app for GATE Civil prep and need beta testers.

✨ Features:
- 1000+ MCQs
- AI tutor
- Battle mode
- Analytics

Interested? Reply here or DM me!
```

---

## Beta Timeline

### Week 1: Preparation
- [ ] Upload beta builds (TestFlight + Play Console)
- [ ] Create feedback form
- [ ] Prepare recruitment materials

### Week 2: Recruitment
- [ ] Send emails to colleges (50 testers)
- [ ] Post on social media
- [ ] WhatsApp groups outreach

### Week 3-4: Active Testing
- [ ] Monitor feedback daily
- [ ] Fix critical bugs
- [ ] Release beta updates
- [ ] Weekly check-ins with testers

### Week 5: Analysis
- [ ] Review all feedback
- [ ] Prioritize fixes
- [ ] Plan v1.0.1 features

---

## Success Metrics

**Target:**
- 50 beta testers recruited
- 30+ active testers (60% engagement)
- 50+ feedback submissions
- 4.0+ average rating
- < 5 critical bugs reported

**Red Flags:**
- Crash rate > 2%
- Login success rate < 90%
- Payment failures > 5%
- Any data loss reports

---

## Beta Tester Incentives

**Rewards:**
1. **Free Premium for 6 months** (₹6,000 value)
2. **Exclusive "Beta Tester" badge** in app
3. **Early access** to new features
4. **Shoutout** on social media
5. **Certificate of Contribution** (if requested)

**Top 3 Feedback Providers:**
- Lifetime free premium
- Personal thank you
- Listed in app credits

---

## Communication Channels

**Email:** beta@civilaura.com

**WhatsApp Group:**
- Create group "CivilAura Beta Testers"
- Add all testers
- Daily updates & quick support

**Discord Server (Optional):**
- #announcements
- #bug-reports
- #feature-requests
- #general-chat

---

## Bug Tracking

**Use Notion/Trello Board:**

**Columns:**
1. **Reported** - All bugs submitted
2. **Verified** - Confirmed by team
3. **In Progress** - Being fixed
4. **Testing** - Fix deployed to beta
5. **Resolved** - Confirmed fixed

**Priority Labels:**
- 🔴 Critical (blocks core functionality)
- 🟠 High (major feature broken)
- 🟡 Medium (minor issue)
- 🟢 Low (cosmetic/edge case)

---

## Weekly Beta Report Template

```markdown
# CivilAura Beta Report - Week X

## Metrics
- Active testers: X/50
- Feedback submissions: X
- Bugs reported: X
- Avg rating: X/5

## Top Issues
1. [Bug title] - Priority: High
2. [Bug title] - Priority: Medium

## Feature Requests
1. [Feature]
2. [Feature]

## Actions Taken
- Fixed: [Bug]
- Updated: [Feature]
- Released: Beta v1.0.X

## Next Week Focus
- [ ] Fix critical bugs
- [ ] Implement top feature request
```

---

## Beta Exit Criteria

**Ready for Public Launch When:**
- [x] 80%+ tester satisfaction (4+ stars)
- [x] All critical bugs fixed
- [x] Crash-free rate > 98%
- [x] Payment success rate > 95%
- [x] 90%+ feature completion
- [x] Performance benchmarks met

---

**Beta Program Manager:** [Your Name]  
**Support Email:** beta@civilaura.com  
**Expected Beta Duration:** 2-3 weeks  
**Target Public Launch:** March 5, 2026

---

*Ready to launch beta testing! 🚀*
