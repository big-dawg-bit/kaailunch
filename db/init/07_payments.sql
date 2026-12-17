-- KaaiLunch: betalingen
--
-- We bewaren nooit kaart- of rekeninggegevens. Van een betaling houden we enkel
-- het bedrag, de status en de referentie bij de betaalprovider bij; al de rest
-- blijft bij de provider.

CREATE TABLE payments (
    id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id     INTEGER NOT NULL REFERENCES orders (id) ON DELETE RESTRICT,
    provider     TEXT NOT NULL CHECK (provider IN ('bancontact', 'payconiq')),
    provider_ref TEXT NOT NULL,
    amount       NUMERIC(6,2) NOT NULL CHECK (amount >= 0),
    status       TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending', 'succeeded', 'failed', 'refunded')),
    paid_at      TIMESTAMPTZ NULL,
    refunded_at  TIMESTAMPTZ NULL,
    CONSTRAINT payments_provider_provider_ref_key UNIQUE (provider, provider_ref),
    -- Een terugbetaalde betaling is eerst geslaagd en houdt dus haar paid_at.
    CONSTRAINT payments_paid_at_matches_status CHECK ((status IN ('succeeded', 'refunded')) = (paid_at IS NOT NULL)),
    CONSTRAINT payments_refunded_at_matches_status CHECK ((status = 'refunded') = (refunded_at IS NOT NULL))
);
COMMENT ON TABLE payments IS 'Betalingen van bestellingen via Bancontact of Payconiq. We bewaren nooit kaart- of rekeninggegevens, enkel het bedrag, de status en de referentie bij de betaalprovider. Een bestelling met een betaling kan niet verwijderd worden (ON DELETE RESTRICT).';
COMMENT ON COLUMN payments.provider_ref IS 'Referentie van de betaling bij de betaalprovider. Bevat nooit kaart- of rekeninggegevens.';

CREATE INDEX payments_order_id_idx ON payments (order_id);

-- Een bestelling kan maar één keer echt betaald zijn: hoogstens één betaling met
-- status succeeded of refunded. Wachtende en mislukte pogingen mogen meerdere
-- keren voorkomen.
CREATE UNIQUE INDEX payments_one_successful_per_order_idx ON payments (order_id)
    WHERE status IN ('succeeded', 'refunded');
