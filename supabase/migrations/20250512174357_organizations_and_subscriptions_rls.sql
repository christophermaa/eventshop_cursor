-- Migration File: RLS Policies - Part 2: Organizations & Subscriptions

-- Ensure RLS is enabled on these tables before applying policies:
-- ALTER TABLE public.organizations ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.organization_members ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.followed_organizations ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.plans ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.plan_features ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.organization_subscriptions ENABLE ROW LEVEL SECURITY;

BEGIN; -- Start a transaction for applying multiple policies

-- Policies for: public.organizations
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Authenticated users can view verified organizations" ON public.organizations;
CREATE POLICY "Authenticated users can view verified organizations"
ON public.organizations FOR SELECT
TO authenticated
USING (is_verified = TRUE);

DROP POLICY IF EXISTS "Organization members can view their own organization details" ON public.organizations;
CREATE POLICY "Organization members can view their own organization details"
ON public.organizations FOR SELECT
USING (public.is_org_member_with_role(id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]));

DROP POLICY IF EXISTS "Organization owners/admins can update their organization" ON public.organizations;
CREATE POLICY "Organization owners/admins can update their organization"
ON public.organizations FOR UPDATE
USING (public.is_org_member_with_role(id, ARRAY['owner', 'admin']::TEXT[]))
WITH CHECK (public.is_org_member_with_role(id, ARRAY['owner', 'admin']::TEXT[]));

DROP POLICY IF EXISTS "Authenticated users can create organizations for themselves" ON public.organizations;
CREATE POLICY "Authenticated users can create organizations for themselves"
ON public.organizations FOR INSERT
TO authenticated
WITH CHECK (owner_profile_id = auth.uid());

DROP POLICY IF EXISTS "Platform super admins can delete organizations" ON public.organizations;
CREATE POLICY "Platform super admins can delete organizations"
ON public.organizations FOR DELETE
USING (public.is_platform_super_admin());

DROP POLICY IF EXISTS "Platform super admins can manage all organizations" ON public.organizations;
CREATE POLICY "Platform super admins can manage all organizations"
ON public.organizations FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.organization_members
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view their own organization memberships" ON public.organization_members;
CREATE POLICY "Users can view their own organization memberships"
ON public.organization_members FOR SELECT
USING (profile_id = auth.uid());

DROP POLICY IF EXISTS "Organization owners/admins can manage members of their organization" ON public.organization_members;
CREATE POLICY "Organization owners/admins can manage members of their organization"
ON public.organization_members FOR ALL -- Covers INSERT, SELECT (for their org), UPDATE, DELETE
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin']::TEXT[]))
WITH CHECK (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin']::TEXT[]));

DROP POLICY IF EXISTS "Platform super admins can manage all organization_members" ON public.organization_members;
CREATE POLICY "Platform super admins can manage all organization_members"
ON public.organization_members FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.followed_organizations
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can manage their own followed organizations" ON public.followed_organizations;
CREATE POLICY "Users can manage their own followed organizations"
ON public.followed_organizations FOR ALL
USING (profile_id = auth.uid())
WITH CHECK (profile_id = auth.uid());

DROP POLICY IF EXISTS "Platform super admins can view all followed_organizations" ON public.followed_organizations;
CREATE POLICY "Platform super admins can view all followed_organizations"
ON public.followed_organizations FOR SELECT
USING (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.plans
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view active and public plans" ON public.plans;
CREATE POLICY "Public can view active and public plans"
ON public.plans FOR SELECT
USING (is_active = TRUE AND is_public = TRUE);

DROP POLICY IF EXISTS "Platform super admins can manage plans" ON public.plans;
CREATE POLICY "Platform super admins can manage plans"
ON public.plans FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.plan_features
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view features of active and public plans" ON public.plan_features;
CREATE POLICY "Public can view features of active and public plans"
ON public.plan_features FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.plans p
        WHERE p.id = plan_features.plan_id AND p.is_active = TRUE AND p.is_public = TRUE
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage plan_features" ON public.plan_features;
CREATE POLICY "Platform super admins can manage plan_features"
ON public.plan_features FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.organization_subscriptions
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Organization owners/admins can view their subscription" ON public.organization_subscriptions;
CREATE POLICY "Organization owners/admins can view their subscription"
ON public.organization_subscriptions FOR SELECT
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'finance']::TEXT[]));

-- Inserts are handled by a trigger (for default free plan) or by secure backend processes (for paid plans/changes).
-- This policy prevents direct, arbitrary inserts by regular authenticated users via the API.
DROP POLICY IF EXISTS "Restrict direct user inserts into subscriptions" ON public.organization_subscriptions;
CREATE POLICY "Restrict direct user inserts into subscriptions"
ON public.organization_subscriptions FOR INSERT
WITH CHECK (false); -- Deny direct inserts unless a more specific permissive policy exists or service_role is used.

-- Updates are primarily handled by secure backend processes (e.g., Stripe webhooks using service_role).
-- This policy allows platform admins to make manual corrections if necessary.
DROP POLICY IF EXISTS "Platform super admins can update subscriptions" ON public.organization_subscriptions;
CREATE POLICY "Platform super admins can update subscriptions"
ON public.organization_subscriptions FOR UPDATE
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

-- Deletion of subscriptions is highly restricted.
DROP POLICY IF EXISTS "Platform super admins can delete subscriptions" ON public.organization_subscriptions;
CREATE POLICY "Platform super admins can delete subscriptions"
ON public.organization_subscriptions FOR DELETE
USING (public.is_platform_super_admin());

-- Platform super admins can select all subscriptions for oversight.
DROP POLICY IF EXISTS "Platform super admins can select all organization_subscriptions" ON public.organization_subscriptions;
CREATE POLICY "Platform super admins can select all organization_subscriptions"
ON public.organization_subscriptions FOR SELECT
USING (public.is_platform_super_admin());

COMMIT; -- Commit the transaction