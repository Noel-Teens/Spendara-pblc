-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ═══════════════════════════════════════════════════════════════════════
-- Drop existing tables (in reverse dependency order)
-- ═══════════════════════════════════════════════════════════════════════

DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS budgets CASCADE;
DROP TABLE IF EXISTS recurring_expenses CASCADE;
DROP TABLE IF EXISTS group_members CASCADE;
DROP TABLE IF EXISTS groups CASCADE;
DROP TABLE IF EXISTS expenses CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- ═══════════════════════════════════════════════════════════════════════
-- Tables
-- ═══════════════════════════════════════════════════════════════════════

-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Categories table
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    color TEXT NOT NULL,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Expenses table
CREATE TABLE expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    merchant TEXT NOT NULL,
    date DATE NOT NULL,
    payment_method TEXT,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Groups table (for Family Mode)
CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    created_by UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Group members table
CREATE TABLE group_members (
    group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role TEXT NOT NULL DEFAULT 'member',
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (group_id, user_id)
);

-- Recurring expenses table
CREATE TABLE recurring_expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount > 0),
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    merchant TEXT NOT NULL,
    frequency TEXT NOT NULL, -- daily, weekly, monthly, yearly, custom
    interval_value INTEGER DEFAULT 1,
    interval_unit TEXT DEFAULT 'months', -- days, weeks, months, years
    is_variable_amount BOOLEAN DEFAULT FALSE,
    auto_log_expense BOOLEAN DEFAULT TRUE,
    next_due_date DATE NOT NULL,
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Budgets table
CREATE TABLE budgets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
    limit_amount DECIMAL(10, 2) NOT NULL CHECK (limit_amount > 0),
    period TEXT NOT NULL DEFAULT 'monthly',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Notifications table
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL,
    read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ═══════════════════════════════════════════════════════════════════════
-- Indexes
-- ═══════════════════════════════════════════════════════════════════════

CREATE INDEX idx_expenses_user_id ON expenses(user_id);
CREATE INDEX idx_expenses_category_id ON expenses(category_id);
CREATE INDEX idx_expenses_date ON expenses(date);
CREATE INDEX idx_categories_user_id ON categories(user_id);
CREATE INDEX idx_groups_created_by ON groups(created_by);
CREATE INDEX idx_recurring_expenses_user_id ON recurring_expenses(user_id);
CREATE INDEX idx_budgets_user_id ON budgets(user_id);
CREATE INDEX idx_notifications_user_id ON notifications(user_id);

-- ═══════════════════════════════════════════════════════════════════════
-- Unique Constraints (prevent duplicates)
-- ═══════════════════════════════════════════════════════════════════════

-- One category name per global default set
CREATE UNIQUE INDEX idx_unique_global_category_name
    ON categories (name) WHERE user_id IS NULL;

-- One category name per user
CREATE UNIQUE INDEX idx_unique_user_category_name
    ON categories (user_id, name) WHERE user_id IS NOT NULL;

-- One budget per category per period per user
CREATE UNIQUE INDEX idx_unique_budget_per_category
    ON budgets (user_id, category_id, period);

-- ═══════════════════════════════════════════════════════════════════════
-- Default Categories (seed data)
-- ═══════════════════════════════════════════════════════════════════════

INSERT INTO categories (name, color, is_default) VALUES
    ('Groceries',      '#2E7D32', TRUE),
    ('Food',           '#F97316', TRUE),
    ('Transport',      '#3B82F6', TRUE),
    ('Shopping',       '#A855F7', TRUE),
    ('Utilities',      '#F59E0B', TRUE),
    ('Medical',        '#EF4444', TRUE),
    ('Entertainment',  '#06B6D4', TRUE),
    ('Other',          '#9CA3AF', TRUE)
ON CONFLICT DO NOTHING;

-- ═══════════════════════════════════════════════════════════════════════
-- Row Level Security (RLS) Policies
-- Ensures each user can only access their own data
-- ═══════════════════════════════════════════════════════════════════════

-- Users table
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
CREATE POLICY users_select_own ON users FOR SELECT USING (id = auth.uid());
CREATE POLICY users_update_own ON users FOR UPDATE USING (id = auth.uid());

-- Categories table
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY categories_select ON categories FOR SELECT
    USING (user_id = auth.uid() OR (is_default = TRUE AND user_id IS NULL));
CREATE POLICY categories_insert_own ON categories FOR INSERT
    WITH CHECK (user_id = auth.uid());
CREATE POLICY categories_update_own ON categories FOR UPDATE
    USING (user_id = auth.uid());
CREATE POLICY categories_delete_own ON categories FOR DELETE
    USING (user_id = auth.uid());

-- Expenses table
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;
CREATE POLICY expenses_select_own ON expenses FOR SELECT
    USING (user_id = auth.uid());
CREATE POLICY expenses_insert_own ON expenses FOR INSERT
    WITH CHECK (user_id = auth.uid());
CREATE POLICY expenses_update_own ON expenses FOR UPDATE
    USING (user_id = auth.uid());
CREATE POLICY expenses_delete_own ON expenses FOR DELETE
    USING (user_id = auth.uid());

-- Groups table
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
CREATE POLICY groups_select_member ON groups FOR SELECT
    USING (
        created_by = auth.uid()
        OR id IN (SELECT group_id FROM group_members WHERE user_id = auth.uid())
    );
CREATE POLICY groups_insert_own ON groups FOR INSERT
    WITH CHECK (created_by = auth.uid());
CREATE POLICY groups_update_own ON groups FOR UPDATE
    USING (created_by = auth.uid());
CREATE POLICY groups_delete_own ON groups FOR DELETE
    USING (created_by = auth.uid());

-- Group members table
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;
CREATE POLICY group_members_select ON group_members FOR SELECT
    USING (
        user_id = auth.uid()
        OR group_id IN (SELECT id FROM groups WHERE created_by = auth.uid())
    );
CREATE POLICY group_members_insert ON group_members FOR INSERT
    WITH CHECK (
        group_id IN (SELECT id FROM groups WHERE created_by = auth.uid())
    );
CREATE POLICY group_members_delete ON group_members FOR DELETE
    USING (
        user_id = auth.uid()
        OR group_id IN (SELECT id FROM groups WHERE created_by = auth.uid())
    );

-- Recurring expenses table
ALTER TABLE recurring_expenses ENABLE ROW LEVEL SECURITY;
CREATE POLICY recurring_expenses_select_own ON recurring_expenses FOR SELECT
    USING (user_id = auth.uid());
CREATE POLICY recurring_expenses_insert_own ON recurring_expenses FOR INSERT
    WITH CHECK (user_id = auth.uid());
CREATE POLICY recurring_expenses_update_own ON recurring_expenses FOR UPDATE
    USING (user_id = auth.uid());
CREATE POLICY recurring_expenses_delete_own ON recurring_expenses FOR DELETE
    USING (user_id = auth.uid());

-- Budgets table
ALTER TABLE budgets ENABLE ROW LEVEL SECURITY;
CREATE POLICY budgets_select_own ON budgets FOR SELECT
    USING (user_id = auth.uid());
CREATE POLICY budgets_insert_own ON budgets FOR INSERT
    WITH CHECK (user_id = auth.uid());
CREATE POLICY budgets_update_own ON budgets FOR UPDATE
    USING (user_id = auth.uid());
CREATE POLICY budgets_delete_own ON budgets FOR DELETE
    USING (user_id = auth.uid());

-- Notifications table
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY notifications_select_own ON notifications FOR SELECT
    USING (user_id = auth.uid());
CREATE POLICY notifications_update_own ON notifications FOR UPDATE
    USING (user_id = auth.uid());
CREATE POLICY notifications_delete_own ON notifications FOR DELETE
    USING (user_id = auth.uid());
