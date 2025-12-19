DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS alerts CASCADE;
DROP TABLE IF EXISTS relations CASCADE;
DROP TABLE IF EXISTS devices CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    national_id VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE NOT NULL,
    role VARCHAR(20) CHECK (role IN ('elder', 'relative', 'volunteer')) NOT NULL,
    password_hash TEXT NOT NULL,
    fcm_token TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE devices (
    id SERIAL PRIMARY KEY,
    device_code VARCHAR(50) UNIQUE NOT NULL,
    sim_number VARCHAR(30),
    owner_id INT REFERENCES users(id) ON DELETE SET NULL,
    last_contact TIMESTAMP,
    status VARCHAR(20) CHECK (status IN ('active', 'inactive', 'no_response')) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE alerts (
    id SERIAL PRIMARY KEY,
    device_id INT REFERENCES devices(id) ON DELETE CASCADE,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    alert_type VARCHAR(50)
      CHECK (alert_type IN ('medical', 'fall', 'social', 'other')) NOT NULL,
    coordinates VARCHAR(100),
    event_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    message TEXT,
    status VARCHAR(20)
      CHECK (status IN ('pending', 'in_progress', 'resolved')) DEFAULT 'pending'
);

CREATE INDEX idx_alerts_status_time ON alerts (status, event_time DESC);

CREATE TABLE relations (
    id SERIAL PRIMARY KEY,
    elder_id INT REFERENCES users(id) ON DELETE CASCADE,
    supporter_id INT REFERENCES users(id) ON DELETE CASCADE,
    relation_type VARCHAR(20)
      CHECK (relation_type IN ('relative', 'volunteer')) NOT NULL,
    status VARCHAR(20)
      CHECK (status IN ('pending', 'accepted', 'rejected')) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (elder_id, supporter_id)
);

CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    alert_id INT REFERENCES alerts(id) ON DELETE CASCADE,
    event_type VARCHAR(50) NOT NULL,
    content JSONB,a
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE VIEW vw_alerts_full AS
SELECT 
    a.id AS alert_id,
    u.full_name AS user_name,
    d.device_code,
    a.alert_type,
    a.coordinates,
    a.event_time,
    a.status
FROM alerts a
JOIN users u ON a.user_id = u.id
LEFT JOIN devices d ON a.device_id = d.id;
