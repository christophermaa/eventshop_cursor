-- Roles for organization members
CREATE TYPE organization_role AS ENUM (
    'owner',
    'admin',
    'editor',
    'viewer',
    'finance'
);
-- Status for various entities
CREATE TYPE entity_status AS ENUM (
    'draft',
    'pending_approval',
    'pending_invitation',
    'active',
    'inactive',
    'private_published',
    'published',
    'unlisted',
    'canceled',
    'completed',
    'archived',
    'voided', -- For issued_tickets
    'checked_in', -- For issued_tickets
    'trialing', -- For subscriptions
    'past_due', -- For subscriptions
    'unpaid', -- For subscriptions
    'incomplete', -- For subscriptions
    'pending_payment', -- For orders
    'awaiting_confirmation', -- For orders
    'processing', -- For orders
    'paid', -- For orders
    'failed', -- For orders
    'partially_refunded', -- For orders
    'refunded', -- For orders
    'waiting', -- For waitlist
    'notified_available', -- For waitlist
    'booked_from_waitlist', -- For waitlist
    'expired_notification', -- For waitlist
    'canceled_by_user' -- For waitlist
);
-- Event categories or product types
CREATE TYPE event_category_enum AS ENUM (
    'trip',
    'concert',
    'workshop',
    'conference',
    'student_event',
    'general_event',
    'online_event',
    'sports',
    'community'
    -- Add more as needed
);
CREATE TYPE product_type_enum AS ENUM (
    'ticket_base',          -- A primary ticket for an event if no tiers
    'ticket_tier',          -- A specific tier of a ticket (e.g., GA, VIP)
    'addon_activity',       -- An optional activity
    'addon_rental',         -- An optional rental (e.g., ski gear)
    'addon_service',        -- An optional service (e.g., transport upgrade)
    'addon_food_bev',       -- Food and beverage add-on
    'merchandise_event',    -- Merchandise specific to an event
    'merchandise_org'       -- Merchandise for the organization, not event-specific
    -- Add more as needed
);
CREATE TYPE participant_field_type_enum AS ENUM (
    'text_short',
    'text_long',
    'email',
    'phone',
    'date',
    'select_single',
    'select_multiple',
    'checkbox',
    'number',
    'file_upload'
);
CREATE TYPE review_entity_type_enum AS ENUM (
    'event',
    'organization',
    'product' -- If allowing reviews on products
);
CREATE TYPE saved_item_entity_type_enum AS ENUM (
    'event',
    'product',
    'organization'
);
CREATE TYPE discount_type_enum AS ENUM (
    'percentage',
    'fixed_amount_cart',
    'fixed_amount_item'
);
CREATE TYPE discount_application_enum AS ENUM (
    'all_products',
    'specific_products',
    'specific_event_tickets',
    'order_total',
    'specific_categories'
);
CREATE TYPE visibility_enum AS ENUM (
    'public', -- Visible to everyone
    'unlisted', -- Accessible with a direct link only
    'private_invite_only' -- Requires specific invitation/permission
);
CREATE TYPE itinerary_item_type_enum AS ENUM (
    'activity',
    'meal',
    'transfer',
    'accommodation_checkin',
    'accommodation_checkout',
    'free_time',
    'briefing',
    'flight',
    'custom'
);
