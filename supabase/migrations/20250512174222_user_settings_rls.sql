-- Users can view and manage their own settings.
CREATE POLICY "Users can manage their own settings"
ON public.user_settings FOR ALL -- SELECT, INSERT, UPDATE, DELETE
USING (auth.uid() = profile_id)
WITH CHECK (auth.uid() = profile_id);

-- Platform super admins can manage all user settings (e.g., for support).
CREATE POLICY "Platform super admins can manage all user_settings"
ON public.user_settings FOR ALL
USING (public.is_platform_super_admin())
WITH CHECK (public.is_platform_super_admin());