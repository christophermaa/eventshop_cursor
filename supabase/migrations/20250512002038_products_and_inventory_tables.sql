CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID REFERENCES events(id) ON DELETE CASCADE,
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description_html TEXT,
    type product_type_enum NOT NULL,
    parent_product_id UUID REFERENCES products(id) ON DELETE SET NULL,
    unit_price_cents INTEGER DEFAULT 0 NOT NULL,
    currency TEXT NOT NULL,
    total_quantity_available INTEGER,
    remaining_quantity INTEGER, -- Consider using a trigger or view for this
    max_per_order INTEGER,
    min_per_order INTEGER DEFAULT 1,
    sale_start_datetime TIMESTAMPTZ,
    sale_end_datetime TIMESTAMPTZ,
    is_taxable BOOLEAN DEFAULT TRUE NOT NULL,
    tax_code_id TEXT, -- Could FK to a tax_codes table or be Stripe Tax Code
    requires_event_ticket BOOLEAN DEFAULT FALSE NOT NULL,
    requires_separate_verification_qr BOOLEAN DEFAULT FALSE NOT NULL,
    is_standalone BOOLEAN DEFAULT FALSE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    display_order INTEGER DEFAULT 0 NOT NULL,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE products IS 'All sellable items: tickets, tiers, add-ons, merchandise.';

CREATE TABLE waitlist_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    event_id UUID REFERENCES events(id) ON DELETE CASCADE, -- Denormalized
    quantity_desired INTEGER DEFAULT 1 NOT NULL,
    status entity_status DEFAULT 'waiting' NOT NULL,
    requested_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    notified_at TIMESTAMPTZ,
    notification_expires_at TIMESTAMPTZ,
    notes TEXT,
    UNIQUE (product_id, profile_id)
);
COMMENT ON TABLE waitlist_entries IS 'For Sold-Out Products.';