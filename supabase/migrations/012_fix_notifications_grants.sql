-- Grant INSERT to service_role so Edge Function can write notifications
GRANT INSERT ON public.notifications TO service_role;
GRANT INSERT ON public.notifications TO authenticated;
