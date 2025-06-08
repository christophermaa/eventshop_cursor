CREATE OR REPLACE FUNCTION public.get_user_active_cart(p_profile_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER -- Or INVOKER depending on your RLS strategy
AS $$
DECLARE
    active_cart RECORD;
    cart_item_record RECORD;
    addon_item JSONB;
    result_cart JSONB;
    result_items JSONB[] := ARRAY[]::JSONB[];
    base_product_info RECORD; -- Holds name, unit_price_cents
    addon_product_info RECORD;
    selected_addons_array JSONB;
    current_item_addons JSONB[];
    v_event_id UUID; -- Added to store event_id from products table
    v_parent_product_id_from_db UUID; -- Added to store parent_product_id from products table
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
        -- Fetch base product details including event_id and parent_product_id
        SELECT p.name, p.unit_price_cents, p.event_id, p.parent_product_id
        INTO base_product_info.name, base_product_info.unit_price_cents, v_event_id, v_parent_product_id_from_db
        FROM public.products p
        WHERE p.id = cart_item_record.base_product_id;

        IF NOT FOUND THEN
            RAISE WARNING 'Base product not found for ID: % in cart_item_id: %', cart_item_record.base_product_id, cart_item_record.id;
            -- Add placeholder item with nulls for the new fields as well
            result_items := array_append(result_items, jsonb_build_object(
                'id', cart_item_record.id,
                'base_product_id', cart_item_record.base_product_id,
                'base_product_name', 'Base Product Not Found',
                'base_product_price_cents', NULL,
                'attendee_name', cart_item_record.attendee_name,
                'quantity', cart_item_record.quantity,
                'selected_addons', COALESCE(cart_item_record.selected_addons_json, '[]'::JSONB), -- Or just '[]' if addons cannot be processed
                'custom_form_data', COALESCE(cart_item_record.custom_form_data_json, '{}'::JSONB),
                'unit_price_at_add_cents', cart_item_record.unit_price_at_add_cents,
                'event_id', NULL, -- Explicitly null
                'parent_event_product_id', NULL -- Explicitly null
            ));
            CONTINUE; -- Skip further processing for this cart item
        END IF;

        current_item_addons := ARRAY[]::JSONB[];

        IF cart_item_record.selected_addons_json IS NOT NULL AND jsonb_typeof(cart_item_record.selected_addons_json) = 'array' THEN
            selected_addons_array := cart_item_record.selected_addons_json;

            FOR addon_item IN SELECT * FROM jsonb_array_elements(selected_addons_array)
            LOOP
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
            'base_product_price_cents', base_product_info.unit_price_cents,
            'attendee_name', cart_item_record.attendee_name,
            'quantity', cart_item_record.quantity,
            'selected_addons', COALESCE(array_to_json(current_item_addons)::JSONB, '[]'::JSONB),
            'custom_form_data', COALESCE(cart_item_record.custom_form_data_json, '{}'::JSONB),
            'unit_price_at_add_cents', cart_item_record.unit_price_at_add_cents,
            'event_id', v_event_id, -- Added event_id
            'parent_event_product_id', COALESCE(v_parent_product_id_from_db, cart_item_record.base_product_id) -- Added parent_event_product_id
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
        -- Return a structured error or re-raise, depending on desired client handling
        RETURN jsonb_build_object('error', SQLERRM, 'error_details', 'Error fetching active cart.');
END;
$$;