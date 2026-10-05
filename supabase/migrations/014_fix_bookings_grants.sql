-- bookings table missing GRANT for authenticated role
GRANT SELECT, INSERT, UPDATE ON public.bookings TO authenticated;

-- bonus_transactions missing GRANT (for client insert)
GRANT SELECT ON public.bonus_transactions TO authenticated;
