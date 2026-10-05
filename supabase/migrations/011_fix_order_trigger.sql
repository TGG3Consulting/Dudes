-- Drop the pg_net trigger from 010 — it required app.supabase_url and
-- app.supabase_service_role_key to be set as DB settings, which isn't automatic.
-- Order-status push notifications are now sent directly from the admin panel
-- Flutter code (or Edge Function) when updating the order status.
drop trigger if exists on_order_status_changed on public.orders;
drop function if exists public.notify_order_status_change();
