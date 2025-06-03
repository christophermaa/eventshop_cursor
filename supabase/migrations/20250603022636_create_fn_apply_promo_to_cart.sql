CREATE OR REPLACE FUNCTION public.apply_promo_to_cart(
    p_profile_id UUID,
    p_promo_code_text TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_promo_code_id UUID;
    v_cart_id UUID;
    v_promo_record RECORD;
BEGIN
    -- 1. Find and validate the promo code
    SELECT pc.id, pc.is_active, pc.valid_from, pc.valid_until, pc.max_uses, pc.current_uses
    INTO v_promo_record
    FROM public.promo_codes pc
    WHERE pc.code_text = p_promo_code_text;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Promo code "%" not found.', p_promo_code_text;
    END IF;

    IF NOT v_promo_record.is_active THEN
        RAISE EXCEPTION 'Promo code "%" is not active.', p_promo_code_text;
    END IF;

    IF v_promo_record.valid_from IS NOT NULL AND v_promo_record.valid_from > now() THEN
        RAISE EXCEPTION 'Promo code "%" is not yet valid.', p_promo_code_text;
    END IF;

    IF v_promo_record.valid_until IS NOT NULL AND v_promo_record.valid_until < now() THEN
        RAISE EXCEPTION 'Promo code "%" has expired.', p_promo_code_text;
    END IF;

    IF v_promo_record.max_uses IS NOT NULL AND v_promo_record.current_uses >= v_promo_record.max_uses THEN
        RAISE EXCEPTION 'Promo code "%" has reached its maximum usage limit.', p_promo_code_text;
    END IF;

    v_promo_code_id := v_promo_record.id;

    -- 2. Find the active user_carts record
    SELECT id
    INTO v_cart_id
    FROM public.user_carts
    WHERE profile_id = p_profile_id AND status = 'active'
    LIMIT 1;

    IF v_cart_id IS NULL THEN
        RAISE EXCEPTION 'Active cart not found for profile ID: %.', p_profile_id;
    END IF;

    -- 3. Update user_carts.applied_promo_code_id and updated_at
    UPDATE public.user_carts
    SET
        applied_promo_code_id = v_promo_code_id,
        updated_at = now()
    WHERE id = v_cart_id;

    -- 4. Return the updated cart details
    RETURN public.get_user_active_cart(p_profile_id);

EXCEPTION
    WHEN OTHERS THEN
        -- Rethrow the exception with a generic prefix or handle as needed
        -- For now, just re-raising to let the client see the specific error
        RAISE;
END;
$$;