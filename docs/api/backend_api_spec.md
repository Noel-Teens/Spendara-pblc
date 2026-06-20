# Spendara Backend API Specification

Version: 1.0  
Framework: FastAPI  
Protocol: REST  

---

# 1. Authentication

## Register

POST /auth/register

Request

{
  "email": "user@email.com",
  "password": "password"
}

Response

{
  "success": true,
  "user_id": "uuid"
}

---

## Login

POST /auth/login

Response

{
  "access_token": "jwt_token",
  "user": {}
}

---

# 2. Expense APIs

## Create Expense

POST /expenses

Request

{
  "amount": 250,
  "category": "Food",
  "merchant": "Swiggy",
  "date": "2026-03-10",
  "notes": "Dinner"
}

Response

{
  "success": true,
  "expense_id": "uuid"
}

---

## Get Expenses

GET /expenses

Query Params

user_id  
category  
date_range

Response

{
  "expenses": []
}

---

## Delete Expense

DELETE /expenses/{id}

---

# 3. Bill Scan

POST /expenses/scan

Request

multipart/form-data

file: bill_image

Response

{
  "merchant": "Reliance Smart",
  "amount": 1420,
  "date": "2026-03-10",
  "category": "Groceries"
}

---

# 4. Dashboard APIs

GET /dashboard/summary

Response

{
  "monthly_total": 12000,
  "top_category": "Groceries",
  "daily_average": 400
}

---

# 5. Categories

GET /categories

POST /categories

DELETE /categories/{id}

---

# 6. AI Assistant

POST /ai/chat

Request

{
  "message": "How much did I spend on groceries this month?"
}

Response

{
  "answer": "You spent ₹3200 on groceries this month."
}

---

# 7. AI Insights

GET /ai/insights

Response

{
  "insights": [
    "Food spending increased by 20%",
    "Groceries are your largest expense"
  ]
}
