-- A small online shop: customers place orders.
CREATE TYPE order_status AS ENUM ('pending', 'paid', 'shipped', 'refunded');

CREATE TABLE customers (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name       text        NOT NULL,
  email      text        NOT NULL UNIQUE,
  country    text        NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE orders (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id bigint        NOT NULL REFERENCES customers (id),
  status      order_status  NOT NULL DEFAULT 'pending',
  amount      numeric(10,2) NOT NULL,
  details     jsonb         NOT NULL DEFAULT '{}',
  created_at  timestamptz   NOT NULL DEFAULT now()
);

-- Exchange rates. Note: numeric WITHOUT precision (the type-trap chapter).
CREATE TABLE fx_rates (
  currency text PRIMARY KEY,
  usd_rate numeric NOT NULL
);
