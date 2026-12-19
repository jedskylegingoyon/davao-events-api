-- ==========================================
-- 1. DROP EXISTING OBJECTS
-- (wipes all data every time this file runs)
-- ==========================================

DROP TRIGGER IF EXISTS trg_events_updated_at;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS categories;


-- ==========================================
-- 2. CREATE CATEGORIES TABLE
-- ==========================================

CREATE TABLE categories (
    id INTEGER PRIMARY KEY,

    name TEXT NOT NULL UNIQUE
        CHECK (length(trim(name)) > 0),

    slug TEXT NOT NULL UNIQUE
        CHECK (length(trim(slug)) > 0),

    description TEXT
);


-- ==========================================
-- 3. CREATE EVENTS TABLE
-- ==========================================

CREATE TABLE events (
    id INTEGER PRIMARY KEY,

    title TEXT NOT NULL
        CHECK (
            length(trim(title)) > 0
            AND length(trim(title)) <= 200
        ),

    description TEXT,

    category_id INTEGER NOT NULL
        REFERENCES categories(id)
        ON DELETE RESTRICT,

    province TEXT
        CHECK (province IN (
            'Davao del Norte',
            'Davao del Sur',
            'Davao Oriental',
            'Davao de Oro',
            'Davao Occidental'
        )),

    city_or_municipality TEXT NOT NULL
        CHECK (length(trim(city_or_municipality)) > 0),

    venue TEXT,

    organizer TEXT NOT NULL
        CHECK (length(trim(organizer)) > 0),

    -- Dates: YYYY-MM-DD
    start_date TEXT NOT NULL,
    end_date TEXT,

    -- Times: HH:MM (24-hour)
    start_time TEXT,
    end_time TEXT,

    status TEXT NOT NULL DEFAULT 'scheduled'
        CHECK (status IN (
            'scheduled',
            'postponed',
            'cancelled',
            'completed'
        )),

    source_url TEXT,

    image_url TEXT,
    image_alt TEXT,
    image_credit TEXT,

    -- UTC, ISO 8601 (e.g. 2026-12-19T08:30:00Z)
    created_at TEXT NOT NULL
        DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),
    updated_at TEXT NOT NULL
        DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),


    -- ======================================
    -- 4. DATA VALIDATION CONSTRAINTS
    -- ======================================

    -- Date format must be a real YYYY-MM-DD date.
    -- "IS" is used because date() returns NULL for invalid input,
    -- and a CHECK that evaluates to NULL would pass.
    CHECK (date(start_date) IS start_date),
    CHECK (end_date IS NULL OR date(end_date) IS end_date),

    -- Time format must be a real HH:MM time.
    CHECK (
        start_time IS NULL
        OR (
            start_time GLOB '[0-2][0-9]:[0-5][0-9]'
            AND strftime('%H:%M', start_time) IS start_time
        )
    ),
    CHECK (
        end_time IS NULL
        OR (
            end_time GLOB '[0-2][0-9]:[0-5][0-9]'
            AND strftime('%H:%M', end_time) IS end_time
        )
    ),

    -- Davao City does not require a province.
    CHECK (
        (
            city_or_municipality = 'Davao City'
            AND province IS NULL
        )
        OR
        (
            city_or_municipality <> 'Davao City'
            AND province IS NOT NULL
        )
    ),

    -- End date cannot be earlier than start date.
    CHECK (
        end_date IS NULL
        OR end_date >= start_date
    ),

    -- End time must be after start time on a single-day event.
    CHECK (
        start_time IS NULL
        OR end_time IS NULL
        OR COALESCE(end_date, start_date) > start_date
        OR end_time > start_time
    ),

    -- Image URL requires alternative text.
    CHECK (
        image_url IS NULL
        OR (
            image_alt IS NOT NULL
            AND length(trim(image_alt)) > 0
        )
    )
);


-- ==========================================
-- 5. CREATE DATABASE INDEXES
-- ==========================================

CREATE INDEX idx_events_start_date
ON events (start_date);

CREATE INDEX idx_events_province_start_date
ON events (province, start_date);

CREATE INDEX idx_events_category_id
ON events (category_id);


-- ==========================================
-- 6. AUTO-UPDATE updated_at
-- ==========================================

CREATE TRIGGER trg_events_updated_at
AFTER UPDATE ON events
FOR EACH ROW
WHEN NEW.updated_at = OLD.updated_at
BEGIN
    UPDATE events
    SET updated_at = strftime('%Y-%m-%dT%H:%M:%SZ', 'now')
    WHERE id = NEW.id;
END;


-- ==========================================
-- END OF SCHEMA
-- ==========================================