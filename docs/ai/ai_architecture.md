# Spendara AI Architecture

Version: 1.0
Purpose: Define AI systems used for intelligent expense management.

---

# 1. Overview

Spendara uses AI to automate and enhance financial tracking.
AI components provide:

* Bill parsing
* Expense categorization
* Financial insights
* Natural language assistant
* Budget suggestions

The AI system is designed to be:

* Modular
* Replaceable
* Cost-efficient
* Free-tier compatible

---

# 2. AI Capabilities

## Bill Parsing

Convert OCR bill text into structured expense data.

Example Input:

Reliance Smart
Date: 10/03/2026
Total: ₹1420

Example Output:

{
"merchant": "Reliance Smart",
"amount": 1420,
"date": "2026-03-10",
"category": "Groceries"
}

---

## Expense Categorization

Automatically determine category.

Example:

Input:
Swiggy ₹350

Output:

Food

---

## Spending Insights

AI analyzes historical expenses.

Examples:

* Food spending increased 20% this month
* Groceries account for 35% of spending

---

## AI Chat Assistant

Natural language financial queries.

Examples:

"How much did I spend on groceries?"

"What is my highest spending category?"

---

## Budget Recommendation

AI generates monthly budgets.

Example Output:

Groceries: ₹5000
Food: ₹2500
Transport: ₹2000

---

# 3. AI Models

Primary Model

Groq + Llama 3.3 70B (llama-3.3-70b-versatile)

Fallback Mode

Regex-based parsing with confidence scoring


---

# 4. AI Processing Pipeline

Bill Processing Pipeline

User Uploads Image
↓
Image stored in Supabase Storage
↓
OCR extracts raw text (PaddleOCR)
↓
Groq API + Llama 3.3 parses structured fields
↓
User confirmation
↓
Data stored in database

---

# 5. OCR System

OCR Library

PaddleOCR

Reason:

* Open source
* High accuracy for receipts
* Runs locally

---

# 6. Prompt Engineering

Example Prompt for Bill Parsing

Extract merchant name, total amount, date, and category from the bill text.

Return JSON only.

Bill text:
{OCR_TEXT}

---

# 7. AI Service Architecture

AI Service Layer

ai_service
│
├── bill_parser
├── expense_categorizer
├── insights_generator
└── chat_assistant

Each component is modular and replaceable.

---

# 8. AI Cost Optimization

Strategies:

* Cache AI responses
* Limit request frequency
* Use lightweight models for categorization

---

# 9. Future AI Enhancements

Potential upgrades:

* Multi-language support (currently English)
* Batch processing for multiple receipts
* Receipt image storage with deduplication
* Expense prediction based on historical patterns
* AI anomaly detection for fraud prevention
* Personalized financial coaching
* Automated budget generation
* Voice-based expense entry

---
