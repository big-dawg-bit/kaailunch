-- KaaiLunch: vertalingen, voorkeurstaal en akkoord met de afhaalvoorwaarden
-- Draait na de tabellen (01-08) en voor de seed-bestanden (20+).

-- Vertaalde namen. De kolom name blijft de Nederlandse naam en is verplicht;
-- name_fr en name_en mogen leeg zijn. Leeg (NULL) = de app toont de Nederlandse naam.
ALTER TABLE allergens
    ADD COLUMN name_fr TEXT NULL,
    ADD COLUMN name_en TEXT NULL;
COMMENT ON COLUMN allergens.name_fr IS 'Franse naam. Leeg (NULL) = de app toont de Nederlandse naam uit name.';
COMMENT ON COLUMN allergens.name_en IS 'Engelse naam. Leeg (NULL) = de app toont de Nederlandse naam uit name.';

ALTER TABLE ingredients
    ADD COLUMN name_fr TEXT NULL,
    ADD COLUMN name_en TEXT NULL;
COMMENT ON COLUMN ingredients.name_fr IS 'Franse naam. Leeg (NULL) = de app toont de Nederlandse naam uit name.';
COMMENT ON COLUMN ingredients.name_en IS 'Engelse naam. Leeg (NULL) = de app toont de Nederlandse naam uit name.';

ALTER TABLE sandwiches
    ADD COLUMN name_fr TEXT NULL,
    ADD COLUMN name_en TEXT NULL;
COMMENT ON COLUMN sandwiches.name_fr IS 'Franse naam. Leeg (NULL) = de app toont de Nederlandse naam uit name.';
COMMENT ON COLUMN sandwiches.name_en IS 'Engelse naam. Leeg (NULL) = de app toont de Nederlandse naam uit name.';

-- Taal waarin de gebruiker de app ziet.
ALTER TABLE users
    ADD COLUMN preferred_language TEXT NOT NULL DEFAULT 'nl'
        CONSTRAINT users_preferred_language_check CHECK (preferred_language IN ('nl', 'fr', 'en'));
COMMENT ON COLUMN users.preferred_language IS 'Taal waarin de gebruiker de app ziet: nl, fr of en. Standaard Nederlands.';

-- Akkoord met de afhaalvoorwaarden. Voor de betaling krijgt de student de melding
-- "afhalen op de afhaaldag binnen het afhaaluur, anders geen geld terug" en moet
-- hij daarmee akkoord gaan. Zonder akkoord kan een bestelling dus niet betaald zijn.
ALTER TABLE orders
    ADD COLUMN pickup_terms_accepted_at TIMESTAMPTZ NULL,
    ADD CONSTRAINT orders_terms_accepted_after_payment CHECK (
        status NOT IN ('paid', 'picked_up', 'not_picked_up') OR pickup_terms_accepted_at IS NOT NULL
    );
COMMENT ON COLUMN orders.pickup_terms_accepted_at IS 'Tijdstip waarop de gebruiker akkoord ging met de melding "afhalen op de afhaaldag binnen het afhaaluur, anders geen geld terug". Verplicht ingevuld bij de statussen paid, picked_up en not_picked_up.';
