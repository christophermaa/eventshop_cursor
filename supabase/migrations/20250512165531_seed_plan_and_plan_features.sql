-- Migration File: Seed Subscription Plans & Features (Corrected)

-- ... (INSERT INTO public.plans ... remains the same) ...

-- 2. Define Features for the Free Plan
INSERT INTO public.plan_features (plan_id, feature_key, feature_value, description)
SELECT
    p.id,
    feat.key,
    feat.value,
    feat.feature_description -- Changed from feat.desc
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
     ) AS feat(key, value, feature_description) -- Changed alias here
WHERE p.slug = 'free';

-- 3. Define Features for the Starter Monthly Plan
INSERT INTO public.plan_features (plan_id, feature_key, feature_value, description)
SELECT
    p.id,
    feat.key,
    feat.value,
    feat.feature_description -- Changed from feat.desc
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
     ) AS feat(key, value, feature_description) -- Changed alias here
WHERE p.slug = 'starter-monthly';

-- 4. Define Features for the Pro Monthly Plan
INSERT INTO public.plan_features (plan_id, feature_key, feature_value, description)
SELECT
    p.id,
    feat.key,
    feat.value,
    feat.feature_description -- Changed from feat.desc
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
     ) AS feat(key, value, feature_description) -- Changed alias here
WHERE p.slug = 'pro-monthly';

-- COMMIT; -- Commit the transaction (if you had BEGIN;)