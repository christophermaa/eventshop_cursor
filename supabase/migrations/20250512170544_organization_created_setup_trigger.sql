DROP TRIGGER IF EXISTS on_organization_created_setup_defaults ON public.organizations;
CREATE TRIGGER on_organization_created_setup_defaults
  AFTER INSERT ON public.organizations
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_organization_setup();

COMMENT ON TRIGGER on_organization_created_setup_defaults ON public.organizations IS 'When a new organization is created, automatically sets up its default owner member and assigns the "free" subscription plan.';