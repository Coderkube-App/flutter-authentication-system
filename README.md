# 🔐 Flutter Firebase Auth System

A complete authentication system built using Flutter and Firebase, supporting multiple sign-in methods including Email/Password, Google Sign-In, and Apple Sign-In.

---

## 🚀 Features

- ✅ Email & Password Authentication
- ✅ Google Sign-In (OAuth)
- ✅ Apple Sign-In (iOS)
- ✅ Firebase Authentication Integration
- ✅ Cloud Firestore User Data Storage
- ✅ New User Detection & Profile Creation
- ✅ Clean Architecture (Service + Controller)
- ✅ GetX State Management
- ✅ Loading & Error Handling UI

---

## 📱 Screens

- Login Screen
- Sign Up Screen
- Home Screen (after authentication)

---

## 🛠️ Tech Stack

- Flutter
- Firebase Authentication
- Cloud Firestore
- GetX
- Google Sign-In
- Sign In with Apple

---

## ⚙️ Setup Instructions

### 1. Clone the Repository

```bash
git clone https://github.com/your-repo/flutter_firebase_auth.git
cd flutter_firebase_auth
```

---

### 2. Install Dependencies

```bash
flutter pub get
```

---

### 3. Firebase Setup

#### 🔹 Create Firebase Project
- Go to Firebase Console
- Create a new project

#### 🔹 Add Apps
- Add Android & iOS apps
- Download config files:
    - `google-services.json` → `android/app/`
    - `GoogleService-Info.plist` → `ios/Runner/`

---

### 4. Enable Authentication Methods

In Firebase Console:

- Email/Password ✅
- Google Sign-In ✅
- Apple Sign-In ✅

---

### 5. iOS Setup (Important)

#### Enable Apple Sign-In
- Open project in Xcode
- Go to Runner → Signing & Capabilities
- Add **Sign In with Apple**

#### Set iOS Deployment Target
```
iOS 15.0+
```

#### Add URL Scheme (Google Sign-In)
Update `Info.plist` with `REVERSED_CLIENT_ID` from `GoogleService-Info.plist`

---

### 6. Android Setup

#### Add SHA-1 Key

```bash
cd android
./gradlew signingReport
```

- Copy SHA-1
- Add it to Firebase → Project Settings → Your Android App

---

### 7. Run the App

```bash
flutter run
```

---

## 🔑 Authentication Flow

### Email/Password
- User registers or logs in
- Firebase handles authentication

### Google Sign-In
- Uses Google OAuth
- Retrieves user info and authenticates with Firebase

### Apple Sign-In
- Uses secure nonce
- Authenticates via Apple → Firebase

---

## 🧠 Important Notes

- Apple returns email and name **only on first login**
- Always handle `null` values safely
- Ensure Bundle ID matches across:
    - Firebase
    - Xcode
    - Apple Developer

---

## ⚠️ Common Issues & Fixes

| Issue | Solution |
|------|--------|
| Module cloud_firestore not found | Run `pod install` and open `.xcworkspace` |
| Google Sign-In fails | Add SHA-1 and correct Firebase config |
| Apple Sign-In stuck | Check nonce, capability, and Firebase setup |
| Firestore permission denied | Update Firestore rules |
| Loader stuck after login | Use `finally { isLoading = false; }` |

---

## 🔐 Firestore Rules (Basic Example)

```js
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## 📄 License

This project is licensed under the Apache-2.0 License.