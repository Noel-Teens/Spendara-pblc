-- Migration to add interval and notification variables to recurring_expenses

ALTER TABLE recurring_expenses 
ADD COLUMN IF NOT EXISTS interval_value INTEGER DEFAULT 1,
ADD COLUMN IF NOT EXISTS interval_unit TEXT DEFAULT 'months',
ADD COLUMN IF NOT EXISTS is_variable_amount BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS auto_log_expense BOOLEAN DEFAULT TRUE;

-- Update existing records if any
UPDATE recurring_expenses 
SET frequency = 'custom', interval_value = 1, interval_unit = 'months' 
WHERE frequency = 'monthly';

UPDATE recurring_expenses 
SET frequency = 'custom', interval_value = 1, interval_unit = 'years' 
WHERE frequency = 'yearly';
