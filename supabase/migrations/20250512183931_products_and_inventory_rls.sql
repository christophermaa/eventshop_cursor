-- Migration File: RLS Policies - Part 4: Products & Inventory

-- Ensure RLS is enabled on these tables before applying policies:
-- ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.waitlist_entries ENABLE ROW LEVEL SECURITY;

BEGIN; -- Start a transaction for applying multiple policies

--------------------------------------------------------------------------
-- Policies for: public.products
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view active products" ON public.products;
CREATE POLICY "Public can view active products"
ON public.products FOR SELECT
USING (
    is_active = TRUE AND
    (
        -- Product is linked to a published, public event
        (event_id IS NOT NULL AND EXISTS (
            SELECT 1 FROM public.events e
            WHERE e.id = products.event_id AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum
        )) OR
        -- Product is standalone organization merchandise
        (event_id IS NULL AND type = 'merchandise_org'::product_type_enum AND is_standalone = TRUE)
    )
);

DROP POLICY IF EXISTS "Org members can view their organizations products" ON public.products;
CREATE POLICY "Org members can view their organizations products"
ON public.products FOR SELECT -- More permissive SELECT for org members
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]));


DROP POLICY IF EXISTS "Organization members can manage their products" ON public.products;
CREATE POLICY "Organization members can manage their products"
ON public.products FOR ALL -- Consolidating, can be split if needed
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))
WITH CHECK (
    public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]) AND
    -- Ensure product's event_id (if set) also belongs to the same organization
    (event_id IS NULL OR EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = products.event_id AND e.organization_id = products.organization_id
    ))
);
-- For INSERT, also ensure organization_id is one they manage.
-- For UPDATE/DELETE, the USING clause already scopes to their org's products.

DROP POLICY IF EXISTS "Platform super admins can manage all products" ON public.products;
CREATE POLICY "Platform super admins can manage all products"
ON public.products FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.waitlist_entries
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can manage their own waitlist entries" ON public.waitlist_entries;
CREATE POLICY "Users can manage their own waitlist entries"
ON public.waitlist_entries FOR ALL -- Covers SELECT, INSERT, UPDATE (e.g. status to canceled_by_user), DELETE
USING (profile_id = auth.uid())
WITH CHECK (profile_id = auth.uid());

DROP POLICY IF EXISTS "Organization members can view waitlists for their products" ON public.waitlist_entries;
CREATE POLICY "Organization members can view waitlists for their products"
ON public.waitlist_entries FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = waitlist_entries.product_id
        AND public.is_org_member_with_role(p.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
    )
);
-- Note: Logic for notifying/offering spots from waitlist typically handled by backend/service_role due to complexity and potential for batch operations.
-- Org members might need UPDATE permission on status if they manually manage waitlist offers (e.g., to 'notified_available').
-- Consider a more granular UPDATE policy for org members if needed.
DROP POLICY IF EXISTS "Organization members can manage status of their product waitlist entries" ON public.waitlist_entries;
CREATE POLICY "Organization members can manage status of their product waitlist entries"
ON public.waitlist_entries FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = waitlist_entries.product_id
        AND public.is_org_member_with_role(p.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK ( -- Ensure they can only update status for their product waitlists and not other fields like profile_id
    EXISTS (
        SELECT 1 FROM public.products p
        WHERE p.id = waitlist_entries.product_id
        AND public.is_org_member_with_role(p.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
    -- AND (column_name = 'status' OR column_name = 'notes') -- This kind of column check is not standard SQL RLS.
    -- Column-level permissions are separate. The check here confirms the row context.
    -- Application logic should enforce which fields they can update.
);


DROP POLICY IF EXISTS "Platform super admins can manage all waitlist_entries" ON public.waitlist_entries;
CREATE POLICY "Platform super admins can manage all waitlist_entries"
ON public.waitlist_entries FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

COMMIT; -- Commit the transaction