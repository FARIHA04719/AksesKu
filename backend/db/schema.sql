-- =====================================================================
-- AksesKu: skema PostgreSQL
-- Jalankan di pgAdmin: klik kanan database "aksesku" > Query Tool > buka file ini > F5
-- Aman dijalankan berulang (IF NOT EXISTS).
-- =====================================================================

CREATE TABLE IF NOT EXISTS users (
  id            SERIAL PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  username      VARCHAR(40)  NOT NULL UNIQUE,
  email         VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(100) NOT NULL,
  role          VARCHAR(10)  NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  created_at    TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Kebutuhan akses (filter di peta)
CREATE TABLE IF NOT EXISTS access_needs (
  code  VARCHAR(20) PRIMARY KEY,
  label VARCHAR(50) NOT NULL
);

-- Jenis fasilitas
CREATE TABLE IF NOT EXISTS facility_types (
  id   SERIAL PRIMARY KEY,
  name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS places (
  id              SERIAL PRIMARY KEY,
  name            VARCHAR(150) NOT NULL,
  category        VARCHAR(60)  NOT NULL,
  address         VARCHAR(255) NOT NULL,
  lat             DOUBLE PRECISION NOT NULL,
  lng             DOUBLE PRECISION NOT NULL,
  verified        BOOLEAN      NOT NULL DEFAULT FALSE,
  last_checked_at TIMESTAMPTZ,
  photo_url       TEXT,
  created_by      INTEGER REFERENCES users(id) ON DELETE SET NULL,
  created_at      TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_places_category ON places(category);

CREATE TABLE IF NOT EXISTS place_needs (
  place_id  INTEGER     NOT NULL REFERENCES places(id) ON DELETE CASCADE,
  need_code VARCHAR(20) NOT NULL REFERENCES access_needs(code) ON DELETE CASCADE,
  PRIMARY KEY (place_id, need_code)
);

-- Fasilitas pada tempat. status: pending (menunggu admin) / verified / rejected
CREATE TABLE IF NOT EXISTS facilities (
  id           SERIAL PRIMARY KEY,
  place_id     INTEGER NOT NULL REFERENCES places(id) ON DELETE CASCADE,
  type_id      INTEGER NOT NULL REFERENCES facility_types(id),
  note         TEXT    NOT NULL DEFAULT '',
  cond         VARCHAR(10) NOT NULL DEFAULT 'baik' CHECK (cond IN ('baik', 'rusak', 'tidak_ada')),
  status       VARCHAR(10) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'verified', 'rejected')),
  photo_url    TEXT,
  reject_reason TEXT,
  submitted_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  verified_at  TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS idx_facilities_place  ON facilities(place_id);
CREATE INDEX IF NOT EXISTS idx_facilities_status ON facilities(status);

CREATE TABLE IF NOT EXISTS reviews (
  id         SERIAL PRIMARY KEY,
  place_id   INTEGER NOT NULL REFERENCES places(id) ON DELETE CASCADE,
  user_id    INTEGER NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
  rating     SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment    TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (place_id, user_id)
);

CREATE TABLE IF NOT EXISTS favorites (
  user_id    INTEGER NOT NULL REFERENCES users(id)  ON DELETE CASCADE,
  place_id   INTEGER NOT NULL REFERENCES places(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, place_id)
);

-- Laporan kerusakan. status: dikirim -> diverifikasi -> diteruskan -> selesai / ditolak
CREATE TABLE IF NOT EXISTS reports (
  id            SERIAL PRIMARY KEY,
  place_id      INTEGER NOT NULL REFERENCES places(id) ON DELETE CASCADE,
  facility_id   INTEGER REFERENCES facilities(id) ON DELETE SET NULL,
  facility_type VARCHAR(60) NOT NULL,
  problem       VARCHAR(10) NOT NULL DEFAULT 'damaged' CHECK (problem IN ('damaged', 'missing', 'other')),
  description   TEXT NOT NULL,
  photo_url     TEXT,
  status        VARCHAR(15) NOT NULL DEFAULT 'dikirim'
                CHECK (status IN ('dikirim', 'diverifikasi', 'diteruskan', 'selesai', 'ditolak')),
  admin_note    TEXT,
  user_id       INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_reports_user   ON reports(user_id);
CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status);
