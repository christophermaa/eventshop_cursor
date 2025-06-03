CREATE OR REPLACE FUNCTION public.remove_promo_from_cart(
    p_profile_id UUID
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_cart_id UUID;
BEGIN
    -- 1. Find the active user_carts record
    SELECT id
    INTO v_cart_id
    FROM public.user_carts
    WHERE profile_id = p_profile_id AND status = 'active'
    LIMIT 1;

    IF v_cart_id IS NULL THEN
        RAISE EXCEPTION 'Active cart not found for profile ID: %.', p_profile_id;
    END IF;

    -- 2. Set user_carts.applied_promo_code_id to NULL and update updated_at
    UPDATE public.user_carts
    SET
        applied_promo_code_id = NULL,
        updated_at = now()
    WHERE id = v_cart_id;

    -- 3. Return the updated cart details
    RETURN public.get_user_active_cart(p_profile_id);

EXCEPTION
    WHEN OTHERS THEN
        RAISE; -- Rethrow any other exceptions
END;
$$;