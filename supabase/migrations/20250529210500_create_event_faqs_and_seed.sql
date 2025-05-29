-- Migration: Create event_faqs table and seed sample FAQs for events
-- Date: 2025-05-29

BEGIN;

-- Ensure uuid-ossp extension is available
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE public.event_faqs (
    id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id uuid NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    question text NOT NULL,
    answer_html text NOT NULL,
    sort_order integer,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_event_faqs_event_id ON public.event_faqs(event_id);

-- Enable Row Level Security
ALTER TABLE public.event_faqs ENABLE ROW LEVEL SECURITY;

-- Policy: Public can SELECT FAQs for accessible events (e.g., published, visible)
CREATE POLICY "Public can view FAQs of accessible events" ON public.event_faqs
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM public.events e
      WHERE e.id = event_faqs.event_id
        AND e.status = 'published'  -- adjust as needed for your visibility logic
        AND e.visibility = 'public' -- adjust as needed for your visibility logic
    )
  );

-- Policy: Event editors (organization members with editor+ role) can manage their own event FAQs
CREATE POLICY "Org editors can manage their own event FAQs" ON public.event_faqs
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM public.events e
      JOIN public.organization_members om ON om.organization_id = e.organization_id
      WHERE e.id = event_faqs.event_id
        AND om.profile_id = auth.uid()
        AND om.role IN ('owner', 'admin', 'editor')
    )
    OR
    EXISTS (
      SELECT 1 FROM public.platform_admins pa WHERE pa.profile_id = auth.uid()
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.events e
      JOIN public.organization_members om ON om.organization_id = e.organization_id
      WHERE e.id = event_faqs.event_id
        AND om.profile_id = auth.uid()
        AND om.role IN ('owner', 'admin', 'editor')
    )
    OR
    EXISTS (
      SELECT 1 FROM public.platform_admins pa WHERE pa.profile_id = auth.uid()
    )
  );

-- Policy: Platform super admins can manage all FAQs
CREATE POLICY "Platform admins can manage all FAQs" ON public.event_faqs
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM public.platform_admins pa WHERE pa.profile_id = auth.uid()
    )
  ) WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.platform_admins pa WHERE pa.profile_id = auth.uid()
    )
  );

-- Note: You may want to REVOKE default privileges if using strict RLS
REVOKE ALL ON public.event_faqs FROM PUBLIC;

-- Seed FAQs for all seeded events, tailored to event type
DO $$
DECLARE
  v_event_id uuid;
BEGIN
  -- Arctic Lights Lapland Tour
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'arctic-lights-lapland-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'What is the best time to see the Northern Lights?', '<p>The Northern Lights are most visible in Lapland from late September to early April, with peak chances during clear, dark nights.</p>', 1),
      (v_event_id, 'What should I pack for this tour?', '<p>Warm, layered clothing, thermal underwear, a good winter jacket, gloves, hat, and waterproof boots are essential. A detailed packing list will be provided after booking.</p>', 2),
      (v_event_id, 'Are all activities included?', '<p>Yes, all excursions mentioned in the itinerary, such as husky sledding and reindeer visits, are included in the package price.</p>', 3),
      (v_event_id, 'Is this trip suitable for children?', '<p>Yes, but please check the minimum age requirement. Some activities may have age or height restrictions for safety.</p>', 4);
  END IF;

  -- Norwegian Fjords Hiking Expedition
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'norwegian-fjords-hike-2026' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'How difficult are the hikes?', '<p>This expedition is rated strenuous. Daily hikes can be long and involve steep ascents/descents. Good physical fitness and hiking experience are required.</p>', 1),
      (v_event_id, 'What gear do I need?', '<p>Sturdy hiking boots, weather-appropriate outdoor clothing, a daypack, and a refillable water bottle are essential. Trekking poles are recommended.</p>', 2),
      (v_event_id, 'Are meals and accommodation included?', '<p>Yes. All meals and cabin stays during the trek are included. Dietary preferences can be accommodated with advance notice.</p>', 3);
  END IF;

  -- Iceland's Golden Circle & South Coast Adventure
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'iceland-golden-circle-south-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Will we visit hot springs?', '<p>Yes, the itinerary includes stops at geothermal areas and time to enjoy Icelandic hot springs.</p>', 1),
      (v_event_id, 'Is glacier hiking safe?', '<p>All glacier activities are led by certified guides and include safety equipment. No prior experience is necessary.</p>', 2),
      (v_event_id, 'What is the group size?', '<p>Group sizes are kept small (max 18) for a personalized experience and easier logistics.</p>', 3);
  END IF;

  -- Swedish Ice Hotel & Abisko Northern Lights
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'swedish-ice-hotel-abisko-2026' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Do we sleep in the actual Ice Hotel?', '<p>Yes, one night is spent in an ice room at the ICEHOTEL. The rest are in warm accommodations. All bedding and thermal gear are provided.</p>', 1),
      (v_event_id, 'How do we maximize our chances of seeing the Aurora?', '<p>Abisko is one of the world’s best locations for Northern Lights. Nightly excursions and real-time Aurora alerts are included.</p>', 2),
      (v_event_id, 'What should I bring?', '<p>Warm clothing, camera, and a sense of adventure! A full packing list will be sent after booking.</p>', 3);
  END IF;

  -- Finnish Lakeland Midsummer Magic
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'finnish-lakeland-midsummer-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'What is a traditional Finnish sauna experience?', '<p>Sauna is a central part of Finnish culture. You’ll enjoy authentic wood-fired saunas and learn local traditions.</p>', 1),
      (v_event_id, 'Are meals included?', '<p>Yes, all meals are included and feature local Finnish cuisine. Please inform us of any dietary needs in advance.</p>', 2),
      (v_event_id, 'Is swimming in the lake safe?', '<p>Yes, the lakes are clean and safe for swimming. Life jackets are available for all water activities.</p>', 3);
  END IF;

  -- Copenhagen & Malmö Twin City Explorer
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'copenhagen-malmo-city-break-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Are guided tours included?', '<p>Yes, guided city tours in both Copenhagen and Malmö are included in the package.</p>', 1),
      (v_event_id, 'Do I need separate currency for each country?', '<p>Denmark uses Danish Krone (DKK) and Sweden uses Swedish Krona (SEK). Credit cards are widely accepted in both cities.</p>', 2),
      (v_event_id, 'What is the best way to travel between the cities?', '<p>The tour includes a crossing over the Øresund Bridge by train or coach, with all tickets arranged for you.</p>', 3);
  END IF;

  -- Stockholm Archipelago Sailing Adventure
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'stockholm-archipelago-sailing-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Do I need sailing experience?', '<p>No prior sailing experience is needed. Our professional skipper will provide all instructions.</p>', 1),
      (v_event_id, 'What is included in the price?', '<p>All meals on board, accommodation in shared cabins, and island excursions are included.</p>', 2),
      (v_event_id, 'Can I bring my own drinks?', '<p>Reasonable amounts of non-alcoholic and alcoholic drinks are allowed. Please drink responsibly and follow the skipper’s guidelines.</p>', 3);
  END IF;

  -- Estonian Escape: Tallinn & Lahemaa Park
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'estonian-escape-tallinn-lahemaa-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Is the tour suitable for families?', '<p>Yes, the tour is family-friendly with activities for various ages. Please check the itinerary for specific age recommendations.</p>', 1),
      (v_event_id, 'Are entrance fees to attractions included?', '<p>All entrance fees mentioned in the itinerary are included in the tour price.</p>', 2),
      (v_event_id, 'What language are the tours conducted in?', '<p>Tours are conducted in English. Other languages may be available on request.</p>', 3);
  END IF;

  -- Greenland Expedition: Icebergs & Inuit Heritage
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'greenland-icebergs-culture-2026' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'What is the weather like in Greenland?', '<p>Expect cool to cold temperatures, even in summer. Weather can be unpredictable, so pack layers and waterproof gear.</p>', 1),
      (v_event_id, 'Are flights included?', '<p>Flights to and from Greenland are included in the package. Local transfers are also arranged.</p>', 2),
      (v_event_id, 'Can I meet local Inuit communities?', '<p>Yes, the tour includes visits to Inuit settlements and cultural experiences.</p>', 3);
  END IF;

  -- Faroe Islands Dramatic Landscapes Photography Tour
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'faroe-islands-photo-tour-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Do I need a professional camera?', '<p>All camera types are welcome, from smartphones to DSLRs. The guide will help you get the best shots with whatever you bring.</p>', 1),
      (v_event_id, 'Will there be photography instruction?', '<p>Yes, daily workshops and field instruction are included, suitable for all levels.</p>', 2),
      (v_event_id, 'What happens if the weather is bad?', '<p>The itinerary is flexible to maximize photo opportunities regardless of weather. Safety is always the top priority.</p>', 3);
  END IF;

  -- Helsinki Culinary Delights Weekend
  SELECT id INTO v_event_id FROM public.events WHERE slug = 'helsinki-culinary-weekend-2025' LIMIT 1;
  IF v_event_id IS NOT NULL THEN
    INSERT INTO public.event_faqs (event_id, question, answer_html, sort_order) VALUES
      (v_event_id, 'Are all meals included?', '<p>Yes, all meals and tastings listed in the itinerary are included. Alcoholic beverages may be extra unless specified.</p>', 1),
      (v_event_id, 'Can you accommodate food allergies?', '<p>Absolutely. Please notify us of any allergies or dietary restrictions when booking, and we’ll do our best to accommodate.</p>', 2),
      (v_event_id, 'Is the cooking class suitable for beginners?', '<p>Yes, the cooking class is designed for all skill levels. Come hungry and ready to learn!</p>', 3);
  END IF;
END $$;

COMMIT;
