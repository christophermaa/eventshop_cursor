CREATE TABLE participant_custom_field_definitions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    event_id UUID REFERENCES events(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    field_name_internal TEXT NOT NULL, -- Programmatic key
    field_label_public TEXT NOT NULL,
    field_type participant_field_type_enum NOT NULL,
    options_json JSONB, -- For select, checkbox_group, radio_group
    placeholder_text TEXT,
    help_text TEXT,
    is_required_for_checkout BOOLEAN DEFAULT FALSE NOT NULL,
    is_required_post_checkout BOOLEAN DEFAULT FALSE NOT NULL,
    validation_rules_json JSONB, -- E.g., {"minLength": 1, "pattern": "..."}
    display_order INTEGER DEFAULT 0 NOT NULL,
    is_active BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    UNIQUE(organization_id, event_id, product_id, field_name_internal) -- Ensure unique field names within context
);
COMMENT ON TABLE participant_custom_field_definitions IS 'Defines Custom Form Fields for Events/Products to collect participant data.';

CREATE TABLE issued_tickets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_item_id UUID NOT NULL REFERENCES order_items(id) ON DELETE CASCADE,
    user_id UUID REFERENCES profiles(id) ON DELETE SET NULL, -- Intended holder/attendee
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES products(id),
    qr_code_data TEXT UNIQUE NOT NULL,
    status entity_status DEFAULT 'active' NOT NULL, -- e.g., 'active', 'voided', 'checked_in', 'transferred'
    checked_in_at TIMESTAMPTZ,
    checked_in_by_profile_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    verification_point_id TEXT,
    attendee_name_override TEXT,
    seat_info TEXT,
    valid_from TIMESTAMPTZ,
    valid_to TIMESTAMPTZ,
    transfer_history_json JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    updated_at TIMESTAMPTZ DEFAULT NOW() NOT NULL
);
COMMENT ON TABLE issued_tickets IS 'Scannable Entitlements (Tickets, Vouchers).';

CREATE TABLE participant_custom_field_values (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    issued_ticket_id UUID REFERENCES issued_tickets(id) ON DELETE CASCADE, -- Link to specific ticket instance
    order_item_id UUID NOT NULL REFERENCES order_items(id) ON DELETE CASCADE, -- Link to purchased item
    profile_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE, -- User who provided the data or whom it's for
    custom_field_definition_id UUID NOT NULL REFERENCES participant_custom_field_definitions(id) ON DELETE CASCADE,
    field_value_text TEXT, -- For simple text, date, single select values
    field_value_json JSONB, -- For multi-select, complex data
    submitted_at TIMESTAMPTZ DEFAULT NOW() NOT NULL,
    -- Ensure a value is unique for a given ticket/order_item and field definition
    UNIQUE (issued_ticket_id, custom_field_definition_id),
    UNIQUE (order_item_id, profile_id, custom_field_definition_id) -- Use if assigning data per attendee within an order item before ticket issuance
);
COMMENT ON TABLE participant_custom_field_values IS 'Stores User-Provided Values for Custom Fields.';