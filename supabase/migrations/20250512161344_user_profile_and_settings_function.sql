CREATE OR REPLACE FUNCTION public.handle_new_user_setup()
RETURNS TRIGGER AS $$
DECLARE
  profile_id_exists UUID;
BEGIN
  -- Check if a profile already exists for this auth.users.id to prevent errors if trigger runs multiple times or for existing users
  SELECT id INTO profile_id_exists FROM public.profiles WHERE id = NEW.id;

  IF profile_id_exists IS NULL THEN
    -- Insert into public.profiles, copying relevant data from auth.users
    -- Ensure email from auth.users is used as it's the source of truth for authentication
    INSERT INTO public.profiles (id, email, created_at, updated_at, last_login_at)
    VALUES (NEW.id, NEW.email, NEW.created_at, NEW.updated_at, NEW.last_sign_in_at);
    -- The user_settings trigger (defined next) will fire AFTER this insert.
  ELSE
    -- Optionally, update last_login_at if the profile exists but this trigger runs on user update too
    -- For an AFTER INSERT trigger on auth.users, this branch is less likely to be hit unless there's a manual insert.
    UPDATE public.profiles SET last_login_at = NEW.last_sign_in_at, updated_at = NOW() WHERE id = NEW.id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION public.handle_new_user_setup() IS 'Creates a public.profiles entry for a new user in auth.users.';