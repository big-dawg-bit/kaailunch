-- KaaiLunch: broodjes en hun ingrediënten

CREATE TABLE sandwiches (
    id            INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          TEXT NOT NULL,
    price         NUMERIC(6,2) NOT NULL CHECK (price >= 0),
    max_per_day   INTEGER NOT NULL CHECK (max_per_day > 0),
    is_vegetarian BOOLEAN NOT NULL DEFAULT FALSE,
    is_vegan      BOOLEAN NOT NULL DEFAULT FALSE,
    is_halal      BOOLEAN NOT NULL DEFAULT FALSE,
    is_active     BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT sandwiches_vegan_is_vegetarian CHECK (NOT is_vegan OR is_vegetarian)
);
COMMENT ON TABLE sandwiches IS 'Broodjes die studenten en docenten kunnen reserveren, met prijs en maximaal aantal per dag.';

CREATE TABLE sandwich_ingredient (
    sandwich_id   INTEGER NOT NULL REFERENCES sandwiches (id) ON DELETE CASCADE,
    ingredient_id INTEGER NOT NULL REFERENCES ingredients (id) ON DELETE RESTRICT,
    PRIMARY KEY (sandwich_id, ingredient_id)
);
COMMENT ON TABLE sandwich_ingredient IS 'Koppeling tussen broodjes en de ingrediënten waaruit ze bestaan. Een ingrediënt dat in een broodje zit, kan niet verwijderd worden (ON DELETE RESTRICT); de keuken zet het dan op is_available = false.';
