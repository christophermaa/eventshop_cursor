-- Migration File: RLS Policies - Part 3: Event Core & Content

-- Ensure RLS is enabled on these tables before applying policies:
-- ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.tags ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.event_categories ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.event_tags ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.trip_details ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.concert_details ENABLE ROW LEVEL SECURITY;
-- ... (add any other event-specific detail tables here, e.g., workshop_details)
-- ALTER TABLE public.itinerary_items ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE public.event_images ENABLE ROW LEVEL SECURITY;

BEGIN; -- Start a transaction for applying multiple policies

--------------------------------------------------------------------------
-- Policies for: public.categories
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view categories" ON public.categories;
CREATE POLICY "Public can view categories"
ON public.categories FOR SELECT
USING (TRUE); -- Assuming all categories are publicly browsable

DROP POLICY IF EXISTS "Platform super admins can manage categories" ON public.categories;
CREATE POLICY "Platform super admins can manage categories"
ON public.categories FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.tags
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view tags" ON public.tags;
CREATE POLICY "Public can view tags"
ON public.tags FOR SELECT
USING (TRUE); -- Assuming all tags are publicly browsable

DROP POLICY IF EXISTS "Platform super admins can manage tags" ON public.tags;
CREATE POLICY "Platform super admins can manage tags"
ON public.tags FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.events
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view published and public events" ON public.events;
CREATE POLICY "Public can view published and public events"
ON public.events FOR SELECT
USING (status = 'published'::entity_status AND visibility = 'public'::visibility_enum);

DROP POLICY IF EXISTS "Organization members can view their organizations events" ON public.events;
CREATE POLICY "Organization members can view their organizations events"
ON public.events FOR SELECT -- More permissive SELECT for org members to see drafts, private, etc.
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]));

DROP POLICY IF EXISTS "Organization members can create events" ON public.events;
CREATE POLICY "Organization members can create events"
ON public.events FOR INSERT
WITH CHECK (
    public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    AND created_by_profile_id = auth.uid() -- Creator must be the current user
    -- Add checks against organization's plan features (e.g., max_active_events) in backend API logic
);

DROP POLICY IF EXISTS "Organization members can update their events" ON public.events;
CREATE POLICY "Organization members can update their events"
ON public.events FOR UPDATE
USING (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]))
WITH CHECK (public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[]));

DROP POLICY IF EXISTS "Organization members can delete their draft/canceled events" ON public.events;
CREATE POLICY "Organization members can delete their draft/canceled events"
ON public.events FOR DELETE
USING (
    public.is_org_member_with_role(organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    AND status IN ('draft'::entity_status, 'canceled'::entity_status) -- Or more restrictive (only owner/admin for delete)
);
-- Deletion of published/completed events might be more restricted or an archive flow.

DROP POLICY IF EXISTS "Platform super admins can manage all events" ON public.events;
CREATE POLICY "Platform super admins can manage all events"
ON public.events FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.event_categories (Junction Table)
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view event_categories of public events" ON public.event_categories;
CREATE POLICY "Public can view event_categories of public events"
ON public.event_categories FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = event_categories.event_id AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum
    )
);

DROP POLICY IF EXISTS "Org event editors can manage event_categories" ON public.event_categories;
CREATE POLICY "Org event editors can manage event_categories"
ON public.event_categories FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = event_categories.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = event_categories.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all event_categories" ON public.event_categories;
CREATE POLICY "Platform super admins can manage all event_categories"
ON public.event_categories FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());


--------------------------------------------------------------------------
-- Policies for: public.event_tags (Junction Table)
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Public can view event_tags of public events" ON public.event_tags;
CREATE POLICY "Public can view event_tags of public events"
ON public.event_tags FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = event_tags.event_id AND e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum
    )
);

DROP POLICY IF EXISTS "Org event editors can manage event_tags" ON public.event_tags;
CREATE POLICY "Org event editors can manage event_tags"
ON public.event_tags FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = event_tags.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e
        WHERE e.id = event_tags.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all event_tags" ON public.event_tags;
CREATE POLICY "Platform super admins can manage all event_tags"
ON public.event_tags FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.trip_details
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view trip_details of accessible events" ON public.trip_details;
CREATE POLICY "Users can view trip_details of accessible events"
ON public.trip_details FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = trip_details.event_id
        AND (
            (e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum) -- Publicly visible
            OR public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[]) -- Org member
            OR public.is_platform_super_admin() -- Platform admin
            -- Add a check if the user has bought a ticket to this event, if private events should show details to ticket holders
            OR EXISTS (SELECT 1 FROM public.issued_tickets it WHERE it.event_id = e.id AND it.user_id = auth.uid())
        )
    )
);

DROP POLICY IF EXISTS "Org event editors can manage trip_details of their events" ON public.trip_details;
CREATE POLICY "Org event editors can manage trip_details of their events"
ON public.trip_details FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = trip_details.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = trip_details.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all trip_details" ON public.trip_details;
CREATE POLICY "Platform super admins can manage all trip_details"
ON public.trip_details FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.concert_details
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view concert_details of accessible events" ON public.concert_details;
CREATE POLICY "Users can view concert_details of accessible events"
ON public.concert_details FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = concert_details.event_id
        AND (
            (e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum)
            OR public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
            OR public.is_platform_super_admin()
            OR EXISTS (SELECT 1 FROM public.issued_tickets it WHERE it.event_id = e.id AND it.user_id = auth.uid())
        )
    )
);

DROP POLICY IF EXISTS "Org event editors can manage concert_details of their events" ON public.concert_details;
CREATE POLICY "Org event editors can manage concert_details of their events"
ON public.concert_details FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = concert_details.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = concert_details.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all concert_details" ON public.concert_details;
CREATE POLICY "Platform super admins can manage all concert_details"
ON public.concert_details FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.itinerary_items
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view itinerary_items of accessible events" ON public.itinerary_items;
CREATE POLICY "Users can view itinerary_items of accessible events"
ON public.itinerary_items FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = itinerary_items.event_id
        AND (
            (e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum)
            OR public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
            OR public.is_platform_super_admin()
            OR EXISTS (SELECT 1 FROM public.issued_tickets it WHERE it.event_id = e.id AND it.user_id = auth.uid())
        )
    )
);

DROP POLICY IF EXISTS "Org event editors can manage itinerary_items of their events" ON public.itinerary_items;
CREATE POLICY "Org event editors can manage itinerary_items of their events"
ON public.itinerary_items FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = itinerary_items.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = itinerary_items.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all itinerary_items" ON public.itinerary_items;
CREATE POLICY "Platform super admins can manage all itinerary_items"
ON public.itinerary_items FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

--------------------------------------------------------------------------
-- Policies for: public.event_images
--------------------------------------------------------------------------
DROP POLICY IF EXISTS "Users can view event_images of accessible events" ON public.event_images;
CREATE POLICY "Users can view event_images of accessible events"
ON public.event_images FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = event_images.event_id
        AND (
            (e.status = 'published'::entity_status AND e.visibility = 'public'::visibility_enum)
            OR public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor', 'viewer', 'finance']::TEXT[])
            OR public.is_platform_super_admin()
            OR EXISTS (SELECT 1 FROM public.issued_tickets it WHERE it.event_id = e.id AND it.user_id = auth.uid())
        )
    )
);

DROP POLICY IF EXISTS "Org event editors can manage event_images of their events" ON public.event_images;
CREATE POLICY "Org event editors can manage event_images of their events"
ON public.event_images FOR ALL
USING (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = event_images.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.events e WHERE e.id = event_images.event_id
        AND public.is_org_member_with_role(e.organization_id, ARRAY['owner', 'admin', 'editor']::TEXT[])
    )
);

DROP POLICY IF EXISTS "Platform super admins can manage all event_images" ON public.event_images;
CREATE POLICY "Platform super admins can manage all event_images"
ON public.event_images FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());

COMMIT; -- Commit the transaction