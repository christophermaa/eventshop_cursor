Okay, let's craft a SQL migration file to populate the plans and plan_features tables with three distinct tiers (Free, Starter, Pro). We'll make the Free plan generous for testing and initial adoption.

We'll also consider the manual organization verification flow. The organization will be created, but its subscription (and thus feature access) will effectively be "pending" or very limited until a platform admin verifies it and potentially activates its intended plan.

Migration File: Seed Subscription Plans & Features

      
-- Migration File: Seed Subscription Plans & Features

-- This migration should be run AFTER the tables 'plans' and 'plan_features' have been created.

-- Ensure ENUM types are available if you are using them directly in CHECK constraints or defaults,
-- otherwise, text fields will be used as defined in the schema.

BEGIN; -- Start a transaction

-- Delete existing plans and features to ensure idempotency if re-running (for dev/testing)
-- In production, you'd typically only add new plans or update existing ones carefully.
-- For a first seed, this is fine.
-- DELETE FROM public.plan_features;
-- DELETE FROM public.plans;

-- 1. Define the Plans
INSERT INTO public.plans (id, name, slug, description, stripe_price_id, price_cents, currency, billing_interval, billing_interval_count, trial_period_days, is_active, is_public, display_order)
VALUES
    -- Free Plan (Generous for Testing & Initial Users)
    (
        uuid_generate_v4(), -- Or a fixed UUID if you prefer: 'your_fixed_uuid_for_free_plan'
        'Free Tier',
        'free',
        'Perfect for getting started, testing the platform, and small personal events. Generous limits for initial exploration.',
        NULL, -- No Stripe Price ID for a truly free plan
        0,
        'EUR',
        NULL, -- No recurring billing interval for a perpetually free plan
        NULL,
        0,
        TRUE, -- Active and available
        TRUE, -- Publicly visible
        10
    ),
    -- Starter Plan (Basic Paid Tier)
    (
        uuid_generate_v4(), -- 'your_fixed_uuid_for_starter_plan'
        'Starter Monthly',
        'starter-monthly',
        'Ideal for growing organizations and regular event hosts needing more capacity and core features.',
        'price_starter_monthly_xxxxxxx', -- Replace with your actual Stripe Price ID
        1900, -- e.g., 19.00 EUR
        'EUR',
        'month',
        1,
        14, -- Optional 14-day trial
        TRUE,
        TRUE,
        20
    ),
    -- Pro Plan (Advanced Tier)
    (
        uuid_generate_v4(), -- 'your_fixed_uuid_for_pro_plan'
        'Pro Monthly',
        'pro-monthly',
        'For professional event organizers requiring advanced features, higher limits, and priority support.',
        'price_pro_monthly_xxxxxxxx', -- Replace with your actual Stripe Price ID
        7900, -- e.g., 79.00 EUR
        'EUR',
        'month',
        1,
        0, -- No trial, or a different trial period
        TRUE,
        TRUE,
        30
    );
    -- You can add annual versions of Starter/Pro as separate plan records with different stripe_price_ids and billing_intervals.

-- 2. Define Features for the Free Plan
-- (Assuming the 'free' plan's ID can be fetched using its slug)
INSERT INTO public.plan_features (plan_id, feature_key, feature_value, description)
SELECT
    p.id, feat.key, feat.value, feat.desc
FROM public.plans p,
     (VALUES
        ('max_active_events', '5', 'Maximum number of concurrently published/active events.'),
        ('max_team_members', '2', 'Maximum team members per organization.'),
        ('transaction_fee_percentage', '10.0', 'Platform transaction fee per ticket sale (e.g., 10.0 for 10%).'),
        ('max_attendees_per_event', '100', 'Maximum attendees allowed for a single event.'),
        ('custom_branding_enabled', 'false', 'Ability to use custom branding (logo, colors) on event pages.'),
        ('analytics_access_level', 'basic', 'Access to basic sales and attendee analytics.'),
        ('support_tier', 'community', 'Access to community forum and knowledge base support.'),
        ('api_access_enabled', 'false', 'Access to developer APIs.'),
        ('waitlist_enabled', 'true', 'Ability to enable waitlists for sold-out products.'),
        ('max_products_per_event', '10', 'Maximum number of distinct ticket types/add-ons per event.'),
        ('custom_fields_per_event', '3', 'Maximum number of custom participant fields per event.')
     ) AS feat(key, value, desc)
WHERE p.slug = 'free';

-- 3. Define Features for the Starter Monthly Plan
INSERT INTO public.plan_features (plan_id, feature_key, feature_value, description)
SELECT
    p.id, feat.key, feat.value, feat.desc
FROM public.plans p,
     (VALUES
        ('max_active_events', '20', 'Maximum number of concurrently published/active events.'),
        ('max_team_members', '5', 'Maximum team members per organization.'),
        ('transaction_fee_percentage', '7.5', 'Platform transaction fee per ticket sale.'),
        ('max_attendees_per_event', '500', 'Maximum attendees allowed for a single event.'),
        ('custom_branding_enabled', 'true', 'Ability to use custom branding (logo, colors) on event pages.'),
        ('analytics_access_level', 'standard', 'Access to standard sales and attendee analytics.'),
        ('support_tier', 'email', 'Standard email support.'),
        ('api_access_enabled', 'false', 'Access to developer APIs.'),
        ('waitlist_enabled', 'true', 'Ability to enable waitlists for sold-out products.'),
        ('max_products_per_event', '25', 'Maximum number of distinct ticket types/add-ons per event.'),
        ('custom_fields_per_event', '10', 'Maximum number of custom participant fields per event.')
     ) AS feat(key, value, desc)
WHERE p.slug = 'starter-monthly';

-- 4. Define Features for the Pro Monthly Plan
INSERT INTO public.plan_features (plan_id, feature_key, feature_value, description)
SELECT
    p.id, feat.key, feat.value, feat.desc
FROM public.plans p,
     (VALUES
        ('max_active_events', 'unlimited', 'Maximum number of concurrently published/active events.'),
        ('max_team_members', '20', 'Maximum team members per organization.'),
        ('transaction_fee_percentage', '5.0', 'Platform transaction fee per ticket sale.'),
        ('max_attendees_per_event', 'unlimited', 'Maximum attendees allowed for a single event.'),
        ('custom_branding_enabled', 'true', 'Ability to use custom branding (logo, colors) on event pages.'),
        ('analytics_access_level', 'advanced', 'Access to advanced analytics and custom reporting.'),
        ('support_tier', 'priority_email', 'Priority email support with faster response times.'),
        ('api_access_enabled', 'true', 'Access to developer APIs for integrations.'),
        ('waitlist_enabled', 'true', 'Ability to enable waitlists for sold-out products.'),
        ('max_products_per_event', 'unlimited', 'Maximum number of distinct ticket types/add-ons per event.'),
        ('custom_fields_per_event', 'unlimited', 'Maximum number of custom participant fields per event.'),
        ('dedicated_account_manager', 'true', 'Access to a dedicated account manager (for higher Pro tiers potentially).')
     ) AS feat(key, value, desc)
WHERE p.slug = 'pro-monthly';

COMMIT; -- Commit the transaction

    

IGNORE_WHEN_COPYING_START
Use code with caution. SQL
IGNORE_WHEN_COPYING_END

Explanation and Considerations for Organization Verification & Activation:

    Organization Creation (Application):

        A user (who becomes owner_profile_id) submits a form to create an organizations record.

        At this stage, organizations.is_verified should default to FALSE.

        Crucially, the handle_new_organization_setup() trigger (from Migration File 3) will still fire. It will:

            Create the organization_members record for the owner.

            Attempt to assign the default "Free Tier" organization_subscriptions record. This is fine, as the Free Tier can be very restrictive if needed, or its features only truly unlock upon verification.

    "Pending Verification" State:

        Until organizations.is_verified = TRUE, the organization is effectively in a sandbox or limited mode.

        How to enforce limitations:

            RLS Policies: Your RLS policies for creating events, products, etc., can check JOIN organizations o ON target_table.organization_id = o.id WHERE o.is_verified = TRUE.

            Application Logic/API Endpoints: Before allowing event creation or publishing, your backend API checks if the organization is verified.

            Plan Features for Unverified Orgs: You could even have a "hidden" or "unverified" plan type with extremely limited features (e.g., max_active_events = 0 or 1 draft event) that unverified organizations are assigned to, overriding the Free Tier assignment until verification. This is more complex. A simpler approach is to let them be on "Free Tier" but gate core actions (like publishing an event) based on organizations.is_verified.

    Manual Platform Admin Verification:

        Platform admins will have an internal dashboard/tool.

        They review the submitted organization details.

        If approved, a platform admin updates organizations.is_verified = TRUE for that organization.

        They might also at this point confirm or manually adjust the organization_subscriptions record if needed (e.g., if the organization immediately signs up for a paid plan during verification).

    Activation of Features:

        Once organizations.is_verified = TRUE, the RLS policies and application logic will now allow the organization to use the features associated with its active plan (e.g., the Free Tier limits we defined, or a paid plan if they subscribe).

Regarding handle_new_organization_setup() Trigger (from Migration File 3):

    This trigger, as written, assigns the 'free' plan upon organization creation. This is generally okay.

    The key is that actions like publishing an event or accessing certain features should also check organizations.is_verified = TRUE in addition to checking plan feature limits.

    So, an organization can be on the "Free Tier" but unable to publish events until is_verified is set to true by a platform admin.

Workflow Summary:

    User applies to create an organization.

    organizations record created (is_verified = false).

    handle_new_organization_setup() trigger:

        Creates organization_members for owner.

        Creates organization_subscriptions record, assigning the 'free' plan.

    Organization is in a "pending verification" or "limited" state. They might be able to draft an event, but not publish it.

    Platform Admin reviews and sets organizations.is_verified = TRUE.

    Organization can now fully utilize the features of their subscribed plan (initially the 'free' plan, unless they upgrade).

This setup allows you to seed the plans and their features, and the subsequent handle_new_organization_setup() trigger will correctly associate new (unverified) organizations with the defined generous Free Tier. The actual "activation" of full functionality is then controlled by your manual verification step and application logic checking organizations.is_verified.