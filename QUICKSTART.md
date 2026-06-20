# 🚀 Quick Start Guide

Get Spendara up and running in minutes!

---

## Prerequisites

- ✅ Python 3.11+ installed
- ✅ Flutter 3.10+ installed
- ✅ Supabase account
- ✅ Code editor (VS Code recommended)

---

## Step 1: Setup Backend (5 minutes)

### Open Terminal in backend folder
```bash
cd backend
```

### Create Virtual Environment
**Windows:**
```bash
python -m venv venv
venv\Scripts\activate
```

**Mac/Linux:**
```bash
python3 -m venv venv
source venv/bin/activate
```

### Install Dependencies
```bash
pip install -r requirements.txt
```

### Initialize Database

1. Open [Supabase Dashboard]
2. Go to **SQL Editor** (left sidebar)
3. Click **New Query**
4. Copy contents from `database/schema.sql`
5. Paste and click **Run**

### Start Backend Server
```bash
uvicorn app.main:app --reload
```

✅ You should see: `Uvicorn running on http://0.0.0.0:8000`

### Test Backend
Open browser: `http://localhost:8000/health`

You should see:
```json
{
  "status": "healthy",
  "environment": "development"
}
```

---

## Step 2: Setup Mobile App (5 minutes)

### Open New Terminal in mobile_app folder
```bash
cd mobile_app
```

### Install Flutter Dependencies
```bash
flutter pub get
```

### Configure Backend URL

Edit `lib/core/services/api_client.dart`:

**For Android Emulator:**
```dart
baseUrl: 'http://10.0.2.2:8000',
```

**For iOS Simulator:**
```dart
baseUrl: 'http://localhost:8000',
```

**For Physical Device (same network):**
```dart
baseUrl: 'http://YOUR_COMPUTER_IP:8000',
```

### Run the App
```bash
flutter run
```

✅ App should launch on your device/emulator

---

## Step 3: Test the Application

### 1. Register Account
- Open app
- Tap "Register"
- Enter email: `test@example.com`
- Enter password: `password123`
- Tap "Create Account"

### 2. Login
- Enter credentials
- Tap "Login"
- You should reach the dashboard

### 3. Test API Directly (Optional)

**Register:**
```bash
curl -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'
```

**Login:**
```bash
curl -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'
```

---

## 🎉 You're Ready!

Both backend and frontend are now running. You can:

- ✅ Register and login
- ✅ Navigate through the app
- ✅ See placeholder screens

---

## Next Steps

### Add Your First Expense via API

```bash
# Get token from login response first
TOKEN="your_access_token_here"

curl -X POST http://localhost:8000/expenses \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "amount": 50.00,
    "category_id": "UUID_FROM_CATEGORIES_TABLE",
    "merchant": "Test Store",
    "date": "2026-03-13",
    "notes": "My first expense"
  }'
```

### View API Documentation

Visit: `http://localhost:8000/docs`

Interactive Swagger UI with all endpoints!

---

## Troubleshooting

### Backend won't start

**Error: Module not found**
```bash
pip install -r requirements.txt --upgrade
```

**Error: Port already in use**
```bash
# Change port in .env
APP_PORT=8001
```

### Mobile app can't connect

**Android emulator connection refused**
- Use `http://10.0.2.2:8000` instead of localhost
- Make sure backend is running

**iOS simulator connection refused**
- Check if backend firewall allows connections
- Try `http://localhost:8000`

### Database errors

**Table doesn't exist**
- Re-run `database/schema.sql` in Supabase SQL Editor
- Check if migration completed successfully

---

## Development Tips

### Hot Reload Backend
After code changes, uvicorn auto-reloads. No need to restart!

### Hot Reload Flutter
Press `r` in terminal or save file in IDE.

### Debug Mode
Add print statements:
```python
# Backend
print("Debug info")

# Flutter
debugPrint('Debug info');
```

---

Need help? Check the full documentation in `docs/` folder!
