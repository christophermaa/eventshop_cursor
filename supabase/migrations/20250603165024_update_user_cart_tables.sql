-- Ensure the updated_at function exists (standard Supabase utility)
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ### Updates for user_carts Table ###

-- Add CHECK constraint for status if it doesn't exist or needs modification
-- First, remove if an old, less specific one exists (be cautious with this in prod)
-- ALTER TABLE public.user_carts DROP CONSTRAINT IF EXISTS user_carts_status_check; -- Example if an old one exists
ALTER TABLE public.user_carts
ADD CONSTRAINT user_carts_status_check CHECK (status IN ('active', 'merged', 'abandoned', 'cleared', 'completed'));

COMMENT ON COLUMN public.user_carts.status IS 'The current status of the cart. ''active'': currently in use; ''merged'': contents moved to another cart; ''abandoned'': timed out or explicitly abandoned; ''cleared'': emptied by user; ''completed'': cart contents led to an order.';

-- Add trigger for updated_at if it doesn't exist
DROP TRIGGER IF EXISTS on_user_carts_updated ON public.user_carts; -- Drop if exists to prevent duplication
CREATE TRIGGER on_user_carts_updated
  BEFORE UPDATE ON public.user_carts
  FOR EACH ROW
  EXECUTE PROCEDURE public.handle_updated_at();

-- Enable RLS on user_carts if not already enabled
ALTER TABLE public.user_carts ENABLE ROW LEVEL SECURITY;

-- RLS Policies for user_carts
DROP POLICY IF EXISTS "Allow user to select their own active cart" ON public.user_carts;
CREATE POLICY "Allow user to select their own active cart"
  ON public.user_carts FOR SELECT
  USING (auth.uid() = profile_id AND status = 'active');

DROP POLICY IF EXISTS "Allow user to insert a cart for themselves" ON public.user_carts;
CREATE POLICY "Allow user to insert a cart for themselves"
  ON public.user_carts FOR INSERT
  WITH CHECK (auth.uid() = profile_id);

DROP POLICY IF EXISTS "Allow user to update their own active cart" ON public.user_carts;
CREATE POLICY "Allow user to update their own active cart"
  ON public.user_carts FOR UPDATE
  USING (auth.uid() = profile_id AND status = 'active')
  WITH CHECK (auth.uid() = profile_id); -- Allow updating fields but profile_id should remain the same for the user

DROP POLICY IF EXISTS "Disallow direct delete by users" ON public.user_carts;
CREATE POLICY "Disallow direct delete by users"
    ON public.user_carts FOR DELETE
    USING (false);


-- ### Updates for user_cart_items Table ###

-- Add comments to JSONB columns for clarity
COMMENT ON COLUMN public.user_cart_items.selected_addons_json IS 'Stores List<{"productId": "addon_uuid", "quantity": 1}>. Resolved details fetched from products table.';
COMMENT ON COLUMN public.user_cart_items.custom_form_data_json IS 'Stores Map<String (customFieldDefId), dynamic (value)>. Populated during checkout.';
COMMENT ON COLUMN public.user_cart_items.quantity IS 'Quantity of this uniquely configured ticket instance. Always 1 as per design.';
COMMENT ON COLUMN public.user_cart_items.unit_price_at_add_cents IS 'Snapshot of the base_product_id''s price when this item was added/configured.';


-- Enable RLS on user_cart_items if not already enabled
ALTER TABLE public.user_cart_items ENABLE ROW LEVEL SECURITY;

-- RLS Policies for user_cart_items
DROP POLICY IF EXISTS "Allow user to select items from their own active cart" ON public.user_cart_items;
CREATE POLICY "Allow user to select items from their own active cart"
  ON public.user_cart_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1
      FROM public.user_carts uc
      WHERE uc.id = cart_id AND uc.profile_id = auth.uid() AND uc.status = 'active'
    )
  );

DROP POLICY IF EXISTS "Allow user to insert items into their own active cart" ON public.user_cart_items;
CREATE POLICY "Allow user to insert items into their own active cart"
  ON public.user_cart_items FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.user_carts uc
      WHERE uc.id = cart_id AND uc.profile_id = auth.uid() AND uc.status = 'active'
    )
  );

DROP POLICY IF EXISTS "Allow user to update items in their own active cart" ON public.user_cart_items;
CREATE POLICY "Allow user to update items in their own active cart"
  ON public.user_cart_items FOR UPDATE
  USING ( -- This part is for selecting which rows can be updated
    EXISTS (
      SELECT 1
      FROM public.user_carts uc
      WHERE uc.id = cart_id AND uc.profile_id = auth.uid() AND uc.status = 'active'
    )
  )
  WITH CHECK ( -- This part is for validating the new data
     EXISTS (
      SELECT 1
      FROM public.user_carts uc
      WHERE uc.id = cart_id AND uc.profile_id = auth.uid() AND uc.status = 'active'
    )
  );


DROP POLICY IF EXISTS "Allow user to delete items from their own active cart" ON public.user_cart_items;
CREATE POLICY "Allow user to delete items from their own active cart"
  ON public.user_cart_items FOR DELETE
  USING (
    EXISTS (
      SELECT 1
      FROM public.user_carts uc
      WHERE uc.id = cart_id AND uc.profile_id = auth.uid() AND uc.status = 'active'
    )
  );

-- Grant usage on schema and select on tables to authenticated role if needed for RLS to function correctly via RPCs with SECURITY INVOKER
-- This might already be in place in your Supabase setup.
-- GRANT USAGE ON SCHEMA public TO authenticated;
-- GRANT SELECT ON public.products TO authenticated; -- Needed by RPCs
-- GRANT SELECT ON public.promo_codes TO authenticated; -- Needed by RPCs

-- Note: Your RPC functions (get_user_active_cart, upsert_cart_item, etc.) are defined with SECURITY INVOKER.
-- This means they run with the permissions of the calling user. The RLS policies above will correctly
-- restrict data access through these functions. The functions themselves don't need explicit grants
-- if the user's role (e.g., 'authenticated') has the necessary underlying table permissions controlled by RLS.
-- The `SELECT` grants on `products` and `promo_codes` might be necessary if your RLS on those tables is very restrictive
-- and the RPC needs to read them on behalf of the user.