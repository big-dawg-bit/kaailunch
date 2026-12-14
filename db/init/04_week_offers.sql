-- KaaiLunch: weekaanbod en de broodjes die erin zitten

CREATE TABLE week_offers (
    id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    week_start   DATE NOT NULL UNIQUE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    published_at TIMESTAMPTZ NULL,
    CONSTRAINT week_offers_week_start_monday CHECK (EXTRACT(ISODOW FROM week_start) = 1),
    CONSTRAINT week_offers_published_matches_published_at CHECK (is_published = (published_at IS NOT NULL))
);
COMMENT ON TABLE week_offers IS 'Weekaanbod van broodjes, per week aangeduid met de startdatum. Pas na publicatie zichtbaar voor studenten en docenten.';

CREATE TABLE week_offer_sandwich (
    week_offer_id INTEGER NOT NULL REFERENCES week_offers (id) ON DELETE CASCADE,
    sandwich_id   INTEGER NOT NULL REFERENCES sandwiches (id) ON DELETE RESTRICT,
    PRIMARY KEY (week_offer_id, sandwich_id)
);
COMMENT ON TABLE week_offer_sandwich IS 'Koppeling tussen een weekaanbod en de broodjes die die week te reserveren zijn. Een broodje dat in een weekaanbod zat, kan niet verwijderd worden (ON DELETE RESTRICT); de keuken zet het dan op is_active = false.';
