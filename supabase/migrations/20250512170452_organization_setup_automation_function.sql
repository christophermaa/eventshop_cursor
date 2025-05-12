CREATE OR REPLACE FUNCTION public.handle_new_organization_setup()
RETURNS TRIGGER AS $$
DECLARE
  default_plan_id UUID;
  v_stripe_customer_id TEXT;
BEGIN
  -- 1. Create the 'owner' role for the organization creator
  -- Check if member already exists to make trigger idempotent (though AFTER INSERT makes it less likely to be an issue)
  IF NOT EXISTS (SELECT 1 FROM public.organization_members WHERE organization_id = NEW.id AND profile_id = NEW.owner_profile_id) THEN
    INSERT INTO public.organization_members (organization_id, profile_id, role, status, joined_at)
    VALUES (NEW.id, NEW.owner_profile_id, 'owner'::organization_role, 'active'::entity_status, NOW());
    RAISE LOG 'Owner member created for organization_id: %', NEW.id;
  END IF;

  -- 2. Assign a default "Free" plan
  -- It's assumed the organization's stripe_customer_id might be created by application logic
  -- *before* or in the same transaction that creates the organization, or updated shortly after.
  -- If NEW.stripe_customer_id is NULL here, the subscription might need to be created/updated later
  -- once the Stripe Customer ID is available.
  v_stripe_customer_id := NEW.stripe_customer_id;

  IF v_stripe_customer_id IS NULL THEN
    RAISE WARNING 'Stripe Customer ID is NULL for new organization % during default subscription setup. Subscription might need manual linking or update.', NEW.id;
    -- Decide: either don't create subscription, or create it with a placeholder/pending status
    -- For now, we'll proceed assuming it might be set, or a free plan doesn't strictly need it for DB record.
  END IF;

  -- Check if a subscription already exists for this organization
  IF NOT EXISTS (SELECT 1 FROM public.organization_subscriptions WHERE organization_id = NEW.id) THEN
    SELECT id INTO default_plan_id FROM public.plans WHERE slug = 'free' AND is_active = TRUE LIMIT 1;

    IF default_plan_id IS NOT NULL THEN
      INSERT INTO public.organization_subscriptions (
          organization_id,
          plan_id,
          stripe_customer_id, -- Will be NULL if v_stripe_customer_id was NULL
          status,
          current_period_start,
          current_period_end -- For a truly free plan, end might be NULL or very far in future
      )
      VALUES (
          NEW.id,
          default_plan_id,
          v_stripe_customer_id,
          'active'::entity_status, -- Or 'trialing' if free plan transitions
          NOW(),
          NULL -- Perpetual free plan
      );
      RAISE LOG 'Default free subscription assigned to organization_id: %', NEW.id;
    ELSE
      RAISE WARNING 'Default "free" plan not found or inactive for new organization % setup.', NEW.id;
    END IF;
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- This function likely runs fine as SECURITY INVOKER if the user creating the organization
-- (the owner) has RLS permissions to insert into organization_members and organization_subscriptions
-- for their own new organization. If RLS is tighter, SECURITY DEFINER might be considered
-- but it's generally better if application logic handles this with elevated privileges temporarily.

COMMENT ON FUNCTION public.handle_new_organization_setup() IS 'Sets up initial owner member and default "free" subscription for a new organization.';