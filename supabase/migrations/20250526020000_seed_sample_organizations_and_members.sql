-- Migration to seed two sample organizations and assign members.

-- Ensure uuid-ossp extension is available for uuid_generate_v4()
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp"; -- Assumed to be enabled

-- Start a transaction
BEGIN;

-- Define User Profile IDs to be used as owners
-- IMPORTANT: These profiles MUST exist in your public.profiles table before running this script.
CREATE TEMP TABLE owner_profile_ids AS (
    SELECT
        '7fe4eaa2-65ea-4849-9e35-988929066f2a'::UUID AS profile_id_user1,
        'cd8ee879-18f1-4782-8b23-404707fa2703'::UUID AS profile_id_user2
);

-- Seed Organization 1: Nordic Excursions
WITH org1_insert AS (
    INSERT INTO public.organizations (
        id, owner_profile_id, name, slug, description, logo_url, banner_url, website_url,
        contact_email, contact_phone, default_currency, default_timezone, is_verified,
        stripe_account_id, stripe_account_status
    )
    SELECT
        uuid_generate_v4(),     -- Generate new UUID for the organization
        (SELECT profile_id_user1 FROM owner_profile_ids), -- Assign User 1 as owner
        'Nordic Excursions',    -- Organization Name
        'nordic-excursions',    -- Slug
        'Your premier partner for unforgettable adventures across the Nordic region. Specializing in Lapland tours, Fjord expeditions, and unique cultural experiences.',
        'https://example.com/logos/nordic_excursions_logo.png',
        'https://example.com/banners/nordic_excursions_banner.jpg',
        'https://www.nordicexcursions.example.com',
        'contact@nordicexcursions.example.com',
        '+358123456789',
        'EUR',
        'Europe/Helsinki',
        true,                   -- Assume verified for seed data
        'acct_mockNordicExcursions123', -- Example Stripe Account ID
        'verified'              -- Example Stripe Account Status
    RETURNING id
)
-- Add User 1 as 'owner' to Organization 1
INSERT INTO public.organization_members (organization_id, profile_id, role, status, joined_at)
SELECT
    (SELECT id FROM org1_insert),
    (SELECT profile_id_user1 FROM owner_profile_ids),
    'owner'::public.organization_role,
    'active'::public.entity_status,
    now();

-- Seed Organization 2: Urban Beat Makers
WITH org2_insert AS (
    INSERT INTO public.organizations (
        id, owner_profile_id, name, slug, description, logo_url, banner_url, website_url,
        contact_email, contact_phone, default_currency, default_timezone, is_verified,
        stripe_account_id, stripe_account_status
    )
    SELECT
        uuid_generate_v4(),     -- Generate new UUID for the organization
        (SELECT profile_id_user2 FROM owner_profile_ids), -- Assign User 2 as owner
        'Urban Beat Makers',    -- Organization Name
        'urban-beat-makers',    -- Slug
        'Connecting music lovers with electrifying concerts, festivals, and urban music events. Home of Nordic Beats Electronic Fest.',
        'https://example.com/logos/urban_beat_makers_logo.png',
        'https://example.com/banners/urban_beat_makers_banner.jpg',
        'https://www.urbanbeatmakers.example.com',
        'info@urbanbeatmakers.example.com',
        '+46987654321',
        'SEK',
        'Europe/Stockholm',
        true,                   -- Assume verified for seed data
        'acct_mockUrbanBeatMakers456', -- Example Stripe Account ID
        'verified'              -- Example Stripe Account Status
    RETURNING id
)
-- Add User 2 as 'owner' to Organization 2
INSERT INTO public.organization_members (organization_id, profile_id, role, status, joined_at)
SELECT
    (SELECT id FROM org2_insert),
    (SELECT profile_id_user2 FROM owner_profile_ids),
    'owner'::public.organization_role,
    'active'::public.entity_status,
    now();

SELECT 'Two sample organizations and their owners seeded successfully' AS result;

-- Commit the transaction
COMMIT; 