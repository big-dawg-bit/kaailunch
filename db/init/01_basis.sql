-- KaaiLunch: basistabellen (allergenen, ingrediënten, instellingen)

CREATE TABLE allergens (
    id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);
COMMENT ON TABLE allergens IS 'Allergenen die in ingrediënten kunnen voorkomen.';

CREATE TABLE ingredients (
    id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name         TEXT NOT NULL,
    type         TEXT NOT NULL CHECK (type IN ('brood', 'beleg', 'groente', 'saus')),
    is_available BOOLEAN NOT NULL DEFAULT TRUE
);
COMMENT ON TABLE ingredients IS 'Ingrediënten waarmee broodjes samengesteld worden.';

CREATE TABLE ingredient_allergen (
    ingredient_id INTEGER NOT NULL REFERENCES ingredients (id) ON DELETE CASCADE,
    allergen_id   INTEGER NOT NULL REFERENCES allergens (id) ON DELETE CASCADE,
    PRIMARY KEY (ingredient_id, allergen_id)
);
COMMENT ON TABLE ingredient_allergen IS 'Koppeling tussen ingrediënten en de allergenen die ze bevatten.';

CREATE TABLE settings (
    key   TEXT PRIMARY KEY,
    value TEXT
);
COMMENT ON TABLE settings IS 'Algemene instellingen van de applicatie als sleutel-waardeparen.';
