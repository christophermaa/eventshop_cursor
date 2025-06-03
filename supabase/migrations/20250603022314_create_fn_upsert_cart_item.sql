CREATE OR REPLACE FUNCTION public.upsert_cart_item(
    p_profile_id UUID,
    p_base_product_id UUID,
    p_attendee_name TEXT DEFAULT NULL,
    p_selected_addons_json JSONB DEFAULT '[]'::jsonb,
    p_custom_form_data_json JSONB DEFAULT '{}'::jsonb,
    p_existing_cart_item_id UUID DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
    v_cart_id UUID;
    v_current_base_product_price_cents INTEGER;
    v_base_product_name TEXT;
    v_affected_cart_item_id UUID;
    v_upserted_cart_item_details RECORD;
    v_resolved_addons JSONB[] := ARRAY[]::JSONB[];
    v_addon_item JSONB;
    v_addon_product_info RECORD;
BEGIN
    -- 1. Find or create an active user_carts record
    SELECT id INTO v_cart_id
    FROM public.user_carts
    WHERE profile_id = p_profile_id AND status = 'active'
    LIMIT 1;

    IF NOT FOUND THEN
        INSERT INTO public.user_carts (profile_id, status)
        VALUES (p_profile_id, 'active')
        RETURNING id INTO v_cart_id;
    END IF;

    -- 2. Fetch the current unit_price_cents and name for p_base_product_id
    SELECT name, unit_price_cents
    INTO v_base_product_name, v_current_base_product_price_cents
    FROM public.products
    WHERE id = p_base_product_id AND is_active = TRUE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Active base product not found or price unavailable for ID: %', p_base_product_id;
    END IF;

    -- 3. If p_existing_cart_item_id is provided (Update)
    IF p_existing_cart_item_id IS NOT NULL THEN
        PERFORM 1
        FROM public.user_cart_items uci
        WHERE uci.id = p_existing_cart_item_id AND uci.cart_id = v_cart_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Cart item % not found in active cart % or does not belong to user.', p_existing_cart_item_id, v_cart_id;
        END IF;

        UPDATE public.user_cart_items
        SET
            base_product_id = p_base_product_id,
            attendee_name = p_attendee_name,
            selected_addons_json = p_selected_addons_json,
            custom_form_data_json = p_custom_form_data_json,
            unit_price_at_add_cents = v_current_base_product_price_cents,
            quantity = 1, -- Ensure quantity is 1
            updated_at = now()
        WHERE id = p_existing_cart_item_id
        RETURNING id, base_product_id, attendee_name, quantity, selected_addons_json, custom_form_data_json, unit_price_at_add_cents
        INTO v_upserted_cart_item_details;

        v_affected_cart_item_id := p_existing_cart_item_id;

    -- 4. Else (Inserting a new item)
    ELSE
        INSERT INTO public.user_cart_items (
            cart_id,
            base_product_id,
            quantity,
            attendee_name,
            selected_addons_json,
            custom_form_data_json,
            unit_price_at_add_cents
        )
        VALUES (
            v_cart_id,
            p_base_product_id,
            1, -- Quantity is always 1
            p_attendee_name,
            p_selected_addons_json,
            p_custom_form_data_json,
            v_current_base_product_price_cents
        )
        RETURNING id, base_product_id, attendee_name, quantity, selected_addons_json, custom_form_data_json, unit_price_at_add_cents
        INTO v_upserted_cart_item_details;

        v_affected_cart_item_id := v_upserted_cart_item_details.id;
    END IF;

    -- Update updated_at on user_carts
    UPDATE public.user_carts
    SET updated_at = now()
    WHERE id = v_cart_id;

    -- 5. Construct and return the JSONB for the affected cart item
    IF v_upserted_cart_item_details.selected_addons_json IS NOT NULL AND jsonb_typeof(v_upserted_cart_item_details.selected_addons_json) = 'array' THEN
        FOR v_addon_item IN SELECT * FROM jsonb_array_elements(v_upserted_cart_item_details.selected_addons_json)
        LOOP
            SELECT p.name, p.unit_price_cents
            INTO v_addon_product_info
            FROM public.products p
            WHERE p.id = (v_addon_item->>'productId')::UUID AND p.is_active = TRUE;

            IF NOT FOUND THEN
                RAISE WARNING 'Active addon product not found for ID: % in cart_item_id: %', (v_addon_item->>'productId'), v_affected_cart_item_id;
                 v_resolved_addons := array_append(v_resolved_addons, jsonb_build_object(
                    'product_id', (v_addon_item->>'productId')::UUID,
                    'product_name', 'Addon Not Found',
                    'product_price_cents', NULL,
                    'quantity', (v_addon_item->>'quantity')::INT
                ));
                CONTINUE;
            END IF;

            v_resolved_addons := array_append(v_resolved_addons, jsonb_build_object(
                'product_id', (v_addon_item->>'productId')::UUID,
                'product_name', v_addon_product_info.name,
                'product_price_cents', v_addon_product_info.unit_price_cents,
                'quantity', (v_addon_item->>'quantity')::INT
            ));
        END LOOP;
    END IF;

    RETURN jsonb_build_object(
        'id', v_upserted_cart_item_details.id,
        'base_product_id', v_upserted_cart_item_details.base_product_id,
        'base_product_name', v_base_product_name,
        'base_product_price_cents', v_current_base_product_price_cents, -- Current market price of base product
        'attendee_name', v_upserted_cart_item_details.attendee_name,
        'quantity', v_upserted_cart_item_details.quantity,
        'selected_addons', COALESCE(array_to_json(v_resolved_addons)::JSONB, '[]'::JSONB),
        'custom_form_data', COALESCE(v_upserted_cart_item_details.custom_form_data_json, '{}'::JSONB),
        'unit_price_at_add_cents', v_upserted_cart_item_details.unit_price_at_add_cents
    );

EXCEPTION
    WHEN others THEN
        RAISE WARNING 'Error in upsert_cart_item for profile %: %', p_profile_id, SQLERRM;
        RETURN jsonb_build_object('error', SQLERRM, 'error_details', 'Error during cart item upsert.');
END;
$$;