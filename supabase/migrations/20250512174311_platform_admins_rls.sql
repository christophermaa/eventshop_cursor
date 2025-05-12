-- As defined previously: Deny all direct API access. Managed out-of-band or via highly secured internal functions.
CREATE POLICY "Deny all direct API access to platform_admins"
ON public.platform_admins FOR ALL
USING (false)
WITH CHECK (false);