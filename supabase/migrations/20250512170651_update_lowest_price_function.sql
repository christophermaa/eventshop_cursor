CREATE OR REPLACE FUNCTION public.update_event_lowest_ticket_price()
RETURNS TRIGGER AS $$
DECLARE
  min_price INTEGER;
  event_to_update UUID;
BEGIN
  IF (TG_OP = 'DELETE') THEN
    event_to_update := OLD.event_id;
  ELSE -- INSERT or UPDATE
    event_to_update := NEW.event_id;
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
        is_free = (min_price IS NULL OR min_price = 0), -- Also update is_free flag
        updated_at = NOW()
    WHERE id = event_to_update;
    RAISE LOG 'Lowest ticket price updated for event_id: % to %', event_to_update, min_price;

    -- If event_id itself changed on product update (product moved from one event to another)
    IF (TG_OP = 'UPDATE' AND OLD.event_id IS NOT NULL AND OLD.event_id <> NEW.event_id) THEN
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

COMMENT ON FUNCTION public.update_event_lowest_ticket_price() IS 'Updates the lowest_ticket_price_cents and is_free flag on the events table when associated ticket products change.';