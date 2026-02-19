# iOS App Setup Guide

## Prerequisites
- macOS with Xcode 15+
- Flutter SDK 3.27.1+
- Apple Developer Account ($99/year)
- CocoaPods installed

---

## Step 1: Create iOS Project

```bash
cd mobile

# Add iOS platform (if not already present)
flutter create --platforms=ios .

# Open iOS project in Xcode
open ios/Runner.xcworkspace
```

---

## Step 2: Configure Bundle Identifier

In Xcode:
1. Select **Runner** project
2. Go to **Signing & Capabilities**
3. Set **Bundle Identifier**: `com.civilaura.app`
4. Select your **Team**
5. Enable **Automatically manage signing**

---

## Step 3: Update Info.plist

**ios/Runner/Info.plist:**

```xml
<key>CFBundleDisplayName</key>
<string>CivilAura</string>

<key>CFBundleVersion</key>
<string>1.0.0</string>

<!-- Camera permission (for profile pictures) -->
<key>NSCameraUsageDescription</key>
<string>We need camera access to take profile pictures</string>

<!-- Photo library permission -->
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select profile pictures</string>

<!-- Prevent screenshots (iOS 17+) -->
<key>UIApplicationSupportsIndirectInputEvents</key>
<true/>
```

---

## Step 4: Add App Icons

1. Generate app icons using https://appicon.co/
2. Upload logo (1024x1024 PNG)
3. Download iOS icon set
4. Replace contents in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

---

## Step 5: Configure Supabase

**lib/core/config.dart:**

```dart
class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key',
  );
}
```

**ios/Runner/Info.plist** (URL Scheme for OAuth):

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.civilaura.app</string>
    </array>
  </dict>
</array>
```

---

## Step 6: Firebase Setup (Push Notifications)

1. **Create Firebase iOS app:**
   - Go to Firebase Console
   - Add iOS app with bundle ID `com.civilaura.app`
   - Download `GoogleService-Info.plist`
   - Place in `ios/Runner/`

2. **Add Firebase SDK** (`ios/Podfile`):

```ruby
platform :ios, '13.0'

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  pod 'Firebase/Messaging'
  pod 'Firebase/Analytics'
end
```

3. **Update AppDelegate.swift:**

**ios/Runner/AppDelegate.swift:**

```swift
import UIKit
import Flutter
import Firebase

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    FirebaseApp.configure()
    
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  // Handle FCM token
  override func application(_ application: UIApplication, 
                          didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    Messaging.messaging().apnsToken = deviceToken
  }
}
```

---

## Step 7: Screenshot Prevention (iOS)

Add native iOS code to prevent screenshots:

**ios/Runner/AppDelegate.swift:**

```swift
import UIKit

extension UIWindow {
    override open var isSecure: Bool {
        get { return true }
        set {}
    }
}

// Or use MethodChannel from Flutter
private func configureSecureMode(call: FlutterMethodCall, result: @escaping FlutterResult) {
    if call.method == "enableSecureMode" {
        DispatchQueue.main.async {
            if let window = UIApplication.shared.windows.first {
                let field = UITextField()
                field.isSecureTextEntry = true
                window.addSubview(field)
                window.layer.superlayer?.addSublayer(field.layer)
                field.layer.sublayers?.first?.addSublayer(window.layer)
            }
        }
        result(true)
    }
}
```

---

## Step 8: Build & Test

```bash
# Run on iOS simulator
flutter run -d ios

# Build for device
flutter build ios --release

# Or open in Xcode for debugging
open ios/Runner.xcworkspace
```

---

## Step 9: App Store Preparation

### 1. Screenshots
Required sizes:
- 6.7" (iPhone 15 Pro Max): 1290 x 2796
- 6.5" (iPhone 14 Plus): 1284 x 2778
- 5.5" (iPhone 8 Plus): 1242 x 2208

Use `flutter screenshot` or real devices.

### 2. App Store Connect

1. Go to https://appstoreconnect.apple.com
2. Create new app
3. Fill in:
   - **App Name**: CivilAura
   - **Primary Language**: English
   - **Bundle ID**: com.civilaura.app
   - **SKU**: CIVILAURA001

### 3. App Information

**Description:**
```
CivilAura - Your Ultimate Civil Engineering Exam Companion

Master GATE, ESE, PSU exams with:
✅ 1000+ practice questions
✅ AI-powered tutor (Gemma 2B)
✅ Battle Mode (1v1)
✅ Study Groups
✅ Detailed analytics
✅ Offline support

Features:
• Comprehensive question bank
• Real-time leaderboards
• Achievement system
• Streak tracking
• Personalized learning paths

Perfect for civil engineering students preparing for competitive exams.
```

**Keywords:**
```
civil engineering, GATE, exam prep, quiz, study, learning, engineering
```

**Categories:**
- Primary: Education
- Secondary: Reference

### 4. Privacy Policy

Create privacy policy at: https://www.freeprivacypolicy.com/

Required sections:
- Data Collection (Email, Phone, Exam Data)
- Data Usage
- Third-party Services (Supabase, Razorpay, Firebase)
- User Rights
- Contact Information

Host at: `https://civilaura.com/privacy`

---

## Step 10: Submit for Review

1. **Archive build in Xcode:**
   - Product → Archive
   - Validate App
   - Distribute App → App Store Connect

2. **Fill in App Store Connect:**
   - Upload screenshots
   - Write What's New
   - Set pricing (Free with IAP)
   - Add privacy policy URL
   - Submit for review

**Review typically takes 24-48 hours**

---

## Step 11: TestFlight (Beta Testing)

```bash
# Build and upload to TestFlight
flutter build ipa --release
```

Upload `.ipa` file via Xcode or Application Loader.

Invite beta testers:
1. App Store Connect → TestFlight
2. Add internal testers (up to 100)
3. Add external testers (up to 10,000)
4. Share TestFlight link

---

## Common Issues

### Issue 1: CocoaPods Error
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter pub get
```

### Issue 2: Signing Error
- Verify Apple Developer account is active
- Check Bundle ID matches exactly
- Ensure provisioning profile is valid

### Issue 3: Firebase Not Working
- Verify `GoogleService-Info.plist` is in `ios/Runner/`
- Check bundle ID matches Firebase project
- Run `pod install` after adding Firebase

---

## App Store Optimization (ASO)

**Title:** CivilAura: GATE Exam Prep

**Subtitle:** Master Civil Engineering Exams

**Promotional Text:**
```
🚀 New: Battle Mode - Challenge friends!
📊 Advanced Analytics - Track your progress
🤖 AI Tutor - Get instant explanations
```

**What's New (v1.0.0):**
```
Welcome to CivilAura!

• 1000+ practice questions
• AI tutor powered by Gemma 2B
• 1v1 Battle Mode
• Study Groups
• Detailed performance analytics
• Offline support

Start your exam prep journey today!
```

---

## Monetization (In-App Purchases)

Configure in App Store Connect:

1. **Pro Monthly** - `com.civilaura.pro.monthly` - ₹299/month
2. **Premium Monthly** - `com.civilaura.premium.monthly` - ₹999/month
3. **Practice Pack** - `com.civilaura.practice.pack` - ₹499 (3 months)

---

## Analytics & Crash Reporting

**Add Firebase Analytics tracking:**

```dart
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final analytics = FirebaseAnalytics.instance;

  static void logScreenView(String screenName) {
    analytics.logScreenView(screenName: screenName);
  }

  static void logEvent(String name, Map<String, dynamic> params) {
    analytics.logEvent(name: name, parameters: params);
  }
}
```

---

## Post-Launch Checklist

- [ ] App submitted to App Store
- [ ] TestFlight beta live
- [ ] Privacy policy published
- [ ] Firebase Analytics configured
- [ ] Crash reporting enabled (Sentry/Firebase Crashlytics)
- [ ] Push notifications tested
- [ ] In-app purchases tested
- [ ] App Store screenshots uploaded
- [ ] Marketing materials ready

---

**Estimated Timeline:**
- iOS setup: 1-2 days
- Testing: 2-3 days
- App Store submission: 2-3 days (review time)
- **Total: ~1 week to App Store**

---

Good luck with your iOS launch! 🚀
