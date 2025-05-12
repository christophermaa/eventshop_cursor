# Migration: Add Onboarding, Consent & Stripe Connect Preparation Fields

**Version:** 2.2.1
**Date:** [Current Date]

## Introduction

This migration adds necessary columns to existing tables (`profiles`, `organizations`, `orders`, `products`) to support:
1.  Tracking user onboarding completion and consent (Terms & Privacy).
2.  Storing fields required for future Stripe Connect integration (linking organizations to Stripe accounts).
3.  Refining order table fields for better Stripe data tracking.

---

## SQL Migration Script

```sql
-- Add Onboarding and Consent fields to 'profiles' table
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS onboarding_completed BOOLEAN DEFAULT FALSE NOT NULL,
  ADD COLUMN IF NOT EXISTS terms_accepted_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS privacy_policy_accepted_at TIMESTAMPTZ;

COMMENT ON COLUMN public.profiles.onboarding_completed IS 'Flag indicating if the user has completed the mandatory onboarding flow.';
COMMENT ON COLUMN public.profiles.terms_accepted_at IS 'Timestamp when the user explicitly accepted the Terms of Service.';
COMMENT ON COLUMN public.profiles.privacy_policy_accepted_at IS 'Timestamp when the user explicitly accepted the Privacy Policy.';

-- Add Stripe Connect Account ID field to 'organizations' table
ALTER TABLE public.organizations
  ADD COLUMN IF NOT EXISTS stripe_account_id TEXT UNIQUE,
  ADD COLUMN IF NOT EXISTS stripe_account_status TEXT CHECK (stripe_account_status IN ('pending', 'verified', 'restricted', 'disabled')); -- Example statuses

COMMENT ON COLUMN public.organizations.stripe_account_id IS 'The Stripe Connected Account ID (acct_...) for this organization, used for Stripe Connect payouts.';
COMMENT ON COLUMN public.organizations.stripe_account_status IS 'The status of the linked Stripe Connected Account (mirrored or managed).';

-- Refine 'orders' table for better Stripe data tracking (ensure these exist and types are correct)
-- Note: Some of these might exist from v2.2 schema, this ensures they are present.
ALTER TABLE public.orders
  ADD COLUMN IF NOT EXISTS stripe_customer_id TEXT, -- Customer ID used for this specific order/payment intent
  ADD COLUMN IF NOT EXISTS application_fee_amount_cents INTEGER; -- For Stripe Connect: platform fee collected

-- Add constraints if not already present (assuming stripe_payment_intent_id was added previously)
ALTER TABLE public.orders
  ADD CONSTRAINT orders_stripe_payment_intent_id_key UNIQUE (stripe_payment_intent_id);

COMMENT ON COLUMN public.orders.stripe_customer_id IS 'Stripe Customer ID associated with the payment method used for this order.';
COMMENT ON COLUMN public.orders.application_fee_amount_cents IS 'For Stripe Connect: The platform fee collected on this order (relevant for Destination Charges/SCT).';

-- Add Organization link to 'products' table (ensure it exists and is NOT NULL)
-- This was likely in the v2.2 schema definition, but double-check and enforce NOT NULL
ALTER TABLE public.products
  ALTER COLUMN organization_id SET NOT NULL;

COMMENT ON COLUMN public.products.organization_id IS 'Ensures every product belongs to an organization.';

-- Optional: Add field to track which Product Type triggered Tax calculation (if using Stripe Tax)
-- ALTER TABLE public.products
--   ADD COLUMN IF NOT EXISTS stripe_tax_code TEXT; -- References Stripe's Tax Codes
-- COMMENT ON COLUMN public.products.stripe_tax_code IS 'Optional: Stripe Tax Code ID for automated tax calculation.';

-- Optional: Add field to track fulfillment status more granularly for products
-- ALTER TABLE public.order_items
--   ADD COLUMN IF NOT EXISTS fulfillment_status TEXT DEFAULT 'pending' NOT NULL CHECK (fulfillment_status IN ('pending', 'fulfilled', 'shipped', 'delivered', 'canceled'));
-- COMMENT ON COLUMN public.order_items.fulfillment_status IS 'Tracks fulfillment specifically for this line item (useful for merchandise).';


-- Note: No changes needed for issued_tickets based on these specific considerations,
-- as its link is primarily through order_items -> products -> organization.