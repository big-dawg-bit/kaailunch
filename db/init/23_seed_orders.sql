-- KaaiLunch: testbestellingen voor woensdag 9 december 2026
-- ENKEL TESTDATA. Bouwt voort op de broodjes (21) en gebruikers (22). Elke
-- bestelling staat in één statement: de bestelling, haar regels en haar betaling.
-- Id's worden op naam of e-mail opgezocht; een tikfout laat het script falen.
-- Alle tijdstippen zijn Belgische wintertijd (+01).
--
-- Overzicht:
--   nr 1  paid              Youssef  1x kaas + 1x kip curry      € 6,50
--   nr 2  paid              Lina     eigen broodje               € 3,80
--   nr 3  picked_up         Sarah    1x hummus                   € 3,50
--   nr 4  paid              Youssef  2x tonijnsla                € 7,00
--   nr 5  paid              Sarah    3x tonijnsla                € 10,50
--   nr 6  cancelled         Lina     1x kaas, terugbetaald       € 3,00
--   -     awaiting_payment  Sarah    1x smos hesp-kaas           € 4,00
-- pickup_terms_accepted_at is ingevuld bij elke bestelling die betaald is of was.

-- Nr 1: betaald, twee klaarbroodjes.
WITH o AS (
    INSERT INTO orders (user_id, pickup_date, daily_number, status, total_price, created_at, pickup_terms_accepted_at)
    VALUES ((SELECT id FROM users WHERE email = 'youssef.elamrani@student.kaailunch.test'),
            '2026-12-09', 1, 'paid', 6.50, '2026-12-08 09:15:00+01', '2026-12-08 09:16:00+01')
    RETURNING id
), i AS (
    INSERT INTO order_items (order_id, sandwich_id, quantity, unit_price)
    SELECT o.id,
           (SELECT id    FROM sandwiches WHERE name = v.sandwich),
           v.quantity,
           (SELECT price FROM sandwiches WHERE name = v.sandwich)
    FROM o CROSS JOIN (VALUES ('Broodje kaas', 1), ('Broodje kip curry', 1)) AS v (sandwich, quantity)
)
INSERT INTO payments (order_id, provider, provider_ref, amount, status, paid_at)
SELECT o.id, 'bancontact', 'TEST-BC-0001', 6.50, 'succeeded', '2026-12-08 09:17:00+01' FROM o;

-- Nr 2: betaald, een eigen broodje. sandwich_id blijft NULL; de ingrediënten staan
-- in order_item_ingredient en combo_key wordt uit hun gesorteerde id's opgebouwd.
-- Lina is vegetarisch en allergisch voor noten en pinda's: dit broodje past daarbij.
WITH o AS (
    INSERT INTO orders (user_id, pickup_date, daily_number, status, total_price, created_at, pickup_terms_accepted_at)
    VALUES ((SELECT id FROM users WHERE email = 'lina.peeters@student.kaailunch.test'),
            '2026-12-09', 2, 'paid', 3.80, '2026-12-08 10:02:00+01', '2026-12-08 10:03:00+01')
    RETURNING id
), ing AS (
    SELECT id FROM ingredients WHERE name IN ('Bruin', 'Kaas', 'Sla', 'Tomaat', 'Komkommer')
), i AS (
    INSERT INTO order_items (order_id, quantity, unit_price, combo_key)
    SELECT o.id, 1, 3.80, (SELECT string_agg(id::text, '-' ORDER BY id) FROM ing)
    FROM o
    RETURNING id
), oii AS (
    INSERT INTO order_item_ingredient (order_item_id, ingredient_id)
    SELECT i.id, ing.id FROM i CROSS JOIN ing
)
INSERT INTO payments (order_id, provider, provider_ref, amount, status, paid_at)
SELECT o.id, 'payconiq', 'TEST-PQ-0001', 3.80, 'succeeded', '2026-12-08 10:04:00+01' FROM o;

-- Nr 3: afgehaald op de afhaaldag, binnen het afhaaluur.
WITH o AS (
    INSERT INTO orders (user_id, pickup_date, daily_number, status, total_price, created_at, pickup_terms_accepted_at, picked_up_at)
    VALUES ((SELECT id FROM users WHERE email = 'sarah.janssens@kaailunch.test'),
            '2026-12-09', 3, 'picked_up', 3.50, '2026-12-08 12:30:00+01', '2026-12-08 12:30:30+01', '2026-12-09 12:05:00+01')
    RETURNING id
), i AS (
    INSERT INTO order_items (order_id, sandwich_id, quantity, unit_price)
    SELECT o.id,
           (SELECT id    FROM sandwiches WHERE name = 'Broodje hummus'),
           1,
           (SELECT price FROM sandwiches WHERE name = 'Broodje hummus')
    FROM o
)
INSERT INTO payments (order_id, provider, provider_ref, amount, status, paid_at)
SELECT o.id, 'bancontact', 'TEST-BC-0002', 3.50, 'succeeded', '2026-12-08 12:31:00+01' FROM o;

-- Nr 4 en 5: samen 5 betaalde tonijnsla's. Broodje tonijnsla heeft max_per_day 5
-- en is daarmee uitverkocht voor 9 december. Bewust verdeeld over twee
-- bestellingen (2 + 3), zodat de backend de aantallen moet optellen en niet
-- gewoon de regels mag tellen.
WITH o AS (
    INSERT INTO orders (user_id, pickup_date, daily_number, status, total_price, created_at, pickup_terms_accepted_at)
    VALUES ((SELECT id FROM users WHERE email = 'youssef.elamrani@student.kaailunch.test'),
            '2026-12-09', 4, 'paid', 7.00, '2026-12-08 13:08:00+01', '2026-12-08 13:09:00+01')
    RETURNING id
), i AS (
    INSERT INTO order_items (order_id, sandwich_id, quantity, unit_price)
    SELECT o.id,
           (SELECT id    FROM sandwiches WHERE name = 'Broodje tonijnsla'),
           2,
           (SELECT price FROM sandwiches WHERE name = 'Broodje tonijnsla')
    FROM o
)
INSERT INTO payments (order_id, provider, provider_ref, amount, status, paid_at)
SELECT o.id, 'payconiq', 'TEST-PQ-0002', 7.00, 'succeeded', '2026-12-08 13:10:00+01' FROM o;

WITH o AS (
    INSERT INTO orders (user_id, pickup_date, daily_number, status, total_price, created_at, pickup_terms_accepted_at)
    VALUES ((SELECT id FROM users WHERE email = 'sarah.janssens@kaailunch.test'),
            '2026-12-09', 5, 'paid', 10.50, '2026-12-08 13:38:00+01', '2026-12-08 13:39:00+01')
    RETURNING id
), i AS (
    INSERT INTO order_items (order_id, sandwich_id, quantity, unit_price)
    SELECT o.id,
           (SELECT id    FROM sandwiches WHERE name = 'Broodje tonijnsla'),
           3,
           (SELECT price FROM sandwiches WHERE name = 'Broodje tonijnsla')
    FROM o
)
INSERT INTO payments (order_id, provider, provider_ref, amount, status, paid_at)
SELECT o.id, 'bancontact', 'TEST-BC-0003', 10.50, 'succeeded', '2026-12-08 13:40:00+01' FROM o;

-- Geannuleerd: betaald en de dag voor de afhaaldag geannuleerd (binnen
-- cancel_days_before), dus terugbetaald. Ze was betaald voor ze geannuleerd
-- werd en houdt dus haar dagnummer 6: nummers worden nooit hergebruikt.
WITH o AS (
    INSERT INTO orders (user_id, pickup_date, daily_number, status, total_price, created_at, pickup_terms_accepted_at, cancelled_at)
    VALUES ((SELECT id FROM users WHERE email = 'lina.peeters@student.kaailunch.test'),
            '2026-12-09', 6, 'cancelled', 3.00, '2026-12-08 14:18:00+01', '2026-12-08 14:19:00+01', '2026-12-08 16:45:00+01')
    RETURNING id
), i AS (
    INSERT INTO order_items (order_id, sandwich_id, quantity, unit_price)
    SELECT o.id,
           (SELECT id    FROM sandwiches WHERE name = 'Broodje kaas'),
           1,
           (SELECT price FROM sandwiches WHERE name = 'Broodje kaas')
    FROM o
)
INSERT INTO payments (order_id, provider, provider_ref, amount, status, paid_at, refunded_at)
SELECT o.id, 'payconiq', 'TEST-PQ-0003', 3.00, 'refunded', '2026-12-08 14:20:00+01', '2026-12-08 16:45:00+01' FROM o;

-- Wacht op betaling: nog geen dagnummer, geen akkoord en geen betaling.
WITH o AS (
    INSERT INTO orders (user_id, pickup_date, status, total_price, created_at)
    VALUES ((SELECT id FROM users WHERE email = 'sarah.janssens@kaailunch.test'),
            '2026-12-09', 'awaiting_payment', 4.00, '2026-12-09 08:50:00+01')
    RETURNING id
)
INSERT INTO order_items (order_id, sandwich_id, quantity, unit_price)
SELECT o.id,
       (SELECT id    FROM sandwiches WHERE name = 'Smos hesp-kaas'),
       1,
       (SELECT price FROM sandwiches WHERE name = 'Smos hesp-kaas')
FROM o;

-- Drie klikken op het uitverkochte Broodje tonijnsla voor 9 december, allemaal
-- nadat het laatste verkocht was (8 december, 13:40).
INSERT INTO sold_out_interest (sandwich_id, user_id, pickup_date, clicked_at)
SELECT (SELECT id FROM sandwiches WHERE name  = 'Broodje tonijnsla'),
       (SELECT id FROM users      WHERE email = v.email),
       '2026-12-09',
       v.clicked_at::timestamptz
FROM (VALUES
    ('lina.peeters@student.kaailunch.test',     '2026-12-08 14:05:00+01'),
    ('youssef.elamrani@student.kaailunch.test', '2026-12-08 17:30:00+01'),
    ('sarah.janssens@kaailunch.test',           '2026-12-09 08:45:00+01')
) AS v (email, clicked_at);
