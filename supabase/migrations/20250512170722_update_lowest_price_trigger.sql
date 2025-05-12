-- Part 4: Denormalization - Event Lowest Ticket Price

-- Function: update_event_lowest_ticket_price()
CREATE OR REPLACE FUNCTION public.update_event_lowest_ticket_price()
RETURNS TRIGGER AS $$
DECLARE
  min_price INTEGER;
  event_to_update UUID;
  product_type_to_check product_type_enum;
BEGIN
  -- Determine which record's type to check based on the operation
  IF (TG_OP = 'DELETE') THEN
    event_to_update := OLD.event_id;
    product_type_to_check := OLD.type;
  ELSE -- INSERT or UPDATE
    event_to_update := NEW.event_id;
    product_type_to_check := NEW.type;
  END IF;

  -- Only proceed if the product type is relevant (a ticket type)
  IF product_type_to_check NOT IN ('ticket_base'::product_type_enum, 'ticket_tier'::product_type_enum) THEN
    -- If it's not a ticket type, and this isn't an update that *changed* it from a ticket type,
    -- then we might not need to do anything unless the event_id changed for a ticket.
    -- This check ensures we only run expensive queries for relevant product types.
    -- If it was an UPDATE and OLD.type WAS a ticket type, the logic below for OLD.event_id will handle it.
    IF TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND OLD.type NOT IN ('ticket_base'::product_type_enum, 'ticket_tier'::product_type_enum)) THEN
        RETURN NULL; -- Exit if not a relevant product type being inserted/updated to
    END IF;
  END IF;

  IF event_to_update IS NOT NULL THEN
    SELECT COALESCE(MIN(p.unit_price_cents), NULL)
    INTO min_price
    FROM public.products p
    WHERE p.event_id = event_to_update
      AND p.type IN ('ticket_base'::product_type_enum, 'ticket_tier'::product_type_enum)
      AND p.is_active = TRUE
      AND p.unit_price_cents > 0; -- Only consider priced tickets

    UPDATE public.events
    SET lowest_ticket_price_cents = min_price,
        is_free = (min_price IS NULL OR min_price = 0),
        updated_at = NOW()
    WHERE id = event_to_update;
    RAISE LOG 'Lowest ticket price updated for event_id: % to %', event_to_update, min_price;
  END IF;

  -- If it was an UPDATE and the event_id changed for a relevant product type,
  -- we also need to update the OLD event's price.
  IF (TG_OP = 'UPDATE' AND OLD.event_id IS NOT NULL AND OLD.event_id <> NEW.event_id) THEN
    -- Check if the OLD type was a ticket type
    IF OLD.type IN ('ticket_base'::product_type_enum, 'ticket_tier'::product_type_enum) THEN
      SELECT COALESCE(MIN(p.unit_price_cents), NULL)
      INTO min_price
      FROM public.products p
      WHERE p.event_id = OLD.event_id
        AND p.type IN ('ticket_base'::product_type_enum, 'ticket_tier'::product_type_enum)
        AND p.is_active = TRUE
        AND p.unit_price_cents > 0;

      UPDATE public.events
      SET lowest_ticket_price_cents = min_price,
          is_free = (min_price IS NULL OR min_price = 0),
          updated_at = NOW()
      WHERE id = OLD.event_id;
      RAISE LOG 'Lowest ticket price updated for old event_id: % to % due to product move', OLD.event_id, min_price;
    END IF;
  END IF;

  RETURN NULL; -- Result is ignored since this is an AFTER trigger
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION public.update_event_lowest_ticket_price() IS 'Updates the lowest_ticket_price_cents and is_free flag on the events table when associated ticket products change. Logic to check product type is now inside the function.';

-- Trigger: on_product_change_update_event_price
DROP TRIGGER IF EXISTS on_product_change_update_event_price ON public.products;
CREATE TRIGGER on_product_change_update_event_price
  AFTER INSERT OR UPDATE OF unit_price_cents, event_id, type, is_active OR DELETE ON public.products
  FOR EACH ROW
  -- WHEN clause removed from here
EXECUTE FUNCTION public.update_event_lowest_ticket_price();

COMMENT ON TRIGGER on_product_change_update_event_price ON public.products IS 'Updates an event''s lowest ticket price and is_free status when relevant products are inserted, updated, or deleted.';