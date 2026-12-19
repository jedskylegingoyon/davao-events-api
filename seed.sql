
-- ==========================================
-- SEED DATA: CATEGORIES
-- ==========================================

INSERT INTO categories (id, name, slug, description)
VALUES
(1, 'Festivals', 'festivals', 'Festivals and cultural celebrations in Davao Region.'),
(2, 'Concerts', 'concerts', 'Music concerts and live performances.'),
(3, 'Sports', 'sports', 'Sports events and competitions.'),
(4, 'Community Events', 'community-events', 'Community gatherings and activities.'),
(5, 'Food Events', 'food-events', 'Food festivals and culinary events.');


-- ==========================================
-- SEED DATA: EVENTS
-- ==========================================

INSERT INTO events (
    title,
    description,
    category_id,
    province,
    city_or_municipality,
    venue,
    organizer,
    start_date,
    end_date,
    status
)
VALUES
(
    'Davao Community Gathering',
    'A sample community gathering in Davao City.',
    4,
    NULL,
    'Davao City',
    'Davao City',
    'Community Organizers',
    '2027-01-15',
    NULL,
    'scheduled'
),
(
    'Davao Food Festival',
    'A sample food festival in Tagum City.',
    5,
    'Davao del Norte',
    'Tagum City',
    'Tagum City',
    'Local Event Organizers',
    '2027-02-15',
    NULL,
    'scheduled'
);
