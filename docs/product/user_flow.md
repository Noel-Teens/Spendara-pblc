# Spendara – User Flow Documentation

Version: 1.0  
Project: Spendara  
Purpose: Define how users interact with the Spendara application across different features.

This document describes the major user journeys and interaction flows.

---

# 1. Overview

Spendara is designed to help users:

- Track expenses
- Scan receipts
- Understand spending patterns
- Receive reminders
- Manage shared household expenses

Primary navigation structure:

Dashboard  
Expenses  
Scan  
Insights  
Profile

---

# 2. First Time User Flow (Onboarding)

First-time user experience.

Flow:

Install App  
→ Open Spendara  
→ Welcome Screen  
→ Register / Login  
→ Create Profile  
→ Select Currency  
→ Select Categories  
→ Enter Dashboard

---

# 3. User Registration Flow

Flow:

User opens app  
→ Tap "Create Account"  
→ Enter email  
→ Enter password  
→ Submit registration  
→ Supabase creates user  
→ Profile record created  
→ User logged into app

Result:

User reaches Dashboard.

---

# 4. Login Flow

Flow:

User opens app  
→ Tap Login  
→ Enter email and password  
→ Authentication request sent  
→ Supabase validates credentials  
→ Session created  
→ User enters Dashboard

---

# 5. Manual Expense Entry Flow

Flow:

User taps "Add Expense"  
→ Expense form opens  
→ User enters details

Fields:

Amount  
Category  
Merchant  
Date  
Notes  
Payment Method

→ User taps Save  
→ Expense stored in database  
→ Dashboard updates

---

# 6. Receipt Scanning Flow

Flow:

User taps Scan tab  
→ Camera opens  
→ User scans receipt or uploads image  
→ Image uploaded to storage  
→ OCR extracts text  
→ AI parses receipt data  
→ Preview shown to user

Preview fields:

Merchant  
Amount  
Date  
Category

→ User edits if needed  
→ User confirms  
→ Expense saved

---

# 7. Expense History Flow

Flow:

User opens Expenses tab  
→ Expense list displayed  
→ User scrolls through history  
→ User taps expense item

Options:

Edit expense  
Delete expense

---

# 8. Dashboard Flow

Dashboard provides overview of spending.

Displayed elements:

Monthly spending total  
Category distribution chart  
Daily spending trend  
Top spending category

Flow:

User opens Dashboard  
→ Data fetched from database  
→ Charts rendered  
→ Insights displayed

---

# 9. AI Insights Flow

Flow:

Backend analyzes user expenses  
→ AI generates insights  
→ Insights stored in system  
→ User opens Insights tab  
→ Insights displayed

Example insights:

Food spending increased this week  
Groceries account for 30% of expenses

---

# 10. AI Assistant Flow

User asks financial questions.

Flow:

User opens AI assistant  
→ User enters question  
→ Backend fetches expense data  
→ AI processes question  
→ Response generated  
→ Response shown to user

Example questions:

How much did I spend on groceries this month?  
What is my highest spending category?

---

# 11. Recurring Expense Flow

Flow:

User opens Recurring Expenses  
→ Create recurring expense rule

Example:

Amount: 1500  
Category: Utilities  
Frequency: Monthly

→ Rule stored in database  
→ Scheduler runs daily  
→ System generates expense automatically  
→ Notification sent

---

# 12. Bill Reminder Flow

Flow:

User sets bill reminder  
→ Reminder rule stored  
→ Daily scheduler checks due bills  
→ Reminder triggered  
→ Push notification sent

Example:

Electricity bill due tomorrow.

---

# 13. Notification Flow

Flow:

Event occurs (bill due / insight generated)  
→ Backend generates notification  
→ Notification stored in database  
→ Push notification sent to device  
→ User taps notification  
→ Relevant screen opens

---

# 14. Family Mode Flow

Flow:

User creates group  
→ Invites members  
→ Members accept invitation  
→ Group created

Members can:

Add expenses  
View shared expenses  
Track group spending

---

# 15. Data Export Flow

Flow:

User opens Settings  
→ Tap Export Data  
→ Choose format

Options:

CSV  
Excel  
PDF

→ Backend generates export file  
→ File downloaded

---

# 16. Profile Management Flow

Flow:

User opens Profile  
→ View account information  
→ Update profile details

Options:

Change name  
Change currency  
Toggle notifications  
Toggle dark mode

---

# 17. Logout Flow

Flow:

User opens Profile  
→ Tap Logout  
→ Session cleared  
→ Redirect to login screen

---

# 18. Error Handling Flow

Example scenarios:

OCR failure  
→ Show manual entry form

Network failure  
→ Show retry option

AI unavailable  
→ Disable AI insights temporarily

---

# 19. Offline Usage Flow (Optional Future Feature)

Flow:

User adds expense offline  
→ Data stored locally  
→ Internet connection restored  
→ Data synced with backend

---

# 20. Overall User Journey Summary

Typical daily usage:

User buys groceries  
→ Scans receipt  
→ Expense automatically added

Later:

User checks dashboard  
→ Sees spending trends

Weekly:

AI insights highlight spending patterns

Monthly:

User exports expense report

---

# Conclusion

The Spendara user flows are designed to minimize friction while helping users maintain financial awareness through:

- quick expense entry
- automated receipt scanning
- AI insights
- reminders and alerts