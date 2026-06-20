# Spendara - Mobile App

Flutter mobile application for AI-powered household expense management.

## Setup Instructions

### 1. Install Dependencies

```bash
cd mobile_app
flutter pub get
```

### 2. Configure Backend URL

Update the API client with your backend URL:

```dart
// lib/core/services/api_client.dart
baseUrl: 'http://YOUR_BACKEND_URL:8000',
```

For local development:
- Android emulator: `http://10.0.2.2:8000`
- iOS simulator: `http://localhost:8000`

### 3. Run the App

```bash
flutter run
```

## Project Structure

```
mobile_app/
├── lib/
│   ├── core/
│   │   ├── config/
│   │   │   └── app_theme.dart          # App theming
│   │   └── services/
│   │       └── api_client.dart         # API service
│   ├── features/
│   │   ├── auth/
│   │   │   └── presentation/
│   │   │       └── screens/
│   │   │           ├── login_screen.dart
│   │   │           └── register_screen.dart
│   │   └── dashboard/
│   │       └── presentation/
│   │           └── screens/
│   │               └── dashboard_screen.dart
│   └── main.dart                        # App entry point
├── pubspec.yaml
└── ...
```

## Features Implemented

### ✅ Completed
- [x] Project setup and configuration
- [x] Theme system (Light/Dark mode)
- [x] Login screen UI
- [x] Register screen UI
- [x] Dashboard navigation structure
- [x] API client with interceptors

### 🚧 In Progress
- [ ] Authentication integration with backend
- [ ] Expense CRUD operations
- [ ] Dashboard charts and analytics
- [ ] Receipt scanning UI
- [ ] AI assistant interface

### 📋 To Do
- [ ] State management with Riverpod
- [ ] Local caching
- [ ] Push notifications
- [ ] Offline support

## Running on Different Platforms

### Android
```bash
flutter run -d android
```

### iOS
```bash
flutter run -d ios
```

### Web
```bash
flutter run -d chrome
```

## Building for Production

### Android APK
```bash
flutter build apk --release
```

### iOS IPA
```bash
flutter build ios --release
```

## Testing

```bash
flutter test
```

## Code Generation

If using Riverpod annotations:
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Next Steps

1. **Authentication Integration**
   - Connect login/register screens to backend API
   - Implement token storage
   - Add session management

2. **Expense Management**
   - Create expense form
   - Build expense list with filtering
   - Add edit/delete functionality

3. **Dashboard**
   - Implement monthly summary cards
   - Add pie chart for category breakdown
   - Add line/bar chart for trends

4. **Receipt Scanner**
   - Camera integration
   - Image upload
   - Display OCR results

5. **AI Features**
   - Chat interface
   - Display insights
   - Smart categorization
