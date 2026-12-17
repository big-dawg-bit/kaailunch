-- KaaiLunch: testdata voor broodjes en een gepubliceerd weekaanbod
-- Bouwt voort op de ingrediënten uit 20_seed_basis.sql.

-- Broodje tonijnsla heeft bewust een lage max_per_day (5), zodat het in tests
-- snel uitverkocht is. Halal staat enkel aan waar geen vlees of kaas in zit: de hesp,
-- kip en kaas in deze testdata zijn niet halal-gecertificeerd.
INSERT INTO sandwiches (name, name_fr, name_en, price, max_per_day, is_vegetarian, is_vegan, is_halal) VALUES
    ('Broodje kaas',      'Sandwich fromage',              'Cheese sandwich',                    3.00, 30, TRUE,  FALSE, FALSE),
    ('Broodje kip curry', 'Sandwich poulet curry',         'Curry chicken sandwich',             3.50, 25, FALSE, FALSE, FALSE),
    ('Broodje tonijnsla', 'Sandwich salade de thon',       'Tuna salad sandwich',                3.80,  5, FALSE, FALSE, TRUE),
    ('Broodje hummus',    'Sandwich houmous',              'Hummus sandwich',                    3.50, 15, TRUE,  TRUE,  TRUE),
    ('Broodje ei',        'Sandwich œuf',                  'Egg sandwich',                       3.20, 15, TRUE,  FALSE, TRUE),
    ('Smos hesp-kaas',    'Sandwich garni jambon-fromage', 'Ham and cheese sandwich with salad', 4.00, 20, FALSE, FALSE, FALSE);

-- Ingrediënten per broodje. De id's worden op naam opgezocht: een tikfout in een
-- naam geeft NULL en laat het script falen.
INSERT INTO sandwich_ingredient (sandwich_id, ingredient_id)
SELECT (SELECT id FROM sandwiches  WHERE name = v.sandwich),
       (SELECT id FROM ingredients WHERE name = v.ingredient)
FROM (VALUES
    ('Broodje kaas',      'Wit'),
    ('Broodje kaas',      'Kaas'),
    ('Broodje kaas',      'Sla'),
    ('Broodje kaas',      'Tomaat'),
    ('Broodje kip curry', 'Wit'),
    ('Broodje kip curry', 'Kip curry'),
    ('Broodje kip curry', 'Sla'),
    ('Broodje tonijnsla', 'Bruin'),
    ('Broodje tonijnsla', 'Tonijnsla'),
    ('Broodje tonijnsla', 'Sla'),
    ('Broodje tonijnsla', 'Tomaat'),
    ('Broodje hummus',    'Meergranen'),
    ('Broodje hummus',    'Hummus'),
    ('Broodje hummus',    'Komkommer'),
    ('Broodje hummus',    'Wortel'),
    ('Broodje ei',        'Bruin'),
    ('Broodje ei',        'Ei'),
    ('Broodje ei',        'Sla'),
    ('Broodje ei',        'Tomaat'),
    ('Broodje ei',        'Mayonaise'),
    ('Smos hesp-kaas',    'Wit'),
    ('Smos hesp-kaas',    'Hesp'),
    ('Smos hesp-kaas',    'Kaas'),
    ('Smos hesp-kaas',    'Sla'),
    ('Smos hesp-kaas',    'Tomaat'),
    ('Smos hesp-kaas',    'Ei'),
    ('Smos hesp-kaas',    'Mayonaise')
) AS v (sandwich, ingredient);

-- Gepubliceerd weekaanbod voor de week van maandag 7 december 2026, met alle
-- broodjes hierboven. Gepubliceerd op de donderdag ervoor.
INSERT INTO week_offers (week_start, is_published, published_at) VALUES
    ('2026-12-07', TRUE, '2026-12-03 12:00:00+01');

INSERT INTO week_offer_sandwich (week_offer_id, sandwich_id)
SELECT (SELECT id FROM week_offers WHERE week_start = '2026-12-07'), id
FROM sandwiches;
