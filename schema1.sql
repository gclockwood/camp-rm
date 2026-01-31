-- =============================================================================
-- CRM for Summer Camps - Postgres 17/18 Optimized Migration
-- =============================================================================

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- For fuzzy text search

-- =============================================================================
-- ENUM TYPES
-- =============================================================================

CREATE TYPE family_role AS ENUM (
    'parent',
    'guardian',
    'emergency_contact',
    'other_adult'
);

CREATE TYPE phone_type AS ENUM (
    'mobile',
    'home',
    'work'
);

-- =============================================================================
-- CORE PERSON TABLES
-- =============================================================================

CREATE TABLE parents (
                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         first_name VARCHAR(255) NOT NULL,
                         last_name VARCHAR(255) NOT NULL,
                         address_line_1 VARCHAR(255),
                         address_line_2 VARCHAR(255),
                         city VARCHAR(100),
                         state VARCHAR(50),
                         postal_code VARCHAR(20),
                         country VARCHAR(100) DEFAULT 'USA',
                         custom_fields JSONB DEFAULT '{}' NOT NULL,
                         source_id VARCHAR(255),
                         created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         CONSTRAINT parents_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object')
);

CREATE TABLE campers (
                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         first_name VARCHAR(255) NOT NULL,
                         last_name VARCHAR(255) NOT NULL,
                         date_of_birth DATE,
                         address_line_1 VARCHAR(255),
                         address_line_2 VARCHAR(255),
                         city VARCHAR(100),
                         state VARCHAR(50),
                         postal_code VARCHAR(20),
                         country VARCHAR(100) DEFAULT 'USA',
                         custom_fields JSONB DEFAULT '{}' NOT NULL,
                         source_id VARCHAR(255),
                         created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         CONSTRAINT campers_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object')
);

-- =============================================================================
-- CONTACT INFORMATION TABLES
-- =============================================================================

CREATE TABLE parent_emails (
                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               parent_id BIGINT NOT NULL REFERENCES parents(id) ON DELETE CASCADE,
                               email VARCHAR(255) NOT NULL,
                               is_primary BOOLEAN DEFAULT FALSE NOT NULL,
                               created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               CONSTRAINT parent_emails_valid_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    UNIQUE(parent_id, email)
);

CREATE TABLE parent_phones (
                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               parent_id BIGINT NOT NULL REFERENCES parents(id) ON DELETE CASCADE,
                               phone VARCHAR(50) NOT NULL,
                               phone_type phone_type DEFAULT 'mobile' NOT NULL,
                               is_primary BOOLEAN DEFAULT FALSE NOT NULL,
                               created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               UNIQUE(parent_id, phone)
);

CREATE TABLE camper_emails (
                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               camper_id BIGINT NOT NULL REFERENCES campers(id) ON DELETE CASCADE,
                               email VARCHAR(255) NOT NULL,
                               is_primary BOOLEAN DEFAULT FALSE NOT NULL,
                               created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               CONSTRAINT camper_emails_valid_email CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    UNIQUE(camper_id, email)
);

CREATE TABLE camper_phones (
                               id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               camper_id BIGINT NOT NULL REFERENCES campers(id) ON DELETE CASCADE,
                               phone VARCHAR(50) NOT NULL,
                               phone_type phone_type DEFAULT 'mobile' NOT NULL,
                               is_primary BOOLEAN DEFAULT FALSE NOT NULL,
                               created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                               UNIQUE(camper_id, phone)
);

-- =============================================================================
-- FAMILY RELATIONSHIPS
-- =============================================================================

CREATE TABLE families (
                          id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                          parent_id BIGINT NOT NULL REFERENCES parents(id) ON DELETE CASCADE,
                          camper_id BIGINT NOT NULL REFERENCES campers(id) ON DELETE CASCADE,
                          role family_role DEFAULT 'parent' NOT NULL,
                          is_primary_contact BOOLEAN DEFAULT FALSE NOT NULL,
                          custom_fields JSONB DEFAULT '{}' NOT NULL,
                          created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                          updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                          CONSTRAINT families_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object'),
                          UNIQUE(parent_id, camper_id)
);

-- =============================================================================
-- CAMP PROGRAM STRUCTURE
-- =============================================================================

CREATE TABLE seasons (
                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         name VARCHAR(255) NOT NULL,
                         year INTEGER NOT NULL,
                         start_date DATE NOT NULL,
                         end_date DATE NOT NULL,
                         custom_fields JSONB DEFAULT '{}' NOT NULL,
                         created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         CONSTRAINT seasons_date_range_check CHECK (start_date <= end_date),
                         CONSTRAINT seasons_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object')
);

CREATE TABLE sessions (
                          id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                          name VARCHAR(255) NOT NULL,
                          season_id BIGINT NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
                          start_date DATE NOT NULL,
                          end_date DATE NOT NULL,
                          custom_fields JSONB DEFAULT '{}' NOT NULL,
                          created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                          updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                          CONSTRAINT sessions_date_range_check CHECK (start_date <= end_date),
                          CONSTRAINT sessions_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object')
);

CREATE TABLE classes (
                         id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                         name VARCHAR(255) NOT NULL,
                         description TEXT,
                         season_id BIGINT NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
                         custom_fields JSONB DEFAULT '{}' NOT NULL,
                         created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                         CONSTRAINT classes_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object')
);

CREATE TABLE class_sessions (
                                id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                class_id BIGINT NOT NULL REFERENCES classes(id) ON DELETE CASCADE,
                                session_id BIGINT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
                                custom_fields JSONB DEFAULT '{}' NOT NULL,
                                created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                CONSTRAINT class_sessions_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object'),
                                UNIQUE(class_id, session_id)
);

CREATE TABLE enrollments (
                             id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                             camper_id BIGINT NOT NULL REFERENCES campers(id) ON DELETE CASCADE,
                             class_session_id BIGINT NOT NULL REFERENCES class_sessions(id) ON DELETE CASCADE,
                             custom_fields JSONB DEFAULT '{}' NOT NULL,
                             created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                             updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
                             CONSTRAINT enrollments_custom_fields_is_object CHECK (jsonb_typeof(custom_fields) = 'object'),
                             UNIQUE(camper_id, class_session_id)
);

-- =============================================================================
-- INDEXES FOR PERFORMANCE
-- =============================================================================

-- Person lookups
CREATE INDEX idx_parents_last_name ON parents(last_name);
CREATE INDEX idx_parents_source_id ON parents(source_id) WHERE source_id IS NOT NULL;
CREATE INDEX idx_campers_last_name ON campers(last_name);
CREATE INDEX idx_campers_dob ON campers(date_of_birth);
CREATE INDEX idx_campers_source_id ON campers(source_id) WHERE source_id IS NOT NULL;

-- Full text search on names
CREATE INDEX idx_parents_name_search ON parents
    USING GIN (to_tsvector('english', first_name || ' ' || last_name));
CREATE INDEX idx_campers_name_search ON campers
    USING GIN (to_tsvector('english', first_name || ' ' || last_name));

-- Fuzzy name search (trigram)
CREATE INDEX idx_parents_name_trgm ON parents
    USING GIN ((first_name || ' ' || last_name) gin_trgm_ops);
CREATE INDEX idx_campers_name_trgm ON campers
    USING GIN ((first_name || ' ' || last_name) gin_trgm_ops);

-- Contact lookups
CREATE INDEX idx_parent_emails_email ON parent_emails(email);
CREATE INDEX idx_camper_emails_email ON camper_emails(email);

-- Ensure only one primary per parent/camper
CREATE UNIQUE INDEX idx_parent_emails_one_primary ON parent_emails(parent_id) WHERE is_primary = TRUE;
CREATE UNIQUE INDEX idx_parent_phones_one_primary ON parent_phones(parent_id) WHERE is_primary = TRUE;
CREATE UNIQUE INDEX idx_camper_emails_one_primary ON camper_emails(camper_id) WHERE is_primary = TRUE;
CREATE UNIQUE INDEX idx_camper_phones_one_primary ON camper_phones(camper_id) WHERE is_primary = TRUE;

-- Family relationships
CREATE INDEX idx_families_parent ON families(parent_id);
CREATE INDEX idx_families_camper ON families(camper_id);
CREATE INDEX idx_families_primary_contact ON families(camper_id) WHERE is_primary_contact = TRUE;

-- Program structure
CREATE INDEX idx_sessions_season ON sessions(season_id);
CREATE INDEX idx_sessions_dates ON sessions(start_date, end_date);
CREATE INDEX idx_sessions_current ON sessions(season_id, start_date, end_date)
    WHERE end_date >= CURRENT_DATE;
CREATE INDEX idx_classes_season ON classes(season_id);
CREATE INDEX idx_class_sessions_class ON class_sessions(class_id);
CREATE INDEX idx_class_sessions_session ON class_sessions(session_id);

-- Enrollments
CREATE INDEX idx_enrollments_camper ON enrollments(camper_id);
CREATE INDEX idx_enrollments_class_session ON enrollments(class_session_id);

-- JSONB custom fields (GIN index for efficient querying)
CREATE INDEX idx_parents_custom_fields ON parents USING GIN (custom_fields);
CREATE INDEX idx_campers_custom_fields ON campers USING GIN (custom_fields);
CREATE INDEX idx_families_custom_fields ON families USING GIN (custom_fields);
CREATE INDEX idx_seasons_custom_fields ON seasons USING GIN (custom_fields);
CREATE INDEX idx_sessions_custom_fields ON sessions USING GIN (custom_fields);
CREATE INDEX idx_classes_custom_fields ON classes USING GIN (custom_fields);
CREATE INDEX idx_class_sessions_custom_fields ON class_sessions USING GIN (custom_fields);
CREATE INDEX idx_enrollments_custom_fields ON enrollments USING GIN (custom_fields);

-- =============================================================================
-- TRIGGERS FOR UPDATED_AT
-- =============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_parents_updated_at BEFORE UPDATE ON parents
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_campers_updated_at BEFORE UPDATE ON campers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_parent_emails_updated_at BEFORE UPDATE ON parent_emails
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_parent_phones_updated_at BEFORE UPDATE ON parent_phones
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_camper_emails_updated_at BEFORE UPDATE ON camper_emails
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_camper_phones_updated_at BEFORE UPDATE ON camper_phones
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_families_updated_at BEFORE UPDATE ON families
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_seasons_updated_at BEFORE UPDATE ON seasons
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sessions_updated_at BEFORE UPDATE ON sessions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_classes_updated_at BEFORE UPDATE ON classes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_class_sessions_updated_at BEFORE UPDATE ON class_sessions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_enrollments_updated_at BEFORE UPDATE ON enrollments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- COMMENTS FOR DOCUMENTATION
-- =============================================================================

COMMENT ON TABLE parents IS 'Adults associated with campers (parents, guardians, emergency contacts)';
COMMENT ON TABLE campers IS 'Children enrolled in camp programs';
COMMENT ON TABLE families IS 'Many-to-many relationship between parents and campers';
COMMENT ON COLUMN families.is_primary_contact IS 'Designates the primary contact for imports and communications';
COMMENT ON TABLE class_sessions IS 'Join table allowing classes to run during multiple sessions';