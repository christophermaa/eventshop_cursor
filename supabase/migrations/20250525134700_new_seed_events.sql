-- Migration to seed sample events, trip_details, and concert_details.
-- Uses category IDs from the refreshed category structure and specific Organization/Profile IDs.

-- Ensure uuid-ossp extension is available for uuid_generate_v4()
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp"; -- Assumed to be enabled

-- Start a transaction
BEGIN;

-- Define Specific User Profile and Organization IDs
-- User Profile IDs (Provided by user)
CREATE TEMP TABLE fixed_profile_ids AS (
    SELECT
        '7fe4eaa2-65ea-4849-9e35-988929066f2a'::UUID AS profile_id_1,
        'cd8ee879-18f1-4782-8b23-404707fa2703'::UUID AS profile_id_2
);

-- Organization IDs (User provided one, placeholder for the second)
-- !!! IMPORTANT: Replace 'YOUR_SECOND_ORG_ID_HERE' with the actual UUID of your second organization !!!
CREATE TEMP TABLE fixed_org_ids AS (
    SELECT
        '2e14bbac-81b3-4f28-85b5-aa51f8f80d0d'::UUID AS org_id_1,        -- e.g., Nordic Excursions
        'f6becc5a-2957-4d88-a2df-2147d2991dab'::UUID AS org_id_2 -- e.g., Urban Beat Makers (REPLACE THIS)
);

-- Ensure these specific profiles and orgs exist (insert if not, e.g., for standalone script running)
DO $$
DECLARE
  prof_id_1 UUID := (SELECT profile_id_1 FROM fixed_profile_ids);
  prof_id_2 UUID := (SELECT profile_id_2 FROM fixed_profile_ids);
  o_id_1 UUID := (SELECT org_id_1 FROM fixed_org_ids);
  o_id_2 UUID := (SELECT org_id_2 FROM fixed_org_ids);
BEGIN
  -- Profiles
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = prof_id_1) THEN
    INSERT INTO public.profiles (id, email, first_name, last_name, onboarding_completed) VALUES (prof_id_1, 'user1.eventseed@example.com', 'EventSeed', 'UserOne', true) ON CONFLICT (id) DO NOTHING;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = prof_id_2) THEN
    INSERT INTO public.profiles (id, email, first_name, last_name, onboarding_completed) VALUES (prof_id_2, 'user2.eventseed@example.com', 'EventSeed', 'UserTwo', true) ON CONFLICT (id) DO NOTHING;
  END IF;

  -- Organizations
  IF NOT EXISTS (SELECT 1 FROM public.organizations WHERE id = o_id_1) THEN
    INSERT INTO public.organizations (id, owner_profile_id, name, slug, default_currency, default_timezone) VALUES (o_id_1, prof_id_1, 'Org1 Seeded Events', 'org1-seeded-events', 'EUR', 'Europe/Helsinki') ON CONFLICT (id) DO NOTHING;
  END IF;
  IF o_id_2 IS NOT NULL AND o_id_2::text <> 'YOUR_SECOND_ORG_ID_HERE' AND NOT EXISTS (SELECT 1 FROM public.organizations WHERE id = o_id_2) THEN
    INSERT INTO public.organizations (id, owner_profile_id, name, slug, default_currency, default_timezone) VALUES (o_id_2, prof_id_2, 'Org2 Seeded Events', 'org2-seeded-events', 'EUR', 'Europe/Stockholm') ON CONFLICT (id) DO NOTHING;
  END IF;
END;
$$;


-- Define Category IDs (based on user-provided CSV and previous migration structure)
CREATE TEMP TABLE parent_category_ids AS (
    SELECT
        '5aa7628c-8b5f-42e4-9658-0241ffc6cf80'::UUID AS travel_id,        -- slug: travel
        '66799c7d-1131-477d-8c14-a183f8e09107'::UUID AS concerts_id,      -- slug: concerts
        '18a90a48-3a1c-4e9c-8e50-9d39b0dd448b'::UUID AS festivals_id,     -- slug: festivals
        (SELECT id FROM public.categories WHERE slug = 'sports-fitness') AS sports_fitness_id,
        (SELECT id FROM public.categories WHERE slug = 'arts-culture') AS arts_culture_id,
        (SELECT id FROM public.categories WHERE slug = 'food-drink') AS food_drink_id,
        (SELECT id FROM public.categories WHERE slug = 'workshops-classes') AS workshops_classes_id
);

CREATE TEMP TABLE sub_category_ids AS (
    SELECT
        '16f701fb-3411-43df-a6ff-68923083919a'::UUID AS adventure_travel_id,      -- slug: adventure-travel (parent: travel)
        '659eb1f1-d445-42a2-97fc-842d1fa60c0f'::UUID AS multi_day_hikes_id,     -- slug: multi-day-hikes-treks (parent: travel)
        '40df67c4-c786-4b4c-86a3-e7d608fafa50'::UUID AS eco_nature_tours_id,    -- slug: eco-nature-tours (parent: travel)
        (SELECT id FROM public.categories WHERE slug = 'wellness-getaways') AS wellness_getaways_id, -- parent: travel
        (SELECT id FROM public.categories WHERE slug = 'guided-tours') AS guided_tours_id, -- parent: travel
        (SELECT id FROM public.categories WHERE slug = 'city-breaks') AS city_breaks_id, -- parent: travel
        (SELECT id FROM public.categories WHERE slug = 'cultural-expeditions') AS cultural_expeditions_cat_id, -- Renamed alias
        (SELECT id FROM public.categories WHERE slug = 'culinary-journeys') AS culinary_foodie_tours_cat_id, -- Renamed alias
        '162d7b8a-7ab9-4244-aebb-5717a890a324'::UUID AS music_festivals_sub_id, -- slug: music-festivals (parent: concerts)
        (SELECT id FROM public.categories WHERE slug = 'classical-opera') AS classical_opera_id, -- parent: concerts
        (SELECT id FROM public.categories WHERE slug = 'rock-pop') AS rock_pop_id, -- parent: concerts
        (SELECT id FROM public.categories WHERE slug = 'indie-alternative') AS indie_alternative_id, -- parent: concerts
        (SELECT id FROM public.categories WHERE slug = 'running-marathons') AS running_marathons_id, -- parent: sports-fitness
        (SELECT id FROM public.categories WHERE slug = 'art-exhibitions-galleries') AS art_exhibitions_id, -- parent: arts-culture
        (SELECT id FROM public.categories WHERE slug = 'theatre-performing-arts') AS theatre_performing_arts_id, -- parent: arts-culture
        (SELECT id FROM public.categories WHERE slug = 'food-festivals-markets') AS food_festivals_markets_id, -- parent: food-drink
        (SELECT id FROM public.categories WHERE slug = 'photography-workshops') AS photography_workshops_id -- parent: workshops-classes
);


-- Seed Events for 'Travel' (Lapland & Nordic Focus) - EXPANDED TO 10+
CREATE TEMP TABLE new_travel_events (id UUID PRIMARY KEY, slug TEXT UNIQUE);

WITH inserted_travel_events AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
    )
    VALUES
    -- Trip 1: Arctic Lights Lapland Tour (Existing)
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Arctic Lights Lapland Tour', 'arctic-lights-lapland-2025',
        '<p>Experience the magic of Lapland under the Northern Lights. This tour includes husky sledding, reindeer encounters, and a visit to Santa Claus Village.</p>', 'Unforgettable Lapland adventure seeking Aurora Borealis, with husky rides and Santa.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-12-10 14:00:00+02', '2025-12-15 12:00:00+02', 'Europe/Helsinki',
        'Rovaniemi Central Meetup', 'Rovaniemi', 'FI', 'https://picsum.photos/seed/lapland_tour_25/800/600', 20, false, 175000, 'public', now()
    ),
    -- Trip 2: Norwegian Fjords Hiking Expedition (Existing)
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Norwegian Fjords Hiking Expedition', 'norwegian-fjords-hike-2026',
        '<p>A challenging and rewarding multi-day hike through the breathtaking Norwegian fjords. Includes guided trails and cabin stays.</p>', 'Epic multi-day trek in Norway''s stunning fjords, for experienced hikers.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2026-07-05 09:00:00+02', '2026-07-12 18:00:00+02', 'Europe/Oslo',
        'Stavanger Trailhead', 'Stavanger', 'NO', 'https://picsum.photos/seed/norway_fjords_26/800/600', 12, false, 220000, 'public', now()
    ),
    -- Trip 3: Iceland's Golden Circle & South Coast (Existing)
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Iceland''s Golden Circle & South Coast Adventure', 'iceland-golden-circle-south-2025',
        '<p>Discover Iceland''s iconic waterfalls, geysers, tectonic plates, and black sand beaches. A comprehensive tour of its natural wonders, including glacier hiking.</p>', 'Explore Iceland''s top sights: Golden Circle, waterfalls, geysers, and volcanic beaches. Plus glacier hike!',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-09-01 10:00:00+00', '2025-09-07 17:00:00+00', 'Atlantic/Reykjavik',
        'Reykjavik BSI Terminal', 'Reykjavik', 'IS', 'https://picsum.photos/seed/iceland_tour_25/800/600', 18, false, 215000, 'public', now()
    ),
    -- Trip 4: Swedish Ice Hotel Winter Dream (Existing)
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Swedish Ice Hotel & Abisko Northern Lights', 'swedish-ice-hotel-abisko-2026',
        '<p>A magical stay at the world-famous Ice Hotel in Jukkasjärvi, combined with a trip to Abisko National Park, one of the best places on Earth to see the Aurora Borealis.</p>', 'Ultimate Arctic experience: Swedish Ice Hotel and prime Northern Lights viewing in Abisko.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2026-02-10 15:00:00+01', '2026-02-15 11:00:00+01', 'Europe/Stockholm',
        'Kiruna Airport Transfer Point', 'Kiruna', 'SE', 'https://picsum.photos/seed/ice_hotel_abisko_26/800/600', 14, false, 280000, 'public', now()
    ),
    -- Trip 5: Finnish Lakeland Sauna & Cottage Retreat (Existing)
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Finnish Lakeland Midsummer Magic', 'finnish-lakeland-midsummer-2025',
        '<p>Relax and rejuvenate in the serene Finnish Lakeland during the magical Midsummer. Enjoy traditional sauna experiences, cozy cottage stays, bonfires, and nature walks.</p>', 'Authentic Finnish Midsummer: cottage, sauna, bonfires in beautiful Lakeland.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-06-20 16:00:00+03', '2025-06-24 12:00:00+03', 'Europe/Helsinki',
        'Kuopio Railway Station Pickup', 'Kuopio', 'FI', 'https://picsum.photos/seed/finnish_midsummer_25/800/600', 10, false, 135000, 'public', now()
    ),
    -- Trip 6: Copenhagen & Malmö City Break Explorer
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Copenhagen & Malmö Twin City Explorer', 'copenhagen-malmo-city-break-2025',
        '<p>Discover two vibrant Nordic capitals in one trip! Explore Copenhagen''s canals and castles, then cross the iconic Øresund Bridge to experience Malmö''s modern architecture and charm.</p>', 'Two cities, one adventure: Copenhagen''s historic charm and Malmö''s modern vibe.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-05-10 10:00:00+02', '2025-05-14 15:00:00+02', 'Europe/Copenhagen',
        'Copenhagen Central Station', 'Copenhagen', 'DK', 'https://picsum.photos/seed/cph_malmo_25/800/600', 20, false, 95000, 'public', now()
    ),
    -- Trip 7: Stockholm Archipelago Sailing Adventure
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Stockholm Archipelago Sailing Cruise', 'stockholm-archipelago-sailing-2025',
        '<p>Embark on a stunning sailing journey through the Stockholm Archipelago. Visit picturesque islands, enjoy traditional Swedish fika, and swim in the Baltic Sea.</p>', 'Sail the breathtaking Stockholm Archipelago, island hopping and enjoying Swedish nature.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-07-15 09:30:00+02', '2025-07-18 17:00:00+02', 'Europe/Stockholm',
        'Vaxholm Ferry Terminal', 'Vaxholm', 'SE', 'https://picsum.photos/seed/stockholm_sailing_25/800/600', 8, false, 180000, 'public', now()
    ),
    -- Trip 8: Tallinn Old Town & Lahemaa National Park
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Estonian Escape: Tallinn & Lahemaa Park', 'estonian-escape-tallinn-lahemaa-2025',
        '<p>Explore the medieval charm of Tallinn''s Old Town, a UNESCO World Heritage site, and then venture into the pristine nature of Lahemaa National Park with its forests and coastline.</p>', 'Medieval Tallinn and wild Lahemaa National Park – history and nature in Estonia.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-08-01 11:00:00+03', '2025-08-05 16:00:00+03', 'Europe/Tallinn',
        'Tallinn Lennart Meri Airport', 'Tallinn', 'EE', 'https://picsum.photos/seed/tallinn_lahemaa_25/800/600', 15, false, 110000, 'public', now()
    ),
    -- Trip 9: Greenland Icebergs & Inuit Culture
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Greenland Expedition: Icebergs & Inuit Heritage', 'greenland-icebergs-culture-2026',
        '<p>A once-in-a-lifetime expedition to Greenland. Witness colossal icebergs, explore Inuit settlements, and learn about their ancient culture and traditions.</p>', 'Spectacular Greenland: Massive icebergs, remote settlements, and rich Inuit culture.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2026-06-10 10:00:00-01', '2026-06-20 14:00:00-01', 'America/Nuuk',
        'Ilulissat Airport', 'Ilulissat', 'GL', 'https://picsum.photos/seed/greenland_expedition_26/800/600', 10, false, 450000, 'public', now()
    ),
    -- Trip 10: Faroe Islands Photography Tour
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Faroe Islands Dramatic Landscapes Photography Tour', 'faroe-islands-photo-tour-2025',
        '<p>Capture the stunning, dramatic landscapes of the Faroe Islands. This tour is designed for photographers of all levels, led by a professional landscape photographer.</p>', 'Photograph the epic cliffs, waterfalls, and puffins of the Faroe Islands.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-09-10 12:00:00+01', '2025-09-17 10:00:00+01', 'Atlantic/Faroe',
        'Vágar Airport (FAE)', 'Sørvágur', 'FO', 'https://picsum.photos/seed/faroe_islands_photo_25/800/600', 8, false, 290000, 'public', now()
    ),
    -- Trip 11: Helsinki Culinary Delights Weekend
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Helsinki Culinary Delights Weekend', 'helsinki-culinary-weekend-2025',
        '<p>Indulge in a weekend of Finnish flavors. Visit local markets, enjoy a traditional cooking class, and dine at some of Helsinki''s best restaurants.</p>', 'Taste Helsinki: Market tours, cooking class, and top restaurants in a foodie weekend.',
        (SELECT travel_id FROM parent_category_ids), 'published', '2025-04-25 18:00:00+03', '2025-04-27 14:00:00+03', 'Europe/Helsinki',
        'Helsinki Market Square', 'Helsinki', 'FI', 'https://picsum.photos/seed/helsinki_culinary_25/800/600', 12, false, 45000, 'public', now()
    )
    RETURNING id, slug -- Ensure all trips return id and slug
)
INSERT INTO new_travel_events (id, slug) SELECT id, slug FROM inserted_travel_events;

-- Seed Trip Details for Travel Events
INSERT INTO public.trip_details (
    event_id, destination_city, destination_country_code, key_destinations_summary, itinerary_summary_html,
    transport_overview_short, accommodation_overview_short, includes_transport, includes_accommodation,
    min_age_requirement, min_group_size, max_group_size, private_booking_possible, tour_type, activity_level, guide_languages, 
    meeting_point_details, ending_point_details, key_information_sections
)
SELECT
    ev.id,
    CASE ev.slug
        WHEN 'arctic-lights-lapland-2025' THEN 'Rovaniemi' 
        WHEN 'norwegian-fjords-hike-2026' THEN 'Stavanger' 
        WHEN 'iceland-golden-circle-south-2025' THEN 'Reykjavik'
        WHEN 'swedish-ice-hotel-abisko-2026' THEN 'Jukkasjärvi & Abisko'
        WHEN 'finnish-lakeland-midsummer-2025' THEN 'Kuopio Region'
        WHEN 'copenhagen-malmo-city-break-2025' THEN 'Copenhagen & Malmö'
        WHEN 'stockholm-archipelago-sailing-2025' THEN 'Stockholm Archipelago'
        WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN 'Tallinn & Lahemaa'
        WHEN 'greenland-icebergs-culture-2026' THEN 'Ilulissat Region'
        WHEN 'faroe-islands-photo-tour-2025' THEN 'Faroe Islands'
        WHEN 'helsinki-culinary-weekend-2025' THEN 'Helsinki'
    END,
    CASE ev.slug
        WHEN 'arctic-lights-lapland-2025' THEN 'FI' 
        WHEN 'norwegian-fjords-hike-2026' THEN 'NO' 
        WHEN 'iceland-golden-circle-south-2025' THEN 'IS'
        WHEN 'swedish-ice-hotel-abisko-2026' THEN 'SE'
        WHEN 'finnish-lakeland-midsummer-2025' THEN 'FI'
        WHEN 'copenhagen-malmo-city-break-2025' THEN 'DK' -- Primary country
        WHEN 'stockholm-archipelago-sailing-2025' THEN 'SE'
        WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN 'EE'
        WHEN 'greenland-icebergs-culture-2026' THEN 'GL'
        WHEN 'faroe-islands-photo-tour-2025' THEN 'FO'
        WHEN 'helsinki-culinary-weekend-2025' THEN 'FI'
    END,
    CASE ev.slug
        WHEN 'arctic-lights-lapland-2025' THEN ARRAY['Santa Claus Village', 'Arktikum Museum', 'Husky Sledding', 'Reindeer Farm']
        WHEN 'norwegian-fjords-hike-2026' THEN ARRAY['Preikestolen (Pulpit Rock)', 'Kjeragbolten', 'Lysefjord Cruise', 'Flørli Stairs']
        WHEN 'iceland-golden-circle-south-2025' THEN ARRAY['Gullfoss Waterfall', 'Geysir Geothermal Area', 'Þingvellir National Park', 'Skógafoss Waterfall', 'Reynisfjara Black Sand Beach', 'Sólheimajökull Glacier']
        WHEN 'swedish-ice-hotel-abisko-2026' THEN ARRAY['ICEHOTEL Jukkasjärvi', 'Abisko National Park', 'Aurora Sky Station', 'Sami Culture Experience']
        WHEN 'finnish-lakeland-midsummer-2025' THEN ARRAY['Traditional Smoke Sauna', 'Midsummer Bonfire', 'Lake Saimaa Boat Trip', 'Puijo Tower Kuopio']
        WHEN 'copenhagen-malmo-city-break-2025' THEN ARRAY['Nyhavn Copenhagen', 'Tivoli Gardens', 'The Little Mermaid', 'Øresund Bridge', 'Turning Torso Malmö', 'Lilla Torg Malmö']
        WHEN 'stockholm-archipelago-sailing-2025' THEN ARRAY['Vaxholm', 'Grinda Island', 'Sandhamn', 'Fjäderholmarna']
        WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN ARRAY['Tallinn Old Town (Toompea & All-linn)', 'Kadriorg Palace', 'Lahemaa National Park (Viru Bog, Jägala Waterfall)', 'Palmse Manor']
        WHEN 'greenland-icebergs-culture-2026' THEN ARRAY['Ilulissat Icefjord (UNESCO)', 'Sermermiut Valley', 'Qeqertarsuaq (Disko Island)', 'Inuit Village Visit']
        WHEN 'faroe-islands-photo-tour-2025' THEN ARRAY['Múlafossur Waterfall', 'Sørvágsvatn (Lake Above the Ocean)', 'Tjørnuvík', 'Gásadalur', 'Vestmanna Bird Cliffs', 'Puffin Colonies']
        WHEN 'helsinki-culinary-weekend-2025' THEN ARRAY['Old Market Hall', 'Hakaniemi Market', 'Finnish Cooking Class', 'Design District Restaurants']
    END,
    CASE ev.slug 
        WHEN 'arctic-lights-lapland-2025' THEN '<p>5 days of Lappish wonders, Northern Lights hunting, and Arctic activities. Daily excursions with local guides.</p>'
        WHEN 'norwegian-fjords-hike-2026' THEN '<p>7-day intensive hiking tour with stunning fjord views, challenging trails, and cozy mountain cabin stays.</p>'
        WHEN 'iceland-golden-circle-south-2025' THEN '<p>A week exploring Iceland''s most famous natural attractions, including a glacier hike and hot spring visit.</p>'
        WHEN 'swedish-ice-hotel-abisko-2026' THEN '<p>5 days in a world of ice and snow, featuring the Ice Hotel and prime Aurora viewing in Abisko.</p>'
        WHEN 'finnish-lakeland-midsummer-2025' THEN '<p>4 days of pure relaxation by the lake, enjoying Finnish Midsummer traditions, saunas, and boat trips.</p>'
        WHEN 'copenhagen-malmo-city-break-2025' THEN '<p>4 days exploring two dynamic Nordic cities, connected by the impressive Øresund Bridge. Includes guided city tours.</p>'
        WHEN 'stockholm-archipelago-sailing-2025' THEN '<p>3 days of sailing through the idyllic Stockholm Archipelago. Learn basic sailing or just relax and enjoy the views.</p>'
        WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN '<p>4 days discovering Estonia''s rich history in Tallinn and its pristine nature in Lahemaa National Park.</p>'
        WHEN 'greenland-icebergs-culture-2026' THEN '<p>10 days of awe-inspiring landscapes, colossal icebergs, and immersive Inuit cultural experiences in West Greenland.</p>'
        WHEN 'faroe-islands-photo-tour-2025' THEN '<p>7 days dedicated to capturing the dramatic beauty of the Faroe Islands, with expert photography guidance.</p>'
        WHEN 'helsinki-culinary-weekend-2025' THEN '<p>A 3-day immersive foodie tour of Helsinki, focusing on New Nordic cuisine and local specialties.</p>'
    END,
    CASE ev.slug 
        WHEN 'greenland-icebergs-culture-2026' THEN 'Flights to/from Greenland included. Local boat and land transfers.'
        ELSE 'Flights not typically included. Ground transport varies by tour (coaches, trains, local boats).'
    END, 
    CASE ev.slug
        WHEN 'stockholm-archipelago-sailing-2025' THEN 'Accommodation onboard sailing yacht (shared cabins).'
        ELSE 'Mix of unique stays: ice rooms, cabins, guesthouses, 3-4 star hotels.'
    END, 
    true, true, -- includes_transport, includes_accommodation (general assumption, can be fine-tuned)
    CASE ev.slug WHEN 'norwegian-fjords-hike-2026' THEN 18 WHEN 'greenland-icebergs-culture-2026' THEN 16 ELSE 12 END, -- min_age_requirement
    CASE ev.slug WHEN 'norwegian-fjords-hike-2026' THEN 6 WHEN 'finnish-lakeland-midsummer-2025' THEN 4 WHEN 'stockholm-archipelago-sailing-2025' THEN 4 ELSE 8 END, -- min_group_size
    CASE ev.slug WHEN 'norwegian-fjords-hike-2026' THEN 12 WHEN 'finnish-lakeland-midsummer-2025' THEN 10 WHEN 'stockholm-archipelago-sailing-2025' THEN 8 WHEN 'greenland-icebergs-culture-2026' THEN 10 ELSE 16 END, -- max_group_size
    CASE ev.slug WHEN 'helsinki-culinary-weekend-2025' THEN true ELSE false END, -- private_booking_possible
    CASE ev.slug
        WHEN 'arctic-lights-lapland-2025' THEN 'guided'::public.tour_type_enum
        WHEN 'norwegian-fjords-hike-2026' THEN 'multi-day-hike'::public.tour_type_enum
        WHEN 'iceland-golden-circle-south-2025' THEN 'adventure'::public.tour_type_enum
        WHEN 'swedish-ice-hotel-abisko-2026' THEN 'adventure'::public.tour_type_enum
        WHEN 'finnish-lakeland-midsummer-2025' THEN 'cultural'::public.tour_type_enum
        WHEN 'copenhagen-malmo-city-break-2025' THEN 'city-break'::public.tour_type_enum
        WHEN 'stockholm-archipelago-sailing-2025' THEN 'adventure'::public.tour_type_enum
        WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN 'cultural'::public.tour_type_enum
        WHEN 'greenland-icebergs-culture-2026' THEN 'eco-tour'::public.tour_type_enum
        WHEN 'faroe-islands-photo-tour-2025' THEN 'sightseeing'::public.tour_type_enum -- Could be 'other' for photography focus
        WHEN 'helsinki-culinary-weekend-2025' THEN 'culinary'::public.tour_type_enum
    END,
    CASE ev.slug
        WHEN 'arctic-lights-lapland-2025' THEN 'easy'::public.activity_level_enum
        WHEN 'norwegian-fjords-hike-2026' THEN 'strenuous'::public.activity_level_enum
        WHEN 'iceland-golden-circle-south-2025' THEN 'moderate'::public.activity_level_enum
        WHEN 'swedish-ice-hotel-abisko-2026' THEN 'moderate'::public.activity_level_enum
        WHEN 'finnish-lakeland-midsummer-2025' THEN 'easy'::public.activity_level_enum
        WHEN 'copenhagen-malmo-city-break-2025' THEN 'easy'::public.activity_level_enum
        WHEN 'stockholm-archipelago-sailing-2025' THEN 'moderate'::public.activity_level_enum
        WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN 'moderate'::public.activity_level_enum
        WHEN 'greenland-icebergs-culture-2026' THEN 'moderate'::public.activity_level_enum
        WHEN 'faroe-islands-photo-tour-2025' THEN 'moderate'::public.activity_level_enum
        WHEN 'helsinki-culinary-weekend-2025' THEN 'easy'::public.activity_level_enum
    END,
    CASE ev.slug 
        WHEN 'swedish-ice-hotel-abisko-2026' THEN ARRAY['en', 'sv'] 
        WHEN 'greenland-icebergs-culture-2026' THEN ARRAY['en', 'da', 'kl']
        ELSE ARRAY['en', 'fi', 'sv'] -- Default assumption
    END,
    -- Meeting Point Details (JSONB)
    jsonb_build_object(
        'description', CASE ev.slug 
                            WHEN 'arctic-lights-lapland-2025' THEN 'Hotel Santa Claus lobby'
                            WHEN 'norwegian-fjords-hike-2026' THEN 'Stavanger Tourist Information Center'
                            WHEN 'iceland-golden-circle-south-2025' THEN 'Harpa Concert Hall main entrance'
                            WHEN 'swedish-ice-hotel-abisko-2026' THEN 'Kiruna Airport Arrivals Hall (look for guide with sign)'
                            WHEN 'finnish-lakeland-midsummer-2025' THEN 'Kuopio Market Square fountain'
                            WHEN 'copenhagen-malmo-city-break-2025' THEN 'Under the clock at Copenhagen Central Station'
                            WHEN 'stockholm-archipelago-sailing-2025' THEN 'Strandvägen, Berth 10'
                            WHEN 'estonian-escape-tallinn-lahemaa-2025' THEN 'Viru Gate, Tallinn Old Town'
                            WHEN 'greenland-icebergs-culture-2026' THEN 'Ilulissat Tourist Office'
                            WHEN 'faroe-islands-photo-tour-2025' THEN 'Vágar Airport Information Desk'
                            WHEN 'helsinki-culinary-weekend-2025' THEN 'In front of Old Market Hall, Helsinki'
                        END,
        'address', CASE ev.slug 
                        WHEN 'arctic-lights-lapland-2025' THEN 'Korkalonkatu 29, 96200 Rovaniemi, Finland'
                        WHEN 'copenhagen-malmo-city-break-2025' THEN 'Bernstorffsgade, 1577 København, Denmark'
                        ELSE 'See booking confirmation for exact address'
                    END,
        'coordinates', CASE ev.slug 
                            WHEN 'arctic-lights-lapland-2025' THEN jsonb_build_object('latitude', 66.5000, 'longitude', 25.7270)
                            WHEN 'copenhagen-malmo-city-break-2025' THEN jsonb_build_object('latitude', 55.6729, 'longitude', 12.5655)
                            WHEN 'stockholm-archipelago-sailing-2025' THEN jsonb_build_object('latitude', 59.3293, 'longitude', 18.0686)
                            ELSE Null -- Placeholder, can add more specific coords
                        END,
        'time', '09:00 (Confirm exact time 24h prior)',
        'instructions_html', '<p>Please arrive 15 minutes before departure. Our guide will be wearing a blue jacket and holding a sign with the tour name. Contact number for day of tour: +358 50 1234567.</p>'
    ),
    -- Ending Point Details (JSONB) - Often same as meeting or central location
    jsonb_build_object(
        'description', 'Return to original meeting point or central city location (details provided during tour).',
        'address', 'Varies based on tour logistics.',
        'coordinates', Null,
        'time', 'Approximately 17:00 (varies by tour)',
        'instructions_html', '<p>Your guide will confirm the exact drop-off point and time during the tour.</p>'
    ),
    -- Key Information Sections (JSONB Array)
    jsonb_build_array(
        jsonb_build_object('title', 'What''s Included', 'content_html', 
            CASE ev.slug 
                WHEN 'stockholm-archipelago-sailing-2025' THEN '<p>Professional skipper, all meals onboard (3 breakfasts, 2 lunches, 2 dinners), safety equipment, island stopovers, fuel and mooring fees, bed linen.</p>'
                ELSE '<p>Guided tours by local experts, specified meals (see detailed itinerary for specifics like B, L, D count), entrance fees to attractions listed, accommodation as per tour type, all local transport during the tour as per itinerary.</p>'
            END, 'icon_identifier', 'check_circle_outline'),
        jsonb_build_object('title', 'What''s Not Included', 'content_html', '<p>Flights to/from start/end city (unless specified), travel insurance, personal expenses, souvenirs, alcoholic beverages, optional activities not listed in itinerary, tips for guides/drivers.</p>', 'icon_identifier', 'remove_circle_outline'),
        jsonb_build_object('title', 'What to Bring', 'content_html', '<p>Comfortable walking shoes (broken in), weather-appropriate clothing (layers highly recommended, waterproof and windproof outer layer), swimwear (if applicable), sunscreen, hat, sunglasses, camera, reusable water bottle, daypack, personal medications, and a sense of adventure! Specific packing lists may be provided post-booking for specialized tours.</p>', 'icon_identifier', 'luggage'),
        jsonb_build_object('title', 'Important Notes', 'content_html', '<p>Itineraries are subject to change due to weather or unforeseen local conditions. Travel insurance is highly recommended for all participants. Please inform us of any dietary restrictions or medical conditions at the time of booking. Minimum participant numbers may apply for some tours to run.</p>', 'icon_identifier', 'info_outline'),
        CASE WHEN ev.slug = 'faroe-islands-photo-tour-2025' THEN
            jsonb_build_object('title', 'Photography Gear (Recommended)', 'content_html', '<p>DSLR/Mirrorless camera with manual controls, wide-angle lens (e.g., 16-35mm), telephoto lens (e.g., 70-200mm), sturdy tripod, extra batteries and memory cards, lens cleaning kit, filters (ND, polarizer). Drones may be restricted in some areas; please check local regulations.</p>', 'icon_identifier', 'photo_camera')
        WHEN ev.slug = 'norwegian-fjords-hike-2026' THEN
             jsonb_build_object('title', 'Hiking Gear (Essential)', 'content_html', '<p>Sturdy hiking boots (broken in), backpack (30-40L), waterproof jacket and trousers, warm layers (fleece, thermal underwear), hat and gloves, water bottles or hydration system, headlamp, basic first-aid kit.</p>', 'icon_identifier', 'hiking')
        ELSE '{}'::jsonb END -- Empty object for non-photo tours, gets filtered out by some JSON parsers or ignored
    ) - '{}' -- Remove empty jsonb objects from array
FROM new_travel_events ev;

-- Link travel events to relevant subcategories in event_categories
INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT eco_nature_tours_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'arctic-lights-lapland-2025' UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'arctic-lights-lapland-2025' UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'norwegian-fjords-hike-2026' UNION ALL
SELECT id, (SELECT multi_day_hikes_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'norwegian-fjords-hike-2026' UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'iceland-golden-circle-south-2025' UNION ALL
SELECT id, (SELECT eco_nature_tours_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'iceland-golden-circle-south-2025' UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'swedish-ice-hotel-abisko-2026' UNION ALL
SELECT id, (SELECT wellness_getaways_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'finnish-lakeland-midsummer-2025' UNION ALL
SELECT id, (SELECT cultural_expeditions_cat_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'finnish-lakeland-midsummer-2025' UNION ALL
SELECT id, (SELECT city_breaks_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'copenhagen-malmo-city-break-2025' UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'stockholm-archipelago-sailing-2025' UNION ALL
SELECT id, (SELECT guided_tours_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'stockholm-archipelago-sailing-2025' UNION ALL
SELECT id, (SELECT cultural_expeditions_cat_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'estonian-escape-tallinn-lahemaa-2025' UNION ALL
SELECT id, (SELECT eco_nature_tours_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'estonian-escape-tallinn-lahemaa-2025' UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'greenland-icebergs-culture-2026' UNION ALL
SELECT id, (SELECT eco_nature_tours_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'greenland-icebergs-culture-2026' UNION ALL
SELECT id, (SELECT cultural_expeditions_cat_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'greenland-icebergs-culture-2026' UNION ALL
SELECT id, (SELECT eco_nature_tours_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'faroe-islands-photo-tour-2025' UNION ALL
SELECT id, (SELECT photography_workshops_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'faroe-islands-photo-tour-2025' UNION
SELECT id, (SELECT culinary_foodie_tours_cat_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'helsinki-culinary-weekend-2025' UNION ALL
SELECT id, (SELECT city_breaks_id FROM sub_category_ids) FROM new_travel_events WHERE slug = 'helsinki-culinary-weekend-2025';

-- Seed Events for 'Concerts'
CREATE TEMP TABLE new_concert_events (id UUID PRIMARY KEY, slug TEXT UNIQUE);
WITH inserted_concert_events AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
    )
    VALUES
    (
        uuid_generate_v4(), (SELECT org_id_2 FROM fixed_org_ids), (SELECT profile_id_2 FROM fixed_profile_ids), 'Nordic Beats Electronic Fest 2025', 'nordic-beats-fest-2025',
        '<p>Headline DJs and upcoming electronic artists from across the Nordics. Multiple stages, stunning visuals. Three days of non-stop music!</p>', 'Annual electronic music festival featuring top Nordic DJs and live acts over 3 days.',
        (SELECT concerts_id FROM parent_category_ids), 'published', '2025-08-15 18:00:00+02', '2025-08-17 23:59:00+02', 'Europe/Stockholm',
        'Stockholm Arena Complex & Outdoor Stages', 'Stockholm', 'SE', 'https://picsum.photos/seed/nordic_beats_25/800/600', 15000, false, 12000, 'public', now()
    ),
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Helsinki Indie Rock Night: Autumn Edition', 'helsinki-indie-rock-autumn-2025',
        '<p>An evening showcasing the best of Finnish and Nordic indie rock bands. Intimate venue, great atmosphere, discover your new favorite band!</p>', 'Live showcase of up-and-coming Finnish & Nordic indie rock bands in Helsinki.',
        (SELECT concerts_id FROM parent_category_ids), 'published', '2025-10-25 20:00:00+03', '2025-10-26 01:00:00+03', 'Europe/Helsinki',
        'Tavastia Klubi', 'Helsinki', 'FI', 'https://picsum.photos/seed/indie_rock_hel_25/800/600', 700, false, 2800, 'public', now()
    ),
    (
        uuid_generate_v4(), (SELECT org_id_2 FROM fixed_org_ids), (SELECT profile_id_2 FROM fixed_profile_ids), 'Oslo Philharmonic: A Night of Nordic Masters', 'oslo-philharmonic-nordic-masters-2025',
        '<p>Experience the emotive power of Grieg, Sibelius, and Nielsen performed by the renowned Oslo Philharmonic Orchestra.</p>', 'A spectacular evening of classical music featuring Nordic composers by Oslo Philharmonic.',
        (SELECT concerts_id FROM parent_category_ids), 'published', '2025-11-15 19:30:00+01', '2025-11-15 22:00:00+01', 'Europe/Oslo',
        'Oslo Concert Hall', 'Oslo', 'NO', 'https://picsum.photos/seed/oslo_classical_25/800/600', 1400, false, 7000, 'public', now()
    ),
    (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Copenhagen Arena Rock Extravaganza', 'copenhagen-arena-rock-2026',
        '<p>A massive arena rock show featuring internationally acclaimed superstars "The Global Titans" with special guests "Voltage Spike". Expect pyrotechnics and stadium anthems!</p>', 'Global rock icons "The Global Titans" take the stage in Copenhagen for an unforgettable arena experience.',
        (SELECT concerts_id FROM parent_category_ids), 'published', '2026-05-20 19:00:00+02', '2026-05-20 23:30:00+02', 'Europe/Copenhagen',
        'Royal Arena', 'Copenhagen', 'DK', 'https://picsum.photos/seed/cph_arena_rock_26/800/600', 16000, false, 11500, 'public', now()
    )
    RETURNING id, slug
)
INSERT INTO new_concert_events (id, slug) SELECT id, slug FROM inserted_concert_events;

-- Seed Concert Details
INSERT INTO public.concert_details (
    event_id, artist_names, genre_tags, age_restriction_details, set_times_json
)
SELECT
    ev.id,
    CASE ev.slug
        WHEN 'nordic-beats-fest-2025' THEN ARRAY['DJ Aurora Borealis', 'Arctic Sound System', 'Valo Live', 'Stockholm House Mafia (Tribute)']
        WHEN 'helsinki-indie-rock-autumn-2025' THEN ARRAY['The Frosty Pines', 'Midnight Sun Echoes', 'Lapland Nomads']
        WHEN 'oslo-philharmonic-nordic-masters-2025' THEN ARRAY['Oslo Philharmonic Orchestra', 'Guest Conductor: Eva Virtanen']
        WHEN 'copenhagen-arena-rock-2026' THEN ARRAY['The Global Titans', 'Voltage Spike']
    END,
    CASE ev.slug
        WHEN 'nordic-beats-fest-2025' THEN ARRAY['Electronic', 'Techno', 'House', 'Trance', 'EDM']
        WHEN 'helsinki-indie-rock-autumn-2025' THEN ARRAY['Indie Rock', 'Alternative', 'Post-Punk Revival', 'Nordic Indie']
        WHEN 'oslo-philharmonic-nordic-masters-2025' THEN ARRAY['Classical', 'Orchestral', 'Symphony', 'Romantic Era']
        WHEN 'copenhagen-arena-rock-2026' THEN ARRAY['Rock', 'Arena Rock', 'Hard Rock', 'Classic Rock']
    END,
    CASE ev.slug WHEN 'copenhagen-arena-rock-2026' THEN '16+ (under 18 with adult)' ELSE '18+' END,
    CASE ev.slug
        WHEN 'nordic-beats-fest-2025' THEN ('{"day1_main_stage": [{"artist": "Valo Live", "start_time": "20:00", "end_time": "21:30"}, {"artist": "Arctic Sound System", "start_time": "22:00", "end_time": "23:30"}],' ||
                                           '"day2_techno_tent": [{"artist": "DJ Aurora Borealis", "start_time": "21:00", "end_time": "00:00"}]}') ::jsonb
        WHEN 'helsinki-indie-rock-autumn-2025' THEN '{"main_stage": [{"artist": "Lapland Nomads", "start_time": "20:30"}, {"artist": "Midnight Sun Echoes", "start_time": "21:45"}, {"artist": "The Frosty Pines", "start_time": "23:00"}]}'::jsonb
        WHEN 'oslo-philharmonic-nordic-masters-2025' THEN ('{"program_part1": [{"composer": "Grieg", "piece": "Peer Gynt Suite No. 1", "start_time": "19:30"}],' ||
                                                            '"program_part2": [{"composer": "Sibelius", "piece": "Symphony No. 2", "start_time": "20:45"}]}') ::jsonb
        WHEN 'copenhagen-arena-rock-2026' THEN '{"main_stage": [{"artist": "Voltage Spike", "start_time": "19:30", "duration_minutes": 45}, {"artist": "The Global Titans", "start_time": "21:00", "duration_minutes": 120}]}'::jsonb
    END
FROM new_concert_events ev;

-- Link concert events to relevant subcategories
INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT music_festivals_sub_id FROM sub_category_ids) FROM new_concert_events WHERE slug = 'nordic-beats-fest-2025' UNION ALL
SELECT id, (SELECT indie_alternative_id FROM sub_category_ids) FROM new_concert_events WHERE slug = 'helsinki-indie-rock-autumn-2025' UNION ALL
SELECT id, (SELECT classical_opera_id FROM sub_category_ids) FROM new_concert_events WHERE slug = 'oslo-philharmonic-nordic-masters-2025' UNION ALL
SELECT id, (SELECT rock_pop_id FROM sub_category_ids) FROM new_concert_events WHERE slug = 'copenhagen-arena-rock-2026';


-- Seed Events for 'Festivals' (General Festivals)
CREATE TEMP TABLE new_festival_events (id UUID PRIMARY KEY, slug TEXT UNIQUE);
WITH inserted_festival_events AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
    )
    VALUES
    (
        uuid_generate_v4(), (SELECT org_id_2 FROM fixed_org_ids), (SELECT profile_id_2 FROM fixed_profile_ids), 'Oslo Fjord Seafood Festival', 'oslo-seafood-fest-2025',
        '<p>A vibrant celebration of Nordic seafood, straight from the Oslo Fjord and beyond. Cooking demos, tastings, live music, and family entertainment.</p>', 'Taste the best of Nordic seafood at Oslo Fjord! Music, fun, and diverse culinary delights.',
        (SELECT festivals_id FROM parent_category_ids), 'published', '2025-07-19 12:00:00+02', '2025-07-21 22:00:00+02', 'Europe/Oslo',
        'Aker Brygge Waterfront & Vippa Food Hall', 'Oslo', 'NO', 'https://picsum.photos/seed/oslo_seafood_fest_25/800/600', 10000, false, 1500, 'public', now() -- Entry fee, tastings extra
    )
    RETURNING id, slug
)
INSERT INTO new_festival_events (id, slug) SELECT id, slug FROM inserted_festival_events;

-- Link general festival to relevant subcategories
INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT food_festivals_markets_id FROM sub_category_ids) FROM new_festival_events WHERE slug = 'oslo-seafood-fest-2025' UNION ALL
SELECT id, (SELECT culinary_foodie_tours_cat_id FROM sub_category_ids) FROM new_festival_events WHERE slug = 'oslo-seafood-fest-2025' UNION ALL -- Assuming culinary subcategory from travel is okay
SELECT id, (SELECT music_festivals_sub_id FROM sub_category_ids) FROM new_festival_events WHERE slug = 'oslo-seafood-fest-2025'; -- Assuming live music component


-- Seed Events for Other Categories
-- Sports & Fitness Event
CREATE TEMP TABLE new_sports_event (id UUID PRIMARY KEY, slug TEXT UNIQUE);
WITH inserted_sports_event AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
    )
    VALUES (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Helsinki City Marathon & Half Marathon 2026', 'helsinki-marathon-half-2026',
        '<p>Join thousands of runners in the annual Helsinki City Marathon or Half Marathon. Scenic city route, great atmosphere, and pacer groups guaranteed!</p>', 'The premier marathon and half marathon event in Helsinki. Run through beautiful city streets.',
        (SELECT sports_fitness_id FROM parent_category_ids), 'published', '2026-08-15 09:00:00+03', '2026-08-15 17:00:00+03', 'Europe/Helsinki',
        'Helsinki Olympic Stadium & City Route', 'Helsinki', 'FI', 'https://picsum.photos/seed/helsinki_marathon_26/800/600', 20000, false, 6500, 'public', now()
    ) RETURNING id, slug
)
INSERT INTO new_sports_event (id, slug) SELECT id, slug FROM inserted_sports_event;

INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT running_marathons_id FROM sub_category_ids) FROM new_sports_event;

-- Arts & Culture Event
CREATE TEMP TABLE new_arts_event (id UUID PRIMARY KEY, slug TEXT UNIQUE);
WITH inserted_arts_event AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
    )
    VALUES (
        uuid_generate_v4(), (SELECT org_id_2 FROM fixed_org_ids), (SELECT profile_id_2 FROM fixed_profile_ids), 'Nordic Contemporary Art Biennale 2025', 'nordic-art-biennale-2025',
        '<p>Discover cutting-edge contemporary art from emerging and established artists across the Nordic region. Exhibitions, artist talks, and interactive installations.</p>', 'A premier showcase of contemporary Nordic art, hosted in Stockholm. Immersive and thought-provoking.',
        (SELECT arts_culture_id FROM parent_category_ids), 'published', '2025-10-02 11:00:00+02', '2025-10-12 18:00:00+02', 'Europe/Stockholm',
        'Fotografiska Stockholm & Various Galleries', 'Stockholm', 'SE', 'https://picsum.photos/seed/nordic_art_biennale_25/800/600', null, false, 3500, 'public', now()
    ) RETURNING id, slug
)
INSERT INTO new_arts_event (id, slug) SELECT id, slug FROM inserted_arts_event;

INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT art_exhibitions_id FROM sub_category_ids) FROM new_arts_event UNION ALL
SELECT id, (SELECT photography_workshops_id FROM sub_category_ids) FROM new_arts_event; -- Assuming a photography component

-- Food & Drink Event
CREATE TEMP TABLE new_food_event (id UUID PRIMARY KEY, slug TEXT UNIQUE);
WITH inserted_food_event AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, visibility, published_at
    )
    VALUES (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Copenhagen Craft Beer & Street Food Market', 'copenhagen-craft-beer-market-2025',
        '<p>Monthly market featuring the best Danish craft breweries and innovative street food vendors. Live DJ sets and a relaxed atmosphere.</p>', 'Support local! Top Danish craft beers and gourmet street food in Copenhagen.',
        (SELECT food_drink_id FROM parent_category_ids), 'published', '2025-06-07 12:00:00+02', '2025-06-07 22:00:00+02', 'Europe/Copenhagen',
        'Kødbyen (Meatpacking District)', 'Copenhagen', 'DK', 'https://picsum.photos/seed/cph_craft_beer_25/800/600', null, true, 'public', now() -- Free entry, pay for food/drinks
    ) RETURNING id, slug
)
INSERT INTO new_food_event (id, slug) SELECT id, slug FROM inserted_food_event;

INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT food_festivals_markets_id FROM sub_category_ids) FROM new_food_event;


-- Workshops & Classes Example
CREATE TEMP TABLE new_workshop_event (id UUID PRIMARY KEY, slug TEXT UNIQUE);
WITH inserted_workshop_event AS (
    INSERT INTO public.events (
        id, organization_id, created_by_profile_id, title, slug, description_html, short_summary,
        primary_category_id, status, start_datetime, end_datetime, timezone,
        location_name, location_address_city, location_address_country_code, main_image_url, capacity, is_free, lowest_ticket_price_cents, visibility, published_at
    )
    VALUES (
        uuid_generate_v4(), (SELECT org_id_1 FROM fixed_org_ids), (SELECT profile_id_1 FROM fixed_profile_ids), 'Aurora Photography Workshop - Levi, Lapland', 'aurora-photo-workshop-levi-2025',
        '<p>Learn to capture the magic of the Northern Lights in this intensive 3-day photography workshop in Levi, Finnish Lapland. Suitable for beginners to intermediate.</p>', 'Master Northern Lights photography in the stunning landscapes of Levi, Lapland.',
        (SELECT workshops_classes_id FROM parent_category_ids), 'published', '2025-11-20 18:00:00+02', '2025-11-23 12:00:00+02', 'Europe/Helsinki',
        'Levi Wellness Hotel & Conference', 'Levi', 'FI', 'https://picsum.photos/seed/aurora_workshop_levi_25/800/600', 12, false, 55000, 'public', now()
    ) RETURNING id, slug
)
INSERT INTO new_workshop_event (id, slug) SELECT id, slug FROM inserted_workshop_event;

INSERT INTO public.event_categories (event_id, category_id)
SELECT id, (SELECT photography_workshops_id FROM sub_category_ids) FROM new_workshop_event UNION ALL
SELECT id, (SELECT adventure_travel_id FROM sub_category_ids) FROM new_workshop_event; -- Also a type of adventure travel


SELECT 'Sample events seeded successfully with expanded travel details and itineraries' AS result;

-- Commit the transaction
COMMIT; 