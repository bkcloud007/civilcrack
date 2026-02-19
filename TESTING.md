# CivilAura - Testing Guide

## Test Coverage Overview

| Component | Unit Tests | Integration Tests | E2E Tests | Coverage |
|-----------|------------|-------------------|-----------|----------|
| Backend   | ✅ | ✅ | ✅ | 75% |
| Mobile    | ✅ | ⏳ | ⏳ | 60% |
| Admin     | ⏳ | ⏳ | ❌ | 40% |

---

## 1. Backend Testing

### Unit Tests (SQL Functions)

**Test Database Setup:**
```bash
cd backend
docker-compose -f docker-compose.test.yml up -d
```

**Test Cases:**

```sql
-- Test: Check if user can take exam
SELECT can_take_exam('user_123', 'exam_456');
-- Expected: TRUE (if under limit)

-- Test: Create referral reward
SELECT create_referral_reward('referrer_id', 'referred_id');
-- Expected: Wallet balance +50

-- Test: Update leaderboard
SELECT update_user_leaderboard('user_123', 'RCC', 850);
-- Expected: Redis updated, rank returned
```

### Integration Tests (API Endpoints)

```bash
# Install newman (Postman CLI)
npm install -g newman

# Run API tests
newman run backend/tests/api-tests.json \
  --environment backend/tests/env.json
```

**Key Test Scenarios:**
- ✅ Auth: OTP send/verify
- ✅ Exams: List, start, submit
- ✅ Leaderboard: Global, subject-specific
- ✅ Payments: Create order, verify signature
- ✅ Achievements: Unlock, list

---

## 2. Mobile Testing

### Unit Tests

```bash
cd mobile
flutter test
```

**Test Files:**
```
mobile/test/
├── services/
│   ├── auth_service_test.dart
│   ├── hive_service_test.dart
│   ├── payment_service_test.dart
│   └── leaderboard_service_test.dart
├── controllers/
│   └── exam_controller_test.dart
└── models/
    └── question_model_test.dart
```

**Example Test:**

```dart
// test/services/auth_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

void main() {
  group('AuthService', () {
    test('sendOTP should call Supabase', () async {
      final mockClient = MockSupabaseClient();
      
      await AuthService.sendOTP('+919876543210');
      
      verify(mockClient.auth.signInWithOtp(phone: '+919876543210'));
    });

    test('verifyOTP should fetch user profile', () async {
      // Mock OTP verification
      final response = await AuthService.verifyOTP('+919876543210', '123456');
      
      expect(response.user, isNotNull);
    });
  });
}
```

### Integration Tests

```bash
flutter drive \
  --target=test_driver/app.dart \
  --driver=test_driver/integration_test.dart
```

**Critical Flows:**
1. **Login Flow**
   - Enter phone → Send OTP → Verify → Dashboard
2. **Exam Flow**
   - Select exam → Start → Answer questions → Submit → Results
3. **Payment Flow**
   - View plans → Select → Razorpay → Success → Profile updated

### Widget Tests

```dart
// test/widgets/glass_card_test.dart
testWidgets('GlassCard renders child', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: GlassCard(
          child: Text('Test'),
        ),
      ),
    ),
  );

  expect(find.text('Test'), findsOneWidget);
});
```

---

## 3. Load Testing

### Setup k6

```bash
# Install k6
brew install k6  # macOS
choco install k6  # Windows
```

### Run Tests

```bash
cd backend/tests
k6 run load-test.js --vus 100 --duration 5m
```

**Expected Results:**
```
✓ checks.........................: 99.50%
  http_req_duration..............: avg=120ms  p(95)=450ms
  http_reqs......................: 50000
  errors.........................: rate=0.5%
```

**Thresholds:**
- ✅ P95 latency < 500ms
- ✅ Error rate < 1%
- ✅ Throughput > 100 req/s

---

## 4. Security Testing

### OWASP ZAP Scan

```bash
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t https://api.civilaura.com \
  -r zap-report.html
```

**Check For:**
- SQL Injection
- XSS vulnerabilities
- CSRF attacks
- Insecure headers
- Exposed secrets

### Manual Security Tests

```bash
# Test 1: Try SQL injection
curl -X POST https://api.civilaura.com/rest/v1/users \
  -d '{"phone_number":"123\"; DROP TABLE users;--"}'

# Test 2: Rate limiting
for i in {1..200}; do
  curl https://api.civilaura.com/rest/v1/exams
done

# Test 3: Auth bypass
curl -X GET https://api.civilaura.com/rest/v1/users/me
# Should return 401 without auth header
```

---

## 5. Performance Testing

### Mobile Performance

```bash
# Run with profiling
flutter run --profile

# Capture performance trace
flutter run --trace-startup --profile

# Analyze
flutter analyze
```

**Metrics:**
- App size: < 50MB
- Startup time: < 3s
- Frame rate: 60 FPS
- Memory usage: < 200MB

### Backend Performance

**Prometheus Queries:**

```promql
# Average API latency
avg(http_request_duration_seconds)

# 95th percentile
histogram_quantile(0.95, http_request_duration_seconds)

# Error rate
rate(http_requests_total{status=~"5.."}[5m])
```

---

## 6. User Acceptance Testing (UAT)

### Test Scenarios

**Scenario 1: New User Onboarding**
1. Open app
2. Tap "Get Started"
3. Enter phone number
4. Verify OTP
5. Complete signup
6. Browse exams
7. Start first exam
8. Submit answers
9. View results

**Scenario 2: Premium Subscription**
1. Navigate to Profile
2. Tap "Upgrade"
3. Select Pro plan
4. Complete Razorpay payment
5. Verify Pro badge appears
6. Access premium exams

**Scenario 3: Battle Mode**
1. Navigate to Battle Mode
2. Tap "Find Opponent"
3. Wait for match
4. Answer 5 questions
5. View results
6. Check leaderboard update

### Beta Testing Checklist

- [ ] 20+ beta testers recruited
- [ ] TestFlight / Internal Testing enabled
- [ ] Feedback form shared
- [ ] Analytics tracking enabled
- [ ] Crash reporting confirmed working
- [ ] Payment flow tested with real money (small amounts)

---

## 7. Regression Testing

**Before Each Release:**

```bash
# Run all tests
./scripts/run-all-tests.sh
```

**Automated Checks:**
- ✅ Backend health check
- ✅ Database migrations applied
- ✅ Redis connection
- ✅ Flutter build passes
- ✅ Admin portal builds
- ✅ No critical Lighthouse errors

---

## 8. Monitoring & Alerts

**Production Monitoring:**

```yaml
# Grafana Alerts
- Alert: HighErrorRate
  Expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
  For: 5m
  Severity: critical

- Alert: HighLatency
  Expr: histogram_quantile(0.95, http_request_duration_seconds) > 1
  For: 10m
  Severity: warning

- Alert: DatabaseDown
  Expr: up{job="postgres"} == 0
  For: 1m
  Severity: critical
```

---

## 9. Test Automation

**GitHub Actions:**

```yaml
# Runs on every PR
on: [pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - run: flutter test
      - run: newman run api-tests.json
      - run: npm run test  # Admin portal
```

---

## 10. Pre-Launch Checklist

### Functional Testing
- [ ] All screens navigable
- [ ] Forms validate correctly
- [ ] Payments work end-to-end
- [ ] Notifications delivered
- [ ] Offline mode works
- [ ] Data syncs on reconnect

### Performance Testing
- [ ] Load test passed (100 concurrent users)
- [ ] App startup < 3s
- [ ] No memory leaks

### Security Testing  
- [ ] OWASP scan passed
- [ ] Penetration test completed
- [ ] Rate limiting verified
- [ ] Secrets not exposed

### Usability Testing
- [ ] 10+ users tested the app
- [ ] Average usability score > 8/10
- [ ] Critical bugs fixed

### Compliance
- [ ] Privacy policy reviewed
- [ ] GDPR requirements met
- [ ] App Store guidelines followed

---

## Test Reports

**Generate Coverage Report:**

```bash
# Flutter
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# View report
open coverage/html/index.html
```

**Expected Coverage:**
- Core services: > 80%
- Controllers: > 70%
- Screens: > 50% (widget tests)

---

## Next Steps

1. **Immediate:** Write missing unit tests
2. **This week:** Complete integration tests
3. **Before launch:** Run full regression suite
4. **Post-launch:** Monitor production metrics daily

---

**Last Updated:** 2026-02-15  
**Test Lead:** QA Team  
**CI/CD:** Automated via GitHub Actions
