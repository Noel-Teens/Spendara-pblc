# Spendara Backend Architecture (FastAPI)

Version: 1.0

---

# Architecture Pattern

The backend follows:

Clean Architecture + Service Layer + Repository Pattern

This ensures:

* Separation of concerns
* Testability
* Scalability
* Maintainability

---

# Backend Folder Structure

backend/

app/

api/
API route definitions

core/
core configurations

models/
database models

schemas/
pydantic schemas

services/
business logic

repositories/
database access layer

ai/
AI integration

ocr/
OCR pipeline

utils/
helper utilities

tests/

---

# Detailed Structure

backend/

app/

api/

auth_routes.py
expense_routes.py
dashboard_routes.py
ai_routes.py

---

core/

config.py
security.py
dependencies.py

---

models/

user_model.py
expense_model.py
category_model.py
group_model.py

---

schemas/

user_schema.py
expense_schema.py
category_schema.py
ai_schema.py

---

repositories/

user_repository.py
expense_repository.py
category_repository.py

---

services/

auth_service.py
expense_service.py
dashboard_service.py
notification_service.py

---

ai/

ai_service.py
categorization_engine.py
insights_engine.py
chat_engine.py

---

ocr/

ocr_processor.py

---

utils/

logger.py
helpers.py

---

# Request Flow Example

User → API → Service → Repository → Database

Example

POST /expenses

expense_routes → expense_service → expense_repository → database

---

# Dependency Injection

FastAPI dependency injection is used for:

* database sessions
* authentication
* service instances

---

# Error Handling

Centralized error handling middleware.

Example error response:

{
"success": false,
"error": "Invalid request"
}

---

# Logging

Logging should include:

* API calls
* errors
* AI requests

---

# Testing

Testing framework:

pytest

Test coverage includes:

* API routes
* services
* AI components

---
