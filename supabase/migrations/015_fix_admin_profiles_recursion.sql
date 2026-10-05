-- Fix infinite recursion in admin policy on profiles table.
-- The old policy queried profiles inside a profiles policy → recursion.
-- Solution: use a SECURITY DEFINER function that bypasses RLS.

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
SECURITY DEFINER
STABLE
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
$$;

-- Drop recursive policies
DROP POLICY IF EXISTS "admin_all_profiles" ON public.profiles;
DROP POLICY IF EXISTS "admin_update_profiles" ON public.profiles;

-- Recreate using the safe helper function
CREATE POLICY "admin_all_profiles" ON public.profiles
  FOR SELECT
  USING (public.is_admin());

CREATE POLICY "admin_update_profiles" ON public.profiles
  FOR UPDATE
  USING (public.is_admin());

-- Fix other admin policies that may also cause recursion
DROP POLICY IF EXISTS "admin_all_orders" ON public.orders;
CREATE POLICY "admin_all_orders" ON public.orders
  FOR ALL
  USING (public.is_admin());

DROP POLICY IF EXISTS "admin_insert_bonus_transactions" ON public.bonus_transactions;
CREATE POLICY "admin_insert_bonus_transactions" ON public.bonus_transactions
  FOR INSERT
  WITH CHECK (public.is_admin());

DROP POLICY IF EXISTS "admin_all_bonus_transactions" ON public.bonus_transactions;
CREATE POLICY "admin_all_bonus_transactions" ON public.bonus_transactions
  FOR SELECT
  USING (public.is_admin());
