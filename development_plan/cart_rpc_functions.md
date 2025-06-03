## apply_promo_to_cart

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

## clear_active_cart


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

## get_user_active_cart


DECLARE
    active_cart RECORD;
    cart_item_record RECORD; -- Renamed to avoid conflict with potential reserved words
    addon_item JSONB;
    result_cart JSONB;
    result_items JSONB[] := ARRAY[]::JSONB[];
    base_product_info RECORD;
    addon_product_info RECORD;
    selected_addons_array JSONB;
    current_item_addons JSONB[];
BEGIN
    -- Find active cart for the user
    SELECT uc.id, uc.profile_id, uc.applied_promo_code_id
    INTO active_cart
    FROM public.user_carts uc
    WHERE uc.profile_id = p_profile_id AND uc.status = 'active'
    LIMIT 1;

    -- If no active cart, return a default structure
    IF NOT FOUND THEN
        RETURN jsonb_build_object(
            'id', NULL,
            'profile_id', p_profile_id,
            'applied_promo_code_id', NULL,
            'items', '[]'::JSONB
        );
    END IF;

    -- Fetch cart items
    FOR cart_item_record IN
        SELECT uci.id, uci.base_product_id, uci.attendee_name, uci.quantity, uci.selected_addons_json, uci.custom_form_data_json, uci.unit_price_at_add_cents
        FROM public.user_cart_items uci
        WHERE uci.cart_id = active_cart.id
    LOOP
        -- Fetch base product details
        SELECT p.name, p.unit_price_cents
        INTO base_product_info
        FROM public.products p
        WHERE p.id = cart_item_record.base_product_id;

        IF NOT FOUND THEN
            RAISE WARNING 'Base product not found for ID: % in cart_item_id: %', cart_item_record.base_product_id, cart_item_record.id;
            CONTINUE; -- Skip this cart item
        END IF;

        current_item_addons := ARRAY[]::JSONB[]; -- Initialize for current cart_item_record

        -- Process selected_addons_json if it's not null and is an array
        IF cart_item_record.selected_addons_json IS NOT NULL AND jsonb_typeof(cart_item_record.selected_addons_json) = 'array' THEN
            selected_addons_array := cart_item_record.selected_addons_json;

            FOR addon_item IN SELECT * FROM jsonb_array_elements(selected_addons_array)
            LOOP
                -- Fetch addon product details
                SELECT p.name, p.unit_price_cents
                INTO addon_product_info
                FROM public.products p
                WHERE p.id = (addon_item->>'productId')::UUID;

                IF NOT FOUND THEN
                    RAISE WARNING 'Addon product not found for ID: % in cart_item_id: %', (addon_item->>'productId'), cart_item_record.id;
                    current_item_addons := array_append(current_item_addons, jsonb_build_object(
                        'product_id', (addon_item->>'productId')::UUID,
                        'product_name', 'Addon Not Found',
                        'product_price_cents', NULL,
                        'quantity', (addon_item->>'quantity')::INT
                    ));
                    CONTINUE;
                END IF;

                current_item_addons := array_append(current_item_addons, jsonb_build_object(
                    'product_id', (addon_item->>'productId')::UUID,
                    'product_name', addon_product_info.name,
                    'product_price_cents', addon_product_info.unit_price_cents,
                    'quantity', (addon_item->>'quantity')::INT
                ));
            END LOOP;
        END IF;

        result_items := array_append(result_items, jsonb_build_object(
            'id', cart_item_record.id,
            'base_product_id', cart_item_record.base_product_id,
            'base_product_name', base_product_info.name,
            'base_product_price_cents', base_product_info.unit_price_cents, -- Current price from products table
            'attendee_name', cart_item_record.attendee_name,
            'quantity', cart_item_record.quantity, -- Should be 1 as per plan for configurable items
            'selected_addons', COALESCE(array_to_json(current_item_addons)::JSONB, '[]'::JSONB),
            'custom_form_data', COALESCE(cart_item_record.custom_form_data_json, '{}'::JSONB),
            'unit_price_at_add_cents', cart_item_record.unit_price_at_add_cents
        ));
    END LOOP;

    result_cart := jsonb_build_object(
        'id', active_cart.id,
        'profile_id', active_cart.profile_id,
        'applied_promo_code_id', active_cart.applied_promo_code_id,
        'items', COALESCE(array_to_json(result_items)::JSONB, '[]'::JSONB)
    );

    RETURN result_cart;

EXCEPTION
    WHEN others THEN
        RAISE WARNING 'Error in get_user_active_cart for profile %: %', p_profile_id, SQLERRM;
        RETURN jsonb_build_object(
            'error', SQLERRM,
            'id', NULL,
            'profile_id', p_profile_id,
            'applied_promo_code_id', NULL,
            'items', '[]'::JSONB
        );
END;

## remove_cart_item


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

## remove_promo_from_cart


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


## upsert_cart_item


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


