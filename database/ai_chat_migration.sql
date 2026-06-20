-- ═══════════════════════════════════════════════════════════════════════
-- Spendara — AI Chat Messages Migration
-- Run in Supabase SQL Editor to add AI chat support.
-- ═══════════════════════════════════════════════════════════════════════

-- Enable UUID extension (idempotent)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- AI Chat Messages table
CREATE TABLE IF NOT EXISTS ai_chat_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_ai_chat_messages_user_id ON ai_chat_messages(user_id);
CREATE INDEX IF NOT EXISTS idx_ai_chat_messages_created_at ON ai_chat_messages(created_at);

-- Row Level Security: users can only access their own messages
ALTER TABLE ai_chat_messages ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE policyname = 'ai_chat_select_own'
    ) THEN
        CREATE POLICY ai_chat_select_own ON ai_chat_messages FOR SELECT
            USING (user_id = auth.uid());
    END IF;
END $$;

DO $$ BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE policyname = 'ai_chat_insert_own'
    ) THEN
        CREATE POLICY ai_chat_insert_own ON ai_chat_messages FOR INSERT
            WITH CHECK (user_id = auth.uid());
    END IF;
END $$;

DO $$ BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies WHERE policyname = 'ai_chat_delete_own'
    ) THEN
        CREATE POLICY ai_chat_delete_own ON ai_chat_messages FOR DELETE
            USING (user_id = auth.uid());
    END IF;
END $$;

-- Auto-delete messages older than 30 days (run periodically via pg_cron or app-level cleanup)
-- This function can be called by a scheduled job
CREATE OR REPLACE FUNCTION cleanup_old_chat_messages()
RETURNS void AS $$
BEGIN
    DELETE FROM ai_chat_messages
    WHERE created_at < NOW() - INTERVAL '30 days';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
