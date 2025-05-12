CREATE OR REPLACE FUNCTION public.handle_new_profile_create_settings()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.user_settings (profile_id)
  VALUES (NEW.id);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER; -- Or SECURITY INVOKER if RLS on user_settings allows self-insert

COMMENT ON FUNCTION public.handle_new_profile_create_settings() IS 'Creates a default public.user_settings entry for a new profile.';