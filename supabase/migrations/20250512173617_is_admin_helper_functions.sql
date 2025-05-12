-- Helper function to check if the current user is a platform super admin
-- This function needs to read the 'platform_admins' table, which has very restrictive RLS.
CREATE OR REPLACE FUNCTION public.is_platform_super_admin()
RETURNS BOOLEAN AS $$
DECLARE
  is_admin BOOLEAN;
BEGIN
  IF session_user = 'authenticator' THEN -- Check if called within a Supabase auth context
    SELECT EXISTS (
      SELECT 1 FROM public.platform_admins pa WHERE pa.profile_id = auth.uid()
    ) INTO is_admin;
    RETURN COALESCE(is_admin, FALSE);
  ELSE
    RETURN FALSE; -- Not an authenticated Supabase user
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;
-- STABLE: Indicates the function cannot modify the database and always
-- returns the same results for the same argument values within a single transaction.
COMMENT ON FUNCTION public.is_platform_super_admin() IS 'Checks if the currently authenticated user is a platform super admin. SECURITY DEFINER.';

-- Helper function to get the role of the current user for a specific organization
CREATE OR REPLACE FUNCTION public.get_my_organization_role(org_id UUID)
RETURNS TEXT AS $$
DECLARE
  user_role TEXT;
BEGIN
  IF session_user = 'authenticator' THEN
    SELECT om.role INTO user_role
    FROM public.organization_members om
    WHERE om.organization_id = org_id AND om.profile_id = auth.uid() AND om.status = 'active'::entity_status;
    RETURN user_role; -- Will be NULL if not a member or not active
  ELSE
    RETURN NULL;
  END IF;
END;
$$ LANGUAGE plpgsql STABLE; -- SECURITY INVOKER is fine if RLS on organization_members allows users to see their own active memberships.
                           -- If RLS on organization_members is more restrictive, this might need SECURITY DEFINER.
                           -- For now, assuming RLS on org_members allows self-select of active roles.
COMMENT ON FUNCTION public.get_my_organization_role(UUID) IS 'Returns the role of the current authenticated user for a given organization, or NULL if not an active member.';

-- Helper function to check if the current user is an active member of a specific organization with at least a certain role
-- Example roles in order of privilege: 'viewer', 'editor', 'finance', 'admin', 'owner'
CREATE OR REPLACE FUNCTION public.is_org_member_with_role(
    p_organization_id UUID,
    p_required_roles TEXT[] -- Array of roles that satisfy the check e.g. ARRAY['admin', 'owner']
)
RETURNS BOOLEAN AS $$
DECLARE
  member_role TEXT;
BEGIN
  member_role := public.get_my_organization_role(p_organization_id);
  IF member_role IS NULL THEN
    RETURN FALSE;
  END IF;
  RETURN member_role = ANY(p_required_roles);
END;
$$ LANGUAGE plpgsql STABLE;
COMMENT ON FUNCTION public.is_org_member_with_role(UUID, TEXT[]) IS 'Checks if the current user is an active member of the organization with one of the specified roles.';