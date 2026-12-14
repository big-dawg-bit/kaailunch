-- KaaiLunch: bestellingen

CREATE TABLE orders (
    id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id      INTEGER NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    pickup_date  DATE NOT NULL,
    daily_number INTEGER NULL CONSTRAINT orders_daily_number_positive CHECK (daily_number > 0),
    status       TEXT NOT NULL DEFAULT 'awaiting_payment'
                 CHECK (status IN ('awaiting_payment', 'paid', 'cancelled', 'picked_up', 'not_picked_up')),
    total_price  NUMERIC(6,2) NOT NULL CHECK (total_price >= 0),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    cancelled_at TIMESTAMPTZ NULL,
    picked_up_at TIMESTAMPTZ NULL,
    CONSTRAINT orders_pickup_date_daily_number_key UNIQUE (pickup_date, daily_number),
    CONSTRAINT orders_no_number_before_payment CHECK (status <> 'awaiting_payment' OR daily_number IS NULL),
    CONSTRAINT orders_number_after_payment CHECK (
        status NOT IN ('paid', 'picked_up', 'not_picked_up') OR daily_number IS NOT NULL
    ),
    CONSTRAINT orders_cancelled_at_matches_status CHECK ((status = 'cancelled') = (cancelled_at IS NOT NULL)),
    CONSTRAINT orders_picked_up_at_matches_status CHECK ((status = 'picked_up') = (picked_up_at IS NOT NULL))
);
COMMENT ON TABLE orders IS 'Bestellingen van broodjes. Een bestelling wordt pas aanvaard bij de betaling en krijgt dan een dagnummer dat elke ophaaldag opnieuw bij 1 begint. Een bestelling die geannuleerd wordt voor de betaling heeft geen nummer; wordt ze na de betaling geannuleerd, dan houdt ze haar nummer, want nummers worden nooit hergebruikt.';

CREATE INDEX orders_pickup_date_status_idx ON orders (pickup_date, status);
