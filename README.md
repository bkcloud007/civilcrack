# CivilAura - README

**Production-Grade Civil Engineering Exam Platform**

[![Flutter](https://img.shields.io/badge/Flutter-3.27.1-blue)](https://flutter.dev)
[![Supabase](https://img.shields.io/badge/Supabase-Powered-green)](https://supabase.com)
[![License](https://img.shields.io/badge/License-Proprietary-red)]()

---

## 🚀 Overview

CivilAura is a comprehensive exam preparation platform for civil engineering students, featuring:

- **Offline-First Architecture**: Study anywhere with Hive encrypted storage
- **AI Tutor**: Gemma 2B for conversational explanations  
- **Gamification**: Achievements, streaks, XP, leaderboards
- **Social Features**:  Study groups, battle mode, real-time chat
- **Admin CRM**: Comprehensive management portal
- **Production-Ready**: Docker deployment, monitoring, backups

---

## 📱 Features

### For Students

- ✅ Phone OTP authentication
- ✅ 3 subscription tiers (Free/Pro/Premium)
- ✅ Unlimited practice exams
- ✅ Real-time leaderboards (Redis-powered)
- ✅ Streak tracking & achievements
- ✅ Detailed performance analytics
- ⏳ AI tutor (Gemma 2B) - Coming soon
- ⏳ Battle Mode (1v1) - Coming soon
- ⏳ Study Groups - Coming soon

### For Admins

- ✅ Real-time dashboard (users, revenue, engagement)
- ✅ User management
- ⏳ AI content pipeline (PDF → Bedrock → Questions)
- ⏳ Broadcast notifications
- ⏳ Feature flags control
- ⏳ WhatsApp automation

---

## 🏗️ Architecture

```
civilaura/
├── mobile/              # Flutter Android app
│   ├── lib/
│   │   ├── core/       # Services, models, controllers
│   │   ├── screens/    # UI screens
│   │   └── widgets/    # Reusable components
│   └── pubspec.yaml
│
├── backend/            # Docker infrastructure
│   ├── docker-compose.yml    # 11 services
│   ├── migrations/           # Database schema
│   ├── supabase/
│   │   └── functions/       # Edge Functions
│   ├── kong.yml             # API Gateway
│   ├── prometheus.yml       # Monitoring
│   └── alertmanager.yml     # Alerts
│
└── admin/              # Next.js CRM portal
    ├── app/
    ├── lib/
    └── package.json
```

---

## 🛠️ Tech Stack

### Mobile (Flutter)
- **State Management**: Provider, Riverpod
- **Local Database**: Hive (AES-256)
- **Backend**: Supabase (Auth, DB, Realtime, Storage)
- **Payments**: Razorpay
- **AI**: TensorFlow Lite (Gemma 2B)

### Backend (Docker)
- **Database**: PostgreSQL 15 + PgBouncer
- **Cache**: Redis 7 (leaderboards)
- **API Gateway**: Kong
- **Auth**: Supabase Auth (JWT)
- **Monitoring**: Prometheus + Grafana
- **Alerts**: AlertManager (WhatsApp, Email, Telegram)

### Admin (Next.js 14)
- **Framework**: Next.js 14 (App Router)
- **Styling**: Tailwind CSS
- **Charts**: Recharts
- **State**: Zustand

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.27.1+
- Docker & Docker Compose
- Node.js 18+

### 1. Clone Repository

```bash
git clone https://github.com/your-org/civilaura.git
cd civilaura
```

### 2. Backend Setup

```bash
cd backend

# Configure environment
cp .env.example .env
nano .env  # Add your secrets

# Start services
docker-compose up -d

# Run migrations
docker exec -it postgres psql -U postgres -f /migrations/001_initial_schema.sql
docker exec -it postgres psql -U postgres -f /migrations/002_seed_data.sql
```

### 3. Mobile App

```bash
cd mobile

# Install dependencies
flutter pub get

# Run on Chrome (for testing)
flutter run -d chrome

# Build APK
flutter build apk --release
```

### 4. Admin Portal

```bash
cd admin

# Install dependencies
npm install

# Development
npm run dev

# Production
npm run build
npm start
```

---

## 📊 Deployment

See [DEPLOYMENT.md](./DEPLOYMENT.md) for complete production deployment guide.

**Quick Deploy:**

```bash
# On Ubuntu 22.04 server
bash <(curl -s https://deploy.civilaura.com/install.sh)
```

---

## 🔐 Environment Variables

### Backend `.env`

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-key
POSTGRES_PASSWORD=your-db-password
REDIS_PASSWORD=your-redis-password
RAZORPAY_KEY_ID=rzp_live_...
RAZORPAY_KEY_SECRET=your-secret
```

### Mobile `lib/core/config.dart`

```dart
static const supabaseUrl = 'https://api.civilaura.com';
static const supabaseAnonKey = 'your-anon-key';
static const razorpayKeyId = 'rzp_live_...';
```

---

## 📈 Monitoring

Access Grafana dashboard at `https://grafana.civilaura.com`

**Key Metrics:**
- Active users (last 7 days)
- Exam attempts per hour
- API latency (P50, P95, P99)
- Database connections
- Redis hit rate
- Revenue (daily/monthly)

**Alerts:**
- CPU > 80%
- Memory > 90%
- Disk > 85%
- API errors > 10/min
- Payment failures

---

## 🧪 Testing

```bash
# Flutter unit tests
cd mobile
flutter test

# Integration tests
flutter drive --target=test_driver/app.dart

# Backend health check
curl https://api.civilaura.com/health
```

---

## 📝 API Documentation

API docs available at: `https://api.civilaura.com/docs`

**Key Endpoints:**

```
POST /auth/otp/send          # Send OTP
POST /auth/otp/verify        # Verify & login
GET  /exams                  # List exams
POST /exams/:id/start        # Start attempt
POST /exams/:id/submit       # Submit answers
GET  /leaderboard            # Global leaderboard
GET  /leaderboard/:subject   # Subject leaderboard
```

---

## 🤝 Contributing

This is a proprietary project. For internal team members:

1. Create feature branch: `git checkout -b feature/your-feature`
2. Commit changes: `git commit -m 'Add feature'`
3. Push: `git push origin feature/your-feature`4. Create Pull Request

---

## 📖 Documentation

- [Deployment Guide](./DEPLOYMENT.md)
- [Implementation Plan](./brain/implementation_plan.md)
- [API Reference](https://api.civilaura.com/docs)
- [Admin Guide](./admin/README.md)

---

## 📞 Support

- **Email**: support@civilaura.com
- **WhatsApp**: +91-XXXXXXXXXX
- **Dashboard**: https://admin.civilaura.com

---

## 📄 License

Copyright © 2026 CivilAura. All rights reserved.

---

## 🎯 Roadmap

**Q1 2026:**
- ✅ Core platform launch
- ✅ Razorpay payments
- ✅ Leaderboards
- ⏳ AI Tutor (Gemma 2B)
- ⏳ Battle Mode

**Q2 2026:**
- Study Groups
- Video explanations
- Mock exams (full GATE syllabus)
- iOS app

**Q3 2026:**
- AI-generated question paper
- Personalized study plans
- Peer tutoring marketplace

---

**Made with ❤️ for Civil Engineering Students**
