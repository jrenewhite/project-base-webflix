TRUNCATE TABLE playback_events,episodes, profiles, payments, subscriptions, content_items, plans, users_app RESTART IDENTITY CASCADE;

INSERT INTO users_app (user_id, full_name, country_code, created_at) VALUES
  (1, 'Laura Marin', 'MX', '2026-05-01 10:00:00'), -- Cuenta Activa (Engagement alto)
  (2, 'Pablo Vega', 'CO', '2026-05-08 12:00:00'), -- Cuenta en Riesgo Crítico (Pago Fallido reciente + Inactividad)
  (3, 'Sofia Luna', 'MX', '2026-05-15 19:30:00'), -- Cuenta Cancelada
  (4, 'Carlos Mendoza', 'MX', '2026-06-01 09:00:00'); -- NUEVO: Cuenta en riesgo crítico

INSERT INTO plans (plan_id, plan_name, monthly_price, active) VALUES
  (1, 'Basic', 129.00, TRUE),
  (2, 'Standard', 179.00, TRUE),
  (3, 'Premium', 249.00, TRUE);

INSERT INTO subscriptions (subscription_id, user_id, plan_id, subscription_status, started_at, cancelled_at) VALUES
  (1001, 1, 2, 'active', '2026-05-02', NULL),
  (1002, 2, 1, 'active', '2026-05-10', NULL),
  (1003, 3, 3, 'cancelled', '2026-05-16', '2026-06-12'),
  (1004, 4, 3, 'paused', '2026-06-02', NULL); -- Pausada automáticamente por nuestra regla de negocio

INSERT INTO payments (payment_id, subscription_id, payment_status, amount, paid_at) VALUES
  (5001, 1001, 'confirmed', 179.00, '2026-06-02 08:00:00'),
  (5002, 1002, 'failed', 129.00, '2026-06-10 09:00:00'),
  (5003, 1003, 'confirmed', 249.00, '2026-06-01 07:45:00'),
  (5004, 1004, 'failed', 249.00, '2026-07-03 09:00:00'),
  (5005, 1002, 'confirmed', 129.00, '2026-06-12 14:30:00'),
  (5006, 1001, 'confirmed', 179.00, '2026-07-02 10:15:00');

INSERT INTO content_items (content_id, title, content_type, genre) VALUES
  (201, 'Orbit City', 'series', 'sci-fi'),
  (202, 'Last Harbor', 'movie', 'drama'),
  (203, 'Code Hearts', 'series', 'romance'),
  (204, 'Breaking Bad', 'series', 'drama'),
  (205, 'Interstellar', 'movie', 'sci-fi'),
  (206, 'Death Note', 'series', 'anime');
  
INSERT INTO profiles (profile_id, user_id, profile_name, avatar_url) VALUES
  (1, 1, 'Laura Principal', 'avatar_adult.png'),
  (2, 1, 'Laura Hija', 'avatar_office.png'),
  (3, 2, 'Pablo Personal', 'avatar_pablo.png'),
  (4, 3, 'Sofia Personal', 'avatar_sofia.png'),
  (5, 4, 'Carlos Papá', 'avatar_carlos.png'),
  (6, 4, 'Carlos Hijo', 'avatar_carlos_jr.png');

INSERT INTO episodes (episode_id, content_id, season_number, episode_number, title, duration_minutes) VALUES
  (1, 201, 1, 1, 'Pilot City', 45),
  (2, 201, 1, 2, 'The Dark Sector', 42),
  (3, 201, 1, 3, 'Lost Signals', 44),
  (4, 203, 1, 1, 'Syntax Error of Love', 30),
  (5, 204, 1, 1, 'Pilot', 58),
  (6, 204, 1, 2, 'Cat''s in the Bag...', 48),
  (7, 204, 1, 3, '...And the Bag''s in the River', 50),
  (8, 204, 1, 4, 'Cancer Man', 48),
  (9, 204, 1, 5, 'Gray Matter', 48),
  (10, 206, 1, 1, 'Rebirth', 23),
  (11, 206, 1, 2, 'Confrontation', 23),
  (12, 206, 1, 3, 'Dealings', 23),
  (13, 206, 1, 4, 'Pursuit', 23);

INSERT INTO playback_events (event_id, profile_id, content_id, episode_id, played_at, watched_minutes) VALUES
  (9001, 1, 201, 1, '2026-06-10 21:10:00', 42),
  (9002, 1, 203, 4, '2026-06-11 20:05:00', 30),
  (9003, 3, 202, NULL, '2026-06-09 22:00:00', 110),
  (9004, 4, 201, 1, '2026-06-05 18:40:00', 18),
  (9005, 2, 204, 5, '2026-07-04 15:00:00', 58),
  (9006, 2, 204, 6, '2026-07-05 11:00:00', 48);
