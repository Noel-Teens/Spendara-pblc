# Spendara System Architecture

Version: 1.0  
Project: Spendara  
Architecture Style: Mobile-first Modular Architecture  

---

# 1. Overview

Spendara is a **mobile-first expense management platform** that enables users to track and analyze household expenses using AI-driven insights.

The architecture is designed to be:

- Scalable
- Modular
- Cost-efficient
- Free-tier friendly

---

# 2. Architecture Principles

The system follows these principles:

- Clean Architecture
- SOLID Principles
- Service Layer Separation
- API-first design
- Stateless backend

---

# 3. High Level Architecture


Mobile App (Flutter)
│
│ REST API
▼
FastAPI Backend
│
├── Authentication (Supabase)
├── Expense Service
├── AI Service
├── OCR Service
├── Notification Service
│
└── Database (Supabase PostgreSQL)

Storage (Supabase Storage)

External Services
├── Groq API (Llama 3.3 70B)
└── PaddleOCR


---

# 4. C4 Model

---

# Level 1 – System Context

### Actors

User  
Primary user interacting with the Spendara mobile app.

### External Systems

Supabase  
Provides authentication, database, and storage.

Gemini AI  
Provides AI processing for receipt parsing and expense categorization.

Note: Migrated to Groq + Llama 3.3 70B in March 2026 for better performance (62% faster, 92% accuracy).

---

System Context Diagram


User
│
▼
Spendara Mobile App
│
▼
Spendara Backend API
│
├── Supabase Auth
├── Supabase DB
├── Supabase Storage
└── AI Services


---

# Level 2 – Container Diagram


Container: Flutter Mobile App
Purpose: User Interface and interaction

Container: FastAPI Backend
Purpose: Business logic and API gateway

Container: Supabase Database
Purpose: Persistent storage

Container: Supabase Storage
Purpose: Bill image storage

Container: AI Service
Purpose: Expense insights and categorization

Container: OCR Service
Purpose: Extract bill text


---

# Level 3 – Component Diagram (Backend)


FastAPI Backend

├── API Layer
│ ├── auth_routes
│ ├── expense_routes
│ ├── dashboard_routes
│ └── ai_routes
│
├── Service Layer
│ ├── auth_service
│ ├── expense_service
│ ├── ai_service
│ └── notification_service
│
├── Data Layer
│ ├── expense_repository
│ ├── category_repository
│ └── user_repository
│
├── AI Module
│ ├── categorization_engine
│ ├── insights_engine
│ └── chat_engine
│
└── OCR Module
    └── PaddleOCR Processor


---

# 5. Data Flow

## Expense Entry


User → Mobile App → API → Database


---

## Bill Scan Flow


User uploads bill image
↓
Image stored in Supabase Storage
↓
OCR extracts text
↓
AI structures bill data
↓
User confirms parsed data
↓
Expense saved in database


---

# 6. AI Processing Flow


Input

User Query or Bill Text

↓

AI Service

↓

Gemini Model

↓

Processed Output

↓

Response to User


---

# 7. Deployment Architecture


Flutter App
↓
FastAPI Backend (Render / Railway)
↓
Supabase Services
├── Auth
├── PostgreSQL
└── Storage

AI Services
└── Groq API (Llama 3.3 70B)


---

# 8. Scalability Considerations

Future upgrades:

- Microservices architecture
- Event queues for AI tasks
- Background workers
- Distributed caching
- Multi-language OCR support

---

# 9. Security

Security measures include:

- JWT authentication
- Supabase Row Level Security
- API rate limiting
- Secure key management