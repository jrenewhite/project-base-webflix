-- Webflix starter schema

CREATE TABLE users_app (
  user_id INTEGER PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  country_code VARCHAR(10),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE plans (
  plan_id INTEGER PRIMARY KEY,
  plan_name VARCHAR(80) NOT NULL,
  monthly_price NUMERIC(10,2) NOT NULL CHECK (monthly_price >= 0),
  active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE subscriptions (
  subscription_id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users_app(user_id),
  plan_id INTEGER NOT NULL REFERENCES plans(plan_id),
  subscription_status VARCHAR(30) NOT NULL CHECK (subscription_status IN ('active', 'paused', 'cancelled')),
  started_at DATE NOT NULL,
  cancelled_at DATE
);

CREATE TABLE payments (
  payment_id INTEGER PRIMARY KEY,
  subscription_id INTEGER NOT NULL REFERENCES subscriptions(subscription_id),
  payment_status VARCHAR(30) NOT NULL CHECK (payment_status IN ('confirmed', 'failed', 'pending')),
  amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
  paid_at TIMESTAMP
);

CREATE TABLE content_items (
  content_id INTEGER PRIMARY KEY,
  title VARCHAR(160) NOT NULL,
  content_type VARCHAR(30) NOT NULL CHECK (content_type IN ('movie', 'series')),
  genre VARCHAR(60) NOT NULL
);

CREATE TABLE playback_events (
  event_id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users_app(user_id),
  content_id INTEGER NOT NULL REFERENCES content_items(content_id),
  played_at TIMESTAMP NOT NULL,
  watched_minutes INTEGER NOT NULL CHECK (watched_minutes >= 0)
  -- TODO: decidir si conviene episodio, dispositivo o perfil.
);
