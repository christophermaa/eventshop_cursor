INSERT INTO public.categories (name, slug, description, display_order) VALUES
('Guided Nordic Tours', 'guided-nordic-tours', 'Explore the Nordics with expert guides.', 1),
('Adventure Trips', 'adventure-trips', 'Exciting trips for thrill-seekers.', 2),
('Cultural Experiences', 'cultural-experiences', 'Immerse yourself in local cultures.', 3),
('City Breaks', 'city-breaks', 'Short and sweet city explorations.', 4),
('Wellness Retreats', 'wellness-retreats', 'Relax and rejuvenate body and mind.', 5),
('Food & Culinary', 'food-culinary', 'Discover local tastes and gastronomic delights.', 6),
('Music Festivals', 'music-festivals', 'Live music and vibrant atmospheres.', 7),
('Workshops & Classes', 'workshops-classes', 'Learn new skills and crafts.', 8),
('Outdoor Activities', 'outdoor-activities', 'Hiking, biking, and nature explorations.', 9),
('Online Events', 'online-events', 'Join events from anywhere in the world.', 10)
ON CONFLICT (slug) DO NOTHING;

-- You can add more categories or sub-categories here.
-- Example of a sub-category (assuming 'Adventure Trips' UUID is known or queried):
-- INSERT INTO public.categories (name, slug, parent_category_id, description, display_order) VALUES
-- ('Mountain Biking', 'mountain-biking', (SELECT id FROM public.categories WHERE slug = 'adventure-trips'), 'Off-road biking adventures.', 1); 