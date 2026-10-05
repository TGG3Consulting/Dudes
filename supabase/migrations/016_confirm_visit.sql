-- Migration 016: Admin bookings policy + confirm_visit RPC
-- Необходимо применить в Supabase SQL Editor перед релизом H-05

-- 1. Admin can read all bookings (uses existing is_admin() SECURITY DEFINER from migration 015)
CREATE POLICY "admin_all_bookings" ON public.bookings
  FOR SELECT USING (public.is_admin());

-- 2. Atomic confirm_visit RPC
--    p_user_id       — UUID клиента
--    p_description   — описание визита (название услуги)
--    p_earn_amount   — сколько бонусов начислить (0 = не начислять)
--    p_deduct_amount — сколько списать (0 = не списывать)
CREATE OR REPLACE FUNCTION public.confirm_visit(
  p_user_id       uuid,
  p_description   text,
  p_earn_amount   numeric DEFAULT 0,
  p_deduct_amount numeric DEFAULT 0
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RETURN jsonb_build_object('error', 'Unauthorized');
  END IF;

  -- Increment visit_count and earn bonuses
  UPDATE public.profiles
  SET visit_count   = visit_count + 1,
      bonus_balance = bonus_balance + p_earn_amount
  WHERE id = p_user_id;

  IF p_earn_amount > 0 THEN
    INSERT INTO public.bonus_transactions (user_id, amount, type, description)
    VALUES (p_user_id, p_earn_amount, 'earned', p_description);
  END IF;

  -- Deduct bonuses if requested
  IF p_deduct_amount > 0 THEN
    UPDATE public.profiles
    SET bonus_balance = GREATEST(bonus_balance - p_deduct_amount, 0)
    WHERE id = p_user_id;

    INSERT INTO public.bonus_transactions (user_id, amount, type, description)
    VALUES (p_user_id, -p_deduct_amount, 'redeemed', 'Списание при оплате визита');
  END IF;

  RETURN jsonb_build_object('success', true);
END;
$$;

-- Grant execute to authenticated users (RLS check is inside the function)
GRANT EXECUTE ON FUNCTION public.confirm_visit TO authenticated;
