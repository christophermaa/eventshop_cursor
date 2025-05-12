DROP TRIGGER IF EXISTS on_profile_created_create_user_settings ON public.profiles;
CREATE TRIGGER on_profile_created_create_user_settings
  AFTER INSERT ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_profile_create_settings();

COMMENT ON TRIGGER on_profile_created_create_user_settings ON public.profiles IS 'When a new public.profiles record is created, automatically create a corresponding public.user_settings record.';