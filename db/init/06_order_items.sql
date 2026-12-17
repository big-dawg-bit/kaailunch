-- KaaiLunch: de broodjes binnen een bestelling
--
-- Een bestelregel is ofwel een klaarbroodje, ofwel een eigen broodje:
--   * klaarbroodje: sandwich_id is ingevuld, combo_key is NULL.
--   * eigen broodje: sandwich_id is NULL; de gekozen ingrediënten staan in
--     order_item_ingredient en combo_key bevat de oplopend gesorteerde
--     ingredient-id's, gescheiden door een streepje (bv. '3-8-12').
-- Dankzij combo_key kunnen dezelfde eigen broodjes samen geteld worden in de
-- statistieken, zonder telkens de ingrediënten te moeten vergelijken.

CREATE TABLE order_items (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id    INTEGER NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    sandwich_id INTEGER NULL REFERENCES sandwiches (id) ON DELETE RESTRICT,
    quantity    INTEGER NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC(6,2) NOT NULL CHECK (unit_price >= 0),
    combo_key   TEXT NULL CONSTRAINT order_items_combo_key_format CHECK (combo_key ~ '^[0-9]+(-[0-9]+)*$'),
    -- Precies één van beide: een klaarbroodje (sandwich_id) of een eigen broodje (combo_key).
    CONSTRAINT order_items_sandwich_or_combo CHECK ((sandwich_id IS NULL) <> (combo_key IS NULL))
);
COMMENT ON TABLE order_items IS 'Regels van een bestelling. Een klaarbroodje heeft een sandwich_id. Een eigen broodje heeft sandwich_id NULL en een combo_key; zijn ingrediënten staan in order_item_ingredient. unit_price is de prijs per stuk op het moment van bestellen.';
COMMENT ON COLUMN order_items.combo_key IS 'Alleen voor eigen broodjes: de oplopend gesorteerde ingredient-id''s, gescheiden door een streepje (bv. ''3-8-12''). Zo kunnen dezelfde eigen broodjes samen geteld worden in de statistieken.';

CREATE INDEX order_items_order_id_idx ON order_items (order_id);

CREATE TABLE order_item_ingredient (
    order_item_id INTEGER NOT NULL REFERENCES order_items (id) ON DELETE CASCADE,
    ingredient_id INTEGER NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    PRIMARY KEY (order_item_id, ingredient_id)
);
COMMENT ON TABLE order_item_ingredient IS 'Ingrediënten van een eigen broodje in een bestelling. Klaarbroodjes hebben hier geen rijen: hun ingrediënten staan in sandwich_ingredient. Een ingrediënt dat ooit besteld is, kan niet verwijderd worden (ON DELETE RESTRICT).';
