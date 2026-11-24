-- KinShield Initial Schema (PostgreSQL 16)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS family_rooms (
    room_id        VARCHAR(32) PRIMARY KEY,
    threshold_vnd  BIGINT NOT NULL DEFAULT 5000000,
    status         VARCHAR(32) NOT NULL DEFAULT 'MONITORING',
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS incident_reports (
    id                   VARCHAR(32) PRIMARY KEY,
    source               VARCHAR(32) NOT NULL,          -- XRAY | FAMILY_CALL
    room_id              VARCHAR(32) REFERENCES family_rooms(room_id) ON DELETE SET NULL,
    scam_category        TEXT NOT NULL,
    risk_score           INTEGER NOT NULL CHECK (risk_score BETWEEN 0 AND 100),
    level                VARCHAR(16) NOT NULL,          -- SAFE | WARN | BLOCK | LOCKDOWN
    summary              TEXT NOT NULL,
    indicators           JSONB NOT NULL DEFAULT '[]'::jsonb,
    amount_protected_vnd BIGINT,
    status               VARCHAR(32) NOT NULL DEFAULT 'DETECTED',
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_incident_reports_created_at
    ON incident_reports (created_at DESC);

CREATE TABLE IF NOT EXISTS community_denylist (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    indicator_type     VARCHAR(24) NOT NULL,            -- DOMAIN | URL | BANK_ACCOUNT | PHONE
    value              TEXT NOT NULL UNIQUE,
    brand_impersonated VARCHAR(64),
    source             VARCHAR(64) NOT NULL DEFAULT 'kinshield-community',
    verified           BOOLEAN NOT NULL DEFAULT TRUE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO family_rooms (room_id, threshold_vnd, status)
VALUES ('FAM-2026', 5000000, 'MONITORING')
ON CONFLICT (room_id) DO NOTHING;

INSERT INTO community_denylist (indicator_type, value, brand_impersonated, source)
VALUES
    ('DOMAIN', 'dichvucong-vneid-vn.top', 'VNeID', 'seed-vn-scam'),
    ('DOMAIN', 'm0mo-hoantien.xyz', 'MoMo', 'seed-vn-scam'),
    ('DOMAIN', 'giao-hang-nhanh-vn.top', 'GHN', 'seed-vn-scam'),
    ('DOMAIN', 'momo-tri-an.vip', 'MoMo', 'seed-vn-scam'),
    ('DOMAIN', 'vneid-capnhat.xyz', 'VNeID', 'seed-vn-scam')
ON CONFLICT (value) DO NOTHING;
