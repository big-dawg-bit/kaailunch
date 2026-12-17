-- KaaiLunch: testdata voor de basistabellen (instellingen, allergenen, ingrediënten)

-- Instellingen. Alle waarden zijn tekst; de backend zet ze om.
--   order_deadline           : bestellen kan tot dit uur op de afhaaldag zelf.
--   cancel_days_before       : annuleren kan tot uiterlijk zoveel dagen voor de
--                              afhaaldag. De backend rekent dat uit in Brusselse
--                              tijd (Europe/Brussels), niet in UTC.
--   own_sandwich_price       : prijs van een eigen broodje, in euro.
--   own_sandwich_max_per_day : maximaal aantal eigen broodjes per dag.
--   pickup_from, pickup_until: het afhaaluur op de afhaaldag. VOORLOPIGE uren,
--                              nog te bevestigen met de keuken. De backend
--                              gebruikt ze voor de afhaalmelding, het swipen bij
--                              het afhalen en het markeren als niet afgehaald.
INSERT INTO settings (key, value) VALUES
    ('order_deadline',           '10:40'),
    ('cancel_days_before',       '1'),
    ('own_sandwich_price',       '3.80'),
    ('own_sandwich_max_per_day', '20'),
    ('pickup_from',              '11:30'),
    ('pickup_until',             '13:30');

-- De 14 allergenen waarvoor de EU een meldingsplicht oplegt
-- (Verordening (EU) nr. 1169/2011, bijlage II), met hun Franse en Engelse naam.
INSERT INTO allergens (name, name_fr, name_en) VALUES
    ('Gluten',       'Gluten',         'Gluten'),
    ('Schaaldieren', 'Crustacés',      'Crustaceans'),
    ('Eieren',       'Œufs',           'Eggs'),
    ('Vis',          'Poisson',        'Fish'),
    ('Pinda''s',     'Arachides',      'Peanuts'),
    ('Soja',         'Soja',           'Soy'),
    ('Melk',         'Lait',           'Milk'),
    ('Noten',        'Fruits à coque', 'Tree nuts'),
    ('Selderij',     'Céleri',         'Celery'),
    ('Mosterd',      'Moutarde',       'Mustard'),
    ('Sesamzaad',    'Sésame',         'Sesame'),
    ('Sulfiet',      'Sulfites',       'Sulphites'),
    ('Lupine',       'Lupin',          'Lupin'),
    ('Weekdieren',   'Mollusques',     'Molluscs');

INSERT INTO ingredients (name, type, name_fr, name_en) VALUES
    ('Wit',          'brood',   'Blanc',          'White'),
    ('Bruin',        'brood',   'Gris',           'Brown'),
    ('Meergranen',   'brood',   'Multicéréales',  'Multigrain'),
    ('Kaas',         'beleg',   'Fromage',        'Cheese'),
    ('Hesp',         'beleg',   'Jambon',         'Ham'),
    ('Kip curry',    'beleg',   'Poulet curry',   'Curry chicken'),
    ('Tonijnsla',    'beleg',   'Salade de thon', 'Tuna salad'),
    ('Hummus',       'beleg',   'Houmous',        'Hummus'),
    ('Sla',          'groente', 'Salade',         'Lettuce'),
    ('Tomaat',       'groente', 'Tomate',         'Tomato'),
    ('Komkommer',    'groente', 'Concombre',      'Cucumber'),
    ('Ei',           'groente', 'Œuf',            'Egg'),
    ('Wortel',       'groente', 'Carotte',        'Carrot'),
    ('Mayonaise',    'saus',    'Mayonnaise',     'Mayonnaise'),
    ('Cocktailsaus', 'saus',    'Sauce cocktail', 'Cocktail sauce'),
    ('Pesto',        'saus',    'Pesto',          'Pesto');

-- Allergenen per ingrediënt. Hesp, sla, tomaat, komkommer en wortel bevatten er
-- geen. De id's worden op naam opgezocht: een tikfout in een naam geeft NULL en
-- laat het script falen, in plaats van de koppeling stil over te slaan.
INSERT INTO ingredient_allergen (ingredient_id, allergen_id)
SELECT (SELECT id FROM ingredients WHERE name = v.ingredient),
       (SELECT id FROM allergens   WHERE name = v.allergen)
FROM (VALUES
    ('Wit',          'Gluten'),
    ('Bruin',        'Gluten'),
    ('Meergranen',   'Gluten'),
    ('Meergranen',   'Sesamzaad'),
    ('Kaas',         'Melk'),
    ('Kip curry',    'Eieren'),
    ('Kip curry',    'Mosterd'),
    ('Kip curry',    'Selderij'),
    ('Tonijnsla',    'Vis'),
    ('Tonijnsla',    'Eieren'),
    ('Hummus',       'Sesamzaad'),
    ('Ei',           'Eieren'),
    ('Mayonaise',    'Eieren'),
    ('Mayonaise',    'Mosterd'),
    ('Cocktailsaus', 'Eieren'),
    ('Cocktailsaus', 'Mosterd'),
    ('Pesto',        'Melk'),
    ('Pesto',        'Noten')
) AS v (ingredient, allergen);
