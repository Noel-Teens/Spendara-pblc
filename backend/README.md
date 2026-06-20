# Spendara - Backend

FastAPI backend for the Spendara AI-powered expense management platform.

## Setup Instructions

### 1. Create Virtual Environment

```bash
cd backend
python -m venv venv
venv\Scripts\activate  # Windows
# or
source venv/bin/activate  # Mac/Linux
```

### 2. Install Dependencies

```bash
pip install -r requirements.txt
```

### 3. Initialize Database

Execute the SQL script in Supabase SQL Editor:

1. Open [Supabase Dashboard]
2. Go to **SQL Editor** (left sidebar)
3. Click **New Query**
4. Copy contents from `database/schema.sql`
5. Paste and click **Run**

This will create all tables, indexes, and insert default categories.

### 4. Start the Server

```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

The API will be available at `http://localhost:8000`

### 4. Start the Server

Once running, visit:
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

## Project Structure

```
backend/
├── app/
│   ├── api/              # API routes
│   │   ├── auth_routes.py
│   │   ├── expense_routes.py
│   │   ├── dashboard_routes.py
│   │   └── category_routes.py
│   ├── core/             # Core configurations
│   │   ├── config.py
│   │   ├── security.py
│   │   ├── dependencies.py
│   │   ├── exceptions.py
│   │   └── supabase_client.py
│   ├── schemas/          # Pydantic schemas
│   │   └── schemas.py
│   ├── services/         # Business logic
│   │   ├── auth_service.py
│   │   ├── expense_service.py
│   │   ├── dashboard_service.py
│   │   └── category_service.py
│   └── main.py           # FastAPI application
├── tests/                # Test files (to be added)
├── .env                  # Environment variables
├── .gitignore
└── requirements.txt
```

## API Endpoints

### Authentication
- `POST /auth/register` - Register new user
- `POST /auth/login` - Login user

### Expenses
- `GET /expenses` - Get all expenses (with optional filters)
- `GET /expenses/{id}` - Get specific expense
- `POST /expenses` - Create new expense
- `PUT /expenses/{id}` - Update expense
- `DELETE /expenses/{id}` - Delete expense

### Dashboard
- `GET /dashboard/summary` - Get monthly summary
- `GET /dashboard/categories` - Get category breakdown
- `GET /dashboard/trend` - Get monthly trend

### Categories
- `GET /categories` - Get all categories
- `POST /categories` - Create custom category
- `PUT /categories/{id}` - Update category
- `DELETE /categories/{id}` - Delete category

## Testing with cURL

### Register User
```bash
curl -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'
```

### Login
```bash
curl -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password123"}'
```

## Next Steps

- [ ] Add AI service for bill parsing and insights
- [ ] Implement OCR integration
- [ ] Add recurring expenses functionality
- [ ] Implement family mode (groups)
- [ ] Add notification system
- [ ] Write unit and integration tests
- [ ] Deploy to production (Render/Railway)
