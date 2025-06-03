CREATE OR REPLACE FUNCTION public.remove_cart_item(
    p_profile_id UUID,
    p_cart_item_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_cart_id UUID;
    v_item_exists BOOLEAN;
BEGIN
    -- Find the user_carts.id for the active cart of p_profile_id.
    SELECT id
    INTO v_cart_id
    FROM public.user_carts
    WHERE profile_id = p_profile_id AND status = 'active'
    LIMIT 1;

    IF v_cart_id IS NULL THEN
        RAISE EXCEPTION 'Active cart not found for profile ID: %', p_profile_id;
        RETURN;
    END IF;

    -- Verify p_cart_item_id exists in user_cart_items and belongs to this cart_id.
    SELECT EXISTS (
        SELECT 1
        FROM public.user_cart_items
        WHERE id = p_cart_item_id AND cart_id = v_cart_id
    )
    INTO v_item_exists;

    IF NOT v_item_exists THEN
        RAISE EXCEPTION 'Cart item ID: % not found in active cart ID: %', p_cart_item_id, v_cart_id;
        RETURN;
    END IF;

    -- Delete the user_cart_items row.
    DELETE FROM public.user_cart_items
    WHERE id = p_cart_item_id;

    -- Update updated_at on the associated user_carts record.
    UPDATE public.user_carts
    SET updated_at = now()
    WHERE id = v_cart_id;

END;
$$;