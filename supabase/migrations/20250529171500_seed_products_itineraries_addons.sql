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

-- === Additional Seed Data for All Events ===

-- Arctic Lights Lapland Tour: More ticket types, add-ons, and merchandise
DO $$
DECLARE
    event_id_lapland UUID;
    org_id_lapland UUID;
    child_ticket_lapland_id UUID;
    group_ticket_lapland_id UUID;
    insurance_addon_id UUID;
    souvenir_mug_id UUID;
    aurora_photo_addon_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_lapland, org_id_lapland 
    FROM temp_event_details WHERE slug = 'arctic-lights-lapland-2025';

    IF event_id_lapland IS NULL THEN RAISE NOTICE 'Event arctic-lights-lapland-2025 not found, skipping additional seeds.'; RETURN; END IF;

    -- Extra Ticket Types
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Lapland Tour - Child Ticket', '<p>Discounted ticket for children under 12 years old.</p>', 95000, 'EUR', 6, 6, true)
    RETURNING id INTO child_ticket_lapland_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Lapland Tour - Group Ticket (4+)', '<p>Special price for groups of 4 or more participants.</p>', 600000, 'EUR', 3, 3, true)
    RETURNING id INTO group_ticket_lapland_id;

    -- More Add-ons
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Travel Insurance Package', '<p>Comprehensive travel insurance for the duration of your trip.</p>', 3500, 'EUR', 20, 20, true)
    RETURNING id INTO insurance_addon_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_activity', 'Aurora Photography Excursion', '<p>Join a guided night excursion with a pro photographer. Includes equipment rental.</p>', 14000, 'EUR', 8, 8, true)
    RETURNING id INTO aurora_photo_addon_id;

    -- Merchandise
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Lapland Tour Souvenir Mug', '<p>Ceramic mug featuring the Arctic Lights Lapland 2025 logo.</p>', 1800, 'EUR', 40, 40, true, '{ "image_url": "https://picsum.photos/seed/lapland_mug/300/300", "color": "White", "volume_ml": 350 }')
    RETURNING id INTO souvenir_mug_id;

    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Arctic Lights Beanie', '<p>Warm beanie hat with embroidered aurora motif.</p>', 2200, 'EUR', 30, 30, true, '{ "image_url": "https://picsum.photos/seed/lapland_beanie/300/300", "sizes": ["One Size"], "color": "Midnight Blue" }');

    -- Extra Itinerary Items
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes, location_name, is_optional, display_order
    ) VALUES
        (event_id_lapland, 'Morning Sauna & Ice Swimming', '<p>Try a traditional Finnish sauna followed by a dip in an icy lake!</p>', 'activity', 2, '07:30:00', 90, 'Lakeside Sauna', true, 0),
        (event_id_lapland, 'Lappish Handicraft Workshop', '<p>Make your own souvenir with local artisans.</p>', 'workshop_session', 4, '15:00:00', 120, 'Craft Studio', true, 2),
        (event_id_lapland, 'Farewell Gala Dinner', '<p>A festive dinner with local entertainment to celebrate the end of your adventure.</p>', 'meal', 4, '19:00:00', 120, 'Hotel Banquet Hall', false, 3);
END $$;

-- === Arctic Lights Lapland Tour: Dramatically Expanded Data ===
DO $$
DECLARE
    event_id_lapland UUID;
    org_id_lapland UUID;
    ticket_premium_id UUID;
    ticket_family_id UUID;
    ticket_solo_id UUID;
    ticket_senior_id UUID;
    ticket_student_id UUID;
    addon_private_guide_id UUID;
    addon_spa_id UUID;
    addon_meal_upgrade_id UUID;
    addon_sim_id UUID;
    addon_airport_lounge_id UUID;
    addon_gear_rental_id UUID;
    merch_scarf_id UUID;
    merch_water_bottle_id UUID;
    merch_gloves_id UUID;
    merch_postcards_id UUID;
    merch_photo_book_id UUID;
    merch_travel_journal_id UUID;
    merch_handmade_craft_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_lapland, org_id_lapland 
    FROM temp_event_details WHERE slug = 'arctic-lights-lapland-2025';

    IF event_id_lapland IS NULL THEN RAISE NOTICE 'Event arctic-lights-lapland-2025 not found, skipping expanded seeds.'; RETURN; END IF;

    -- Dramatically Expanded Ticket Types
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Premium Arctic Lights Experience', '<p>Includes all premium excursions, private airport transfer, and nightly aurora wake-up call.</p>', 290000, 'EUR', 4, 4, true)
    RETURNING id INTO ticket_premium_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Family Adventure Pass (2 Adults + 2 Kids)', '<p>Special package for families, includes kids activities and family suite.</p>', 520000, 'EUR', 2, 2, true)
    RETURNING id INTO ticket_family_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Solo Explorer', '<p>Perfect for solo travelers. Includes single room and group meetups.</p>', 185000, 'EUR', 3, 3, true)
    RETURNING id INTO ticket_solo_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Senior Discovery', '<p>For guests 65+, includes gentle activities and extra comfort amenities.</p>', 165000, 'EUR', 2, 2, true)
    RETURNING id INTO ticket_senior_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'ticket_tier', 'Student Adventure', '<p>Discounted rate for students (ID required). Shared accommodation.</p>', 135000, 'EUR', 3, 3, true)
    RETURNING id INTO ticket_student_id;

    -- Dramatically Expanded Add-ons
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Private Guide (Full Trip)', '<p>Your own expert guide for a fully personalized Lapland experience.</p>', 49000, 'EUR', 2, 2, true)
    RETURNING id INTO addon_private_guide_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Lapland Spa & Wellness Access', '<p>Unlimited access to spa, saunas, and wellness center throughout your stay.</p>', 11000, 'EUR', 8, 8, true)
    RETURNING id INTO addon_spa_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_food_bev', 'Premium Meal Upgrade', '<p>Upgrade to gourmet dinners with wine pairings every night.</p>', 8500, 'EUR', 10, 10, true)
    RETURNING id INTO addon_meal_upgrade_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Finnish SIM Card (Unlimited Data)', '<p>Stay connected with unlimited data during your trip.</p>', 3500, 'EUR', 10, 10, true)
    RETURNING id INTO addon_sim_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_service', 'Airport Lounge Access (Helsinki/Rovaniemi)', '<p>Relax in style before your journey with premium lounge access.</p>', 3200, 'EUR', 8, 8, true)
    RETURNING id INTO addon_airport_lounge_id;
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES (uuid_generate_v4(), event_id_lapland, org_id_lapland, 'addon_rental', 'Snowshoe & Winter Gear Rental', '<p>Rent snowshoes, poles, and extra winter gear for the full trip.</p>', 4500, 'EUR', 10, 10, true)
    RETURNING id INTO addon_gear_rental_id;

    -- Dramatically Expanded Merchandise
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Arctic Lights Scarf', '<p>Wool scarf with aurora-inspired colors and event logo.</p>', 3200, 'EUR', 20, 20, true, '{ "image_url": "https://picsum.photos/seed/lapland_scarf/300/300", "color": "Aurora Green", "material": "Wool" }'),
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Lapland Stainless Water Bottle', '<p>Insulated bottle, keeps drinks hot or cold for hours.</p>', 2700, 'EUR', 25, 25, true, '{ "image_url": "https://picsum.photos/seed/lapland_bottle/300/300", "volume_ml": 500, "color": "Silver" }'),
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Thermal Gloves', '<p>Warm, touchscreen-compatible gloves with event branding.</p>', 2100, 'EUR', 18, 18, true, '{ "image_url": "https://picsum.photos/seed/lapland_gloves/300/300", "sizes": ["S", "M", "L"], "color": "Black" }'),
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Lapland Postcard Set', '<p>Set of 8 postcards featuring stunning Lapland landscapes.</p>', 900, 'EUR', 40, 40, true, '{ "image_url": "https://picsum.photos/seed/lapland_postcards/300/300", "count": 8 }'),
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Aurora Borealis Photo Book', '<p>High-quality photo book with images from your trip and the northern lights.</p>', 4900, 'EUR', 10, 10, true, '{ "image_url": "https://picsum.photos/seed/lapland_photobook/300/300", "pages": 48 }'),
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Lapland Travel Journal', '<p>Custom journal to record your Arctic adventure.</p>', 1700, 'EUR', 15, 15, true, '{ "image_url": "https://picsum.photos/seed/lapland_journal/300/300", "pages": 96 }'),
        (event_id_lapland, org_id_lapland, 'merchandise_event', 'Handmade Sami Bracelet', '<p>Traditional Sami handicraft, ethically sourced and unique.</p>', 5800, 'EUR', 8, 8, true, '{ "image_url": "https://picsum.photos/seed/lapland_sami/300/300", "material": "Reindeer Leather & Pewter" }');

    -- Dramatically Expanded Itinerary Items
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes, location_name, is_optional, display_order
    ) VALUES
        (event_id_lapland, 'Sunrise Snowshoe Trek', '<p>Early morning trek through pristine snowfields. Includes gear and guide.</p>', 'activity', 2, '06:30:00', 120, 'Forest Trail', true, 0),
        (event_id_lapland, 'Ice Fishing on Frozen Lake', '<p>Try your hand at traditional ice fishing, warm drinks provided.</p>', 'activity', 2, '13:00:00', 90, 'Lake Area', true, 3),
        (event_id_lapland, 'Sauna Ritual & Snow Rolling', '<p>Experience the invigorating Finnish sauna tradition and snow rolling.</p>', 'activity', 3, '17:00:00', 60, 'Hotel Spa', false, 2),
        (event_id_lapland, 'Northern Lights Wake-Up Service', '<p>Opt-in to be woken up if the aurora appears overnight.</p>', 'other', 3, '22:00:00', NULL, 'Hotel', true, 3),
        (event_id_lapland, 'Local Sami Culture Evening', '<p>Storytelling, music, and crafts with local Sami hosts.</p>', 'other', 4, '20:00:00', 120, 'Community Hall', false, 4),
        (event_id_lapland, 'Snow Castle Visit', '<p>Tour a castle built entirely of snow and ice, with optional ice bar visit.</p>', 'guided_tour_slot', 4, '13:00:00', 120, 'Snow Castle', true, 2),
        (event_id_lapland, 'Optional Cross-Country Skiing', '<p>Guided skiing session for all levels. Equipment provided.</p>', 'activity', 4, '10:00:00', 120, 'Ski Trail', true, 1),
        (event_id_lapland, 'Winter Photography Workshop', '<p>Learn to capture the beauty of Lapland in winter with your camera or phone.</p>', 'workshop_session', 2, '14:00:00', 90, 'Hotel Lounge', true, 4),
        (event_id_lapland, 'Kids Snow Fun Park', '<p>Supervised snow play and games for children.</p>', 'activity', 2, '15:00:00', 120, 'Snow Park', true, 5),
        (event_id_lapland, 'Solo Travelers Meetup', '<p>Meet other solo travelers for a group dinner and activities.</p>', 'other', 1, '18:00:00', 120, 'Hotel Restaurant', true, 3),
        (event_id_lapland, 'Senior Gentle Walk', '<p>Leisurely walk for seniors with local nature guide.</p>', 'activity', 2, '11:00:00', 60, 'Accessible Trail', true, 2),
        (event_id_lapland, 'Student Night Out', '<p>Special evening for students with live music and games.</p>', 'activity', 3, '21:00:00', 180, 'Hotel Bar', true, 4);
END $$;

-- Helsinki Culinary Weekend: More add-ons, ticket tiers, and merchandise
DO $$
DECLARE
    event_id_helsinki_culinary UUID;
    org_id_helsinki_culinary UUID;
    child_ticket_helsinki_id UUID;
    group_ticket_helsinki_id UUID;
    vegan_addon_id UUID;
    souvenir_apron_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_helsinki_culinary, org_id_helsinki_culinary 
    FROM temp_event_details WHERE slug = 'helsinki-culinary-weekend-2025';

    IF event_id_helsinki_culinary IS NULL THEN RAISE NOTICE 'Event helsinki-culinary-weekend-2025 not found, skipping additional seeds.'; RETURN; END IF;

    -- Extra Ticket Types
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_helsinki_culinary, org_id_helsinki_culinary, 'ticket_tier', 'Culinary Weekend - Child Ticket', '<p>Discounted ticket for children under 12. Includes special kids menu.</p>', 18000, 'EUR', 3, 3, true)
    RETURNING id INTO child_ticket_helsinki_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_helsinki_culinary, org_id_helsinki_culinary, 'ticket_tier', 'Culinary Weekend - Group Pass (4+)', '<p>Special price for groups of 4+ adults.</p>', 150000, 'EUR', 2, 2, true)
    RETURNING id INTO group_ticket_helsinki_id;

    -- More Add-ons
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_helsinki_culinary, org_id_helsinki_culinary, 'addon_food_bev', 'Vegan Menu Upgrade', '<p>Upgrade your meals to a gourmet vegan menu for the entire weekend.</p>', 3500, 'EUR', 5, 5, true)
    RETURNING id INTO vegan_addon_id;

    -- Merchandise
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_helsinki_culinary, org_id_helsinki_culinary, 'merchandise_event', 'Official Culinary Weekend Apron', '<p>High-quality apron with event logo, perfect for your home kitchen.</p>', 2900, 'EUR', 15, 15, true, '{ "image_url": "https://picsum.photos/seed/culinary_apron/300/300", "color": "Black", "material": "Cotton" }')
    RETURNING id INTO souvenir_apron_id;

    -- Extra Itinerary Items
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes, location_name, is_optional, display_order
    ) VALUES
        (event_id_helsinki_culinary, 'Kids Cooking Workshop', '<p>Fun hands-on cooking class for kids, led by a local chef.</p>', 'workshop_session', 2, '11:00:00', 90, 'Culinary Studio', true, 2),
        (event_id_helsinki_culinary, 'Cocktail Masterclass', '<p>Learn to craft signature Nordic cocktails with a professional mixologist.</p>', 'workshop_session', 2, '16:00:00', 60, 'Hotel Bar', true, 3);
END $$;

-- Nordic Beats Fest: More ticket types, add-ons, and merchandise
DO $$
DECLARE
    event_id_nordic_beats UUID;
    org_id_nordic_beats UUID;
    group_ticket_nordic_beats_id UUID;
    child_ticket_nordic_beats_id UUID;
    cap_merch_id UUID;
    insurance_addon_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_nordic_beats, org_id_nordic_beats 
    FROM temp_event_details WHERE slug = 'nordic-beats-fest-2025';

    IF event_id_nordic_beats IS NULL THEN RAISE NOTICE 'Event nordic-beats-fest-2025 not found, skipping additional seeds.'; RETURN; END IF;

    -- Extra Ticket Types
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_nordic_beats, org_id_nordic_beats, 'ticket_tier', 'Nordic Beats Fest - Group Pass (6+)', '<p>Discounted entry for groups of 6 or more.</p>', 33000, 'EUR', 10, 10, true)
    RETURNING id INTO group_ticket_nordic_beats_id;

    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_nordic_beats, org_id_nordic_beats, 'ticket_tier', 'Nordic Beats Fest - Child Ticket', '<p>Reduced price ticket for children under 12. Must be accompanied by an adult.</p>', 2000, 'EUR', 30, 30, true)
    RETURNING id INTO child_ticket_nordic_beats_id;

    -- More Add-ons
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_nordic_beats, org_id_nordic_beats, 'addon_service', 'Event Insurance', '<p>Optional event insurance for ticket holders.</p>', 700, 'EUR', 100, 100, true)
    RETURNING id INTO insurance_addon_id;

    -- Merchandise
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_nordic_beats, org_id_nordic_beats, 'merchandise_event', 'Nordic Beats Fest Cap', '<p>Adjustable cap with embroidered festival logo.</p>', 1700, 'EUR', 120, 120, true, '{ "image_url": "https://picsum.photos/seed/nb_cap/300/300", "color": "Nordic Blue", "sizes": ["One Size"] }')
    RETURNING id INTO cap_merch_id;

    -- Extra Itinerary Items
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes, location_name, is_optional, display_order
    ) VALUES
        (event_id_nordic_beats, 'Pre-Festival Yoga Session', '<p>Start your festival day with a relaxing yoga session on the grass.</p>', 'activity', 1, '09:00:00', 60, 'Festival Lawn', true, 0),
        (event_id_nordic_beats, 'Silent Disco', '<p>Dance the night away at our late-night silent disco party.</p>', 'activity', 2, '23:00:00', 120, 'Club Tent', true, 3);
END $$;

-- Helsinki Indie Rock Autumn: More merchandise and add-ons
DO $$
DECLARE
    event_id_indie_rock UUID;
    org_id_indie_rock UUID;
    mug_merch_id UUID;
    tote_merch_id UUID;
    insurance_addon_id UUID;
BEGIN
    SELECT id, organization_id INTO event_id_indie_rock, org_id_indie_rock 
    FROM temp_event_details WHERE slug = 'helsinki-indie-rock-autumn-2025';

    IF event_id_indie_rock IS NULL THEN RAISE NOTICE 'Event helsinki-indie-rock-autumn-2025 not found, skipping additional seeds.'; RETURN; END IF;

    -- More Merchandise
    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_indie_rock, org_id_indie_rock, 'merchandise_event', 'Indie Rock Autumn - Coffee Mug', '<p>Ceramic mug with Indie Rock Autumn 2025 artwork.</p>', 1500, 'EUR', 40, 40, true, '{ "image_url": "https://picsum.photos/seed/ir_mug/300/300", "color": "White", "volume_ml": 350 }')
    RETURNING id INTO mug_merch_id;

    INSERT INTO public.products (
        event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active, metadata
    ) VALUES
        (event_id_indie_rock, org_id_indie_rock, 'merchandise_event', 'Indie Rock Autumn - Tote Bag', '<p>Canvas tote bag with band logos and event branding.</p>', 1900, 'EUR', 60, 60, true, '{ "image_url": "https://picsum.photos/seed/ir_tote/300/300", "color": "Natural", "material": "Canvas" }')
    RETURNING id INTO tote_merch_id;

    -- More Add-ons
    INSERT INTO public.products (
        id, event_id, organization_id, type, name, description_html, unit_price_cents, currency, total_quantity_available, remaining_quantity, is_active
    ) VALUES
        (uuid_generate_v4(), event_id_indie_rock, org_id_indie_rock, 'addon_service', 'Ticket Insurance', '<p>Optional ticket insurance for peace of mind.</p>', 600, 'EUR', 100, 100, true)
    RETURNING id INTO insurance_addon_id;

    -- Extra Itinerary Items
    INSERT INTO public.itinerary_items (
        event_id, title, description_html, item_type, day_number, start_time, duration_minutes, location_name, is_optional, display_order
    ) VALUES
        (event_id_indie_rock, 'Band Q&A Panel', '<p>Interact with your favorite artists in a live Q&A session.</p>', 'workshop_session', 1, '16:00:00', 60, 'Main Stage', true, 2),
        (event_id_indie_rock, 'Afterparty DJ Set', '<p>Keep the night going with an exclusive DJ set after the main concert.</p>', 'activity', 1, '23:30:00', 90, 'Club Tent', true, 3);
END $$;

DROP TABLE IF EXISTS temp_event_details;

COMMIT;
