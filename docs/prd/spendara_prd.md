# Spendara – Product Requirements Document (PRD)

```md
# Spendara
AI-Powered Household Expense Management Platform

Version: 1.0
Status: Draft
Author: Teenie
Last Updated: 2026-03-10
```

---

# 1. Product Overview

## 1.1 Product Name

**Spendara**

## 1.2 Tagline

AI-Powered Smart Household Expense Manager

## 1.3 Product Vision

Spendara is a **mobile-first personal finance platform** designed to help individuals and families track, analyze, and optimize their household expenses using **AI-driven insights and automation**.

The platform simplifies financial awareness by allowing users to:

* Track expenses easily
* Scan and process bills
* Automatically categorize spending
* Get AI-powered financial insights
* Manage household finances collaboratively

Spendara focuses on **simplicity, intelligence, and automation** while maintaining **cost efficiency through free-tier infrastructure**.

---

# 2. Goals and Objectives

## 2.1 Primary Goals

1. Provide a **simple and intuitive expense tracking system**
2. Use **AI to enhance financial awareness**
3. Support **bill scanning and automated data extraction**
4. Enable **household-level expense monitoring**
5. Maintain a **fully free-tier architecture**

---

## 2.2 Success Metrics

| Metric                     | Target     |
| -------------------------- | ---------- |
| Monthly active users       | > 250      |
| Expense entries per user   | > 50/month |
| Bill scan success rate     | > 90%      |
| AI categorization accuracy | > 90%      |

---

# 3. Target Users

## Primary Users

### Individual Users

People tracking their personal expenses.

### Families / Shared Households

Multiple members managing shared expenses.

### Students / Young Professionals

Users wanting financial awareness.

---

# 4. Key Features

## 4.1 Authentication

Users must be able to:

* Register
* Login
* Logout
* Reset password

Authentication is handled using:

```
Supabase Auth
```

Supported methods:

* Email/password
* Google login (optional)

---

# 4.2 Expense Management

Users can add expenses through:

### Manual Entry

Fields:

```
amount
category
merchant
date
payment_method
notes
```

---

### Bill Scan

Users can:

```
Scan receipt
Upload bill image
```

Processing pipeline:

```
Image Upload
→ OCR extraction
→ AI parsing
→ User confirmation
→ Save expense
```

---

# 4.3 Expense Categories

Default categories:

```
Groceries
Food
Transport
Electricity
Water
Shopping
Medical
Entertainment
Other
```

Users can also:

```
Create custom categories
Edit categories
Delete categories
```

---

# 4.4 Dashboard

Dashboard should display:

### Monthly Overview

Metrics:

```
Total Spending
Top Category
Daily Average
Monthly Trend
```

Charts:

```
Category distribution (pie chart)
Monthly expenses (bar chart)
Spending trend (line chart)
```

---

# 4.5 Recurring Expenses

Users can create recurring entries for:

```
Rent
Electric bill
Subscriptions
Internet
```

System auto-generates entries based on recurrence rules.

---

# 4.6 Bill Reminders

Users can set reminders for recurring bills.

Example:

```
Electricity bill due tomorrow
```

Notification triggers include:

```
Push notification
In-app notification
```

---

# 4.7 AI Assistant

AI assistant helps users understand spending.

Example queries:

```
How much did I spend on groceries this month?
Why are my expenses higher this month?
```

---

# 4.8 AI Spending Insights

Examples:

```
You spent 35% more on food compared to last month.
Your highest spending category is groceries.
```

---

# 4.9 Smart Categorization

AI automatically categorizes expenses.

Example:

```
Swiggy → Food
Uber → Transport
Reliance Smart → Groceries
```

---

# 4.10 Smart Search

Users can search expenses using:

```
merchant
category
amount
date
keyword
```

Example:

```
pizza
electric bill
uber
```

---

# 4.11 Family Mode

Users can create shared groups.

Example:

```
Family
Roommates
Household
```

Members can:

```
Add expenses
View group spending
```

---

# 4.12 Export Data

Users can export expenses to:

```
CSV
Excel
PDF
```

---

# 5. AI System

## 5.1 AI Model

Primary model:

```
Groq + Llama 3.3 70B (llama-3.3-70b-versatile)
```

Fallback:

```
Regex-based parsing with confidence scoring
```

---

## 5.2 AI Responsibilities

AI handles:

```
Bill parsing
Expense categorization
Spending insights
Chat assistant
Budget suggestions
```

---

# 6. OCR Pipeline

OCR is used to extract bill text.

Recommended library:

```
PaddleOCR
```

Pipeline:

```
User uploads image
→ OCR extracts text
→ AI parses structured fields
→ Data stored
```

Images stored temporarily:

```
Retention: 30–60 days
```

---

# 7. System Architecture

```
Flutter Mobile App
        │
        │ REST API
        ▼
FastAPI Backend
        │
        ├── Supabase Auth
        ├── Supabase PostgreSQL
        ├── Supabase Storage
        ├── OCR Service
        └── AI Service
```

---

# 8. Technology Stack

## Frontend

```
Flutter
Dart
```

Libraries:

```
fl_chart
dio
riverpod
```

---

## Backend

```
FastAPI
Python
```

Libraries:

```
pydantic
sqlalchemy
httpx
```

---

## Database

```
Supabase PostgreSQL
```

---

## Storage

```
Supabase Storage
```

---

## OCR

```
PaddleOCR
```

---

## AI

```
Groq + Llama 3.3 70B
```

---

# 9. Database Schema

## Users

```
id
email
created_at
```

---

## Expenses

```
id
user_id
amount
category
merchant
date
payment_method
notes
created_at
```

---

## Categories

```
id
user_id
name
color
```

---

## Budgets

```
id
user_id
category
limit
```

---

## Groups

```
id
name
created_by
```

---

## Group Members

```
group_id
user_id
role
```

---

# 10. Security

Security requirements:

```
JWT authentication
Row-level security
Encrypted storage
Secure API keys
```

Sensitive data must never be exposed to frontend.

---

# 11. Deployment

Backend hosting:

```
Render
Railway
```

Database:

```
Supabase
```

Mobile distribution:

```
Google Play
```

---

# 12. Scalability

Future scalability considerations:

```
microservice architecture
AI pipeline separation
event-based processing
```

---

# 13. Non Functional Requirements

## Performance

API response time:

```
< 500ms
```

---

## Availability

Target uptime:

```
99%
```

---

## Data Retention

Bill images:

```
30–60 days
```

Expenses:

```
permanent
```

---

# 14. Risks

Potential risks include:

```
OCR accuracy
AI misclassification
Free-tier API limits
```

Mitigation strategies include:

```
manual correction
fallback models
caching
```

---

# 15. Future Roadmap

Future features:

```
Bank integrations
Expense predictions
Investment tracking
Budget automation
```

---

# 16. Folder Structure

Recommended monorepo structure.

```
spendara/
│
├── docs/
│   ├── prd/
│   │   └── spendara_prd.md
│   ├── architecture/
│   └── api/
│
├── mobile_app/
│   ├── lib/
│   │   ├── core/
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   ├── expenses/
│   │   │   ├── dashboard/
│   │   │   ├── ai_assistant/
│   │   │   └── categories/
│   │   ├── services/
│   │   ├── models/
│   │   └── ui/
│
├── backend/
│   ├── app/
│   │   ├── api/
│   │   ├── core/
│   │   ├── models/
│   │   ├── services/
│   │   ├── ai/
│   │   └── ocr/
│   │
│   ├── tests/
│   └── requirements.txt
│
├── scripts/
│
└── README.md
```

---

# 17. Design Principles

Spendara follows:

### SOLID principles

* **Single Responsibility**
* **Open/Closed**
* **Dependency Injection**
* **Interface separation**

---

# 18. Development Guidelines

### Code Quality

Requirements:

```
type-safe models
modular architecture
clear service layers
```

---

### API Design

Use:

```
REST standards
consistent JSON responses
```

Example response:

```
{
  "success": true,
  "data": {},
  "error": null
}
```

---

# 19. Contribution Guidelines

All contributors must:

```
follow linting rules
write tests
document APIs
```

---

# 20. Appendix

Related documentation:

```
API Specification
System Architecture
Database ER Diagram
```

---

END OF DOCUMENT

```