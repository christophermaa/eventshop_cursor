-- Profiles
DROP TRIGGER IF EXISTS set_profiles_updated_at ON public.profiles;
CREATE TRIGGER set_profiles_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- User Settings
DROP TRIGGER IF EXISTS set_user_settings_updated_at ON public.user_settings;
CREATE TRIGGER set_user_settings_updated_at
BEFORE UPDATE ON public.user_settings
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Organizations
DROP TRIGGER IF EXISTS set_organizations_updated_at ON public.organizations;
CREATE TRIGGER set_organizations_updated_at
BEFORE UPDATE ON public.organizations
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Organization Members
DROP TRIGGER IF EXISTS set_organization_members_updated_at ON public.organization_members;
CREATE TRIGGER set_organization_members_updated_at
BEFORE UPDATE ON public.organization_members
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Plans
DROP TRIGGER IF EXISTS set_plans_updated_at ON public.plans;
CREATE TRIGGER set_plans_updated_at
BEFORE UPDATE ON public.plans
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Plan Features
DROP TRIGGER IF EXISTS set_plan_features_updated_at ON public.plan_features;
CREATE TRIGGER set_plan_features_updated_at
BEFORE UPDATE ON public.plan_features
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Organization Subscriptions
DROP TRIGGER IF EXISTS set_organization_subscriptions_updated_at ON public.organization_subscriptions;
CREATE TRIGGER set_organization_subscriptions_updated_at
BEFORE UPDATE ON public.organization_subscriptions
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Categories
DROP TRIGGER IF EXISTS set_categories_updated_at ON public.categories;
CREATE TRIGGER set_categories_updated_at
BEFORE UPDATE ON public.categories
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Events
DROP TRIGGER IF EXISTS set_events_updated_at ON public.events;
CREATE TRIGGER set_events_updated_at
BEFORE UPDATE ON public.events
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Itinerary Items
DROP TRIGGER IF EXISTS set_itinerary_items_updated_at ON public.itinerary_items;
CREATE TRIGGER set_itinerary_items_updated_at
BEFORE UPDATE ON public.itinerary_items
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Products
DROP TRIGGER IF EXISTS set_products_updated_at ON public.products;
CREATE TRIGGER set_products_updated_at
BEFORE UPDATE ON public.products
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Orders
DROP TRIGGER IF EXISTS set_orders_updated_at ON public.orders;
CREATE TRIGGER set_orders_updated_at
BEFORE UPDATE ON public.orders
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Issued Tickets
DROP TRIGGER IF EXISTS set_issued_tickets_updated_at ON public.issued_tickets;
CREATE TRIGGER set_issued_tickets_updated_at
BEFORE UPDATE ON public.issued_tickets
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Participant Custom Field Definitions
DROP TRIGGER IF EXISTS set_participant_custom_field_definitions_updated_at ON public.participant_custom_field_definitions;
CREATE TRIGGER set_participant_custom_field_definitions_updated_at
BEFORE UPDATE ON public.participant_custom_field_definitions
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Reviews
DROP TRIGGER IF EXISTS set_reviews_updated_at ON public.reviews;
CREATE TRIGGER set_reviews_updated_at
BEFORE UPDATE ON public.reviews
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Promo Codes
DROP TRIGGER IF EXISTS set_promo_codes_updated_at ON public.promo_codes;
CREATE TRIGGER set_promo_codes_updated_at
BEFORE UPDATE ON public.promo_codes
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();

-- Order Groups
DROP TRIGGER IF EXISTS set_order_groups_updated_at ON public.order_groups;
CREATE TRIGGER set_order_groups_updated_at
BEFORE UPDATE ON public.order_groups
FOR EACH ROW EXECUTE FUNCTION public.trigger_set_timestamp();