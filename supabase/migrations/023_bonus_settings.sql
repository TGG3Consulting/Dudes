-- Migration 023: add editable bonus settings to app_settings
ALTER TABLE public.app_settings
  ADD COLUMN IF NOT EXISTS max_bonus_spend_percent INTEGER NOT NULL DEFAULT 50,
  ADD COLUMN IF NOT EXISTS burn_months             INTEGER NOT NULL DEFAULT 12;
