CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    entity_type review_entity_type_enum NOT NULL, -- 'event', 'organization'
    entity_id UUID NOT NULL, -- ID of the event or organization
    order_id UUID REFERENCES orders(id) ON DELETE SET NULL, -- To verify reviewer attended
    rating SMALLINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title TEXT,
    comment_text TEXT,
    is_anonymous BOOLEAN DEFAULT FALSE NOT NULL,
    status entity_status DEFAULT 'pending_approval' NOT NULL, -- 'pending_approval', 'approved', 'rejected'
    moderator_notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
CREATE INDEX idx_reviews_entity ON reviews(entity_type, entity_id);
COMMENT ON TABLE reviews IS 'User Reviews for Events/Organizers.';

CREATE TABLE saved_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    entity_type saved_item_entity_type_enum NOT NULL, -- 'event', 'product', 'organization'
    entity_id UUID NOT NULL,
    notes TEXT,
    saved_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    UNIQUE (profile_id, entity_type, entity_id)
);
COMMENT ON TABLE saved_items IS 'User Wishlist/Saved Events/Products/Organizations.';

CREATE TABLE promo_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    code TEXT NOT NULL UNIQUE,
    description TEXT,
    discount_type discount_type_enum NOT NULL,
    discount_value NUMERIC(10,2) NOT NULL, -- Percentage or fixed amount (store fixed in cents if integer preferred)
    applies_to_entity_type discount_application_enum,
    applicable_product_ids UUID[],
    applicable_event_ids UUID[],
    applicable_category_ids UUID[], -- FK to categories.id
    max_uses_total INTEGER,
    max_uses_per_user INTEGER DEFAULT 1,
    current_total_uses INTEGER DEFAULT 0 NOT NULL,
    min_order_value_cents INTEGER,
    valid_from_datetime TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    valid_until_datetime TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE promo_codes IS 'Discount/Promotional Codes.';

CREATE TABLE order_discounts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    promo_code_id UUID NOT NULL REFERENCES promo_codes(id),
    discount_amount_cents_applied INTEGER NOT NULL,
    applied_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    UNIQUE (order_id, promo_code_id)
);
COMMENT ON TABLE order_discounts IS 'Applied Discounts on an Order.';