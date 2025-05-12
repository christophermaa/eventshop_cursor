CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    slug TEXT NOT NULL UNIQUE,
    description TEXT,
    parent_category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    image_url TEXT,
    display_order INTEGER DEFAULT 0 NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE categories IS 'Hierarchical event categories for classification and discovery.';

CREATE TABLE tags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL UNIQUE,
    slug TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE tags IS 'Flexible event tagging.';

-- Example: enable the "postgis" extension
CREATE EXTENSION postgis with schema "public";

CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    created_by_profile_id UUID NOT NULL REFERENCES profiles(id),
    title TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    description_html TEXT,
    short_summary TEXT,
    primary_category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    status entity_status DEFAULT 'draft' NOT NULL,
    start_datetime TIMESTAMPTZ NOT NULL,
    end_datetime TIMESTAMPTZ NOT NULL,
    timezone TEXT NOT NULL, -- IANA timezone
    is_online_event BOOLEAN DEFAULT FALSE NOT NULL,
    online_event_url TEXT,
    location_name TEXT,
    location_address_street TEXT,
    location_address_city TEXT,
    location_address_postal_code TEXT,
    location_address_country_code TEXT,
    location_coordinates TEXT,--GEOGRAPHY(POINT, 4326), -- Requires PostGIS extension
    main_image_url TEXT,
    video_url TEXT,
    capacity INTEGER,
    is_free BOOLEAN DEFAULT FALSE NOT NULL,
    lowest_ticket_price_cents INTEGER,
    visibility visibility_enum DEFAULT 'public' NOT NULL,
    published_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    CONSTRAINT check_end_datetime_after_start CHECK (end_datetime >= start_datetime)
);
COMMENT ON TABLE events IS 'Core table for any type of event or trip.';
-- Enable PostGIS extension if not already enabled (run once per database)
-- CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE event_categories (
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (event_id, category_id)
);
COMMENT ON TABLE event_categories IS 'Junction Table: Event to Categories.';

CREATE TABLE event_tags (
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (event_id, tag_id)
);
COMMENT ON TABLE event_tags IS 'Junction Table: Event to Tags.';

CREATE TABLE trip_details (
    event_id UUID PRIMARY KEY REFERENCES events(id) ON DELETE CASCADE,
    destination_city TEXT,
    destination_country_code TEXT,
    itinerary_summary_html TEXT,
    includes_transport BOOLEAN DEFAULT FALSE NOT NULL,
    transport_details TEXT,
    includes_accommodation BOOLEAN DEFAULT FALSE NOT NULL,
    accommodation_details TEXT,
    difficulty_level TEXT,
    min_age_requirement INTEGER
);
COMMENT ON TABLE trip_details IS 'Details specific to events of category ''trip''.';

CREATE TABLE concert_details (
    event_id UUID PRIMARY KEY REFERENCES events(id) ON DELETE CASCADE,
    artist_names TEXT[],
    genre_tags TEXT[],
    age_restriction_details TEXT,
    set_times_json JSONB
);
COMMENT ON TABLE concert_details IS 'Details specific to events of category ''concert''.';
-- Add other event-specific detail tables here (e.g., workshop_details)

CREATE TABLE itinerary_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    day_number INTEGER,
    start_time TIME,
    end_time TIME,
    duration_minutes INTEGER,
    title TEXT NOT NULL,
    description_html TEXT,
    location_name TEXT,
    location_address TEXT,
    location_coordinates GEOGRAPHY(POINT, 4326),
    item_type itinerary_item_type_enum NOT NULL,
    is_optional BOOLEAN DEFAULT FALSE NOT NULL,
    display_order INTEGER DEFAULT 0 NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE itinerary_items IS 'Detailed Schedule/Itinerary for Trips/Events.';

CREATE TABLE event_images (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    image_url TEXT NOT NULL,
    alt_text TEXT,
    caption TEXT,
    display_order INTEGER DEFAULT 0 NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE event_images IS 'Gallery images for an event.';