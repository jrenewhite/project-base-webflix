TRUNCATE TABLE playback_events, payments, subscriptions, content_items, plans, users_app RESTART IDENTITY CASCADE;

INSERT INTO users_app (user_id, full_name, country_code, created_at) VALUES
  (1, 'Laura Marin', 'MX', '2026-05-01 10:00:00'),
  (2, 'Pablo Vega', 'CO', '2026-05-08 12:00:00'),
  (3, 'Sofia Luna', 'MX', '2026-05-15 19:30:00');

INSERT INTO plans (plan_id, plan_name, monthly_price, active) VALUES
  (1, 'Basic', 129.00, TRUE),
  (2, 'Standard', 179.00, TRUE),
  (3, 'Premium', 249.00, TRUE);

INSERT INTO subscriptions (subscription_id, user_id, plan_id, subscription_status, started_at, cancelled_at) VALUES
  (1001, 1, 2, 'active', '2026-05-02', NULL),
  (1002, 2, 1, 'active', '2026-05-10', NULL),
  (1003, 3, 3, 'cancelled', '2026-05-16', '2026-06-12');

INSERT INTO payments (payment_id, subscription_id, payment_status, amount, paid_at) VALUES
  (5001, 1001, 'confirmed', 179.00, '2026-06-02 08:00:00'),
  (5002, 1002, 'failed', 129.00, '2026-06-10 09:00:00'),
  (5003, 1003, 'confirmed', 249.00, '2026-06-01 07:45:00');

INSERT INTO content_items (content_id, title, content_type, genre) VALUES
  (201, 'Orbit City', 'series', 'sci-fi'),
  (202, 'Last Harbor', 'movie', 'drama'),
  (203, 'Code Hearts', 'series', 'romance');

INSERT INTO playback_events (event_id, user_id, content_id, played_at, watched_minutes) VALUES
  (9001, 1, 201, '2026-06-10 21:10:00', 42),
  (9002, 1, 203, '2026-06-11 20:05:00', 30),
  (9003, 2, 202, '2026-06-09 22:00:00', 110),
  (9004, 3, 201, '2026-06-05 18:40:00', 18);
