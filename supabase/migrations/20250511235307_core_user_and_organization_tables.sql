-- 3.1. Users & Authentication
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    email TEXT UNIQUE NOT NULL CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    full_name TEXT,
    avatar_url TEXT,
    phone_number TEXT UNIQUE,
    phone_verified_at TIMESTAMPTZ,
    date_of_birth DATE,
    bio TEXT,
    home_city TEXT,
    home_country_code TEXT, -- Consider FK to a countries table if needed
    address_primary JSONB,
    last_login_at TIMESTAMPTZ,
    is_banned BOOLEAN DEFAULT FALSE NOT NULL,
    ban_reason TEXT,
    deletion_requested_at TIMESTAMPTZ,
    data_export_requested_at TIMESTAMPTZ
);
COMMENT ON TABLE profiles IS 'Stores public and private information about authenticated users, extending auth.users.';

CREATE TABLE user_settings (
    profile_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    preferred_language TEXT DEFAULT 'en' NOT NULL,
    preferred_timezone TEXT DEFAULT 'Europe/Helsinki' NOT NULL,
    preferred_currency TEXT DEFAULT 'EUR' NOT NULL,
    preferred_color_mode TEXT DEFAULT 'system' NOT NULL CHECK (preferred_color_mode IN ('light', 'dark', 'system')),
    allow_all_email_notifications BOOLEAN DEFAULT TRUE NOT NULL,
    allow_all_push_notifications BOOLEAN DEFAULT TRUE NOT NULL,
    email_order_confirmations BOOLEAN DEFAULT TRUE NOT NULL,
    email_event_updates_and_reminders BOOLEAN DEFAULT TRUE NOT NULL,
    email_cancellations_and_refunds BOOLEAN DEFAULT TRUE NOT NULL,
    email_account_activity BOOLEAN DEFAULT TRUE NOT NULL,
    email_review_requests BOOLEAN DEFAULT FALSE NOT NULL,
    email_newsletter_general BOOLEAN DEFAULT FALSE NOT NULL,
    email_new_events_in_preferred_categories BOOLEAN DEFAULT FALSE NOT NULL,
    email_events_in_home_city BOOLEAN DEFAULT FALSE NOT NULL,
    email_saved_event_alerts BOOLEAN DEFAULT FALSE NOT NULL,
    email_organizer_promotions_followed BOOLEAN DEFAULT FALSE NOT NULL,
    push_order_confirmations_and_tickets BOOLEAN DEFAULT TRUE NOT NULL,
    push_event_updates_and_reminders BOOLEAN DEFAULT TRUE NOT NULL,
    push_cancellations_and_refunds BOOLEAN DEFAULT TRUE NOT NULL,
    push_account_activity BOOLEAN DEFAULT TRUE NOT NULL,
    push_new_events_in_preferred_categories BOOLEAN DEFAULT FALSE NOT NULL,
    push_events_in_home_city_nearby BOOLEAN DEFAULT FALSE NOT NULL,
    push_saved_event_alerts BOOLEAN DEFAULT FALSE NOT NULL,
    push_organizer_promotions_followed BOOLEAN DEFAULT FALSE NOT NULL,
    push_flash_sales_and_special_offers BOOLEAN DEFAULT FALSE NOT NULL,
    profile_visibility TEXT DEFAULT 'private' NOT NULL CHECK (profile_visibility IN ('public', 'friends_only', 'private')),
    activity_sharing BOOLEAN DEFAULT FALSE NOT NULL,
    data_processing_for_personalization BOOLEAN DEFAULT TRUE NOT NULL,
    accessibility_high_contrast_mode BOOLEAN DEFAULT FALSE NOT NULL,
    accessibility_reduced_motion BOOLEAN DEFAULT FALSE NOT NULL
);
COMMENT ON TABLE user_settings IS 'Stores user-configurable preferences and settings.';

CREATE TABLE platform_admins (
    profile_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    granted_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    reason TEXT,
    granted_by_profile_id UUID REFERENCES profiles(id) ON DELETE SET NULL
);
COMMENT ON TABLE platform_admins IS 'Stores profile IDs of users with platform-wide super administrative privileges. Managed out-of-band.';

-- 3.2. Organizations & Subscriptions
CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    owner_profile_id UUID NOT NULL REFERENCES profiles(id),
    name TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    description TEXT,
    logo_url TEXT,
    banner_url TEXT,
    website_url TEXT,
    contact_email TEXT,
    contact_phone TEXT,
    address JSONB,
    default_currency TEXT DEFAULT 'EUR' NOT NULL,
    default_timezone TEXT DEFAULT 'Europe/Helsinki' NOT NULL,
    is_verified BOOLEAN DEFAULT FALSE NOT NULL,
    stripe_customer_id TEXT UNIQUE
);
COMMENT ON TABLE organizations IS 'Represents the event organizer entities/companies.';

CREATE TABLE organization_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    role organization_role NOT NULL,
    status entity_status DEFAULT 'pending_invitation' NOT NULL,
    joined_at TIMESTAMPTZ,
    invited_by_profile_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    UNIQUE (organization_id, profile_id)
);
COMMENT ON TABLE organization_members IS 'Junction table defining user roles within an organization.';

CREATE TABLE followed_organizations (
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    followed_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    PRIMARY KEY (profile_id, organization_id)
);
COMMENT ON TABLE followed_organizations IS 'Allows users to follow organizations for updates.';