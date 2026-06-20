# Spendara Database Schema

Database: PostgreSQL (Supabase)

---

# 1. Users

Table: users

Columns

id UUID PK  
email TEXT  
created_at TIMESTAMP  

---

# 2. Expenses

Table: expenses

Columns

id UUID PK  
user_id UUID FK  
amount DECIMAL  
category_id UUID FK  
merchant TEXT  
date DATE  
payment_method TEXT  
notes TEXT  
created_at TIMESTAMP  

---

# 3. Categories

Table: categories

Columns

id UUID PK  
user_id UUID FK  
name TEXT  
color TEXT  

---

# 4. Groups

Table: groups

Columns

id UUID PK  
name TEXT  
created_by UUID  

---

# 5. Group Members

Table: group_members

Columns

group_id UUID FK  
user_id UUID FK  
role TEXT  

---

# 6. Recurring Expenses

Table: recurring_expenses

Columns

id UUID PK  
user_id UUID FK  
amount DECIMAL  
category_id UUID  
frequency TEXT  
next_due_date DATE  

---

# 7. Budgets

Table: budgets

Columns

id UUID PK  
user_id UUID  
category_id UUID  
limit_amount DECIMAL  

---

# ER Relationships

User
│
├── Expenses
├── Categories
├── Budgets
├── Recurring Expenses
│
└── Groups
      └── Group Members
