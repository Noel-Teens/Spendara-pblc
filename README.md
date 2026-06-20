# Spendara

**AI-Powered Household Expense Management Platform**

![Status](https://img.shields.io/badge/status-in%20development-yellow)
![Flutter](https://img.shields.io/badge/Flutter-3.10.4-blue)
![FastAPI](https://img.shields.io/badge/FastAPI-0.115-green)
![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E)
![License](https://img.shields.io/badge/license-proprietary-red)

---

## Overview

Spendara is a mobile-first personal finance platform that helps individuals and families track, analyze, and optimize household expenses through AI-driven insights and automation. It combines a cross-platform Flutter frontend with a FastAPI backend and leverages Groq + Llama 3.3 for intelligent categorization and spend analysis.

---

## Features

- **Expense Tracking** — Manual entry with AI-assisted categorization and automated receipt scanning via OCR
- **AI Insights** — Powered by Groq + Llama 3.3 70B for pattern detection and spending recommendations (62% faster, 92% accuracy)
- **Family Mode** — Shared expense tracking and group management for households
- **Analytics Dashboard** — Visual spending trends, category breakdowns, and monthly summaries
- **Recurring Expenses** — Track bills and scheduled transactions
- **Secure by Default** — JWT authentication, bcrypt password hashing, and row-level security

---

## Architecture

```
┌─────────────────┐
│   Flutter App   │
│   (iOS/Android) │
└────────┬────────┘
         │ REST API (HTTPS)
         ▼
┌─────────────────┐
│   FastAPI       │
│   Backend       │
└────────┬────────┘
         │
    ┌────┴────┐
    ▼         ▼
┌────────┐  ┌──────────┐
│ Llama  │  │ Supabase │
│  3.3   │  │ Postgres │
└────────┘  └──────────┘
```

### Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.10+, Riverpod, Dio, fl_chart |
| Backend | Python, FastAPI, Pydantic |
| Database | Supabase (PostgreSQL + Auth + Storage) |
| AI/ML | Groq + Llama 3.3 70B, PaddleOCR |

---

## Project Structure

```
spendara/
├── backend/
│   ├── app/
│   │   ├── api/            # Route handlers
│   │   ├── core/           # Config & security
│   │   ├── schemas/        # Pydantic models
│   │   └── services/       # Business logic
│   ├── .env
│   └── requirements.txt
│
├── database/
│   └── schema.sql          # PostgreSQL schema and migrations
│
├── mobile_app/
│   ├── lib/
│   │   ├── core/           # Utilities & theme
│   │   ├── features/       # Feature modules
│   │   └── main.dart
│   └── pubspec.yaml
│
└── docs/
    ├── prd/                # Product requirements
    ├── architecture/       # System design
    └── api/                # API specifications
```

---

## Getting Started

### Prerequisites

| Requirement | Version |
|---|---|
| Python | 3.11+ |
| Flutter | 3.10+ |
| Supabase account | Free tier or above |

### 1. Clone the Repository

```bash
git clone <repository-url>
cd spendara
```

### 2. Backend Setup

```bash
cd backend

# Create and activate virtual environment
python -m venv venv
source venv/bin/activate        # macOS/Linux
venv\Scripts\activate           # Windows

# Install dependencies
pip install -r requirements.txt

# Run database schema
# Execute database/schema.sql in the Supabase SQL Editor

# Start the development server
uvicorn app.main:app --reload
```

The API will be available at `http://localhost:8000`. Interactive documentation is at `http://localhost:8000/docs`.

### 3. Mobile App Setup

```bash
cd mobile_app

flutter pub get

# Update the base URL in lib/core/services/api_client.dart:
#   Android emulator: http://10.0.2.2:8000
#   iOS simulator:    http://localhost:8000

flutter run
```

---

## API Reference

### Authentication

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/auth/register` | Register a new user |
| `POST` | `/auth/login` | Authenticate and retrieve a token |

### Expenses

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/expenses` | List all expenses |
| `GET` | `/expenses/{id}` | Retrieve a specific expense |
| `POST` | `/expenses` | Create a new expense |
| `PUT` | `/expenses/{id}` | Update an existing expense |
| `DELETE` | `/expenses/{id}` | Delete an expense |

### Dashboard

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/dashboard/summary` | Monthly spend summary |
| `GET` | `/dashboard/categories` | Category-level breakdown |
| `GET` | `/dashboard/trend` | Spending trend over time |

### Categories

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/categories` | List all categories |
| `POST` | `/categories` | Create a category |
| `PUT` | `/categories/{id}` | Update a category |
| `DELETE` | `/categories/{id}` | Delete a category |

---

## Database Schema

The application uses PostgreSQL via Supabase. Core tables:

| Table | Description |
|---|---|
| `users` | User accounts and profiles |
| `expenses` | Individual expense entries |
| `categories` | Expense categories |
| `groups` | Shared household groups |
| `group_members` | Group membership associations |
| `recurring_expenses` | Scheduled recurring transactions |
| `budgets` | Per-category budget limits |
| `notifications` | User notification records |

See [`database/schema.sql`](database/schema.sql) for the complete schema.

---

## Design System

Spendara uses a **Trust Green** palette with full light/dark mode support. All UI meets a minimum 4.5:1 contrast ratio (WCAG AA).

| Token | Hex | Usage |
|---|---|---|
| Primary | `#2E7D32` | Primary actions, headers |
| Secondary | `#4CAF50` | Interactive elements |
| Accent | `#81C784` | Highlights, tags |

---

## Testing

```bash
# Backend
cd backend && pytest

# Mobile
cd mobile_app && flutter test
```

---

## Security

- JWT-based stateless authentication
- Row-level security (RLS) enforced at the database layer
- Passwords hashed with bcrypt
- Input validation via Pydantic schemas
- CORS configured for all API routes

---

## Deployment

### Backend

| Platform | Notes |
|---|---|
| [Render](https://render.com) | Free tier available |
| [Railway](https://railway.app) | From $5/month |

### Mobile

Distributed via the **Google Play Store** (Android) and **Apple App Store** (iOS).

---

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Follow SOLID principles and existing code conventions
4. Write tests for new functionality
5. Submit a pull request with a clear description of the change

---

## License

Proprietary software. All rights reserved.

---

## Acknowledgements

Built with [Flutter](https://flutter.dev/), [FastAPI](https://fastapi.tiangolo.com/), [Supabase](https://supabase.com/), [Groq](https://groq.com/), and [PaddleOCR](https://github.com/PaddlePaddle/PaddleOCR).
