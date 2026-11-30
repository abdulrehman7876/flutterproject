# SkillBridge 🎓
> **Share Skills. Learn Together.**

SkillBridge is a modern, student-to-student skill exchange mobile platform built with **Flutter (Material Design 3)**, **Firebase Authentication**, **Cloud Firestore**, **Firebase Storage**, and **Firebase Cloud Messaging**. 

It enables university students to exchange practical skills on a barter basis (e.g. Student A teaches Graphic Design and learns Flutter from Student B) with zero monetary cost.

---

## 📱 Features

- **Branded Onboarding & Authentication**:
  - Animated SkillBridge splash screen and 3-slide value proposition walkthrough.
  - University registration with full name, university email, department, semester, and password.
  - Email verification gate before allowing students to send exchange requests.
  - Password recovery and reset via email.
  - Persistent authenticated session management.

- **Student Profile & Skill Management**:
  - Profile completion progress indicator.
  - Profile picture upload to Firebase Storage with automatic cache and fallback initials.
  - Dedicated "Skills I Can Teach" and "Skills I Want to Learn" management with duplicate prevention.
  - Proficiency level badges (Beginner, Intermediate, Advanced) and category tags.
  - Availability and preferred learning method (Online, In-Person, Both).

- **Discovery & Algorithmic Matching Engine**:
  - Rule-based complementary skill matching engine.
  - Clearly identifies **"MUTUAL MATCH"** (both students have complementary teaching and learning skills) and **"SKILL MATCH"**.
  - Multi-parameter filtering by skill category, campus university, availability, and learning method.
  - Search by skill name or student name.

- **Exchange Lifecycle Management**:
  - Request sending modal with skill pairing (offered skill vs requested skill).
  - Prevention of self-requests and duplicate pending requests.
  - Accept and decline incoming requests.
  - Automatically transitions accepted requests into active exchange records.

- **Real-Time 1-on-1 In-App Messaging**:
  - Real-time Firestore message streams.
  - Unread message counters and unread badges on the bottom navigation bar.
  - Direct chat launcher from active exchanges.

- **Study Session Scheduling**:
  - Arrange learning sessions with date picker, time picker, format (Online/In-Person), and Google Meet / campus location.
  - Session lifecycle tracking: Proposed, Confirmed, Rejected, Rescheduled, Cancelled.

- **Mutual Completion & 5-Star Reviews**:
  - Requires mutual confirmation from both students before marking an exchange completed.
  - Interactive 1 to 5 star rating and written review.
  - Display peer feedback on student profiles.

- **Community Safety & Moderation**:
  - Built-in reporting system for inappropriate profiles or messages.
  - Instant user blocking hiding profiles and preventing communication.
  - Role-protected **Admin Moderation Console** for platform admins to review reports, dismiss flags, or suspend accounts.

- **Modern UI & Theming**:
  - Material Design 3 design system with Deep Indigo (`#4338CA`) and Sky Blue (`#38BDF8`).
  - Native Light Mode and Dark Mode support.
  - Skeleton shimmer loaders, empty states, and feedback banners.

---

## 🏗️ Project Architecture

The application adopts a **Clean Feature-First Architecture**:

```
lib/
├── app.dart                   # Main MaterialApp.router with Theme & Global Providers
├── main.dart                  # Firebase initialization & app entrypoint
├── firebase_options.dart      # Platform Firebase configuration
├── core/
│   ├── constants/             # AppColors, AppConstants
│   ├── theme/                 # Light & Dark Material 3 ThemeData
│   ├── routes/                # GoRouter route hierarchy & bottom navigation shell
│   ├── utils/                 # Validators, formatters
│   ├── widgets/               # CustomButton, CustomTextField, SkillChip, StudentCard, etc.
│   └── services/              # NotificationService, StorageService, MatchingService
├── models/                    # Immutable typed models with fromMap/toMap/copyWith
│   ├── user_model.dart
│   ├── skill_model.dart
│   ├── exchange_request_model.dart
│   ├── exchange_model.dart
│   ├── conversation_model.dart
│   ├── message_model.dart
│   ├── session_model.dart
│   ├── notification_model.dart
│   ├── review_model.dart
│   └── report_model.dart
├── repositories/              # Isolated Firebase & Firestore database repositories
│   ├── auth_repository.dart
│   ├── user_repository.dart
│   ├── skill_repository.dart
│   ├── exchange_repository.dart
│   ├── messaging_repository.dart
│   ├── session_repository.dart
│   ├── notification_repository.dart
│   ├── review_repository.dart
│   └── moderation_repository.dart
└── features/                  # UI screens & dialogs organized by domain
    ├── authentication/
    ├── onboarding/
    ├── home/
    ├── explore/
    ├── profile/
    ├── skills/
    ├── exchange_requests/
    ├── exchanges/
    ├── messaging/
    ├── sessions/
    ├── notifications/
    ├── reviews/
    ├── safety/
    ├── admin/
    └── settings/
```

---

## 🗄️ Cloud Firestore Collections

1. `users`: Student profile documents identified by Firebase Auth UID.
2. `skills`: Teaching and learning skill listings with proficiency and categories.
3. `exchangeRequests`: Proposed skill exchanges between two students.
4. `exchanges`: Active and completed exchanges created upon request acceptance.
5. `conversations`: Direct 1-on-1 messaging threads with unread counts.
   - `conversations/{id}/messages`: Real-time chat message subcollection.
6. `sessions`: Study sessions arranged between paired students.
7. `notifications`: In-app notification alerts with deep links.
8. `reviews`: 5-star peer reviews submitted after exchange completion.
9. `reports`: Safety reports filed against suspicious profiles or messages.
10. `blockedUsers`: User blocking relations preventing interaction.

---

## 🚀 Getting Started

### 1. Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.13+ or higher)
- [Dart SDK](https://dart.dev/get-dart)
- An active Firebase project with Authentication (Email/Password), Firestore, Storage, and Cloud Messaging enabled.

### 2. Dependencies Installation
```bash
flutter pub get
```

### 3. Firebase Configuration
1. Install the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Configure your Firebase project:
   ```bash
   flutterfire configure --project=<your-firebase-project-id>
   ```
   This will update `lib/firebase_options.dart` with your live project credentials.
3. Deploy Firestore rules and indexes:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes,storage:rules
   ```

### 4. Running the Application
```bash
# Run on an Android emulator or connected device
flutter run
```

### 5. Running the Test Suite
```bash
flutter test
```

Static analysis check:
```bash
flutter analyze
```

---

## 🔒 Security Summary

- **Self-Ownership & Role Immutability**: Students can only edit their own profile fields. The `role` field cannot be elevated to `admin` by client requests.
- **Participant-Restricted Queries**: Exchange requests, active exchanges, conversations, and chat messages can only be read or modified by participating students.
- **Single Review Constraint**: Reviews can only be submitted once per completed exchange by actual participants.
- **Admin Moderation Isolation**: User suspension and report resolution are strictly locked to administrators.
- **Image Upload Constraints**: Storage rules restrict uploads to `image/*` MIME types and 5MB max file size.
