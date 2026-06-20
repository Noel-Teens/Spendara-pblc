# Spendara AI Prompt Library

Version: 1.0

Purpose: Standardized prompts for AI services.

---

# 1 Bill Parsing Prompt

Goal

Extract structured expense data from bill text.

Prompt

Extract the following fields from the bill text:

merchant_name
total_amount
date
category

Return JSON format only.

Bill text:

{OCR_TEXT}

---

# 2 Expense Categorization Prompt

Goal

Determine the expense category.

Prompt

Categorize the following expense.

Merchant: {merchant_name}
Description: {description}

Possible categories:

Groceries
Food
Transport
Shopping
Utilities
Entertainment
Medical
Other

Return category only.

---

# 3 Financial Insights Prompt

Goal

Generate financial insights.

Prompt

Analyze the following expense summary.

{EXPENSE_DATA}

Generate 3 insights about spending behavior.

Keep insights short and actionable.

---

# 4 AI Chat Assistant Prompt

Goal

Answer user financial questions.

Prompt

You are a financial assistant for a personal expense tracker.

Use the provided expense data to answer the question.

User Question:
{QUESTION}

Expense Data:
{USER_EXPENSE_DATA}

Respond clearly and concisely.

---

# 5 Budget Recommendation Prompt

Goal

Generate a suggested monthly budget.

Prompt

Based on the following expense history:

{EXPENSE_HISTORY}

Generate recommended monthly budget limits for each category.

---

# Prompt Guidelines

Prompts must:

* return structured outputs
* avoid long explanations
* prioritize actionable responses

---
