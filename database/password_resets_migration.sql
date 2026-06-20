-- ═══════════════════════════════════════════════════════════════════════
-- Migration: Password Recovery
-- Adds the password_reset_tokens table and associated RLS policies.
-- ═══════════════════════════════════════════════════════════════════════

-- Create the table
CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
    reset_code VARCHAR(6) NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE password_reset_tokens ENABLE ROW LEVEL SECURITY;

-- Allow the backend service role to bypass RLS to insert/delete tokens
-- Since our FastAPI backend uses a service role or handles auth itself, 
-- we can just permit all operations for the backend.
CREATE POLICY "Allow backend full access to password_reset_tokens"
ON password_reset_tokens
FOR ALL
USING (true)
WITH CHECK (true);

-- Create index on token and user_id for faster lookups
CREATE INDEX IF NOT EXISTS idx_password_reset_code ON password_reset_tokens(reset_code);
CREATE INDEX IF NOT EXISTS idx_password_reset_user_id ON password_reset_tokens(user_id);
