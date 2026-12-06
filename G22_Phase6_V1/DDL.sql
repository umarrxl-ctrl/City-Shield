-- ============================================================================
-- PROJECT: City Shield - Urban Surveillance & Incident Referral Database
-- GROUP: G22 (Umar Nawaz - BCSF25M034, Hafiz M. Abdullah - BCSF25M023)
-- PHASE: 6 - Physical Database Implementation (DDL + Constraints + Triggers)
-- DBMS: PostgreSQL 15+
-- ============================================================================

-- Clean slate for repeatable execution on a fresh database
DROP SCHEMA IF EXISTS city_shield CASCADE;
CREATE SCHEMA city_shield;
SET search_path TO city_shield, public;

-- ============================================================================
-- 1. TABLES & CONSTRAINTS (14 Normalized Relations from Phase 5)
-- ============================================================================

-- 1.1 Jurisdiction_Zone (Strong, Self-Referencing)
CREATE TABLE Jurisdiction_Zone (
    zone_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parent_zone_id  INTEGER NULL,
    zone_code       VARCHAR(25) NOT NULL UNIQUE,
    zone_name       VARCHAR(100) NOT NULL,
    zone_level      VARCHAR(20) NOT NULL,
    CONSTRAINT fk_zone_parent
        FOREIGN KEY (parent_zone_id) REFERENCES Jurisdiction_Zone(zone_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_zone_not_self_parent
        CHECK (parent_zone_id IS NULL OR zone_id <> parent_zone_id),
    CONSTRAINT chk_zone_level
        CHECK (zone_level IN ('City', 'Division', 'Sector', 'Beat'))
);

-- 1.2 Department (Strong, Self-Referencing)
CREATE TABLE Department (
    dept_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parent_dept_id  INTEGER NULL,
    dept_code       VARCHAR(25) NOT NULL UNIQUE,
    dept_name       VARCHAR(120) NOT NULL,
    CONSTRAINT fk_dept_parent
        FOREIGN KEY (parent_dept_id) REFERENCES Department(dept_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_dept_not_self_parent
        CHECK (parent_dept_id IS NULL OR dept_id <> parent_dept_id)
);

-- 1.3 Control_Room (Strong)
CREATE TABLE Control_Room (
    control_room_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dept_id         INTEGER NOT NULL,
    primary_zone_id INTEGER NOT NULL,
    room_code       VARCHAR(25) NOT NULL UNIQUE,
    room_name       VARCHAR(120) NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_room_dept
        FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_room_zone
        FOREIGN KEY (primary_zone_id) REFERENCES Jurisdiction_Zone(zone_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.4 Camera_Spec (Strong)
CREATE TABLE Camera_Spec (
    spec_id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    spec_code         VARCHAR(30) NOT NULL UNIQUE,
    manufacturer      VARCHAR(80) NOT NULL,
    model_name        VARCHAR(80) NOT NULL,
    resolution        VARCHAR(10) NOT NULL,
    fov_angle_deg     INTEGER NOT NULL,
    coverage_radius_m NUMERIC(6,2) NULL,
    has_night_vision  BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_spec_resolution
        CHECK (resolution IN ('1080p', '2K', '4K', '8K')),
    CONSTRAINT chk_spec_fov
        CHECK (fov_angle_deg BETWEEN 1 AND 360),
    CONSTRAINT chk_spec_radius
        CHECK (coverage_radius_m IS NULL OR coverage_radius_m > 0)
);

-- 1.5 CCTV_Camera (Strong - Composite location_details expanded to atomic columns)
CREATE TABLE CCTV_Camera (
    camera_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    spec_id         INTEGER NOT NULL,
    control_room_id INTEGER NOT NULL,
    camera_code     VARCHAR(30) NOT NULL UNIQUE,
    serial_number   VARCHAR(50) NOT NULL UNIQUE,
    street_address  VARCHAR(200) NOT NULL,
    landmark        VARCHAR(150) NULL,
    latitude        NUMERIC(9,6) NOT NULL,
    longitude       NUMERIC(9,6) NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'Active',
    installed_at    TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cam_spec
        FOREIGN KEY (spec_id) REFERENCES Camera_Spec(spec_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_cam_room
        FOREIGN KEY (control_room_id) REFERENCES Control_Room(control_room_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_cam_lat
        CHECK (latitude BETWEEN -90.0 AND 90.0),
    CONSTRAINT chk_cam_lon
        CHECK (longitude BETWEEN -180.0 AND 180.0),
    CONSTRAINT chk_cam_status
        CHECK (status IN ('Active', 'Offline', 'Maintenance', 'Decommissioned')),
    CONSTRAINT chk_cam_installed_at
        CHECK (installed_at <= CURRENT_TIMESTAMP)
);

-- 1.6 Camera_Zone_Coverage (Associative - Resolves M:N between CCTV_Camera & Jurisdiction_Zone)
CREATE TABLE Camera_Zone_Coverage (
    camera_id           INTEGER NOT NULL,
    zone_id             INTEGER NOT NULL,
    is_primary_coverage BOOLEAN NOT NULL DEFAULT FALSE,
    notes               VARCHAR(255) NULL,
    PRIMARY KEY (camera_id, zone_id),
    CONSTRAINT fk_cov_camera
        FOREIGN KEY (camera_id) REFERENCES CCTV_Camera(camera_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cov_zone
        FOREIGN KEY (zone_id) REFERENCES Jurisdiction_Zone(zone_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 1.7 Operator (Strong)
CREATE TABLE Operator (
    operator_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    control_room_id INTEGER NOT NULL,
    badge_number    VARCHAR(25) NOT NULL UNIQUE,
    full_name       VARCHAR(100) NOT NULL,
    shift_name      VARCHAR(15) NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_op_room
        FOREIGN KEY (control_room_id) REFERENCES Control_Room(control_room_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_op_shift
        CHECK (shift_name IN ('Morning', 'Evening', 'Night'))
);

-- 1.8 Maintenance_Team (Strong)
CREATE TABLE Maintenance_Team (
    team_id        INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zone_id        INTEGER NOT NULL,
    team_code      VARCHAR(25) NOT NULL UNIQUE,
    team_name      VARCHAR(100) NOT NULL,
    specialization VARCHAR(25) NOT NULL,
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_team_zone
        FOREIGN KEY (zone_id) REFERENCES Jurisdiction_Zone(zone_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_team_spec
        CHECK (specialization IN ('Hardware', 'Network/Power', 'Calibration', 'General'))
);

-- 1.9 Maintenance_Log (Weak - Dependent on CCTV_Camera)
CREATE TABLE Maintenance_Log (
    camera_id      INTEGER NOT NULL,
    log_seq_no     INTEGER NOT NULL,
    team_id        INTEGER NOT NULL,
    reported_at    TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at    TIMESTAMPTZ NULL,
    issue_summary  TEXT NOT NULL,
    outcome_status VARCHAR(20) NOT NULL DEFAULT 'Open',
    PRIMARY KEY (camera_id, log_seq_no),
    CONSTRAINT fk_mlog_camera
        FOREIGN KEY (camera_id) REFERENCES CCTV_Camera(camera_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_mlog_team
        FOREIGN KEY (team_id) REFERENCES Maintenance_Team(team_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_mlog_seq
        CHECK (log_seq_no > 0),
    CONSTRAINT chk_mlog_dates
        CHECK (resolved_at IS NULL OR resolved_at >= reported_at),
    CONSTRAINT chk_mlog_status
        CHECK (outcome_status IN ('Open', 'In_Progress', 'Resolved', 'Escalated'))
);

-- 1.10 Incident (Strong)
CREATE TABLE Incident (
    incident_id           INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zone_id               INTEGER NOT NULL,
    logged_by_operator_id INTEGER NOT NULL,
    incident_code         VARCHAR(30) NOT NULL UNIQUE,
    occurred_at           TIMESTAMPTZ NOT NULL,
    reported_at           TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    location_desc         VARCHAR(255) NOT NULL,
    category              VARCHAR(30) NOT NULL,
    severity              VARCHAR(15) NOT NULL,
    status                VARCHAR(20) NOT NULL DEFAULT 'Open',
    closure_reason        TEXT NULL,
    CONSTRAINT fk_inc_zone
        FOREIGN KEY (zone_id) REFERENCES Jurisdiction_Zone(zone_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_inc_operator
        FOREIGN KEY (logged_by_operator_id) REFERENCES Operator(operator_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_inc_occurred_past
        CHECK (occurred_at <= CURRENT_TIMESTAMP),
    CONSTRAINT chk_inc_reported_after_occurred
        CHECK (reported_at >= occurred_at),
    CONSTRAINT chk_inc_category
        CHECK (category IN ('Traffic', 'Theft/Robbery', 'Public_Safety', 'Vandalism', 'Suspicious_Activity', 'Other')),
    CONSTRAINT chk_inc_severity
        CHECK (severity IN ('Low', 'Medium', 'High', 'Critical')),
    CONSTRAINT chk_inc_status
        CHECK (status IN ('Open', 'Under_Review', 'Referred', 'Closed'))
);

-- 1.11 Incident_Camera_Link (Associative - Resolves M:N between Incident & CCTV_Camera)
CREATE TABLE Incident_Camera_Link (
    incident_id            INTEGER NOT NULL,
    camera_id              INTEGER NOT NULL,
    linked_by_operator_id  INTEGER NOT NULL,
    linked_at              TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    camera_status_snapshot VARCHAR(20) NOT NULL,
    relevance_note         TEXT NULL,
    PRIMARY KEY (incident_id, camera_id),
    CONSTRAINT fk_icl_incident
        FOREIGN KEY (incident_id) REFERENCES Incident(incident_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_icl_camera
        FOREIGN KEY (camera_id) REFERENCES CCTV_Camera(camera_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_icl_operator
        FOREIGN KEY (linked_by_operator_id) REFERENCES Operator(operator_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_icl_snapshot
        CHECK (camera_status_snapshot IN ('Active', 'Offline', 'Maintenance', 'Decommissioned')),
    CONSTRAINT chk_icl_decomm_override
        CHECK (
            camera_status_snapshot <> 'Decommissioned'
            OR (relevance_note IS NOT NULL AND LENGTH(TRIM(relevance_note)) >= 10)
        )
);

-- 1.12 Evidence_Item (Weak - Dependent on Incident)
CREATE TABLE Evidence_Item (
    incident_id     INTEGER NOT NULL,
    evidence_seq_no INTEGER NOT NULL,
    evidence_type   VARCHAR(20) NOT NULL,
    storage_ref     VARCHAR(255) NOT NULL UNIQUE,
    checksum_hash   CHAR(64) NOT NULL,
    captured_at     TIMESTAMPTZ NOT NULL,
    custody_status  VARCHAR(20) NOT NULL DEFAULT 'Logged',
    PRIMARY KEY (incident_id, evidence_seq_no),
    CONSTRAINT fk_ev_incident
        FOREIGN KEY (incident_id) REFERENCES Incident(incident_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ev_seq
        CHECK (evidence_seq_no > 0),
    CONSTRAINT chk_ev_type
        CHECK (evidence_type IN ('Video_Clip', 'Snapshot', 'Sensor_Log', 'Report')),
    CONSTRAINT chk_ev_hash_hex
        CHECK (checksum_hash ~ '^[0-9a-fA-F]{64}$'),
    CONSTRAINT chk_ev_custody
        CHECK (custody_status IN ('Logged', 'Verified', 'Transferred', 'Archived'))
);

-- 1.13 Police_Station (Strong)
CREATE TABLE Police_Station (
    station_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    zone_id       INTEGER NOT NULL,
    station_code  VARCHAR(25) NOT NULL UNIQUE,
    station_name  VARCHAR(120) NOT NULL,
    contact_phone VARCHAR(30) NOT NULL,
    CONSTRAINT fk_ps_zone
        FOREIGN KEY (zone_id) REFERENCES Jurisdiction_Zone(zone_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 1.14 Case_Referral (Strong)
CREATE TABLE Case_Referral (
    referral_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    incident_id     INTEGER NOT NULL,
    station_id      INTEGER NOT NULL,
    referred_at     TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    acknowledged_at TIMESTAMPTZ NULL,
    referral_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    referral_notes  TEXT NULL,
    CONSTRAINT fk_ref_incident
        FOREIGN KEY (incident_id) REFERENCES Incident(incident_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ref_station
        FOREIGN KEY (station_id) REFERENCES Police_Station(station_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ref_ack_after_ref
        CHECK (acknowledged_at IS NULL OR acknowledged_at >= referred_at),
    CONSTRAINT chk_ref_status
        CHECK (referral_status IN ('Pending', 'Acknowledged', 'Investigating', 'Escalated', 'Resolved'))
);

-- ============================================================================
-- 2. BUSINESS RULE TRIGGERS (BR-01 through BR-08 Enforcement)
-- ============================================================================

-- BR-06: Prevent cycles in Jurisdiction_Zone hierarchy
CREATE OR REPLACE FUNCTION fn_prevent_zone_cycle()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.parent_zone_id IS NOT NULL THEN
        IF EXISTS (
            WITH RECURSIVE ancestors AS (
                SELECT zone_id, parent_zone_id
                FROM Jurisdiction_Zone
                WHERE zone_id = NEW.parent_zone_id
                UNION ALL
                SELECT jz.zone_id, jz.parent_zone_id
                FROM Jurisdiction_Zone jz
                INNER JOIN ancestors a ON jz.zone_id = a.parent_zone_id
            )
            SELECT 1 FROM ancestors WHERE zone_id = NEW.zone_id
        ) THEN
            RAISE EXCEPTION 'BR-06 Violation: Circular parent-child cycle detected in Jurisdiction_Zone for zone_id %', NEW.zone_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_zone_acyclic
BEFORE INSERT OR UPDATE OF parent_zone_id ON Jurisdiction_Zone
FOR EACH ROW EXECUTE FUNCTION fn_prevent_zone_cycle();

-- BR-06: Prevent cycles in Department hierarchy
CREATE OR REPLACE FUNCTION fn_prevent_dept_cycle()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.parent_dept_id IS NOT NULL THEN
        IF EXISTS (
            WITH RECURSIVE ancestors AS (
                SELECT dept_id, parent_dept_id
                FROM Department
                WHERE dept_id = NEW.parent_dept_id
                UNION ALL
                SELECT d.dept_id, d.parent_dept_id
                FROM Department d
                INNER JOIN ancestors a ON d.dept_id = a.parent_dept_id
            )
            SELECT 1 FROM ancestors WHERE dept_id = NEW.dept_id
        ) THEN
            RAISE EXCEPTION 'BR-06 Violation: Circular parent-child cycle detected in Department for dept_id %', NEW.dept_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_dept_acyclic
BEFORE INSERT OR UPDATE OF parent_dept_id ON Department
FOR EACH ROW EXECUTE FUNCTION fn_prevent_dept_cycle();

-- BR-02 & BR-08: Validate active operator & decommissioned camera override on Incident_Camera_Link
CREATE OR REPLACE FUNCTION fn_validate_incident_camera_link()
RETURNS TRIGGER AS $$
DECLARE
    v_op_active  BOOLEAN;
    v_cam_status VARCHAR(20);
BEGIN
    -- BR-08: Only active operators can link cameras
    SELECT is_active INTO v_op_active
    FROM Operator
    WHERE operator_id = NEW.linked_by_operator_id;

    IF v_op_active IS NOT TRUE THEN
        RAISE EXCEPTION 'BR-08 Violation: Inactive operator (ID %) cannot link cameras to incidents.', NEW.linked_by_operator_id;
    END IF;

    -- BR-02: Decommissioned cameras require explicit override reason in relevance_note
    SELECT status INTO v_cam_status
    FROM CCTV_Camera
    WHERE camera_id = NEW.camera_id;

    IF v_cam_status = 'Decommissioned'
       AND (NEW.relevance_note IS NULL OR LENGTH(TRIM(NEW.relevance_note)) < 10) THEN
        RAISE EXCEPTION 'BR-02 Violation: Decommissioned camera (ID %) requires an explicit override justification in relevance_note.', NEW.camera_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_incident_camera_link
BEFORE INSERT OR UPDATE ON Incident_Camera_Link
FOR EACH ROW EXECUTE FUNCTION fn_validate_incident_camera_link();

-- BR-03: Block hard-delete on Evidence_Item and enforce sequential custody_status transitions
CREATE OR REPLACE FUNCTION fn_protect_evidence_custody()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'BR-03 Violation: Evidence items cannot be hard-deleted once logged (incident_id %, seq %).', OLD.incident_id, OLD.evidence_seq_no;
    END IF;

    IF TG_OP = 'UPDATE' AND NEW.custody_status <> OLD.custody_status THEN
        IF NOT (
            (OLD.custody_status = 'Logged'      AND NEW.custody_status = 'Verified') OR
            (OLD.custody_status = 'Verified'    AND NEW.custody_status = 'Transferred') OR
            (OLD.custody_status = 'Transferred' AND NEW.custody_status = 'Archived')
        ) THEN
            RAISE EXCEPTION 'BR-03 Violation: Invalid custody transition from % to %.', OLD.custody_status, NEW.custody_status;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_protect_evidence_custody
BEFORE UPDATE OR DELETE ON Evidence_Item
FOR EACH ROW EXECUTE FUNCTION fn_protect_evidence_custody();

-- BR-04: Sync CCTV_Camera status when Maintenance_Log opens or resolves
CREATE OR REPLACE FUNCTION fn_sync_camera_maintenance_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.outcome_status IN ('Open', 'In_Progress') THEN
        UPDATE CCTV_Camera
        SET status = 'Maintenance'
        WHERE camera_id = NEW.camera_id
          AND status <> 'Decommissioned';
    ELSIF NEW.outcome_status = 'Resolved' THEN
        UPDATE CCTV_Camera
        SET status = 'Active'
        WHERE camera_id = NEW.camera_id
          AND status = 'Maintenance';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_camera_maintenance
AFTER INSERT OR UPDATE OF outcome_status ON Maintenance_Log
FOR EACH ROW EXECUTE FUNCTION fn_sync_camera_maintenance_status();

-- BR-01: Case_Referral station zone must match Incident zone or be an ancestor zone
CREATE OR REPLACE FUNCTION fn_validate_referral_jurisdiction()
RETURNS TRIGGER AS $$
DECLARE
    v_inc_zone     INTEGER;
    v_station_zone INTEGER;
BEGIN
    SELECT zone_id INTO v_inc_zone FROM Incident WHERE incident_id = NEW.incident_id;
    SELECT zone_id INTO v_station_zone FROM Police_Station WHERE station_id = NEW.station_id;

    IF NOT EXISTS (
        WITH RECURSIVE zone_chain AS (
            SELECT zone_id, parent_zone_id
            FROM Jurisdiction_Zone
            WHERE zone_id = v_inc_zone
            UNION ALL
            SELECT jz.zone_id, jz.parent_zone_id
            FROM Jurisdiction_Zone jz
            INNER JOIN zone_chain zc ON jz.zone_id = zc.parent_zone_id
        )
        SELECT 1 FROM zone_chain WHERE zone_id = v_station_zone
    ) THEN
        RAISE EXCEPTION 'BR-01 Violation: Police Station (zone %) does not cover Incident (zone %).', v_station_zone, v_inc_zone;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_referral_jurisdiction
BEFORE INSERT OR UPDATE OF incident_id, station_id ON Case_Referral
FOR EACH ROW EXECUTE FUNCTION fn_validate_referral_jurisdiction();

-- BR-07: Incident cannot be Closed without at least one Case_Referral or a non-null closure_reason
CREATE OR REPLACE FUNCTION fn_validate_incident_closure()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'Closed' THEN
        IF (NEW.closure_reason IS NULL OR LENGTH(TRIM(NEW.closure_reason)) = 0)
           AND NOT EXISTS (
               SELECT 1 FROM Case_Referral WHERE incident_id = NEW.incident_id
           ) THEN
            RAISE EXCEPTION 'BR-07 Violation: Incident % cannot be marked Closed without a Case_Referral or a documented closure_reason.', NEW.incident_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_incident_closure
BEFORE INSERT OR UPDATE OF status, closure_reason ON Incident
FOR EACH ROW EXECUTE FUNCTION fn_validate_incident_closure();