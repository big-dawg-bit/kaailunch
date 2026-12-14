-- KaaiLunch: bestellingen

CREATE TABLE orders (
    id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id      INTEGER NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
    pickup_date  DATE NOT NULL,
    daily_number INTEGER NULL,
    status       TEXT NOT NULL DEFAULT 'awaiting_payment'
                 CHECK (status IN ('awaiting_payment', 'paid', 'cancelled', 'picked_up', 'not_picked_up')),
    total_price  NUMERIC(6,2) NOT NULL CHECK (total_price >= 0),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    cancelled_at TIMESTAMPTZ NULL,
    picked_up_at TIMESTAMPTZ NULL,
    CONSTRAINT orders_pickup_date_daily_number_key UNIQUE (pickup_date, daily_number),
    CONSTRAINT orders_no_number_before_payment CHECK (status <> 'awaiting_payment' OR daily_number IS NULL)
);
COMMENT ON TABLE orders IS 'Bestellingen van broodjes. Een bestelling wordt pas aanvaard bij de betaling en krijgt dan een dagnummer dat elke ophaaldag opnieuw bij 1 begint.';

CREATE INDEX orders_pickup_date_status_idx ON orders (pickup_date, status);
