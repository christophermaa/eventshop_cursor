-- Migration to seed products (tickets, add-ons, merchandise) and itinerary items for existing events.

BEGIN;

-- Ensure uuid-ossp extension is available if not already handled globally
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Helper CTEs to get Event IDs and Organization IDs by slugs
-- These events are assumed to be created by '20250525134700_new_seed_events.sql'

CREATE TEMP TABLE temp_event_details AS (
    SELECT id, organization_id, slug, title FROM public.events
    WHERE slug IN (
        'arctic-lights-lapland-2025', 
        'helsinki-culinary-weekend-2025',
        'nordic-beats-fest-2025',
        'helsinki-indie-rock-autumn-2025'
    )
);

-- === Trip Event 1: Arctic Lights Lapland Tour ===
DO $$
DECLARE
    event_id_lapland UUID;
    org_id_lapland UUID;
    base_ticket_lapland_id UUID;
    husky_addon_id UUID;
    snowmobile_addon_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_lapland, org_id_lapland 
    FROM temp_event_details WHERE slug = 'arctic-lights-lapland-2025';

    IF event_id_lapland IS NULL THEN RAISE NOTICE 'Event arctic-lights-lapland-2025 not found, skipping related seeds.'; RETURN; END IF;

    -- 1. Base Ticket for Lapland Trip
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES (
        uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_base', 'Arctic Lights Lapland Tour - Standard Package',
        '<p>Full package for the Arctic Lights Lapland Tour, including standard accommodations and activities as per itinerary.</p>',
        175000, 'EUR', 20, 20, true
    ) RETURNING id INTO base_ticket_lapland_id;

    -- 2. Itinerary Items for Lapland Trip (Removed trip_detail_id)
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes,
        location_name, is_optional, display_order
    )
    VALUES
    (event_id_lapland, 'Arrival & Transfer to Accommodation', '<p>Meet at Rovaniemi Airport/Railway, transfer to your hotel.</p>', 'transfer', 1, '14:00:00', 60, 'Rovaniemi Airport/Railway', false, 1),
    (event_id_lapland, 'Welcome Dinner', '<p>Enjoy a welcome dinner with local Lappish cuisine.</p>', 'meal', 1, '19:00:00', 90, 'Hotel Restaurant', false, 2),
    (event_id_lapland, 'Husky Sledding Adventure', '<p>Experience the thrill of a husky sled ride through snowy forests.</p>', 'activity', 2, '10:00:00', 120, 'Husky Farm', false, 1),
    (event_id_lapland, 'Reindeer Farm Visit & Short Ride', '<p>Meet local reindeer herders and enjoy a gentle reindeer sleigh ride.</p>', 'activity', 2, '14:00:00', 90, 'Reindeer Farm', false, 2),
    (event_id_lapland, 'Snowmobile Safari to Wilderness', '<p>An exhilarating snowmobile safari through pristine Lappish wilderness.</p>', 'activity', 3, '10:00:00', 180, 'Wilderness Area', false, 1),
    (event_id_lapland, 'Evening Northern Lights Hunt', '<p>Guided excursion to search for the magical Aurora Borealis.</p>', 'activity', 3, '20:00:00', 180, 'Various Dark Sky Locations', false, 2),
    (event_id_lapland, 'Visit to Santa Claus Village', '<p>Cross the Arctic Circle and meet Santa Claus himself!</p>', 'guided_tour_slot', 4, '10:00:00', 240, 'Santa Claus Village', false, 1),
    (event_id_lapland, 'Departure Transfer', '<p>Transfer to Rovaniemi Airport/Railway for your departure.</p>', 'transfer', 5, '09:00:00', 60, 'Hotel', false, 1);

    -- 3. Add-on Products for Lapland Trip (Separated Inserts for RETURNING)
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_activity', 'Premium Husky Sledding (Extended)', 
     '<p>A longer, more immersive husky sledding experience. Upgrade from standard.</p>', 
     7500, 'EUR', 10, 10, true) RETURNING id INTO husky_addon_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_activity', 'Extended Snowmobile Safari (Single Rider)', 
     '<p>Longer route and option for single rider snowmobile. Upgrade from shared.</p>', 
     12000, 'EUR', 8, 8, true) RETURNING id INTO snowmobile_addon_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Thermal Suit and Winter Gear Rental', 
     '<p>Full set of high-quality thermal outerwear for your stay.</p>', 
     5000, 'EUR', 20, 20, true);

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Northern Lights Photography Workshop', 
     '<p>Join a professional photographer to learn how to capture the Aurora. (Equipment not included)</p>', 
     9500, 'EUR', 10, 10, true);

END $$;

-- === Trip Event 2: Helsinki Culinary Weekend ===
DO $$
DECLARE
    event_id_helsinki_culinary UUID;
    org_id_helsinki_culinary UUID;
    base_ticket_helsinki_id UUID;
    cooking_class_addon_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_helsinki_culinary, org_id_helsinki_culinary 
    FROM temp_event_details WHERE slug = 'helsinki-culinary-weekend-2025';

    IF event_id_helsinki_culinary IS NULL THEN RAISE NOTICE 'Event helsinki-culinary-weekend-2025 not found, skipping related seeds.'; RETURN; END IF;

    -- 1. Base Ticket
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES (
        uuid_generate_v4(), event_id_helsinki_culinary, org_id_helsinki_culinary, 'ticket_base', 'Helsinki Culinary Weekend Pass',
        '<p>Access to all standard activities and meals for the Helsinki Culinary Weekend.</p>',
        45000, 'EUR', 12, 12, true
    ) RETURNING id INTO base_ticket_helsinki_id;

    -- 2. Itinerary Items (Removed trip_detail_id)
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes,
        location_name, is_optional, display_order
    )
    VALUES
    (event_id_helsinki_culinary, 'Arrival & Check-in', '<p>Arrive in Helsinki and check into your accommodation.</p>', 'accommodation_check_in_out', 1, '15:00:00', NULL, 'Partner Hotel', false, 1),
    (event_id_helsinki_culinary, 'Market Hall Tour & Tastings', '<p>Guided tour of a historic Helsinki market hall with local produce tastings.</p>', 'activity', 1, '17:00:00', 120, 'Old Market Hall / Hakaniemi Market', false, 2),
    (event_id_helsinki_culinary, 'Welcome Dinner at a Modern Finnish Bistro', '<p>Dinner showcasing contemporary Finnish cuisine.</p>', 'meal', 1, '20:00:00', 120, 'Selected Bistro', false, 3),
    (event_id_helsinki_culinary, 'Finnish Cooking Class (Optional Add-on)', '<p>Hands-on class learning to prepare traditional Finnish dishes.</p>', 'workshop_session', 2, '10:00:00', 180, 'Culinary Studio', true, 1),
    (event_id_helsinki_culinary, 'Restaurant Hopping in Kallio District', '<p>Explore the diverse food scene in the trendy Kallio district (pay-as-you-go for items not pre-arranged).</p>', 'activity', 2, '18:00:00', 240, 'Kallio District', true, 2),
    (event_id_helsinki_culinary, 'Farewell Brunch', '<p>Enjoy a leisurely brunch before departure.</p>', 'meal', 3, '10:00:00', 90, 'Hotel or Local Cafe', false, 1),
    (event_id_helsinki_culinary, 'Departure', '<p>Check-out and depart.</p>', 'accommodation_check_in_out', 3, '12:00:00', NULL, 'Partner Hotel', false, 2);

    -- 3. Add-on Products (Separated Inserts for RETURNING)
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_helsinki_culinary, org_id_helsinki_culinary, 'addon_activity', 'Finnish Cooking Class Participation', 
     '<p>Secure your spot in the hands-on Finnish cooking class.</p>', 
     8500, 'EUR', 10, 10, true) RETURNING id INTO cooking_class_addon_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_helsinki_culinary, org_id_helsinki_culinary, 'addon_food_bev', 'Curated Wine Pairing Package (2 Dinners)', 
     '<p>Selected wine pairings for the Welcome Dinner and one chosen restaurant during Kallio hopping.</p>', 
     6000, 'EUR', 12, 12, true);

    -- Update the cooking class itinerary item to link to the add-on product
    -- UPDATE public.itinerary_items -- related_product_id column does not exist
    -- SET related_product_id = cooking_class_addon_id
    -- WHERE event_id = event_id_helsinki_culinary AND title = 'Finnish Cooking Class (Optional Add-on)';

END $$;

-- === Concert Event 1: Nordic Beats Fest ===
DO $$
DECLARE
    event_id_nordic_beats UUID;
    org_id_nordic_beats UUID;
    ga_ticket_nordic_beats_id UUID;
    vip_ticket_nordic_beats_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_nordic_beats, org_id_nordic_beats 
    FROM temp_event_details WHERE slug = 'nordic-beats-fest-2025';

    IF event_id_nordic_beats IS NULL THEN RAISE NOTICE 'Event nordic-beats-fest-2025 not found, skipping related seeds.'; RETURN; END IF;

    -- 1. Tickets for Nordic Beats Fest (Separated Inserts for RETURNING)
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_nordic_beats, org_id_nordic_beats, 'ticket_base', 'Nordic Beats Fest - General Admission', 
     '<p>Standard entry to Nordic Beats Fest 2025.</p>', 
     6500, 'EUR', 500, 500, true) RETURNING id INTO ga_ticket_nordic_beats_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active
    )
    VALUES 
    (uuid_generate_v4(), event_id_nordic_beats, org_id_nordic_beats, 'ticket_tier', 'Nordic Beats Fest - VIP Pass', 
     '<p>VIP entry: includes access to VIP lounge, dedicated bar, and premium viewing areas.</p>', 
     12000, 'EUR', 100, 100, true) RETURNING id INTO vip_ticket_nordic_beats_id;

    -- 2. Merchandise for Nordic Beats Fest
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, metadata
    )
    VALUES 
    (event_id_nordic_beats, org_id_nordic_beats, 'merchandise_event', 'Nordic Beats Fest 2025 - Official T-Shirt', 
     '<p>High-quality cotton T-shirt with festival logo and lineup.</p>', 
     2500, 'EUR', 200, 200, true, 
     '{ "image_url": "https://picsum.photos/seed/nb_tshirt/300/300", "sizes": ["S", "M", "L", "XL", "XXL"], "colors": ["Black", "White", "Nordic Blue"] }'),
    (event_id_nordic_beats, org_id_nordic_beats, 'merchandise_event', 'Nordic Beats Fest - Signed Artist Poster (Limited Edition)', 
     '<p>Limited edition poster signed by headlining artists.</p>', 
     4500, 'EUR', 50, 50, true, 
     '{ "image_url": "https://picsum.photos/seed/nb_poster/300/400", "dimensions": "A2 (420x594mm)" }');

    -- 3. Add-ons for Nordic Beats Fest (Using parent_product_id for restriction)
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, parent_product_id
    )
    VALUES 
    (event_id_nordic_beats, org_id_nordic_beats, 'addon_service', 'Fast Lane Entry Pass', 
     '<p>Skip the main queues with a dedicated fast lane entrance.</p>', 
     1500, 'EUR', 200, 200, true, NULL), -- Available to all ticket holders
    (event_id_nordic_beats, org_id_nordic_beats, 'addon_service', 'VIP Lounge Upgrade', 
     '<p>Access to the exclusive VIP lounge with private bar and amenities. Requires a VIP Pass.</p>', 
     3000, 'EUR', 50, 50, true, vip_ticket_nordic_beats_id), -- Restricted to VIP ticket holders by linking to vip_ticket_nordic_beats_id
    (event_id_nordic_beats, org_id_nordic_beats, 'addon_food_bev', 'Drink Vouchers Package (5 Drinks)', 
     '<p>Package of 5 drink vouchers valid for beer, cider, or soft drinks.</p>', 
     3500, 'EUR', 300, 300, true, NULL);
END $$;

-- === Concert Event 2: Helsinki Indie Rock Autumn ===
DO $$
DECLARE
    event_id_indie_rock UUID;
    org_id_indie_rock UUID;
    early_bird_ticket_id UUID;
    regular_ticket_id UUID;
    backstage_pass_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_indie_rock, org_id_indie_rock 
    FROM temp_event_details WHERE slug = 'helsinki-indie-rock-autumn-2025';

    IF event_id_indie_rock IS NULL THEN RAISE NOTICE 'Event helsinki-indie-rock-autumn-2025 not found, skipping related seeds.'; RETURN; END IF;

    -- 1. Tickets for Indie Rock Autumn (Separated Inserts for RETURNING)
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, sale_start_datetime, sale_end_datetime
    )
    VALUES 
    (uuid_generate_v4(), event_id_indie_rock, org_id_indie_rock, 'ticket_tier', 'Indie Rock Autumn - Early Bird GA', 
     '<p>Limited early bird general admission tickets. Get them while they last!</p>', 
     2800, 'EUR', 100, 100, true, now(), now() + interval '14 days') RETURNING id INTO early_bird_ticket_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, sale_start_datetime, sale_end_datetime
    )
    VALUES 
    (uuid_generate_v4(), event_id_indie_rock, org_id_indie_rock, 'ticket_base', 'Indie Rock Autumn - Regular GA', 
     '<p>General admission to the Helsinki Indie Rock Autumn concert.</p>', 
     3500, 'EUR', 300, 300, true, now() + interval '14 days', (SELECT start_datetime FROM public.events WHERE id = event_id_indie_rock) - interval '1 hour') RETURNING id INTO regular_ticket_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, sale_start_datetime, sale_end_datetime
    )
    VALUES 
    (uuid_generate_v4(), event_id_indie_rock, org_id_indie_rock, 'ticket_tier', 'Indie Rock Autumn - Backstage Pass', 
     '<p>Exclusive backstage access, meet the bands, plus all GA benefits.</p>', 
     7500, 'EUR', 20, 20, true, now(), (SELECT start_datetime FROM public.events WHERE id = event_id_indie_rock) - interval '1 hour') RETURNING id INTO backstage_pass_id;

    -- 2. Merchandise for Indie Rock Autumn
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, metadata
    )
    VALUES 
    (event_id_indie_rock, org_id_indie_rock, 'merchandise_event', 'Indie Rock Autumn - Band Hoodie', 
     '<p>Cozy hoodie featuring artwork from one of the performing bands (The Frosty Pines).</p>', 
     4000, 'EUR', 80, 80, true, 
     '{ "image_url": "https://picsum.photos/seed/ir_hoodie/300/300", "sizes": ["S", "M", "L", "XL"], "band_name": "The Frosty Pines", "colors": ["Charcoal Grey", "Forest Green"] }');

    -- 3. Add-ons for Indie Rock Autumn (Using parent_product_id for restriction)
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, 
        total_quantity_available, remaining_quantity, is_active, parent_product_id
    )
    VALUES 
    (event_id_indie_rock, org_id_indie_rock, 'addon_service', 'Meet & Greet with The Frosty Pines', 
     '<p>Exclusive opportunity to meet The Frosty Pines before their set. Requires Backstage Pass.</p>', 
     2000, 'EUR', 10, 10, true, backstage_pass_id), -- Restricted to Backstage Pass holders
    (event_id_indie_rock, org_id_indie_rock, 'addon_food_bev', 'Craft Beer Tasting Package (3 Vouchers)', 
     '<p>Sample three local craft beers available at the venue.</p>', 
     1800, 'EUR', 100, 100, true, NULL);
END $$;

DROP TABLE IF EXISTS temp_event_details;

COMMIT;
