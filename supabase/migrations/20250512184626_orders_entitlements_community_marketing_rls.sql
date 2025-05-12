-- Migration File: RLS Policies - Parts 5, 6, & 7: Orders, Entitlements, Community & Marketing (Corrected)

-- Ensure RLS is enabled on these tables before applying policies:
-- ALTER TABLE public.order_groups ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.participant_custom_field_definitions ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.participant_custom_field_values ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.issued_tickets ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.saved_items ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.order_discounts ENABLE ROW LEVEL SECURITY;

BEGIN; -- Start a transaction for applying multiple policies

--------------------------------------------------------------------------
-- Part 5: Orders, Payments & Group Bookings RLS
--------------------------------------------------------------------------

-- Policies for: public.order_groups
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Lead bookers can manage their order groups" ON public.order_groups;
CREATE POLICY "Lead bookers can manage their order groups"
ON public.order_groups FOR ALL -- Covers SELECT, INSERT, UPDATE, DELETE
USING (lead_booker_profile_id = auth.uid())
WITH CHECK (lead_booker_profile_id = auth.uid());

DROP POLICY IF EXISTS "Organization members can manage their event order groups" ON public.order_groups;
CREATE POLICY "Organization members can manage their event order groups"
ON public.order_groups FOR ALL -- Covers SELECT, INSERT, UPDATE, DELETE
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]))
WITH CHECK (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]));
-- For INSERT, ensure organization_id and event_id are for their org.

DROP POLICY IF EXISTS "Platform super admins can manage all order_groups" ON public.order_groups;
CREATE POLICY "Platform super admins can manage all order_groups"
ON public.order_groups FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.orders
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view their own orders" ON public.orders;
CREATE POLICY "Users can view their own orders"
ON public.orders FOR SELECT
USING (user_id = auth.uid());

DROP POLICY IF EXISTS "Authenticated users can create orders" ON public.orders;
CREATE POLICY "Authenticated users can create orders"
ON public.orders FOR INSERT
TO authenticated
WITH CHECK (user_id = auth.uid() AND status = 'pending_payment'::entity_status);

DROP POLICY IF EXISTS "Organization members can view their organizations orders" ON public.orders;
CREATE POLICY "Organization members can view their organizations orders"
ON public.orders FOR SELECT
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'finance', 'viewer', 'editor']::TEXT[]));

DROP POLICY IF EXISTS "Organization admins can update certain order fields" ON public.orders;
CREATE POLICY "Organization admins can update certain order fields"
ON public.orders FOR UPDATE
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))
WITH CHECK (
    public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    -- App logic must restrict which columns are updatable by this policy.
);

DROP POLICY IF EXISTS "Platform super admins can manage all orders" ON public.orders;
CREATE POLICY "Platform super admins can manage all orders"
ON public.orders FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.order_items
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view their own order items" ON public.order_items;
CREATE POLICY "Users can view their own order items"
ON public.order_items FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.orders o
        WHERE o.id = order_items.order_id AND o.user_id = auth.uid()
    )
);

DROP POLICY IF EXISTS "Organization members can view their organizations order items" ON public.order_items;
CREATE POLICY "Organization members can view their organizations order items"
ON public.order_items FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.orders o
        WHERE o.id = order_items.order_id
        AND public.is_org_member_with_role(o.organization_id, ARRAY['owner', 'admin', 'finance', 'viewer', 'editor']::TEXT[])
    )
);

-- INSERT/UPDATE/DELETE of order_items typically handled by backend logic during order creation/modification
-- (via service_role or implicitly by RLS on `orders` table if a user can create their own order).
-- These default restrictive policies ensure no direct manipulation unless allowed by a more specific policy.
DROP POLICY IF EXISTS "Restrict direct insert of order_items" ON public.order_items;
CREATE POLICY "Restrict direct insert of order_items"
ON public.order_items FOR INSERT
WITH CHECK (false);

DROP POLICY IF EXISTS "Restrict direct update of order_items" ON public.order_items;
CREATE POLICY "Restrict direct update of order_items"
ON public.order_items FOR UPDATE
USING (false); -- No one can update directly via this policy

DROP POLICY IF EXISTS "Restrict direct delete of order_items" ON public.order_items;
CREATE POLICY "Restrict direct delete of order_items"
ON public.order_items FOR DELETE
USING (false); -- No one can delete directly via this policy

-- Allow platform admins full access (overrides the restrictive ones for their role)
DROP POLICY IF EXISTS "Platform super admins can manage order_items" ON public.order_items;
CREATE POLICY "Platform super admins can manage order_items"
ON public.order_items FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());


--------------------------------------------------------------------------
-- Part 6: Entitlements & Participant Custom Fields RLS
--------------------------------------------------------------------------

-- Policies for: public.participant_custom_field_definitions
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Organization members can manage their custom field definitions" ON public.participant_custom_field_definitions;
CREATE POLICY "Organization members can manage their custom field definitions"
ON public.participant_custom_field_definitions FOR ALL -- Covers CRUD
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))
WITH CHECK (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]));

DROP POLICY IF EXISTS "Authenticated users can view applicable custom field definitions" ON public.participant_custom_field_definitions;
CREATE POLICY "Authenticated users can view applicable custom field definitions"
ON public.participant_custom_field_definitions FOR SELECT
TO authenticated
USING (
    is_active = TRUE AND (
        event_id IS NULL OR -- Org-wide or product-specific not tied to an event
        EXISTS ( -- Linked to a public, published event
            SELECT 1 FROM public.events e
            WHERE e.id = participant_custom_field_definitions.event_id
            AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum
        )
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all custom field definitions" ON public.participant_custom_field_definitions;
CREATE POLICY "Platform super admins can manage all custom field definitions"
ON public.participant_custom_field_definitions FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.participant_custom_field_values
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can manage their own custom field values" ON public.participant_custom_field_values;
CREATE POLICY "Users can manage their own custom field values"
ON public.participant_custom_field_values FOR ALL -- Covers CRUD
USING (profile_id = auth.uid()) -- User who submitted or is owner of the data
WITH CHECK (profile_id = auth.uid());

DROP POLICY IF EXISTS "Organization members can view participant data for their events" ON public.participant_custom_field_values;
CREATE POLICY "Organization members can view participant data for their events"
ON public.participant_custom_field_values FOR SELECT
USING (
    EXISTS ( -- Check based on order_item_id link
        SELECT 1 FROM public.order_items oi
        JOIN public.orders o ON oi.order_id = o.id
        WHERE oi.id = participant_custom_field_values.order_item_id
        AND public.is_org_member_with_role(o.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
    ) OR EXISTS ( -- Check based on issued_ticket_id link
        SELECT 1 FROM public.issued_tickets it
        JOIN public.events e ON it.event_id = e.id
        WHERE it.id = participant_custom_field_values.issued_ticket_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
    )
);
-- Org members typically should not INSERT or UPDATE participant_custom_field_values directly for users, only view.

DROP POLICY IF EXISTS "Platform super admins can manage all custom field values" ON public.participant_custom_field_values;
CREATE POLICY "Platform super admins can manage all custom field values"
ON public.participant_custom_field_values FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.issued_tickets
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view their own issued tickets" ON public.issued_tickets;
CREATE POLICY "Users can view their own issued tickets"
ON public.issued_tickets FOR SELECT
USING (user_id = auth.uid());

DROP POLICY IF EXISTS "Organization members can view tickets for their events" ON public.issued_tickets;
CREATE POLICY "Organization members can view tickets for their events"
ON public.issued_tickets FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = issued_tickets.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'viewer', 'finance', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Organization event staff can verify (check-in) tickets" ON public.issued_tickets;
CREATE POLICY "Organization event staff can verify (check-in) tickets"
ON public.issued_tickets FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = issued_tickets.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = issued_tickets.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Restrict direct user insert of tickets" ON public.issued_tickets;
CREATE POLICY "Restrict direct user insert of tickets"
ON public.issued_tickets FOR INSERT
WITH CHECK (false);

DROP POLICY IF EXISTS "Restrict direct user delete of tickets" ON public.issued_tickets;
CREATE POLICY "Restrict direct user delete of tickets"
ON public.issued_tickets FOR DELETE
USING (false); -- Deletion/voiding is a privileged operation

DROP POLICY IF EXISTS "Platform super admins can manage all issued_tickets" ON public.issued_tickets;
CREATE POLICY "Platform super admins can manage all issued_tickets"
ON public.issued_tickets FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());


--------------------------------------------------------------------------
-- Part 7: Community & Marketing RLS
--------------------------------------------------------------------------

-- Policies for: public.reviews
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Authenticated users can create reviews" ON public.reviews;
CREATE POLICY "Authenticated users can create reviews"
ON public.reviews FOR INSERT
TO authenticated
WITH CHECK (profile_id = auth.uid() AND status = 'pending_approval'::entity_status);

DROP POLICY IF EXISTS "Users can manage their own pending reviews" ON public.reviews;
CREATE POLICY "Users can manage their own pending reviews"
ON public.reviews FOR UPDATE -- Only allow update if it's theirs AND still pending
USING (profile_id = auth.uid() AND status = 'pending_approval'::entity_status)
WITH CHECK (profile_id = auth.uid());
-- For DELETE of their own pending review:
DROP POLICY IF EXISTS "Users can delete their own pending reviews" ON public.reviews;
CREATE POLICY "Users can delete their own pending reviews"
ON public.reviews FOR DELETE
USING (profile_id = auth.uid() AND status = 'pending_approval'::entity_status);


DROP POLICY IF EXISTS "Public can view approved reviews" ON public.reviews;
CREATE POLICY "Public can view approved reviews"
ON public.reviews FOR SELECT
USING (status = 'approved'::entity_status);

DROP POLICY IF EXISTS "Organization members can view reviews for their entities" ON public.reviews;
CREATE POLICY "Organization members can view reviews for their entities"
ON public.reviews FOR SELECT
USING (
    (entity_type = 'event'::review_entity_type_enum AND EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = reviews.entity_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
    )) OR
    (entity_type = 'organization'::review_entity_type_enum AND public.is_org_member_with_role(reviews.entity_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]))
);

DROP POLICY IF EXISTS "Organization admins can moderate reviews for their entities" ON public.reviews;
CREATE POLICY "Organization admins can moderate reviews for their entities"
ON public.reviews FOR UPDATE
USING (
    (entity_type = 'event'::review_entity_type_enum AND EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = reviews.entity_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin']::TEXT[])
    )) OR
    (entity_type = 'organization'::review_entity_type_enum AND public.is_org_member_with_role(reviews.entity_id, ARRAY['owner', 'admin']::TEXT[]))
)
WITH CHECK (
    (entity_type = 'event'::review_entity_type_enum AND EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = reviews.entity_id AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin']::TEXT[])
    )) OR
    (entity_type = 'organization'::review_entity_type_enum AND public.is_org_member_with_role(reviews.entity_id, ARRAY['owner', 'admin']::TEXT[]))
);

DROP POLICY IF EXISTS "Platform super admins can manage all reviews" ON public.reviews;
CREATE POLICY "Platform super admins can manage all reviews"
ON public.reviews FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.saved_items
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can manage their own saved items" ON public.saved_items;
CREATE POLICY "Users can manage their own saved items"
ON public.saved_items FOR ALL
USING (profile_id = auth.uid())
WITH CHECK (profile_id = auth.uid());

DROP POLICY IF EXISTS "Platform super admins can view all saved_items" ON public.saved_items;
CREATE POLICY "Platform super admins can view all saved_items"
ON public.saved_items FOR SELECT
USING (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.promo_codes
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Organization members can manage their promo codes" ON public.promo_codes;
CREATE POLICY "Organization members can manage their promo codes"
ON public.promo_codes FOR ALL
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'finance']::TEXT[]))
WITH CHECK (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'finance']::TEXT[]));

DROP POLICY IF EXISTS "Restrict public select on promo_codes" ON public.promo_codes;
CREATE POLICY "Restrict public select on promo_codes"
ON public.promo_codes FOR SELECT
USING (public.is_platform_super_admin());

DROP POLICY IF EXISTS "Platform super admins can manage all promo_codes" ON public.promo_codes;
CREATE POLICY "Platform super admins can manage all promo_codes"
ON public.promo_codes FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.order_discounts
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view discounts on their own orders" ON public.order_discounts;
CREATE POLICY "Users can view discounts on their own orders"
ON public.order_discounts FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.orders o
        WHERE o.id = order_discounts.order_id AND o.user_id = auth.uid()
    )
);

DROP POLICY IF EXISTS "Organization members can view discounts on their orders" ON public.order_discounts;
CREATE POLICY "Organization members can view discounts on their orders"
ON public.order_discounts FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.orders o
        JOIN public.promo_codes pc ON order_discounts.promo_code_id = pc.id
        WHERE o.id = order_discounts.order_id AND o.organization_id = pc.organization_id
        AND public.is_org_member_with_role(o.organization_id, ARRAY['owner', 'admin', 'finance', 'viewer', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Restrict direct insert of order_discounts" ON public.order_discounts;
CREATE POLICY "Restrict direct insert of order_discounts"
ON public.order_discounts FOR INSERT
WITH CHECK (false);

DROP POLICY IF EXISTS "Restrict direct update of order_discounts" ON public.order_discounts;
CREATE POLICY "Restrict direct update of order_discounts"
ON public.order_discounts FOR UPDATE
USING (false);

DROP POLICY IF EXISTS "Restrict direct delete of order_discounts" ON public.order_discounts;
CREATE POLICY "Restrict direct delete of order_discounts"
ON public.order_discounts FOR DELETE
USING (false);

DROP POLICY IF EXISTS "Platform super admins can manage all order_discounts" ON public.order_discounts;
CREATE POLICY "Platform super admins can manage all order_discounts"
ON public.order_discounts FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

COMMIT; -- Commit the transaction