-- KaaiLunch: voorbeeldqueries voor de keuken en de statistieken
--
-- Dit bestand staat bewust NIET in db/init en wordt dus niet automatisch
-- uitgevoerd. Uitvoeren tegen de draaiende database:
--
--   docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < db/queries.sql
--
-- De datum 2026-12-09 is de afhaaldag uit de testdata (23_seed_orders.sql); de
-- backend geeft die mee als parameter.
--
-- "Betaald" betekent hier: de bestelling is betaald en niet geannuleerd, dus de
-- statussen paid, picked_up en not_picked_up. Een broodje dat al afgehaald is,
-- moest ook gemaakt worden en telt dus mee. Bestellingen die nog op betaling
-- wachten of geannuleerd zijn, tellen niet mee.


-- 1. Dagoverzicht keuken: hoeveel stuks van elk broodje moeten er gemaakt worden
--    voor de afhaaldag? Alle eigen broodjes staan samen op één regel.
SELECT COALESCE(s.name, 'Eigen broodje') AS broodje,
       SUM(oi.quantity)                  AS aantal
FROM order_items oi
JOIN orders o          ON o.id = oi.order_id
LEFT JOIN sandwiches s ON s.id = oi.sandwich_id
WHERE o.pickup_date = DATE '2026-12-09'
  AND o.status IN ('paid', 'picked_up', 'not_picked_up')
GROUP BY s.id, s.name
ORDER BY aantal DESC, broodje;


-- 2. Dagoverzicht per dagnummer: welke broodjes horen bij welk nummer? Bij een
--    eigen broodje staan de ingrediënten erbij, in de volgorde waarin het
--    belegd wordt (brood, beleg, groente, saus).
SELECT o.daily_number                    AS nummer,
       o.status,
       COALESCE(s.name, 'Eigen broodje') AS broodje,
       oi.quantity                       AS aantal,
       (SELECT string_agg(i.name, ', ' ORDER BY array_position(ARRAY['brood', 'beleg', 'groente', 'saus'], i.type), i.name)
        FROM order_item_ingredient oii
        JOIN ingredients i ON i.id = oii.ingredient_id
        WHERE oii.order_item_id = oi.id) AS ingredienten
FROM orders o
JOIN order_items oi    ON oi.order_id = o.id
LEFT JOIN sandwiches s ON s.id = oi.sandwich_id
WHERE o.pickup_date = DATE '2026-12-09'
  AND o.status IN ('paid', 'picked_up', 'not_picked_up')
ORDER BY o.daily_number, oi.id;


-- 3. Statistiek: hoe vaak werd er geklikt op een uitverkocht broodje? Per
--    gebruiker, broodje en dag telt maar één klik, dus dit is ook het aantal
--    gemiste verkopen waarvan we weten.
SELECT s.name   AS broodje,
       COUNT(*) AS klikken
FROM sold_out_interest soi
JOIN sandwiches s ON s.id = soi.sandwich_id
GROUP BY s.id, s.name
ORDER BY klikken DESC, broodje;


-- 4. Populairste eigen broodjes. Dezelfde combinatie van ingrediënten heeft
--    dezelfde combo_key, dus groeperen op combo_key telt ze samen. De namen van
--    de ingrediënten worden uit de id's in de combo_key opgezocht.
SELECT oi.combo_key,
       SUM(oi.quantity) AS aantal,
       (SELECT string_agg(i.name, ', ' ORDER BY array_position(ARRAY['brood', 'beleg', 'groente', 'saus'], i.type), i.name)
        FROM ingredients i
        WHERE i.id = ANY (string_to_array(oi.combo_key, '-')::int[])) AS ingredienten
FROM order_items oi
JOIN orders o ON o.id = oi.order_id
WHERE oi.combo_key IS NOT NULL
  AND o.status IN ('paid', 'picked_up', 'not_picked_up')
GROUP BY oi.combo_key
ORDER BY aantal DESC, oi.combo_key;
