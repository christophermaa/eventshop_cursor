-- Create the user_cart_items table
CREATE TABLE public.user_cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cart_id UUID NOT NULL,
    base_product_id UUID NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    attendee_name TEXT,
    selected_addons_json JSONB,
    custom_form_data_json JSONB,
    unit_price_at_add_cents INTEGER,
    added_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT fk_cart
        FOREIGN KEY(cart_id)
        REFERENCES public.user_carts(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_base_product
        FOREIGN KEY(base_product_id)
        REFERENCES public.products(id)
        ON DELETE RESTRICT,

    CONSTRAINT check_quantity_is_one
        CHECK (quantity = 1)
);

-- Add comments to the table and columns
COMMENT ON TABLE public.user_cart_items IS 'Stores individual items within a user''s shopping cart.';
COMMENT ON COLUMN public.user_cart_items.id IS 'Primary key for the cart item.';
COMMENT ON COLUMN public.user_cart_items.cart_id IS 'Foreign key to the user_carts table.';
COMMENT ON COLUMN public.user_cart_items.base_product_id IS 'Foreign key to the products table (the main ticket/item).';
COMMENT ON COLUMN public.user_cart_items.quantity IS 'Quantity of this specific configured item, always 1 as per plan.';
COMMENT ON COLUMN public.user_cart_items.attendee_name IS 'Name of the attendee for this specific ticket/item.';
COMMENT ON COLUMN public.user_cart_items.selected_addons_json IS 'JSONB storing selected add-ons for this item. Structure: List<{"productId": "addon_uuid", "quantity": 1}>';
COMMENT ON COLUMN public.user_cart_items.custom_form_data_json IS 'JSONB storing custom form data for this item. Structure: Map<String (customFieldDefId), dynamic (value)>';
COMMENT ON COLUMN public.user_cart_items.unit_price_at_add_cents IS 'The unit price (for the base_product_id) in cents at the moment the item was added to the cart.';
COMMENT ON COLUMN public.user_cart_items.added_at IS 'Timestamp of when the item was added to the cart.';

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_user_cart_items_cart_id ON public.user_cart_items(cart_id);
CREATE INDEX IF NOT EXISTS idx_user_cart_items_base_product_id ON public.user_cart_items(base_product_id);

-- Enable Row Level Security
ALTER TABLE public.user_cart_items ENABLE ROW LEVEL SECURITY;

-- Grant permissions to roles for the user_cart_items table
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.user_cart_items TO authenticated;
-- GRANT ALL ON TABLE public.user_cart_items TO service_role; -- For backend operations

-- RLS Policy: Allow user to manage items in their own active cart
CREATE POLICY "Allow user to manage items in their own active cart"
ON public.user_cart_items
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.user_carts uc
        WHERE uc.id = user_cart_items.cart_id -- Explicitly qualify cart_id
          AND uc.profile_id = auth.uid()
          AND uc.status = 'active'
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.user_carts uc
        WHERE uc.id = user_cart_items.cart_id -- Explicitly qualify cart_id
          AND uc.profile_id = auth.uid()
          AND uc.status = 'active'
    )
);
