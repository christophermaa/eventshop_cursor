-- Migration File: Update entity_status ENUM

-- Add 'approved' and 'rejected' values to the entity_status ENUM
-- IMPORTANT: Adding values to an ENUM must be done carefully and often within a transaction.
-- The order matters if you ever rely on the internal ordering of ENUMs (though typically you rely on the string values).

-- Check if 'approved' exists, if not, add it
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_enum WHERE enumlabel = 'approved' AND enumtypid = 'entity_status'::regtype) THEN
        ALTER TYPE entity_status ADD VALUE 'approved';
    END IF;
END$$;

-- Check if 'rejected' exists, if not, add it
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_enum WHERE enumlabel = 'rejected' AND enumtypid = 'entity_status'::regtype) THEN
        ALTER TYPE entity_status ADD VALUE 'rejected';
    END IF;
END$$;

-- Add any other status values you might need for other tables/policies if they were missed.
-- For example, if order_groups uses 'pending' which is different from 'pending_payment' or 'pending_invitation',
-- ensure 'pending' is also in the ENUM. (It seems 'pending' was intended to be covered by the existing ones).
-- Let's review our initial list again:
-- 'draft', 'pending_approval', 'pending_invitation', 'active', 'inactive',
-- 'private_published', 'published', 'unlisted', 'canceled', 'completed',
-- 'archived', 'voided', 'checked_in', 'trialing', 'past_due', 'unpaid',
-- 'incomplete', 'pending_payment', 'awaiting_confirmation', 'processing',
-- 'paid', 'failed', 'partially_refunded', 'refunded', 'waiting',
-- 'notified_available', 'booked_from_waitlist', 'expired_notification',
-- 'canceled_by_user'

-- If order_groups uses a generic 'pending' or 'locked', add them:
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_enum WHERE enumlabel = 'pending' AND enumtypid = 'entity_status'::regtype) THEN
        ALTER TYPE entity_status ADD VALUE 'pending'; -- For generic pending status
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_enum WHERE enumlabel = 'locked' AND enumtypid = 'entity_status'::regtype) THEN
        ALTER TYPE entity_status ADD VALUE 'locked'; -- For order_groups
    END IF;
END$$;


COMMENT ON TYPE entity_status IS 'Comprehensive status enum for various entities, now including review moderation and generic pending/locked states.';