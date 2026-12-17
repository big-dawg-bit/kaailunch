-- KaaiLunch: interesse in uitverkochte broodjes, en indexen op foreign keys

CREATE TABLE sold_out_interest (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sandwich_id INTEGER NOT NULL REFERENCES sandwiches (id) ON DELETE CASCADE,
    user_id     INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    pickup_date DATE NOT NULL,
    clicked_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    -- Eén klik per gebruiker, broodje en dag telt.
    CONSTRAINT sold_out_interest_user_sandwich_date_key UNIQUE (user_id, sandwich_id, pickup_date)
);
COMMENT ON TABLE sold_out_interest IS 'Kliks op een uitverkocht broodje: wie had het broodje op welke ophaaldag nog willen bestellen. Per gebruiker, broodje en dag telt maar één klik. De kliks verdwijnen samen met de gebruiker of het broodje (ON DELETE CASCADE).';

-- Dient de foreign key op sandwich_id en de statistiek "hoeveel interesse was er
-- voor dit broodje op die dag".
CREATE INDEX sold_out_interest_sandwich_id_pickup_date_idx ON sold_out_interest (sandwich_id, pickup_date);

-- Indexen op de foreign keys die er nog geen hadden. PostgreSQL maakt zelf geen
-- index op de verwijzende kolom; zonder index moet het bij elke DELETE of UPDATE
-- in de oudertabel de hele kindtabel doorlopen, en joins vanuit de oudertabel
-- zijn traag. Een foreign key die al vooraan in een primaire sleutel of unieke
-- index staat (bv. sandwich_ingredient.sandwich_id) heeft geen extra index nodig.
CREATE INDEX ingredient_allergen_allergen_id_idx     ON ingredient_allergen (allergen_id);
CREATE INDEX user_allergen_allergen_id_idx           ON user_allergen (allergen_id);
CREATE INDEX sandwich_ingredient_ingredient_id_idx   ON sandwich_ingredient (ingredient_id);
CREATE INDEX week_offer_sandwich_sandwich_id_idx     ON week_offer_sandwich (sandwich_id);
CREATE INDEX orders_user_id_idx                      ON orders (user_id);
CREATE INDEX order_items_sandwich_id_idx             ON order_items (sandwich_id);
CREATE INDEX order_item_ingredient_ingredient_id_idx ON order_item_ingredient (ingredient_id);
