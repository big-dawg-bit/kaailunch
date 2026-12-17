-- KaaiLunch: testdata voor de basistabellen (instellingen, allergenen, ingrediënten)

-- Instellingen. Alle waarden zijn tekst; de backend zet ze om.
--   order_deadline           : bestellen kan tot dit uur op de afhaaldag zelf.
--   cancel_days_before       : annuleren kan tot uiterlijk zoveel dagen voor de
--                              afhaaldag. De backend rekent dat uit in Brusselse
--                              tijd (Europe/Brussels), niet in UTC.
--   own_sandwich_price       : prijs van een eigen broodje, in euro.
--   own_sandwich_max_per_day : maximaal aantal eigen broodjes per dag.
INSERT INTO settings (key, value) VALUES
    ('order_deadline',           '10:40'),
    ('cancel_days_before',       '1'),
    ('own_sandwich_price',       '3.80'),
    ('own_sandwich_max_per_day', '20');

-- De 14 allergenen waarvoor de EU een meldingsplicht oplegt
-- (Verordening (EU) nr. 1169/2011, bijlage II).
INSERT INTO allergens (name) VALUES
    ('Gluten'),
    ('Schaaldieren'),
    ('Eieren'),
    ('Vis'),
    ('Pinda''s'),
    ('Soja'),
    ('Melk'),
    ('Noten'),
    ('Selderij'),
    ('Mosterd'),
    ('Sesamzaad'),
    ('Sulfiet'),
    ('Lupine'),
    ('Weekdieren');

INSERT INTO ingredients (name, type) VALUES
    ('Wit',          'brood'),
    ('Bruin',        'brood'),
    ('Meergranen',   'brood'),
    ('Kaas',         'beleg'),
    ('Hesp',         'beleg'),
    ('Kip curry',    'beleg'),
    ('Tonijnsla',    'beleg'),
    ('Hummus',       'beleg'),
    ('Sla',          'groente'),
    ('Tomaat',       'groente'),
    ('Komkommer',    'groente'),
    ('Ei',           'groente'),
    ('Wortel',       'groente'),
    ('Mayonaise',    'saus'),
    ('Cocktailsaus', 'saus'),
    ('Pesto',        'saus');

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
