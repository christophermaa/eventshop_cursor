BEGIN;

-- Create new ENUM types
CREATE TYPE public.tour_type_enum AS ENUM (
    'guided',
    'self-guided',
    'adventure',
    'cultural',
    'eco-tour',
    'sightseeing',
    'culinary',
    'wellness',
    'multi-day-hike',
    'city-break',
    'other'
);

CREATE TYPE public.activity_level_enum AS ENUM (
    'easy',
    'moderate',
    'challenging',
    'strenuous',
    'all-levels'
);

-- Alter existing ENUM type itinerary_item_type_enum
-- Supabase/PostgreSQL doesn't directly support removing values from ENUMs easily or adding before/after existing values without workarounds.
-- The simplest safe approach is to create a new one and transition, or just add new values if order doesn't strictly matter for logic.
-- For this migration, we will add new values. If re-ordering is critical, a more complex migration is needed.
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'accommodation_check_in_out';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'flight';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'train_journey';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'boat_trip';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'guided_tour_slot';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'workshop_session';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'free_time_slot';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'briefing_session';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'debriefing_session';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'custom_point_of_interest';
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'transit_connection';
-- Note: 'other' might already exist or be good to add if not present.
ALTER TYPE public.itinerary_item_type_enum ADD VALUE IF NOT EXISTS 'other';

-- Alter trip_details table
ALTER TABLE public.trip_details
    ADD COLUMN IF NOT EXISTS key_destinations_summary TEXT[] NULL,
    ADD COLUMN IF NOT EXISTS transport_overview_short TEXT NULL,
    ADD COLUMN IF NOT EXISTS accommodation_overview_short TEXT NULL,
    ADD COLUMN IF NOT EXISTS min_group_size INTEGER NULL,
    ADD COLUMN IF NOT EXISTS max_group_size INTEGER NULL,
    ADD COLUMN IF NOT EXISTS private_booking_possible BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN IF NOT EXISTS tour_type public.tour_type_enum NULL,
    ADD COLUMN IF NOT EXISTS activity_level public.activity_level_enum NULL,
    ADD COLUMN IF NOT EXISTS guide_languages TEXT[] NULL,
    ADD COLUMN IF NOT EXISTS meeting_point_details JSONB NULL,
    ADD COLUMN IF NOT EXISTS ending_point_details JSONB NULL,
    ADD COLUMN IF NOT EXISTS key_information_sections JSONB NULL;

-- Remove old columns from trip_details if they are truly deprecated by new fields
-- For example, if transport_details and accommodation_details are fully replaced
-- by _overview_short and key_information_sections
ALTER TABLE public.trip_details
    DROP COLUMN IF EXISTS transport_details,
    DROP COLUMN IF EXISTS accommodation_details,
    DROP COLUMN IF EXISTS difficulty_level; -- Deprecated in favor of activity_level_enum

-- Alter itinerary_items table
ALTER TABLE public.itinerary_items
    ADD COLUMN IF NOT EXISTS supplier_info_json JSONB NULL;

COMMIT; 