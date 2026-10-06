-- Migration 019: altegio webhook — индекс на altegio_record_id + confirm_visit_webhook
--
-- altegio_record_id bigint уже существует в bookings (migration 003).
-- Добавляем индекс для быстрого поиска по нему при получении webhook.
--
-- confirm_visit_webhook — вариант confirm_visit без проверки is_admin(),
-- предназначен для вызова из Edge Function с service role key.

-- Индекс для поиска бронирования по ID записи Altegio
CREATE INDEX IF NOT EXISTS idx_bookings_altegio_record_id
  ON public.bookings (altegio_record_id);

-- Service-role-safe версия confirm_visit для вызова из webhook
CREATE OR REPLACE FUNCTION public.confirm_visit_webhook(
  p_booking_id    uuid,
  p_amount        numeric,
  p_earn_amount   numeric DEFAULT 0
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user    uuid;
  v_status  text;
  v_desc    text;
BEGIN
  IF p_earn_amount < 0 OR p_amount < 0 THEN
    RETURN jsonb_build_object('error', 'negative_amount');
  END IF;

  SELECT user_id, visit_status, service_name
    INTO v_user, v_status, v_desc
    FROM public.bookings
   WHERE id = p_booking_id
     FOR UPDATE;

  IF v_user IS NULL THEN
    RETURN jsonb_build_object('error', 'booking_not_found');
  END IF;

  -- Идемпотентность: если уже обработано — возвращаем OK
  IF v_status <> 'pending' THEN
    RETURN jsonb_build_object('ok', true, 'already_processed', true, 'visit_status', v_status);
  END IF;

  UPDATE public.bookings
     SET visit_status       = 'completed',
         visit_confirmed_at = now(),
         visit_amount       = p_amount,
         bonus_earned       = p_earn_amount,
         bonus_spent        = 0,
         status             = 'completed'
   WHERE id = p_booking_id;

  UPDATE public.profiles
     SET visit_count   = visit_count + 1,
         bonus_balance = bonus_balance + p_earn_amount
   WHERE id = v_user;

  IF p_earn_amount > 0 THEN
    INSERT INTO public.bonus_transactions (user_id, amount, type, description)
    VALUES (v_user, p_earn_amount, 'earned', COALESCE(v_desc, 'Визит подтверждён'));
  END IF;

  RETURN jsonb_build_object('ok', true, 'visit_status', 'completed');
END;
$$;

-- Доступна только для service_role (Edge Functions) и superuser
REVOKE EXECUTE ON FUNCTION public.confirm_visit_webhook(uuid, numeric, numeric) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION public.confirm_visit_webhook(uuid, numeric, numeric) FROM authenticated;
GRANT  EXECUTE ON FUNCTION public.confirm_visit_webhook(uuid, numeric, numeric) TO service_role;
