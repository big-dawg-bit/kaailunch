-- KaaiLunch: gebruikers en hun allergenen

CREATE TABLE users (
    id                   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name                 TEXT NOT NULL,
    email                TEXT NOT NULL UNIQUE,
    role                 TEXT NOT NULL CHECK (role IN ('student', 'teacher', 'kitchen')),
    auth_provider        TEXT NOT NULL CHECK (auth_provider IN ('entra_id', 'local')),
    entra_oid            UUID NULL UNIQUE,
    password_hash        TEXT NULL,
    photo_url            TEXT NULL,
    prefers_vegetarian   BOOLEAN NOT NULL DEFAULT FALSE,
    prefers_vegan        BOOLEAN NOT NULL DEFAULT FALSE,
    prefers_halal        BOOLEAN NOT NULL DEFAULT FALSE,
    payment_customer_ref TEXT NULL,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT users_password_hash_per_provider CHECK (
        (auth_provider = 'entra_id' AND password_hash IS NULL)
        OR (auth_provider = 'local' AND password_hash IS NOT NULL)
    ),
    CONSTRAINT users_entra_oid_per_provider CHECK (
        (auth_provider = 'entra_id' AND entra_oid IS NOT NULL)
        OR (auth_provider = 'local' AND entra_oid IS NULL)
    ),
    CONSTRAINT users_provider_per_role CHECK (
        (role = 'kitchen' AND auth_provider = 'local')
        OR (role IN ('student', 'teacher') AND auth_provider = 'entra_id')
    )
);
COMMENT ON TABLE users IS 'Gebruikers van KaaiLunch. Studenten en docenten loggen in via Microsoft (Entra ID), de keuken met werkmail en wachtwoord-hash.';
COMMENT ON COLUMN users.entra_oid IS 'Vast object-ID (oid) uit het Microsoft Entra ID-token. De backend herkent studenten en docenten hieraan, niet aan hun e-mail, want die kan veranderen.';
COMMENT ON COLUMN users.payment_customer_ref IS 'Enkel een klantreferentie bij de betaalprovider. Nooit kaartgegevens opslaan.';

CREATE TABLE user_allergen (
    user_id     INTEGER NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    allergen_id INTEGER NOT NULL REFERENCES allergens (id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, allergen_id)
);
COMMENT ON TABLE user_allergen IS 'Allergenen van een gebruiker. Optioneel in te vullen: dit zijn gezondheidsgegevens.';
