-- Seed file for Nordic Trips
-- Version: 1.0
-- Timestamp: 20240715100000

-- Ensure the PostGIS extension is enabled (run separately if not already)
-- CREATE EXTENSION IF NOT EXISTS postgis WITH SCHEMA public;
-- Ensure uuid-ossp extension for uuid_generate_v4() (usually enabled in Supabase)
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

BEGIN;

-- 1. Create a dummy user profile (ensure this user exists in auth.users or handle appropriately)
-- For this seed, we assume the auth.users entry would be handled separately or that RLS allows this insert.
-- Using the provided real test user ID.
--INSERT INTO public.profiles (id, email, first_name, last_name, onboarding_completed, terms_accepted_at, privacy_policy_accepted_at)
--VALUES
--('7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'seeduser@example.com', 'Seed', 'User', true, NOW(), NOW())
--ON CONFLICT (id) DO UPDATE SET
--    email = EXCLUDED.email, -- Update relevant fields if the profile already exists for this auth user
--    first_name = EXCLUDED.first_name,
--    last_name = EXCLUDED.last_name,
--    onboarding_completed = EXCLUDED.onboarding_completed,
--    terms_accepted_at = EXCLUDED.terms_accepted_at,
--    privacy_policy_accepted_at = EXCLUDED.privacy_policy_accepted_at;

-- 2. Create an Organization
INSERT INTO public.organizations (id, owner_profile_id, name, slug, description, contact_email, default_currency, default_timezone, is_verified)
VALUES
('a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Nordic Voyager Adventures', 'nordic-voyager-adventures', 'Your premier partner for unforgettable tours across the Nordics, specializing in Lapland auroras, Norwegian fjords, and Icelandic wonders.', 'contact@nordicvoyager.com', 'EUR', 'Europe/Helsinki', true)
ON CONFLICT (id) DO NOTHING;

-- 3. Create a Category for Trips/Tours
INSERT INTO public.categories (id, name, slug, description)
VALUES
('a0000000-0000-0000-0000-000000000003'::uuid, 'Guided Nordic Tours', 'guided-nordic-tours', 'Explore the breathtaking beauty of the Nordic countries with our expert-guided tours.')
ON CONFLICT (id) DO NOTHING;

-- 4. Seed Events, Trip Details, and Itinerary Items

-- Trip 1: Aurora Hunting in Lapland
INSERT INTO public.events (
    id, organization_id, created_by_profile_id, title, slug, description_html, short_summary, 
    primary_category_id, status, start_datetime, end_datetime, timezone, 
    location_name, location_address_city, location_address_country_code, location_coordinates, 
    main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
)
VALUES (
    'e0000000-0000-0000-0000-000000000001'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Magical Aurora Hunting in Finnish Lapland', 'aurora-hunting-finnish-lapland', '<p>Embark on a quest for the Northern Lights in the enchanting landscapes of Finnish Lapland. This tour includes expert guides, thermal gear, and multiple aurora hunts.</p>', 'Chase the Northern Lights in Finland with expert guides and cozy accommodations.', 
    'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2024-12-01T18:00:00Z', '2024-12-05T10:00:00Z', 'Europe/Helsinki', 
    'Various locations around Rovaniemi', 'Rovaniemi', 'FI', ST_MakePoint(25.7209, 66.5039), -- Rovaniemi coordinates
    'https://picsum.photos/seed/lapland_aurora/1200/800', 16, false, 125000, 'public', NOW()
);

INSERT INTO public.trip_details (
    event_id, destination_city, destination_country_code, key_destinations_summary, itinerary_summary_html, 
    transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, 
    min_age_requirement, min_group_size, max_group_size, private_booking_possible, tour_type, activity_level, guide_languages, 
    meeting_point_details, ending_point_details, key_information_sections
)
VALUES (
    'e0000000-0000-0000-0000-000000000001'::uuid, 'Rovaniemi', 'FI', ARRAY['Rovaniemi', 'Arctic Circle', 'Aurora Camps'], '<p>A 4-night adventure focused on maximizing your chances to see the Aurora Borealis. Includes visits to key Lappish attractions.</p>', 
    'Airport transfers in Rovaniemi, minibus for aurora hunts.', 'Comfortable hotel/cabin accommodation for 4 nights.', true, true, 
    8, 6, 16, true, 'guided', 'easy', ARRAY['en', 'fi'], 
    '{ "description": "Rovaniemi Airport (RVN) arrivals hall. Our guide will be holding a ''Nordic Voyager Adventures'' sign.", "address": "Rovaniemi Airport, Lentokentäntie, 96930 Rovaniemi, Finland", "time": "16:00 on Day 1", "instructions_html": "<p>Please look for our representative after baggage claim.</p>" }'::jsonb, 
    '{ "description": "Rovaniemi Airport (RVN) for departure.", "time": "10:00 on Day 5" }'::jsonb, 
    '[ { "title": "What''s Included", "content_html": "<ul><li>Return airport transfers from Rovaniemi Airport</li><li>4 nights accommodation</li><li>Daily breakfast, 2 dinners</li><li>3 guided aurora hunting excursions</li><li>Thermal overalls and boots</li><li>Visit to Santa Claus Village</li><li>English and Finnish speaking guide</li></ul>", "icon_identifier": "check_circle_outline" }, { "title": "What to Bring", "content_html": "<ul><li>Warm layered clothing (wool or synthetics)</li><li>Hat, gloves, scarf</li><li>Winter boots (though thermals provided for hunts)</li><li>Camera with tripod for aurora photography</li><li>Personal medication</li></ul>", "icon_identifier": "luggage" } ]'::jsonb
);

INSERT INTO public.itinerary_items (id, event_id, day_number, start_time, title, description_html, item_type, supplier_info_json)
VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 1, '16:00', 'Arrival in Rovaniemi & Transfer', '<p>Arrive at Rovaniemi Airport (RVN), meet your guide, and transfer to your accommodation.</p>', 'transfer', '{ "supplier_name": "Lapland Transfers Co.", "notes": "Shared minibus transfer."}'::jsonb),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 1, '19:00', 'Welcome Dinner & Aurora Briefing', '<p>Enjoy a welcome dinner with local Lappish cuisine. Briefing on aurora hunting techniques.</p>', 'meal', NULL),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 1, '21:00', 'First Aurora Hunt', '<p>Head out to a dark sky location for your first chance to witness the Northern Lights.</p>', 'activity', '{ "notes": "Duration approx. 3-4 hours. Hot drinks included."}'::jsonb),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 2, '10:00', 'Santa Claus Village Visit', '<p>Visit the official hometown of Santa Claus, cross the Arctic Circle, and send postcards.</p>', 'activity', NULL),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 2, '20:00', 'Evening Aurora Hunt', '<p>Another excursion to search for the elusive Aurora Borealis at a different location.</p>', 'activity', '{ "notes": "Focus on different landscapes for photography."}'::jsonb),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 3, '10:00', 'Optional: Reindeer or Husky Safari', '<p>Choose an optional reindeer sleigh ride or an exhilarating husky sledding adventure (book locally, extra cost).</p>', 'free_time_slot', '{ "notes": "Pre-booking recommended for optional activities."}'::jsonb),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 3, '14:00', 'Arktikum Museum Visit (Self-Guided)', '<p>Explore the Arktikum museum to learn about Arctic life, culture, and science.</p>', 'activity', NULL),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 3, '20:00', 'Final Aurora Hunt & Campfire', '<p>One last chance to see the Northern Lights, possibly with a campfire and stories.</p>', 'activity', NULL),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 4, '09:00', 'Farewell Breakfast', '<p>Enjoy a final breakfast with your group.</p>', 'meal', NULL),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000001'::uuid, 4, '10:00', 'Transfer to Rovaniemi Airport', '<p>Transfer to RVN for your departure.</p>', 'transfer', '{ "supplier_name": "Lapland Transfers Co."}'::jsonb);

-- Trip 2: Norwegian Fjords Discovery Cruise
INSERT INTO public.events (
    id, organization_id, created_by_profile_id, title, slug, description_html, short_summary, 
    primary_category_id, status, start_datetime, end_datetime, timezone, 
    location_name, location_address_city, location_address_country_code, location_coordinates, 
    main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
)
VALUES (
    'e0000000-0000-0000-0000-000000000002'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Breathtaking Norwegian Fjords Cruise', 'norwegian-fjords-cruise', '<p>Experience the majestic beauty of Norway''s fjords on a scenic 7-day cruise. Visit charming coastal villages and witness stunning natural landscapes.</p>', 'Sail through Norway''s iconic fjords, visit Bergen, Geirangerfjord, and more.', 
    'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-06-15T14:00:00Z', '2025-06-22T10:00:00Z', 'Europe/Oslo', 
    'Cruise departs from Bergen', 'Bergen', 'NO', ST_MakePoint(5.3221, 60.3913), -- Bergen coordinates
    'https://picsum.photos/seed/norway_fjords/1200/800', 150, false, 250000, 'public', NOW()
);

INSERT INTO public.trip_details (
    event_id, destination_city, destination_country_code, key_destinations_summary, itinerary_summary_html, 
    transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, 
    min_group_size, max_group_size, tour_type, activity_level, guide_languages, 
    meeting_point_details, ending_point_details, key_information_sections
)
VALUES (
    'e0000000-0000-0000-0000-000000000002'::uuid, 'Bergen', 'NO', ARRAY['Bergen', 'Geirangerfjord', 'Flåm', 'Stavanger'], '<p>A 7-day cruise along Norway''s stunning coastline, including iconic fjords and historic cities.</p>', 
    'Cruise ship transportation throughout.', 'Private cabin accommodation on cruise ship for 7 nights.', true, true, 
    NULL, NULL, 'guided', 'easy', ARRAY['en', 'de', 'no'], 
    '{ "description": "Bergen Cruise Terminal, Skoltegrunnskaien.", "address": "Skoltegrunnskaien, 5003 Bergen, Norway", "time": "12:00 for check-in on Day 1", "instructions_html": "<p>Please arrive at least 2 hours before departure for check-in procedures.</p>" }'::jsonb, 
    '{ "description": "Bergen Cruise Terminal.", "time": "10:00 on Day 8 after disembarkation" }'::jsonb, 
    '[ { "title": "Cruise Highlights", "content_html": "<ul><li>Sailing through Geirangerfjord (UNESCO World Heritage)</li><li>Exploring the historic Bryggen Wharf in Bergen</li><li>The scenic Flåm Railway (optional excursion)</li><li>Views of Pulpit Rock (Preikestolen) near Stavanger</li><li>Full board meals on the cruise</li></ul>", "icon_identifier": "directions_boat" }, { "title": "Life Onboard", "content_html": "<p>Enjoy comfortable cabins, multiple dining options, evening entertainment, and onboard lectures about Norwegian culture and nature.</p>", "icon_identifier": "restaurant_menu" } ]'::jsonb
);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, description_html, item_type)
VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 1, 'Embarkation in Bergen & Departure', '<p>Check in at Bergen cruise terminal, settle into your cabin. Ship departs in the evening.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 2, 'Cruising Hardangerfjord & Ålesund', '<p>Morning cruising the scenic Hardangerfjord. Afternoon arrival in Ålesund, known for its Art Nouveau architecture. Optional walking tour.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 3, 'Geirangerfjord & Seven Sisters Waterfall', '<p>Sail into the spectacular Geirangerfjord. See the famous Seven Sisters and Suitor waterfalls. Optional kayak excursion.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 4, 'Flåm & Optional Flåm Railway', '<p>Arrive in Flåm. Opportunity to take the world-renowned Flåm Railway (optional, extra cost).</p>', 'custom_point_of_interest'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 5, 'Stavanger & Pulpit Rock Views', '<p>Dock in Stavanger. Optional boat trip to Lysefjord for views of Pulpit Rock or hike (challenging option).</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 6, 'Scenic Coastal Cruising & Onboard Activities', '<p>Enjoy a day at sea cruising along the southern Norwegian coast. Participate in onboard activities or relax.</p>', 'transit_connection'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000002'::uuid, 7, 'Return to Bergen & Disembarkation', '<p>Arrive back in Bergen in the morning. Disembark after breakfast.</p>', 'activity');

-- Trip 3: Iceland's Golden Circle & South Coast
INSERT INTO public.events (
    id, organization_id, created_by_profile_id, title, slug, description_html, short_summary, 
    primary_category_id, status, start_datetime, end_datetime, timezone, 
    location_name, location_address_city, location_address_country_code, location_coordinates, 
    main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
)
VALUES (
    'e0000000-0000-0000-0000-000000000003'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Iceland: Golden Circle & South Coast Wonders', 'iceland-golden-circle-south-coast', '<p>Discover Iceland''s iconic Golden Circle sights and the dramatic landscapes of its South Coast, including waterfalls, glaciers, and black sand beaches.</p>', 'Explore geysers, waterfalls, glaciers, and volcanic beaches on this Icelandic adventure.', 
    'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-07-10T09:00:00Z', '2025-07-15T17:00:00Z', 'Atlantic/Reykjavik', 
    'Tour starts and ends in Reykjavik', 'Reykjavik', 'IS', ST_MakePoint(-21.8954, 64.1355), -- Reykjavik coordinates
    'https://picsum.photos/seed/iceland_south/1200/800', 20, false, 180000, 'public', NOW()
);

INSERT INTO public.trip_details (
    event_id, destination_city, destination_country_code, key_destinations_summary, itinerary_summary_html, 
    transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, 
    min_group_size, max_group_size, tour_type, activity_level, guide_languages, 
    meeting_point_details, ending_point_details, key_information_sections
)
VALUES (
    'e0000000-0000-0000-0000-000000000003'::uuid, 'Reykjavik', 'IS', ARRAY['Þingvellir National Park', 'Gullfoss', 'Geysir', 'Seljalandsfoss', 'Skógafoss', 'Jökulsárlón Glacier Lagoon'], '<p>A 5-day small group tour showcasing Iceland''s natural marvels, from tectonic plates to glacier lagoons.</p>', 
    'Comfortable minibus transportation.', 'Guesthouses and country hotels for 5 nights.', true, true, 
    4, 12, 'guided', 'moderate', ARRAY['en'], 
    '{ "description": "Harpa Concert Hall, Reykjavik - main entrance.", "address": "Austurbakki 2, 101 Reykjavík, Iceland", "time": "08:30 on Day 1", "instructions_html": "<p>Look for the ''Nordic Voyager Adventures'' minibus.</p>" }'::jsonb, 
    '{ "description": "Harpa Concert Hall, Reykjavik.", "time": "Approx. 17:00 on Day 6" }'::jsonb, 
    '[ { "title": "Key Sights", "content_html": "<ul><li>Þingvellir National Park (UNESCO site)</li><li>Gullfoss waterfall</li><li>Geysir geothermal area</li><li>Seljalandsfoss and Skógafoss waterfalls</li><li>Reynisfjara black sand beach</li><li>Jökulsárlón glacier lagoon & Diamond Beach</li><li>Optional glacier hike or ice cave tour (seasonal)</li></ul>", "icon_identifier": "landscape" }, { "title": "Activity Note", "content_html": "<p>This tour involves moderate walking over uneven terrain. Please bring sturdy footwear and waterproof clothing.</p>", "icon_identifier": "hiking" } ]'::jsonb
);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, description_html, item_type)
VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000003'::uuid, 1, 'Reykjavik Pick-up & Golden Circle', '<p>Þingvellir National Park, Gullfoss waterfall, Geysir geothermal area. Overnight near Hvolsvöllur.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000003'::uuid, 2, 'South Coast Waterfalls & Black Sand Beaches', '<p>Seljalandsfoss (walk behind it!), Skógafoss, Dyrhólaey cliffs, Reynisfjara black sand beach. Overnight near Vík.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000003'::uuid, 3, 'Skaftafell & Jökulsárlón Glacier Lagoon', '<p>Skaftafell Nature Reserve (Vatnajökull National Park), Jökulsárlón glacier lagoon, Diamond Beach. Overnight near Höfn.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000003'::uuid, 4, 'East Fjords Scenic Drive', '<p>Drive through the picturesque East Fjords, visiting charming fishing villages. Overnight in Egilsstaðir area.</p>', 'transfer'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000003'::uuid, 5, 'Lake Mývatn & Return towards Reykjavik', '<p>Explore the geothermal wonders of Lake Mývatn area (Dimmuborgir, Námaskarð). Drive towards Reykjavik. Overnight near Borgarnes.</p>', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000003'::uuid, 6, 'West Iceland & Return to Reykjavik', '<p>Explore parts of West Iceland (e.g., Hraunfossar waterfalls) before returning to Reykjavik. Tour ends late afternoon.</p>', 'activity');

-- Trip 4: Stockholm Archipelago Kayaking Adventure
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000004'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Stockholm Archipelago Kayaking Escape', 'stockholm-archipelago-kayaking', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-07-20T10:00:00Z', '2025-07-22T16:00:00Z', 'Europe/Stockholm', 'Dalarö Kajak', 'Dalarö', 'SE', 'https://picsum.photos/seed/stockholm_kayak/1200/800', 12, 45000, 'public', NOW(), '3-day guided kayaking and wild camping in the stunning Stockholm Archipelago.', '<p>Paddle through serene waters, explore uninhabited islands, and enjoy the tranquility of the Swedish archipelago. All gear provided.</p>', ST_MakePoint(18.4096, 59.1308));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000004'::uuid, ARRAY['Dalarö', 'Outer Archipelago Islands'], 'Kayaks and safety gear.', 'Wild camping in tents (2 nights).', true, true, 'adventure', 'moderate', ARRAY['en', 'sv'], '{ "description": "Dalarö Kajak rental shop.", "time": "10:00 on Day 1" }'::jsonb, '[ { "title": "Experience", "content_html": "<p>Suitable for beginners with a good fitness level. Basic paddling instruction provided.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000004'::uuid, 1, 'Meet, Gear Up & Paddle to First Camp', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000004'::uuid, 2, 'Island Exploration & Coastal Paddling', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000004'::uuid, 3, 'Morning Paddle & Return to Dalarö', 'activity');

-- Trip 5: Copenhagen Culinary & Design Tour
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000005'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Copenhagen: Culinary Delights & Danish Design', 'copenhagen-culinary-design', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-05-10T11:00:00Z', '2025-05-13T15:00:00Z', 'Europe/Copenhagen', 'Central Copenhagen', 'Copenhagen', 'DK', 'https://picsum.photos/seed/copenhagen_design/1200/800', 15, 65000, 'public', NOW(), 'Explore Copenhagen''s food scene and iconic design heritage over 4 days.', '<p>Indulge in New Nordic cuisine, visit design museums, and explore vibrant neighborhoods. Includes food market tours and a canal trip.</p>', ST_MakePoint(12.5683, 55.6761));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000005'::uuid, ARRAY['Torvehallerne Market', 'Designmuseum Danmark', 'Nyhavn', 'Nørrebro'], 'Walking and public transport (day pass included).', 'Boutique hotel in central Copenhagen (3 nights).', true, true, 'cultural', 'easy', ARRAY['en', 'da'], '{ "description": "Outside Copenhagen Central Station main entrance.", "time": "11:00 on Day 1" }'::jsonb, '[ { "title": "Food Focus", "content_html": "<p>Includes several food tastings, a smørrebrød lunch, and a guided food market tour.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000005'::uuid, 1, 'Arrival, City Stroll & Welcome Dinner', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000005'::uuid, 2, 'Design Museum & Canal Tour', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000005'::uuid, 3, 'Torvehallerne Market & Nørrebro Exploration', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000005'::uuid, 4, 'Morning at leisure & Departure', 'free_time_slot');

-- Trip 6: Hiking Kungsleden Trail (Sweden - Abisko to Nikkaluokta)
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000006'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Trek Sweden''s Kungsleden: Abisko to Nikkaluokta', 'kungsleden-trek-abisko-nikkaluokta', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-08-05T09:00:00Z', '2025-08-12T17:00:00Z', 'Europe/Stockholm', 'Abisko Turiststation', 'Abisko', 'SE', 'https://picsum.photos/seed/kungsleden_hike/1200/800', 10, 95000, 'public', NOW(), 'Guided 7-day trek on the iconic King''s Trail in Swedish Lapland.', '<p>Experience remote wilderness, stunning mountain scenery, and stay in STF mountain huts. Requires good physical condition.</p>', ST_MakePoint(18.8279, 68.3490));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000006'::uuid, ARRAY['Abisko', 'Alesjaure', 'Sälka', 'Kebnekaise Fjällstation', 'Nikkaluokta'], 'Train/bus to Abisko, bus from Nikkaluokta. Hiking.', 'STF Mountain Huts (dormitory style, 6 nights).', false, true, 'multi-day-hike', 'challenging', ARRAY['en', 'sv'], '{ "description": "Abisko Turiststation reception.", "time": "09:00 on Day 1 for briefing." }'::jsonb, '[ { "title": "Important", "content_html": "<p>Participants carry their own personal gear and share of group food. Meals in huts can be purchased.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 1, 'Abisko to Abiskojaure (15km)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 2, 'Abiskojaure to Alesjaure (22km)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 3, 'Alesjaure to Sälka (18km)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 4, 'Sälka to Singi, then Kebnekaise (26km)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 5, 'Rest day at Kebnekaise or optional summit attempt (extra)', 'free_time_slot'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 6, 'Kebnekaise to Nikkaluokta (19km)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000006'::uuid, 7, 'Departure from Nikkaluokta', 'transfer');

-- Trip 7: Helsinki & Tallinn Twin City Break
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000007'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Helsinki & Tallinn: A Baltic Twin City Escape', 'helsinki-tallinn-city-break', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-04-18T14:00:00Z', '2025-04-21T12:00:00Z', 'Europe/Helsinki', 'Helsinki & Tallinn', 'Helsinki', 'FI', 'https://picsum.photos/seed/helsinki_tallinn/1200/800', 20, 55000, 'public', NOW(), 'Discover two vibrant Baltic capitals in 4 days, with a scenic ferry journey between them.', '<p>Explore Helsinki''s modern design and Suomenlinna Fortress, then delve into Tallinn''s medieval Old Town.</p>', ST_MakePoint(24.9384, 60.1699));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000007'::uuid, ARRAY['Helsinki', 'Suomenlinna', 'Tallinn Old Town'], 'Return ferry Helsinki-Tallinn.', 'Central hotels in Helsinki (2 nights) and Tallinn (1 night).', true, true, 'city-break', 'easy', ARRAY['en'], '{ "description": "Helsinki Central Railway Station, under the main clock.", "time": "14:00 on Day 1" }'::jsonb, '[ { "title": "Highlights", "content_html": "<p>Guided tours in both cities, entrance to Suomenlinna, and ferry tickets included.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000007'::uuid, 1, 'Arrival in Helsinki & City Tour', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000007'::uuid, 2, 'Suomenlinna Fortress & Free Afternoon', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000007'::uuid, 3, 'Ferry to Tallinn & Old Town Exploration', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000007'::uuid, 4, 'Tallinn Free Morning & Departure Options', 'free_time_slot');

-- Trip 8: Faroe Islands Photography Workshop
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000008'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Faroe Islands: Dramatic Landscapes Photography Workshop', 'faroe-islands-photography', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2025-09-05T15:00:00Z', '2025-09-10T11:00:00Z', 'Atlantic/Faroe', 'Various locations, based in Tórshavn', 'Tórshavn', 'FO', 'https://picsum.photos/seed/faroe_islands/1200/800', 8, 150000, 'public', NOW(), 'Capture the stunning, raw beauty of the Faroe Islands with a professional photographer guide.', '<p>5-day workshop focusing on landscape and seascape photography. Small group for personalized tuition.</p>', ST_MakePoint(-6.7792, 62.0097));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000008'::uuid, ARRAY['Gásadalur', 'Saksun', 'Tjørnuvík', 'Mykines (weather permitting)'], 'Private minibus for island transport.', 'Comfortable guesthouse/hotel in Tórshavn area (5 nights).', true, true, 'other', 'moderate', ARRAY['en'], '{ "description": "Vágar Airport (FAE) arrivals.", "time": "Upon flight arrival (details TBC based on common flight times)" }'::jsonb, '[ { "title": "Skill Level", "content_html": "<p>Suitable for amateur to intermediate photographers. Bring your DSLR/mirrorless camera and tripod.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000008'::uuid, 1, 'Arrival & Introduction to Faroese Landscapes', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000008'::uuid, 2, 'Iconic Waterfalls & Coastal Vistas (e.g., Gásadalur)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000008'::uuid, 3, 'Northern Islands & Dramatic Cliffs (e.g., Saksun, Tjørnuvík)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000008'::uuid, 4, 'Mykines Puffin Island or Alternative (Weather Dependent)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000008'::uuid, 5, 'Image Review, Post-Processing & Departure', 'workshop_session');

-- Trip 9: Greenland Icebergs & Inuit Culture
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000009'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Greenland: Icebergs of Ilulissat & Inuit Culture', 'greenland-ilulissat-icebergs', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2026-07-01T12:00:00Z', '2026-07-07T10:00:00Z', 'America/Godthab', 'Ilulissat', 'Ilulissat', 'GL', 'https://picsum.photos/seed/greenland_icefjord/1200/800', 12, 350000, 'public', NOW(), 'Witness colossal icebergs at the UNESCO Ilulissat Icefjord and learn about Inuit traditions.', '<p>A 6-day expedition to West Greenland. Includes boat trips among icebergs and cultural encounters.</p>', ST_MakePoint(-52.8000, 69.1333));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000009'::uuid, ARRAY['Ilulissat Icefjord', 'Sermermiut Valley', 'Local Inuit settlement'], 'Flights to Ilulissat (not included in base price usually), local boat trips.', 'Hotel accommodation in Ilulissat (6 nights).', false, true, 'adventure', 'moderate', ARRAY['en', 'da'], '{ "description": "Ilulissat Airport (JAV) upon arrival of flight from Kangerlussuaq.", "time": "Flight dependent" }'::jsonb, '[ { "title": "Note on Flights", "content_html": "<p>International flights to Kangerlussuaq (SFJ) and domestic flight Kangerlussuaq-Ilulissat (JAV) are typically booked by participants separately.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000009'::uuid, 1, 'Arrival in Ilulissat, Icefjord Introduction', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000009'::uuid, 2, 'Sermermiut Valley Hike & Icefjord Views', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000009'::uuid, 3, 'Midnight Sun Icefjord Boat Tour (Summer)', 'boat_trip'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000009'::uuid, 4, 'Visit to a Local Settlement & Cultural Exchange', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000009'::uuid, 5, 'Optional: Kayaking or Helicopter Tour over Icefjord', 'free_time_slot'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000009'::uuid, 6, 'Farewell & Departure from Ilulissat', 'activity');

-- Trip 10: Svalbard Arctic Wildlife Expedition
INSERT INTO public.events (id, organization_id, created_by_profile_id, title, slug, primary_category_id, status, start_datetime, end_datetime, timezone, location_name, location_address_city, location_address_country_code, main_image_url, capacity, lowest_ticket_price_cents, visibility, published_at, short_summary, description_html, location_coordinates)
VALUES ('e0000000-0000-0000-0000-000000000010'::uuid, 'a0000000-0000-0000-0000-000000000002'::uuid, '7fe4eaa2-65ea-4849-9e35-988929066f2a'::uuid, 'Svalbard: Realm of the Polar Bear Arctic Cruise', 'svalbard-arctic-wildlife-cruise', 'a0000000-0000-0000-0000-000000000003'::uuid, 'published', '2026-06-20T16:00:00Z', '2026-06-28T09:00:00Z', 'Arctic/Longyearbyen', 'Longyearbyen, Svalbard', 'Longyearbyen', 'SJ', 'https://picsum.photos/seed/svalbard_polarbear/1200/800', 100, 550000, 'public', NOW(), 'Expedition cruise around Spitsbergen searching for polar bears, walruses, and other Arctic wildlife.', '<p>An 8-day voyage on an ice-strengthened vessel with Zodiac excursions for close wildlife encounters.</p>', ST_MakePoint(15.6267, 78.2232));

INSERT INTO public.trip_details (event_id, key_destinations_summary, transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation, tour_type, activity_level, guide_languages, meeting_point_details, key_information_sections)
VALUES ('e0000000-0000-0000-0000-000000000010'::uuid, ARRAY['Spitsbergen Island', 'Various fjords and pack ice areas'], 'Expedition cruise ship, Zodiac boats.', 'Cabin accommodation on ship (8 nights).', true, true, 'adventure', 'easy', ARRAY['en', 'de'], '{ "description": "Longyearbyen Airport (LYR) transfer to ship, or designated meeting point in Longyearbyen.", "time": "Day 1, afternoon" }'::jsonb, '[ { "title": "Wildlife Focus", "content_html": "<p>Primary goal is wildlife observation, especially polar bears, walrus, seals, reindeer, Arctic fox, and seabirds. Sightings are not guaranteed due to wild nature.</p>" } ]'::jsonb);

INSERT INTO public.itinerary_items (id, event_id, day_number, title, item_type) VALUES 
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 1, 'Embarkation in Longyearbyen', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 2, 'Northwest Spitsbergen: Fjords & Glaciers', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 3, 'Exploring the Pack Ice Edge (Search for Polar Bears)', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 4, 'Hinlopen Strait & Alkefjellet Bird Cliffs', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 5, 'South Spitsbergen: Hornsund Fjord', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 6, 'Bellsund: Geology & History', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 7, 'Return towards Longyearbyen, final Zodiac cruises', 'activity'),
(uuid_generate_v4(), 'e0000000-0000-0000-0000-000000000010'::uuid, 8, 'Disembark in Longyearbyen', 'activity');

COMMIT;

-- Note: This script now uses hardcoded UUIDs and should be compatible with standard SQL execution environments.
