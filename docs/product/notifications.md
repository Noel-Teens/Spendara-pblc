# Spendara – Notification System

Version: 1.0  
Project: Spendara  
Purpose: Define the architecture, workflows, and implementation details for notifications in the Spendara application.

---

# 1. Overview

The notification system informs users about important financial events such as:

- Bill reminders
- Recurring expense creation
- AI insights
- Spending alerts
- Family group activity

Notifications improve user engagement and ensure that users remain aware of their financial responsibilities.

Spendara will use a combination of:

- Push notifications
- In-app notifications
- Local notifications

---

# 2. Notification Types

## 2.1 Bill Reminder

Notifies users about upcoming bills.

Example:

Electricity bill due tomorrow.

Trigger condition:

```

current_date = due_date - reminder_days

```

Example:

```

Bill Due: 25th
Reminder: 1 day before
Notification: 24th

```

---

## 2.2 Recurring Expense Created

Triggered when the system automatically creates a recurring expense.

Example:

Netflix subscription added.

---

## 2.3 AI Insight Alerts

Generated when the AI system detects spending patterns.

Examples:

- "You spent 25% more on food this week."
- "Your grocery spending increased this month."

Frequency:

- Weekly
- Monthly

---

## 2.4 Spending Alerts

Triggered when spending exceeds expected limits.

Example:

"You exceeded your monthly food budget."

---

## 2.5 Family Activity Notifications

Triggered when group members add expenses.

Example:

"John added ₹1200 for groceries."

---

# 3. Notification Channels

Spendara supports multiple delivery channels.

| Channel | Purpose |
|--------|--------|
Push Notification | Immediate alerts |
In-app Notification | Notification history |
Local Notification | Offline reminders |

---

# 4. Push Notification System

Push notifications are delivered using:

Firebase Cloud Messaging (FCM)

Advantages:

- Free
- Reliable
- Cross-platform
- Flutter support

---

# 5. Notification Architecture

```

Flutter App
│
├── Supabase Database
│
└── Backend Service (FastAPI)
│
├── Scheduler
│
└── Firebase Cloud Messaging
│
▼
User Device

```

Components:

Flutter App → Displays notifications  
Supabase → Stores notification data  
FastAPI → Generates notifications  
Firebase → Sends push notifications

---

# 6. Device Registration

Each device must register a push notification token.

Example workflow:

User installs app →  
Firebase generates device token →  
Token stored in database.

Example table:

```

user_devices

```

Fields:

```

id
user_id
device_token
platform
created_at

```

---

# 7. Notifications Database Table

All notifications should be stored for history and UI display.

Example table:

```

notifications

```

Schema:

```

id
user_id
title
message
type
is_read
created_at

```

Example record:

```

Title: Bill Reminder
Message: Electricity bill due tomorrow
Type: reminder

```

---

# 8. Bill Reminder Workflow

Example scenario:

Electricity bill due on 25th.

Workflow:

1. User creates recurring expense
2. Reminder rule stored
3. Daily scheduler runs
4. System checks upcoming bills
5. Notification created
6. Push notification sent

Example:

```

Bill Due Date: 25th
Reminder: 1 day before
Notification Sent: 24th

```

---

# 9. Backend Scheduler

Notifications triggered by a scheduled backend task.

Possible implementations:

- FastAPI background task
- Cron job
- Supabase Edge Function

Recommended schedule:

Daily job runs at midnight.

Example pseudocode:

```

check bills due tomorrow
generate reminder notifications
send push notifications

```

---

# 10. Sending Push Notifications

Push notifications are sent via Firebase Admin SDK.

Example payload:

```

title: "Bill Reminder"
body: "Electricity bill due tomorrow"

```

Push notification includes:

```

title
message
type
metadata

```

---

# 11. In-App Notification Center

Spendara will include a notification center.

Features:

- view notification history
- mark notifications as read
- filter by type

Example list:

```

Electricity bill due tomorrow
Food spending increased this week
Netflix subscription added

```

---

# 12. Local Notifications

Local notifications allow reminders without internet access.

Used for:

- scheduled reminders
- offline alerts

Example:

```

Reminder at 9 AM tomorrow

```

Flutter package used:

```

flutter_local_notifications

```

---

# 13. Notification UI

Notification badge appears on the notification icon.

Example:

```

🔔 (3)

```

Unread notifications appear highlighted.

---

# 14. Notification Preferences

Users should be able to enable or disable certain notifications.

Profile settings example:

```

bill_reminders_enabled
ai_insights_enabled
spending_alerts_enabled

```

---

# 15. Rate Limiting

To prevent spam, notifications should be limited.

Rules:

- Max 1 AI insight per day
- Max 1 spending alert per category per day
- Bill reminders only once per event

---

# 16. Security Considerations

Notifications must respect user data privacy.

Rules:

- Users receive only their own notifications
- Group notifications only visible to group members
- Device tokens stored securely

---

# 17. Error Handling

Possible failures:

| Issue | Handling |
|-----|-----|
Push delivery failure | retry send |
Device token expired | remove token |
Notification generation failure | log error |

---

# 18. Offline Behavior

If device is offline:

Push notification delivered when device reconnects.

Local reminders still work.

---

# 19. Free Tier Considerations

Firebase Cloud Messaging is free.

Supabase stores notification records with minimal storage usage.

Expected storage usage:

```

~1 KB per notification

```

---

# 20. Future Enhancements

Possible future improvements:

- smart spending alerts
- customizable reminder schedules
- financial goal notifications
- AI-based budgeting alerts

---

# Summary

The Spendara notification system ensures users remain informed about:

- upcoming bills
- spending behavior
- financial insights
- shared expenses

It combines push notifications, in-app alerts, and scheduled reminders to provide a reliable financial awareness system.
```

---