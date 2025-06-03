-- Create the user_carts table
CREATE TABLE public.user_carts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID,
    session_id TEXT,
    status TEXT NOT NULL DEFAULT 'active',
    applied_promo_code_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_profile
        FOREIGN KEY(profile_id)
        REFERENCES public.profiles(id)
        ON DELETE SET NULL,

    CONSTRAINT fk_promo_code
        FOREIGN KEY(applied_promo_code_id)
        REFERENCES public.promo_codes(id)
        ON DELETE SET NULL
);

-- Add comments to the table and columns for clarity
COMMENT ON TABLE public.user_carts IS 'Stores user shopping carts, linking to profiles or sessions.';
COMMENT ON COLUMN public.user_carts.id IS 'Primary key for the cart.';
COMMENT ON COLUMN public.user_carts.profile_id IS 'Link to the authenticated user profile, if logged in.';
COMMENT ON COLUMN public.user_carts.session_id IS 'Session identifier for anonymous carts.';
COMMENT ON COLUMN public.user_carts.status IS 'Status of the cart (e.g., active, merged, abandoned).';
COMMENT ON COLUMN public.user_carts.applied_promo_code_id IS 'Link to an applied promotion code.';
COMMENT ON COLUMN public.user_carts.created_at IS 'Timestamp of when the cart was created.';
COMMENT ON COLUMN public.user_carts.updated_at IS 'Timestamp of when the cart was last updated.';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_user_carts_session_id ON public.user_carts(session_id);
CREATE INDEX IF NOT EXISTS idx_user_carts_profile_id ON public.user_carts(profile_id);
CREATE INDEX IF NOT EXISTS idx_user_carts_status ON public.user_carts(status);

-- Enable Row Level Security
ALTER TABLE public.user_carts ENABLE ROW LEVEL SECURITY;

-- Grant permissions to roles for the user_carts table
-- Note: Supabase handles default grants for public schema to postgres, anon, authenticated.
-- Specific table grants might be needed if default privileges are altered or for more fine-grained control.
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.user_carts TO authenticated;
-- service_role typically has superuser-like privileges and bypasses RLS by default, explicit grants often not needed unless defaults changed.
-- GRANT ALL ON TABLE public.user_carts TO service_role;

-- RLS Policy: Allow individual user access to their own active cart
CREATE POLICY "Allow individual user access to their own active cart"
ON public.user_carts
FOR ALL
TO authenticated
USING (auth.uid() = profile_id AND status = 'active')
WITH CHECK (auth.uid() = profile_id AND status = 'active');

-- Example for anonymous users if they need to interact with their session-based carts directly via API (less common for carts)
-- CREATE POLICY "Allow anonymous users to manage their session cart"
-- ON public.user_carts
-- FOR ALL
-- TO anon
-- USING (session_id IS NOT NULL AND profile_id IS NULL AND status = 'active' AND session_id = current_setting('request.jwt.claims', true)::jsonb ->> 'session_id') -- Requires session_id in JWT
-- WITH CHECK (session_id IS NOT NULL AND profile_id IS NULL AND status = 'active' AND session_id = current_setting('request.jwt.claims', true)::jsonb ->> 'session_id');

