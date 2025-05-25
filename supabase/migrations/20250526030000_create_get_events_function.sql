-- Migration to create/update the get_events_with_details SQL function
-- Version 4: Removes Tour Type and Activity Level filters.

DROP FUNCTION IF EXISTS get_events_with_details(INT, INT, TEXT, UUID[], TIMESTAMPTZ, TIMESTAMPTZ, INT, INT);
-- Also drop the previous version that might have had different parameters if it existed
-- This specific signature matches the one being dropped above, but if an older one with tour/activity params existed, it would need a separate DROP.

CREATE OR REPLACE FUNCTION get_events_with_details(
    p_page INT,
    p_limit INT,
    p_search_term TEXT DEFAULT NULL,
    p_category_ids UUID[] DEFAULT NULL,
    p_date_start TIMESTAMPTZ DEFAULT NULL,
    p_date_end TIMESTAMPTZ DEFAULT NULL,
    p_min_price_cents INT DEFAULT NULL,
    p_max_price_cents INT DEFAULT NULL
)
RETURNS JSON -- The function will return a JSON array of events
LANGUAGE plpgsql
SECURITY DEFINER -- Execute with definer's privileges
AS $$
DECLARE
    v_offset INT;
    result_json JSONB; -- Using JSONB for efficiency
BEGIN
    PERFORM set_config('search_path', 'public', false); -- Set search_path for this transaction

    v_offset := (p_page - 1) * p_limit;

    SELECT COALESCE(jsonb_agg(event_data ORDER BY event_data->>'start_datetime' DESC), '[]'::jsonb) -- Aggregate results into a JSONB array, ensuring order
    INTO result_json
    FROM (
        SELECT
            jsonb_build_object(
                'id', e.id,
                'organization_id', e.organization_id,
                'created_by_profile_id', e.created_by_profile_id,
                'title', e.title,
                'slug', e.slug,
                'description_html', e.description_html,
                'short_summary', e.short_summary,
                'primary_category_id', e.primary_category_id,
                'status', e.status,
                'start_datetime', e.start_datetime,
                'end_datetime', e.end_datetime,
                'timezone', e.timezone,
                'is_online_event', e.is_online_event,
                'online_event_url', e.online_event_url,
                'location_name', e.location_name,
                'location_address_street', e.location_address_street,
                'location_address_city', e.location_address_city,
                'location_address_postal_code', e.location_address_postal_code,
                'location_address_country_code', e.location_address_country_code,
                'location_coordinates', e.location_coordinates,
                'main_image_url', e.main_image_url,
                'video_url', e.video_url,
                'capacity', e.capacity,
                'is_free', e.is_free,
                'lowest_ticket_price_cents', e.lowest_ticket_price_cents,
                'visibility', e.visibility,
                'published_at', e.published_at,
                'created_at', e.created_at,
                'updated_at', e.updated_at,
                'organizations', jsonb_build_object(
                    'name', o.name,
                    'logo_url', o.logo_url
                ),
                'categories', jsonb_build_object(
                    'id', pc.id,
                    'name', pc.name,
                    'slug', pc.slug
                ),
                'event_categories', (
                    SELECT COALESCE(jsonb_agg(
                        jsonb_build_object(
                            'categories', jsonb_build_object(
                                'id', sc.id,
                                'name', sc.name,
                                'slug', sc.slug
                            )
                        )
                    ), '[]'::jsonb)
                    FROM event_categories ec_join
                    JOIN categories sc ON ec_join.category_id = sc.id
                    WHERE ec_join.event_id = e.id
                ),
                'trip_details', null
            ) as event_data
        FROM
            events e
        LEFT JOIN
            organizations o ON e.organization_id = o.id
        LEFT JOIN
            categories pc ON e.primary_category_id = pc.id
        WHERE
            (p_search_term IS NULL OR e.title ILIKE '%' || p_search_term || '%')
            AND (
                p_category_ids IS NULL OR
                e.id IN (
                    SELECT e_sub.id FROM events e_sub WHERE e_sub.primary_category_id = ANY(p_category_ids)
                    UNION
                    SELECT ec_sub.event_id FROM event_categories ec_sub WHERE ec_sub.category_id = ANY(p_category_ids)
                )
            )
            AND
            (p_date_start IS NULL OR e.start_datetime >= p_date_start)
            AND
            (p_date_end IS NULL OR e.start_datetime <= p_date_end)
            AND
            (p_min_price_cents IS NULL OR e.lowest_ticket_price_cents >= p_min_price_cents)
            AND
            (p_max_price_cents IS NULL OR e.lowest_ticket_price_cents <= p_max_price_cents)
        LIMIT
            p_limit
        OFFSET
            v_offset
    ) event_data_subquery;

    RETURN result_json;
END;
$$;

COMMENT ON FUNCTION get_events_with_details(INT, INT, TEXT, UUID[], TIMESTAMPTZ, TIMESTAMPTZ, INT, INT)
IS 'Fetches a paginated list of events (V4 - Removed Tour Type/Activity Level, SECURITY DEFINER, search_path).'; 