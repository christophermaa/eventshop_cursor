CREATE OR REPLACE FUNCTION public.clear_active_cart(
    p_profile_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_cart_id UUID;
BEGIN
    -- 1. Find the user_carts.id for the active cart of p_profile_id.
    SELECT id
    INTO v_cart_id
    FROM public.user_carts
    WHERE profile_id = p_profile_id AND status = 'active'
    LIMIT 1;

    -- If no active cart, return.
    IF v_cart_id IS NULL THEN
        RETURN;
    END IF;

    -- 2. Delete all user_cart_items associated with this cart_id.
    DELETE FROM public.user_cart_items
    WHERE cart_id = v_cart_id;

    -- 3. Set user_carts.applied_promo_code_id to NULL.
    -- 4. Update updated_at on the associated user_carts record.
    UPDATE public.user_carts
    SET
        applied_promo_code_id = NULL,
        updated_at = now()
    WHERE id = v_cart_id;

END;
$$;