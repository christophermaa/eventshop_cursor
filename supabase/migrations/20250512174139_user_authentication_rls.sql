-- Users can view their own profile.
CREATE POLICY "Users can view their own profile"
ON public.profiles FOR SELECT
USING (auth.uid() = id);

-- Users can update their own profile (specific columns might be further restricted by application logic/triggers).
CREATE POLICY "Users can update their own profile"
ON public.profiles FOR UPDATE
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- Disallow direct deletion of profiles by users via API (handle via a "request deletion" flow).
CREATE POLICY "Disallow direct profile deletion by users"
ON public.profiles FOR DELETE
USING (public.is_platform_super_admin()); -- Only platform super admins (via backend function) can delete profiles

-- Platform super admins (via backend functions using service_role or calling is_platform_super_admin) can manage all profiles.
-- This is often handled by disabling RLS for service_role or specific functions.
-- If direct RLS policy for super admin is needed:
CREATE POLICY "Platform super admins can manage all profiles"
ON public.profiles FOR ALL -- SELECT, INSERT, UPDATE, DELETE
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());