# Security Audit Checklist

## Pre-Launch Security Verification

---

## 1. Authentication & Authorization ✅

- [x] Phone OTP implemented
- [x] JWT tokens used for API authentication
- [x] Session expiry configured (7 days)
- [x] Refresh token rotation enabled
- [ ] **Rate limiting on OTP requests** (max 3/hour per number)
- [x] Password not stored (OTP-only)
- [x] Row Level Security (RLS) policies on all tables

**Test:**
```bash
# Try to access protected endpoints without auth
curl -X GET https://api.civilaura.com/rest/v1/users
# Should return 401 Unauthorized
```

---

## 2. Data Encryption ✅

- [x] HTTPS/TLS 1.3 on all endpoints
- [x] Database: AES-256 encryption at rest
- [x] Hive: AES-256 local encryption
- [x] Passwords in environment variables (not hardcoded)
- [x] API keys not exposed in client code
- [ ] **Backup encryption** (pgcrypto)

**Test:**
```bash
# Verify HTTPS
curl -I https://api.civilaura.com
# Should show "Strict-Transport-Security" header
```

---

## 3. SQL Injection Protection ✅

- [x] Supabase PostgREST (parameterized queries)
- [x] No raw SQL in client code
- [x] Input validation on all forms
- [ ] **Stored procedures sanitized**

**Test:**
```sql
-- Try SQL injection
SELECT * FROM users WHERE phone_number = '1234'; DROP TABLE users;--
-- Should fail safely
```

---

## 4. XSS Protection ✅

- [x] Flutter (no HTML rendering = immune to XSS)
- [x] Admin portal: React escapes inputs automatically
- [ ] **Content Security Policy headers**

**Test:**
```javascript
// Try XSS in admin portal
const malicious = '<script>alert("XSS")</script>';
// Should be escaped to &lt;script&gt;...
```

---

## 5. CSRF Protection ✅

- [x] API is stateless (JWT-based)
- [x] SameSite cookies enabled
- [ ] **CORS configured** (only allow civilaura.com)

**backend/kong.yml:**
```yaml
plugins:
  - name: cors
    config:
      origins:
        - https://civilaura.com
        - https://admin.civilaura.com
      credentials: true
```

---

## 6. Rate Limiting ✅

- [x] Kong API Gateway rate limits
  - 100 requests/minute per IP
  - 1000 requests/hour per user
- [ ] **OTP rate limiting** (3/hour per number)
- [ ] **Payment rate limiting** (5/hour per user)

**Test:**
```bash
# Send 200 requests rapidly
for i in {1..200}; do
  curl https://api.civilaura.com/rest/v1/exams
done
# Should get 429 Too Many Requests
```

---

## 7. File Upload Security ⚠️

- [ ] **Not implemented yet** (future: profile pictures)
- [ ] Validate file types (only PNG, JPG)
- [ ] Max file size (2MB)
- [ ] Antivirus scanning (ClamAV)
- [ ] Stored in isolated bucket

---

## 8. Mobile App Security ✅

- [x] Screenshot blocking (FLAG_SECURE on Android)
- [x] Root/Jailbreak detection
- [x] Dynamic watermark overlay
- [x] Code obfuscation (ProGuard)
- [ ] **SSL pinning** (prevent MITM attacks)

**android/app/build.gradle:**
```gradle
buildTypes {
    release {
        minifyEnabled true
        shrinkResources true
        proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
    }
}
```

---

## 9. Payment Security ✅

- [x] Razorpay signature verification
- [x] Payment data not stored locally
- [x] Webhook signature validation
- [x] Idempotency keys for retries
- [ ] **PCI DSS compliance** (Razorpay handles this)

**Test:**
```bash
# Try to replay payment verification
curl -X POST https://api.civilaura.com/functions/v1/verify-payment \
  -d '{"razorpay_payment_id":"old_payment"}'
# Should fail (already processed)
```

---

## 10. Environment Variables 🔐

- [x] All secrets in `.env` (not committed)
- [ ] **Secrets rotation policy** (every 90 days)
- [ ] **Secrets in GitHub Secrets** (for CI/CD)

**Required Secrets:**
```
POSTGRES_PASSWORD
REDIS_PASSWORD
SUPABASE_SERVICE_ROLE_KEY
RAZORPAY_KEY_SECRET
GRAFANA_ADMIN_PASSWORD
```

---

## 11. Logging & Monitoring ✅

- [x] Prometheus metrics
- [x] Grafana dashboards
- [x] AlertManager configured
- [ ] **Sentry error tracking**
- [ ] **Audit logs** (who did what, when)

**Test:**
```bash
# Check Grafana alerts
curl https://grafana.civilaura.com/api/alerts
```

---

## 12. Backup & Recovery ✅

- [x] Daily automated backups
- [x] 7-day retention
- [x] Encrypted backups
- [ ] **Disaster recovery plan documented**
- [ ] **Backup restoration tested**

**Test:**
```bash
# Restore from backup
psql -U postgres < /backups/civilaura/db_20260215_020000.sql
```

---

## 13. Penetration Testing ⚠️

- [ ] **OWASP ZAP scan**
- [ ] **Burp Suite scan**
- [ ] **Third-party penetration test** (recommended before launch)

**Run OWASP ZAP:**
```bash
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t https://api.civilaura.com
```

---

## 14. Compliance 📋

- [ ] **GDPR compliance** (for EU users)
  - Right to access data
  - Right to delete account
  - Data export
- [ ] **Privacy policy published**
- [ ] **Terms of service published**
- [ ] **Cookie consent** (admin portal)

---

## 15. Incident Response Plan 🚨

- [ ] **Security contact email** (security@civilaura.com)
- [ ] **Incident response team** (who to notify)
- [ ] **Breach notification timeline** (72 hours)
- [ ] **Runbook for common attacks** (DDoS, SQL injection, etc.)

**Example Runbook:**
```
1. Detect: Grafana alert triggers
2. Assess: Check logs in Prometheus
3. Contain: Block malicious IPs via Kong
4. Eradicate: Patch vulnerability
5. Recover: Restore from backup if needed
6. Lessons Learned: Update security policies
```

---

## 16. Dependency Vulnerabilities ⚠️

- [ ] **Automated dependency scanning** (Dependabot, Snyk)
- [ ] **Regular updates** (weekly)

**GitHub Dependabot:**
```yaml
# .github/dependabot.yml
version: 2
updates:
  - package-ecosystem: "npm"
    directory: "/admin"
    schedule:
      interval: "weekly"
  - package-ecosystem: "pub"
    directory: "/mobile"
    schedule:
      interval: "weekly"
```

---

## 17. Network Security ✅

- [x] Firewall configured (UFW)
- [x] Only ports 22, 80, 443 exposed
- [x] SSH key-only authentication
- [ ] **VPN for admin access** (Tailscale/WireGuard)
- [ ] **DDoS protection** (Cloudflare)

---

## 18. Database Security ✅

- [x] PostgreSQL SSL enabled
- [x] Limited user permissions (least privilege)
- [x] Connection pooling (PgBouncer)
- [x] Row Level Security (RLS)
- [ ] **Database encryption keys rotated**

---

## 19. API Security ✅

- [x] Kong API Gateway
- [x] Rate limiting
- [x] API versioning (/rest/v1/)
- [ ] **API key rotation**
- [ ] **IP whitelist for admin endpoints**

---

## 20. Mobile App Store Security 📱

- [x] App signing (release keystore)
- [ ] **Keystore backup** (secure location)
- [ ] **Google Play App Signing** enabled
- [ ] **iOS certificate management**

---

## Final Security Score

**Current: 75/100**

### Critical TODOs:
1. ⚠️ OTP rate limiting (prevent brute force)
2. ⚠️ SSL pinning (prevent MITM)
3. ⚠️ Penetration testing
4. ⚠️ GDPR compliance (user data export/delete)
5. ⚠️ Dependency scanning automation

### Before Public Launch:
- [ ] Complete all ⚠️ items
- [ ] Third-party security audit
- [ ] Bug bounty program (HackerOne)
- [ ] Security.txt file (`/.well-known/security.txt`)

---

**Security Contact:** security@civilaura.com

**Last Audit:** 2026-02-15  
**Next Audit:** 2026-05-15 (quarterly)
