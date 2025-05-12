CREATE TABLE order_groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    group_name TEXT,
    lead_booker_profile_id UUID NOT NULL REFERENCES profiles(id),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, -- Org running the event
    notes TEXT,
    status entity_status DEFAULT 'active' NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE order_groups IS 'Links multiple orders or a single order to a named group, managed by a lead booker.';

CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    order_group_id UUID REFERENCES order_groups(id) ON DELETE SET NULL, -- For group bookings
    guest_checkout_email TEXT,
    status entity_status NOT NULL,
    subtotal_amount_cents INTEGER NOT NULL,
    discount_amount_cents INTEGER DEFAULT 0 NOT NULL,
    tax_amount_cents INTEGER DEFAULT 0 NOT NULL,
    total_amount_cents INTEGER NOT NULL,
    currency TEXT NOT NULL,
    payment_gateway TEXT DEFAULT 'stripe' NOT NULL,
    stripe_checkout_session_id TEXT UNIQUE,
    stripe_payment_intent_id TEXT UNIQUE,
    stripe_charge_id TEXT UNIQUE,
    stripe_invoice_id TEXT UNIQUE,
    stripe_receipt_url TEXT,
    payment_method_details_json JSONB,
    payment_metadata JSONB,
    billing_address JSONB,
    shipping_address JSONB,
    notes_from_customer TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    paid_at TIMESTAMPTZ,
    fulfilled_at TIMESTAMPTZ,
    refunded_at TIMESTAMPTZ
);
COMMENT ON TABLE orders IS 'Customer Transactions.';

CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id),
    event_id UUID REFERENCES events(id) ON DELETE SET NULL, -- Denormalized
    quantity INTEGER NOT NULL,
    product_name_at_purchase TEXT NOT NULL,
    product_type_at_purchase product_type_enum NOT NULL,
    unit_price_cents_at_purchase INTEGER NOT NULL,
    subtotal_cents_at_purchase INTEGER NOT NULL,
    discount_amount_cents_at_purchase INTEGER DEFAULT 0 NOT NULL,
    tax_amount_cents_at_purchase INTEGER DEFAULT 0 NOT NULL,
    total_cents_at_purchase INTEGER NOT NULL,
    attendee_information JSONB, -- E.g., array of {name, email} if quantity > 1
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE order_items IS 'Line Items within an Order.';