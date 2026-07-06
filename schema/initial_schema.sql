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

-- Extensiones Técnicas del Proyecto Webflix - Daniel de Jesus Nogales Escalona

-- 1. Crear tabla de perfiles independientes por hogar
CREATE TABLE profiles (
  profile_id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users_app(user_id) ON DELETE CASCADE,
  profile_name VARCHAR(60) NOT NULL,
  avatar_url VARCHAR(255),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Crear tabla de episodios para desglosar las series del catálogo
CREATE TABLE episodes (
  episode_id INTEGER PRIMARY KEY,
  content_id INTEGER NOT NULL REFERENCES content_items(content_id) ON DELETE CASCADE,
  season_number INTEGER NOT NULL CHECK (season_number > 0),
  episode_number INTEGER NOT NULL CHECK (episode_number > 0),
  title VARCHAR(160) NOT NULL,
  duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0)
);

-- 3. Modificar la tabla de eventos de reproducción para cambiar su granularidad
-- Eliminamos la referencia global y agregamos profile_id y episode_id (nullable para películas)
ALTER TABLE playback_events DROP CONSTRAINT playback_events_user_id_fkey;
ALTER TABLE playback_events DROP COLUMN user_id;

ALTER TABLE playback_events ADD COLUMN profile_id INTEGER REFERENCES profiles(profile_id) ON DELETE CASCADE;
ALTER TABLE playback_events ADD COLUMN episode_id INTEGER REFERENCES episodes(episode_id) ON DELETE SET NULL;

-- 4. Creación del índice compuesto para optimizar consultas de inactividad por perfil
CREATE INDEX idx_playback_perf_time ON playback_events(played_at, profile_id);