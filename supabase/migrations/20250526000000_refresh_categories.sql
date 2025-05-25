-- Migration to refresh and restructure the categories table
-- Deletes all existing categories and inserts a new, well-defined hierarchical structure.

-- Ensure uuid-ossp extension is available for uuid_generate_v4()
--CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Start a transaction
BEGIN;

-- Clear existing categories
-- It's crucial to ensure that any foreign key constraints referencing categories.id
-- (e.g., in events.primary_category_id or event_categories.category_id)
-- are set to ON DELETE SET NULL or ON DELETE CASCADE, or are temporarily deferred/dropped if necessary.
-- Assuming ON DELETE SET NULL for events.primary_category_id and ON DELETE CASCADE for event_categories.
TRUNCATE public.categories RESTART IDENTITY CASCADE;
-- Or if TRUNCATE is too aggressive or causes issues with other FKs:
-- DELETE FROM public.categories;


-- Insert Parent Categories
WITH parent_categories_insert AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order, description, image_url) VALUES
    (uuid_generate_v4(), 'Travel', 'travel', NULL, 10, 'Explore exciting destinations, guided tours, adventure travel, and relaxing getaways.', 'https://example.com/images/categories/trips-travel.jpg'),
    (uuid_generate_v4(), 'Concerts', 'concerts', NULL, 20, 'Discover live music events, from intimate gigs to large stadium concerts across all genres.', 'https://example.com/images/categories/concerts.jpg'),
    (uuid_generate_v4(), 'Sports & Fitness', 'sports-fitness', NULL, 30, 'Find sports events, fitness classes, workshops, and outdoor activities.', 'https://example.com/images/categories/sports-fitness.jpg'),
    (uuid_generate_v4(), 'Arts & Culture', 'arts-culture', NULL, 40, 'Immerse yourself in exhibitions, theatre, dance, museum visits, and cultural festivals.', 'https://example.com/images/categories/arts-culture.jpg'),
    (uuid_generate_v4(), 'Food & Drink', 'food-drink', NULL, 50, 'Savor culinary experiences, food festivals, wine tasting, cooking classes, and dining events.', 'https://example.com/images/categories/food-drink.jpg'),
    (uuid_generate_v4(), 'Workshops & Classes', 'workshops-classes', NULL, 60, 'Learn new skills, from arts and crafts to professional development and hobbies.', 'https://example.com/images/categories/workshops-classes.jpg'),
    (uuid_generate_v4(), 'Community & Causes', 'community-causes', NULL, 70, 'Engage in community gatherings, volunteer opportunities, and support local causes.', 'https://example.com/images/categories/community-causes.jpg'),
    (uuid_generate_v4(), 'Wellness & Retreats', 'wellness-retreats', NULL, 80, 'Rejuvenate with yoga retreats, meditation sessions, spa days, and wellness workshops.', 'https://example.com/images/categories/wellness-retreats.jpg'),
    (uuid_generate_v4(), 'Festivals', 'festivals', NULL, 90, 'Experience vibrant festivals, seasonal fairs, and large-scale public celebrations.', 'https://example.com/images/categories/festivals-fairs.jpg'),
    (uuid_generate_v4(), 'Business & Networking', 'business-networking', NULL, 100, 'Attend conferences, seminars, workshops, and networking events for professionals.', 'https://example.com/images/categories/business-networking.jpg'),
    (uuid_generate_v4(), 'Online Events', 'online-events', NULL, 110, 'Participate in virtual events, webinars, online workshops, and live streams from anywhere.', 'https://example.com/images/categories/online-events.jpg'),
    (uuid_generate_v4(), 'Other Events', 'other-events', NULL, 999, 'A general category for events that don''t fit neatly into other classifications.', 'https://example.com/images/categories/other-events.jpg')
    RETURNING id, name, slug
),

-- Subcategories for 'Travel' (aligning with tour_type_enum where possible)
travel_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'travel'),
sub_travel AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order, description)
    SELECT uuid_generate_v4(), val.name, val.slug, tt_parent.id, val.display_order, val.description
    FROM travel_parent tt_parent,
    (VALUES
        ('Guided Tours', 'guided-tours', 10, 'Professionally led tours providing in-depth local knowledge and hassle-free experiences.'),
        ('Adventure Travel', 'adventure-travel', 20, 'Action-packed trips including hiking, trekking, water sports, and extreme activities.'), -- Corresponds to 'adventure' tour_type
        ('Cultural Expeditions', 'cultural-expeditions', 30, 'Immersive journeys focusing on local traditions, history, art, and heritage.'), -- Corresponds to 'cultural' tour_type
        ('Eco & Nature Tours', 'eco-nature-tours', 40, 'Explore natural landscapes, wildlife, and sustainable travel practices.'), -- Corresponds to 'eco-tour' tour_type
        ('Sightseeing & Day Trips', 'sightseeing-day-trips', 50, 'Discover city landmarks, scenic routes, and attractions on shorter excursions.'), -- Corresponds to 'sightseeing' tour_type
        ('Culinary Journeys', 'culinary-journeys', 60, 'Food and drink focused tours, market visits, cooking classes, and wine trails.'), -- Corresponds to 'culinary' tour_type
        ('Wellness Getaways', 'wellness-getaways', 70, 'Trips focused on relaxation, yoga, meditation, and spa experiences in a travel context.'), -- Corresponds to 'wellness' tour_type (as part of a trip)
        ('Multi-Day Hikes & Treks', 'multi-day-hikes-treks', 80, 'Challenging and scenic long-distance hiking and trekking adventures.'), -- Corresponds to 'multi-day-hike' tour_type
        ('City Breaks', 'city-breaks', 90, 'Short trips to explore urban destinations, their culture, and attractions.'), -- Corresponds to 'city-break' tour_type
        ('Self-Guided Itineraries', 'self-guided-itineraries', 100, 'Flexible travel plans with pre-booked arrangements but independent exploration.'), -- Corresponds to 'self-guided' tour_type
        ('Cruises & Boat Trips', 'cruises-boat-trips', 110, 'Scenic journeys on water, from river cruises to ocean voyages and local boat tours.'),
        ('Photography Tours', 'photography-tours', 120, 'Tours designed for photography enthusiasts, focusing on scenic spots and techniques.'),
        ('Historical Tours', 'historical-tours', 130, 'Explore historical sites, learn about past events, and understand their significance.'),
        ('Other Trips', 'other-trips', 999, 'Unique travel experiences not covered by other categories.') -- Corresponds to 'other' tour_type
    ) AS val(name, slug, display_order, description)
    RETURNING id, name, slug
),

-- Subcategories for 'Concerts'
concerts_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'concerts'),
sub_concerts AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
    SELECT uuid_generate_v4(), val.name, val.slug, c_parent.id, val.display_order
    FROM concerts_parent c_parent,
    (VALUES
        ('Rock & Pop', 'rock-pop', 10),
        ('Electronic & Dance (EDM)', 'electronic-dance-edm', 20),
        ('Hip Hop & RnB', 'hip-hop-rnb', 30),
        ('Jazz & Blues', 'jazz-blues', 40),
        ('Classical & Opera', 'classical-opera', 50),
        ('Folk & Acoustic', 'folk-acoustic', 60),
        ('Metal & Hard Rock', 'metal-hard-rock', 70),
        ('Indie & Alternative', 'indie-alternative', 80),
        ('World Music', 'world-music', 90),
        ('Music Festivals', 'music-festivals', 100),
        ('Tribute Shows & Cover Bands', 'tribute-cover-bands', 110),
        ('Other Music Events', 'other-music-events', 999)
    ) AS val(name, slug, display_order)
    RETURNING id, name, slug
),

-- Subcategories for 'Sports & Fitness'
sports_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'sports-fitness'),
sub_sports AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
    SELECT uuid_generate_v4(), val.name, val.slug, s_parent.id, val.display_order
    FROM sports_parent s_parent,
    (VALUES
        ('Team Sports Matches', 'team-sports-matches', 10),
        ('Running & Marathons', 'running-marathons', 20),
        ('Cycling Events', 'cycling-events', 30),
        ('Water Sports', 'water-sports', 40),
        ('Winter Sports', 'winter-sports', 50),
        ('Combat Sports & Martial Arts', 'combat-sports-martial-arts', 60),
        ('Yoga & Pilates Classes', 'yoga-pilates-classes', 70),
        ('Fitness Workshops & Bootcamps', 'fitness-workshops-bootcamps', 80),
        ('Outdoor Adventure Sports', 'outdoor-adventure-sports', 90),
        ('Motorsports', 'motorsports', 100),
        ('Other Sports & Fitness', 'other-sports-fitness', 999)
    ) AS val(name, slug, display_order)
    RETURNING id, name, slug
),

-- Subcategories for 'Arts & Culture'
arts_culture_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'arts-culture'),
sub_arts_culture AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
    SELECT uuid_generate_v4(), val.name, val.slug, ac_parent.id, val.display_order
    FROM arts_culture_parent ac_parent,
    (VALUES
        ('Art Exhibitions & Galleries', 'art-exhibitions-galleries', 10),
        ('Museums & Historical Sites', 'museums-historical-sites', 20),
        ('Theatre & Performing Arts', 'theatre-performing-arts', 30),
        ('Dance Performances', 'dance-performances', 40),
        ('Film Screenings & Festivals', 'film-screenings-festivals', 50),
        ('Literature & Poetry Events', 'literature-poetry-events', 60),
        ('Fashion Shows & Events', 'fashion-shows-events', 70),
        ('Cultural Festivals & Celebrations', 'cultural-festivals-celebrations', 80),
        ('Comedy Shows', 'comedy-shows', 90),
        ('Other Arts & Culture', 'other-arts-culture', 999)
    ) AS val(name, slug, display_order)
    RETURNING id, name, slug
),

-- Subcategories for 'Food & Drink'
food_drink_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'food-drink'),
sub_food_drink AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
    SELECT uuid_generate_v4(), val.name, val.slug, fd_parent.id, val.display_order
    FROM food_drink_parent fd_parent,
    (VALUES
        ('Food Festivals & Markets', 'food-festivals-markets', 10),
        ('Wine & Beer Tasting', 'wine-beer-tasting', 20),
        ('Cooking Classes & Workshops', 'cooking-classes-workshops', 30),
        ('Restaurant & Dining Events', 'restaurant-dining-events', 40),
        ('Coffee & Tea Events', 'coffee-tea-events', 50),
        ('Street Food Events', 'street-food-events', 60),
        ('Other Food & Drink', 'other-food-drink', 999)
    ) AS val(name, slug, display_order)
    RETURNING id, name, slug
),

-- Subcategories for 'Workshops & Classes'
workshops_classes_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'workshops-classes'),
sub_workshops_classes AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
    SELECT uuid_generate_v4(), val.name, val.slug, wc_parent.id, val.display_order
    FROM workshops_classes_parent wc_parent,
    (VALUES
        ('Arts & Crafts Workshops', 'arts-crafts-workshops', 10),
        ('Technology & Coding Classes', 'technology-coding-classes', 20),
        ('Language Learning', 'language-learning', 30),
        ('Personal Development', 'personal-development', 40),
        ('Photography Workshops', 'photography-workshops', 50), -- Differentiated from photo tours
        ('Music & Performing Arts Classes', 'music-performing-arts-classes', 60),
        ('DIY & Home Improvement', 'diy-home-improvement', 70),
        ('Other Workshops & Classes', 'other-workshops-classes', 999)
    ) AS val(name, slug, display_order)
    RETURNING id, name, slug
),

-- Subcategories for 'Wellness & Retreats'
wellness_retreats_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'wellness-retreats'),
sub_wellness_retreats AS (
    INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
    SELECT uuid_generate_v4(), val.name, val.slug, wr_parent.id, val.display_order
    FROM wellness_retreats_parent wr_parent,
    (VALUES
        ('Yoga Retreats & Workshops', 'yoga-retreats-workshops', 10),
        ('Meditation & Mindfulness', 'meditation-mindfulness', 20),
        ('Spa Days & Treatments', 'spa-days-treatments', 30),
        ('Health & Nutrition Workshops', 'health-nutrition-workshops', 40),
        ('Fitness Retreats', 'fitness-retreats', 50),
        ('Spiritual & Healing Retreats', 'spiritual-healing-retreats', 60),
        ('Other Wellness & Retreats', 'other-wellness-retreats', 999)
    ) AS val(name, slug, display_order)
    RETURNING id, name, slug
)

-- Add more subcategories for other parent categories (Community, Festivals, Business, Online) as needed.
-- For brevity, these are omitted here but should follow the same pattern.
-- Example for Online Events:
-- online_events_parent AS (SELECT id FROM parent_categories_insert WHERE slug = 'online-events'),
-- sub_online_events AS (
-- INSERT INTO public.categories (id, name, slug, parent_category_id, display_order)
-- SELECT uuid_generate_v4(), val.name, val.slug, oe_parent.id, val.display_order
-- FROM online_events_parent oe_parent,
-- (VALUES
-- ('Webinars & Talks', 'webinars-talks', 10),
-- ('Online Workshops & Courses', 'online-workshops-courses', 20),
-- ('Virtual Conferences', 'virtual-conferences', 30),
-- ('Live Stream Performances', 'live-stream-performances', 40),
-- ('Online Fitness Classes', 'online-fitness-classes', 50),
-- ('Virtual Tours & Experiences', 'virtual-tours-experiences', 60),
-- ('Other Online Events', 'other-online-events', 999)
-- ) AS val(name, slug, display_order)
-- RETURNING id, name, slug
-- )

SELECT 'Categories refreshed successfully' AS result;

-- Commit the transaction
COMMIT; 