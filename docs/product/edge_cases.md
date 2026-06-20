# Spendara – Edge Cases Documentation

Version: 1.0  
Project: Spendara  
Purpose: Define potential edge cases and expected system behavior.

This document lists scenarios where the application may behave unexpectedly and how the system should respond.

---

# 1. Authentication Edge Cases

## 1.1 Duplicate Email Registration

**Scenario**

User tries to register with an email that already exists.

**Expected Behavior**

- System shows message:
  - "An account with this email already exists."
- Offer login option.

---

## 1.2 Weak Password

**Scenario**

User enters weak password during registration.

**Expected Behavior**

Show validation error.

Example:

Password must contain:
- Minimum 8 characters
- At least one number
- At least one special character

---

## 1.3 Email Not Verified (If Enabled)

**Scenario**

User registers but does not verify email.

**Expected Behavior**

User cannot login until email verification is completed.

---

## 1.4 Invalid Login Credentials

**Scenario**

User enters incorrect email or password.

**Expected Behavior**

Show generic error message.

Example:

"Invalid email or password."

---

## 1.5 Supabase Auth Failure

**Scenario**

Authentication service temporarily unavailable.

**Expected Behavior**

Display:

"Authentication service temporarily unavailable. Please try again later."

---

# 2. Expense Entry Edge Cases

## 2.1 Negative Expense Amount

**Scenario**

User enters negative value.

Example:

```

Amount = -200

```

**Expected Behavior**

Reject entry.

Display error:

"Expense amount must be greater than zero."

---

## 2.2 Extremely Large Amount

**Scenario**

User accidentally enters very large number.

Example:

```

₹100000000

```

**Expected Behavior**

Warn user:

"Please verify the entered amount."

Allow override.

---

## 2.3 Missing Required Fields

**Scenario**

User leaves required fields empty.

Example:

```

Amount missing
Category missing

```

**Expected Behavior**

Prevent submission and highlight fields.

---

## 2.4 Duplicate Expense Entry

**Scenario**

User accidentally adds the same expense twice.

Example:

```

Merchant: Uber
Amount: 250
Date: Same

```

**Expected Behavior**

System may warn:

"Possible duplicate expense detected."

User can confirm or cancel.

---

# 3. Receipt Scan Edge Cases

## 3.1 Poor Image Quality

**Scenario**

Receipt is blurry or unreadable.

**Expected Behavior**

OCR fails.

App shows message:

"Unable to read receipt. Please enter details manually."

---

## 3.2 Partial OCR Extraction

**Scenario**

OCR extracts only some fields.

Example:

```

Merchant detected
Amount missing

```

**Expected Behavior**

Allow user to manually complete missing fields.

---

## 3.3 Incorrect OCR Parsing

**Scenario**

OCR misinterprets numbers.

Example:

```

₹1200 → ₹12000

```

**Expected Behavior**

User reviews extracted data before saving.

---

## 3.4 Non-Receipt Image

**Scenario**

User uploads unrelated image.

Example:

```

Photo of food
Screenshot

```

**Expected Behavior**

OCR returns low confidence.

System prompts:

"Unable to detect receipt information."

---

## 3.5 Duplicate Receipt Upload

**Scenario**

Same receipt uploaded multiple times.

**Expected Behavior**

Detect duplicate using:

- Merchant
- Amount
- Date

Warn user.

---

# 4. Category Edge Cases

## 4.1 Too Many Custom Categories

**Scenario**

User creates excessive categories.

Example:

```

50+ categories

```

**Expected Behavior**

Recommend limiting categories.

---

## 4.2 Category Deleted with Expenses

**Scenario**

User deletes category used by expenses.

**Expected Behavior**

Options:

1. Reassign expenses to another category
2. Move to "Other"

---

# 5. Dashboard Edge Cases

## 5.1 No Expenses Recorded

**Scenario**

New user with no expenses.

**Expected Behavior**

Dashboard shows empty state.

Example message:

"Start tracking your expenses to see insights."

---

## 5.2 Very Large Data Volume

**Scenario**

User has thousands of expenses.

**Expected Behavior**

Use pagination or lazy loading.

---

## 5.3 Incorrect Date Range

**Scenario**

User selects future date range.

**Expected Behavior**

Display:

"No expenses available."

---

# 6. AI System Edge Cases

## 6.1 AI Categorization Error

**Scenario**

AI assigns wrong category.

Example:

```

Uber → Food

```

**Expected Behavior**

User can manually change category.

---

## 6.2 AI Insight Incorrect

**Scenario**

AI insight inaccurate.

Example:

```

Wrong spending comparison

```

**Expected Behavior**

Allow user to ignore insight.

---

## 6.3 AI Service Unavailable

**Scenario**

Groq API unavailable.

**Expected Behavior**

Disable AI features temporarily.

Display message:

"AI insights currently unavailable."

Fallback to regex-based parsing.

---

## 6.4 Invalid AI Response

**Scenario**

AI returns malformed JSON or incorrect format.

**Expected Behavior**

Fallback to manual entry with basic regex extraction.

Show warning: "Unable to parse receipt automatically. Please verify the extracted data."

---

# 7. Storage Edge Cases

## 7.1 Image Too Large

**Scenario**

User uploads very large file.

Example:

```

10MB receipt

```

**Expected Behavior**

Reject upload.

Limit:

```

Max file size: 5MB

```

---

## 7.2 Unsupported File Type

**Scenario**

User uploads unsupported file.

Example:

```

PDF
HEIC
GIF

```

**Expected Behavior**

Allow only:

```

JPG
PNG

```

---

## 7.3 Storage Limit Reached

**Scenario**

Supabase storage full.

**Expected Behavior**

Notify admin.

App fallback:

Disable scanning temporarily.

---

# 8. Network Edge Cases

## 8.1 Offline Mode

**Scenario**

User enters expense without internet.

**Expected Behavior**

Save locally.

Sync when connection returns.

---

## 8.2 Slow Network

**Scenario**

API responses slow.

**Expected Behavior**

Show loading indicator.

---

## 8.3 API Timeout

**Scenario**

Backend not responding.

**Expected Behavior**

Retry request automatically.

---

# 9. Family Mode Edge Cases

## 9.1 Member Leaves Group

**Scenario**

User leaves family group.

**Expected Behavior**

Their past expenses remain in history.

---

## 9.2 Multiple Members Edit Same Expense

**Scenario**

Concurrent edit conflict.

**Expected Behavior**

Last update wins.

---

# 10. Data Export Edge Cases

## 10.1 Large Export File

**Scenario**

Exporting thousands of expenses.

**Expected Behavior**

Generate file asynchronously.

---

## 10.2 Empty Export

**Scenario**

User exports data with no expenses.

**Expected Behavior**

Export empty template file.

---

# 11. Security Edge Cases

## 11.1 Unauthorized Data Access

**Scenario**

User tries to access another user's data.

**Expected Behavior**

Blocked by Row Level Security.

---

## 11.2 File Path Manipulation

**Scenario**

User attempts to access another user's receipt.

**Expected Behavior**

Storage policies block access.

---

# 12. Supabase Free Tier Edge Cases

## 12.1 Database Limit Reached

```

500MB limit

```

Expected behavior:

Notify admin and archive old data.

---

## 12.2 Storage Limit Reached

```

1GB limit

```

Expected behavior:

Delete old receipts automatically.

---

# Summary

This document ensures Spendara handles unexpected scenarios safely.

Proper handling of edge cases improves:

- reliability
- user experience
- system stability
```

---