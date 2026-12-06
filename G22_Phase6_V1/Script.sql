-- ============================================================================
-- PROJECT: City Shield - Realistic Seed Data Script
-- GROUP: G22
-- PHASE: 6 - Sample Data (30-50+ main rows, 520+ rows in Incident_Camera_Link)
-- ============================================================================

SET search_path TO city_shield, public;

BEGIN;

-- 1. Jurisdiction_Zone (16 rows: 4-level hierarchy City -> Division -> Sector -> Beat)
INSERT INTO Jurisdiction_Zone (parent_zone_id, zone_code, zone_name, zone_level) VALUES
(NULL, 'ZN-LHR-00', 'Lahore Metropolitan Area', 'City'),         -- 1
(1,    'ZN-DIV-CEN', 'Central Division', 'Division'),              -- 2
(1,    'ZN-DIV-CAN', 'Cantonment Division', 'Division'),           -- 3
(1,    'ZN-DIV-MOD', 'Model Town Division', 'Division'),           -- 4
(2,    'ZN-SEC-GUL', 'Gulberg Sector', 'Sector'),                  -- 5
(2,    'ZN-SEC-MAL', 'Mall Road Sector', 'Sector'),                -- 6
(3,    'ZN-SEC-DHA', 'DHA Main Boulevard Sector', 'Sector'),       -- 7
(3,    'ZN-SEC-CAV', 'Cavalry Ground Sector', 'Sector'),           -- 8
(4,    'ZN-SEC-LIB', 'Liberty & Garden Town Sector', 'Sector'),    -- 9
(4,    'ZN-SEC-JOH', 'Johar Town Sector', 'Sector'),               -- 10
(5,    'ZN-BT-MM1',  'MM Alam Road Beat 1', 'Beat'),               -- 11
(5,    'ZN-BT-HAF',  'Hafeez Center Commercial Beat', 'Beat'),     -- 12
(6,    'ZN-BT-REG',  'Regal Chowk Beat', 'Beat'),                  -- 13
(7,    'ZN-BT-YBL',  'DHA Y-Block Market Beat', 'Beat'),           -- 14
(9,    'ZN-BT-KAL',  'Kalma Chowk Flyover Beat', 'Beat'),          -- 15
(10,   'ZN-BT-EMP',  'Expo & Emporium Beat', 'Beat');              -- 16

-- 2. Department (10 rows: multi-tier municipal & policing units)
INSERT INTO Department (parent_dept_id, dept_code, dept_name) VALUES
(NULL, 'DEPT-HQ-01',  'Punjab Safe Cities Authority (PSCA) HQ'),         -- 1
(1,    'DEPT-OPS-01', 'Urban Surveillance Operations Directorate'),       -- 2
(1,    'DEPT-ENG-01', 'Field Telemetry & Optical Infrastructure Wing'),   -- 3
(1,    'DEPT-INV-01', 'Digital Forensics & Case Dispatch Unit'),          -- 4
(2,    'DEPT-CEN-02', 'Central & Mall Corridor Monitoring Cell'),         -- 5
(2,    'DEPT-CAN-02', 'Cantonment & Airport Perimeter Monitoring Cell'),  -- 6
(2,    'DEPT-MOD-02', 'Model Town & Southern Arteries Cell'),            -- 7
(3,    'DEPT-MNT-03', 'Fiber Optic & Power Continuity Division'),         -- 8
(3,    'DEPT-CAL-03', 'PTZ Calibration & Sensor Diagnostics Team'),       -- 9
(4,    'DEPT-LEG-04', 'Inter-Agency Police Liaison & Custody Desk');      -- 10

-- 3. Control_Room (12 rows)
INSERT INTO Control_Room (dept_id, primary_zone_id, room_code, room_name, is_active) VALUES
(2, 1,  'CR-HQ-01',  'Qurban Lines Central Command Hub', TRUE),
(5, 5,  'CR-GUL-01', 'Gulberg Main Boulevard Monitoring Room', TRUE),
(5, 6,  'CR-MAL-01', 'Mall Road & High Court Corridor Room', TRUE),
(6, 7,  'CR-DHA-01', 'DHA Phase 3 & 5 Surveillance Room', TRUE),
(6, 8,  'CR-CAV-01', 'Cavalry & Walton Perimeter Room', TRUE),
(7, 9,  'CR-LIB-01', 'Liberty & Kalma Chowk Traffic Watch', TRUE),
(7, 10, 'CR-JOH-01', 'Johar Town & Canal West Control Room', TRUE),
(5, 11, 'CR-MM1-02', 'MM Alam Commercial Sub-Console', TRUE),
(5, 12, 'CR-HAF-02', 'Main Market & Hafeez Center Watch', TRUE),
(6, 14, 'CR-YBL-02', 'DHA Commercial Sector Sub-Room', TRUE),
(7, 15, 'CR-KAL-02', 'Ferozepur Road Metro Corridor Console', TRUE),
(2, 2,  'CR-BCK-01', 'Central Division Disaster Failover Room', FALSE);

-- 4. Camera_Spec (12 rows)
INSERT INTO Camera_Spec (spec_code, manufacturer, model_name, resolution, fov_angle_deg, coverage_radius_m, has_night_vision) VALUES
('SPEC-4K-PTZ',  'Hikvision', 'DS-2DF8436IX-AEL', '4K',    360, 250.00, TRUE),
('SPEC-4K-FIX',  'Dahua',     'IPC-HFW5842E-ZE',  '4K',    110, 120.00, TRUE),
('SPEC-8K-PAN',  'Axis',      'Q3819-PVE',        '8K',    180, 300.00, TRUE),
('SPEC-2K-ANPR', 'Hikvision', 'iDS-2CD7A26G0',    '2K',    65,  85.00,  TRUE),
('SPEC-1080-DM', 'Bosch',     'FLEXIDOME IP 5000','1080p', 95,  60.00,  TRUE),
('SPEC-4K-FIS',  'Hanwha',    'PNM-9031RV',       '4K',    360, 90.00,  TRUE),
('SPEC-2K-BUL',  'Dahua',     'IPC-HFW3441T-ZS',  '2K',    102, 95.00,  TRUE),
('SPEC-1080-PT', 'Uniview',   'IPC6322SR-X22P',   '1080p', 360, 180.00, TRUE),
('SPEC-4K-TRM',  'Axis',      'Q1952-E',          '4K',    50,  400.00, TRUE),
('SPEC-2K-IN',   'Bosch',     'AUTODOME IP 4000i','2K',    360, 110.00, FALSE),
('SPEC-4K-SOL',  'Hikvision', 'DS-2XS6A87G1-L',   '4K',    105, 130.00, TRUE),
('SPEC-1080-LG', 'Dahua',     'IPC-HDBW2231E',    '1080p', 88,  50.00,  FALSE);

-- 5. CCTV_Camera (50 rows across Lahore sectors/beats)
INSERT INTO CCTV_Camera (spec_id, control_room_id, camera_code, serial_number, street_address, landmark, latitude, longitude, status, installed_at)
SELECT
    ((g - 1) % 12) + 1 AS spec_id,
    ((g - 1) % 11) + 1 AS control_room_id,
    'CAM-LHR-' || LPAD(g::TEXT, 3, '0') AS camera_code,
    'SN-PSCA-2025-' || LPAD((10000 + g)::TEXT, 6, '0') AS serial_number,
    CASE (g % 8)
        WHEN 0 THEN 'MM Alam Road Junction ' || g
        WHEN 1 THEN 'Main Boulevard Gulberg Pole ' || g
        WHEN 2 THEN 'Mall Road Crossing ' || g
        WHEN 3 THEN 'DHA Phase 5 Ring Interchange ' || g
        WHEN 4 THEN 'Cavalry Ground Bridge Approach ' || g
        WHEN 5 THEN 'Liberty Roundabout Sector ' || g
        WHEN 6 THEN 'Kalma Chowk Underpass Exit ' || g
        ELSE        'Johar Town Expo Avenue ' || g
    END AS street_address,
    'Pole #' || (200 + g) || ' Near Signal' AS landmark,
    ROUND((31.460000 + (g * 0.001850))::NUMERIC, 6) AS latitude,
    ROUND((74.310000 + (g * 0.001420))::NUMERIC, 6) AS longitude,
    CASE
        WHEN g IN (48, 49, 50) THEN 'Decommissioned'
        WHEN g IN (44, 45, 46, 47) THEN 'Offline'
        ELSE 'Active'
    END AS status,
    TIMESTAMPTZ '2024-06-01 09:00:00+05' + (g * INTERVAL '6 days') AS installed_at
FROM generate_series(1, 50) AS g;

-- 6. Camera_Zone_Coverage (68 rows: primary + overlapping boundary coverages)
INSERT INTO Camera_Zone_Coverage (camera_id, zone_id, is_primary_coverage, notes)
SELECT
    c.camera_id,
    cr.primary_zone_id,
    TRUE,
    'Primary fixed/PTZ optical field'
FROM CCTV_Camera c
JOIN Control_Room cr ON c.control_room_id = cr.control_room_id;

-- Add 18 overlapping secondary zone coverages for boundary cameras
INSERT INTO Camera_Zone_Coverage (camera_id, zone_id, is_primary_coverage, notes)
SELECT
    g,
    ((g % 12) + 5),
    FALSE,
    'Overlapping cross-sector intersection coverage'
FROM generate_series(1, 18) AS g
ON CONFLICT DO NOTHING;

-- 7. Operator (35 rows: 32 active, 3 inactive for BR-08 testing)
INSERT INTO Operator (control_room_id, badge_number, full_name, shift_name, is_active)
SELECT
    ((g - 1) % 11) + 1,
    'OP-PSCA-' || LPAD(g::TEXT, 3, '0'),
    (ARRAY[
        'Bilal Ahmed', 'Ayesha Siddiqui', 'Usman Tariq', 'Zainab Fatima', 'Hamza Khalid',
        'Mariam Raza', 'Fahad Mahmood', 'Sana Javed', 'Omer Farooq', 'Hira Nadeem',
        'Talha Yasin', 'Nadia Anwar', 'Kamran Akmal', 'Rabia Bashir', 'Salman Sheikh',
        'Iqra Aslam', 'Daniyal Mirza', 'Khadija Noor', 'Waqas Ali', 'Mahnoor Butt',
        'Saad Qureshi', 'Amina Zahid', 'Haris Rauf', 'Fatima Gillani', 'Junaid Iqbal',
        'Sidra Tul Muntaha', 'Adnan Sami', 'Zoya Khan', 'Hassan Nawaz', 'Mehwish Hayat',
        'Taimoor Shah', 'Nimra Bukhari', 'Asad Ullah', 'Sadia Pervez', 'Rizwan Haider'
    ])[g],
    (ARRAY['Morning', 'Evening', 'Night'])[((g - 1) % 3) + 1],
    CASE WHEN g <= 32 THEN TRUE ELSE FALSE END
FROM generate_series(1, 35) AS g;

-- 8. Maintenance_Team (15 rows)
INSERT INTO Maintenance_Team (zone_id, team_code, team_name, specialization, is_active)
SELECT
    ((g - 1) % 15) + 2,
    'MT-LHR-' || LPAD(g::TEXT, 2, '0'),
    'Rapid Field Unit ' || g,
    (ARRAY['Hardware', 'Network/Power', 'Calibration', 'General'])[((g - 1) % 4) + 1],
    TRUE
FROM generate_series(1, 15) AS g;

-- 9. Police_Station (18 rows covering City, Divisions, Sectors, and Beats)
INSERT INTO Police_Station (zone_id, station_code, station_name, contact_phone) VALUES
(1,  'PS-LHR-HQ',  'DIG Operations Central Control Desk', '+92-42-99200100'),
(2,  'PS-DIV-CEN', 'SP Central Division HQ Station',      '+92-42-99200201'),
(3,  'PS-DIV-CAN', 'SP Cantonment Division HQ Station',   '+92-42-99200202'),
(4,  'PS-DIV-MOD', 'SP Model Town Division HQ Station',   '+92-42-99200203'),
(5,  'PS-GUL-01',  'Gulberg Main Police Station',         '+92-42-35751122'),
(5,  'PS-GUL-02',  'Ghalib Market Police Station',        '+92-42-35754499'),
(6,  'PS-MAL-01',  'Civil Lines Police Station',          '+92-42-99210555'),
(6,  'PS-MAL-02',  'Old Anarkali Police Station',         '+92-42-37221144'),
(7,  'PS-DHA-01',  'Defence-A Police Station',            '+92-42-35721100'),
(7,  'PS-DHA-02',  'Defence-B Police Station',            '+92-42-35741188'),
(8,  'PS-CAV-01',  'North Cantonment Police Station',     '+92-42-36661212'),
(9,  'PS-LIB-01',  'Garden Town Police Station',          '+92-42-35861199'),
(10, 'PS-JOH-01',  'Johar Town Police Station',           '+92-42-35171133'),
(11, 'PS-MM1-01',  'MM Alam Road Police Post',            '+92-42-35758811'),
(12, 'PS-HAF-01',  'Hafeez Center Police Chowki',         '+92-42-35762200'),
(13, 'PS-REG-01',  'Regal Chowk Police Post',             '+92-42-37351190'),
(14, 'PS-YBL-01',  'Y-Block Commercial Police Post',      '+92-42-35749900'),
(15, 'PS-KAL-01',  'Kalma Chowk Traffic & Security Post', '+92-42-35884422');

-- 10. Maintenance_Log (45 rows: 40 Resolved + 5 Active/In_Progress so cameras 40-43 auto-transition to Maintenance via BR-04)
INSERT INTO Maintenance_Log (camera_id, log_seq_no, team_id, reported_at, resolved_at, issue_summary, outcome_status)
SELECT
    ((g - 1) % 39) + 1 AS camera_id,
    ((g - 1) / 39) + 1 AS log_seq_no,
    ((g - 1) % 15) + 1 AS team_id,
    TIMESTAMPTZ '2026-09-01 08:00:00+05' + (g * INTERVAL '1 day'),
    TIMESTAMPTZ '2026-09-01 08:00:00+05' + (g * INTERVAL '1 day') + (((g % 12) + 2) * INTERVAL '1 hour'),
    'Optical lens cleaning, fiber splice verification, and IR illuminator check #' || g,
    'Resolved'
FROM generate_series(1, 40) AS g;

INSERT INTO Maintenance_Log (camera_id, log_seq_no, team_id, reported_at, resolved_at, issue_summary, outcome_status) VALUES
(40, 1, 2, '2026-12-03 10:15:00+05', NULL, 'PTZ motor azimuth stall during windstorm', 'In_Progress'),
(41, 1, 5, '2026-12-04 09:30:00+05', NULL, 'PoE injector voltage drop on junction box', 'Open'),
(42, 1, 8, '2026-12-04 14:20:00+05', NULL, 'Night vision IR array flickering', 'In_Progress'),
(43, 1, 11,'2026-12-05 08:45:00+05', NULL, 'Fiber patch cord attenuation exceeding threshold', 'Open'),
(12, 2, 3, '2026-12-02 11:00:00+05', '2026-12-02 16:30:00+05', 'Firmware patch and time-sync NTP calibration', 'Resolved');

-- 11. Incident (50 rows across zones 5..16, all timestamps <= CURRENT_TIMESTAMP)
INSERT INTO Incident (zone_id, logged_by_operator_id, incident_code, occurred_at, reported_at, location_desc, category, severity, status, closure_reason)
SELECT
    ((g - 1) % 12) + 5 AS zone_id,
    ((g - 1) % 32) + 1 AS logged_by_operator_id,
    'INC-2026-' || LPAD(g::TEXT, 4, '0') AS incident_code,
    TIMESTAMPTZ '2026-10-01 07:30:00+05' + (g * INTERVAL '1 day 3 hours'),
    TIMESTAMPTZ '2026-10-01 07:38:00+05' + (g * INTERVAL '1 day 3 hours'),
    'Intersection & Commercial Block #' || g || ', Lahore',
    (ARRAY['Traffic', 'Theft/Robbery', 'Public_Safety', 'Vandalism', 'Suspicious_Activity', 'Other'])[((g - 1) % 6) + 1],
    (ARRAY['Low', 'Medium', 'High', 'Critical'])[((g - 1) % 4) + 1],
    CASE
        WHEN g <= 30 THEN 'Referred'
        WHEN g <= 38 THEN 'Under_Review'
        WHEN g <= 44 THEN 'Open'
        ELSE 'Closed'
    END AS status,
    CASE
        WHEN g > 44 THEN 'False alarm verified by patrol unit; no police referral required.'
        ELSE NULL
    END AS closure_reason
FROM generate_series(1, 50) AS g;

-- 12. Incident_Camera_Link (520 rows -> Largest table >= 500 rows!)
-- Links 10 to 11 cameras per incident across all 50 incidents (50 * 10 + 20 = 520 rows)
INSERT INTO Incident_Camera_Link (incident_id, camera_id, linked_by_operator_id, linked_at, camera_status_snapshot, relevance_note)
SELECT
    i.incident_id,
    ((i.incident_id * 3 + k) % 47) + 1 AS camera_id,
    ((i.incident_id + k) % 32) + 1 AS linked_by_operator_id,
    i.reported_at + (k * INTERVAL '2 minutes'),
    c.status,
    CASE
        WHEN k = 1 THEN 'Primary angle capturing subject entry and plate'
        WHEN c.status IN ('Offline', 'Maintenance') THEN 'Camera degraded/offline during event; logged for coverage gap audit'
        ELSE 'Secondary perimeter angle #' || k
    END
FROM Incident i
CROSS JOIN generate_series(1, 10) AS k
JOIN CCTV_Camera c ON c.camera_id = ((i.incident_id * 3 + k) % 47) + 1
ON CONFLICT DO NOTHING;

-- Add 20 more rows (including valid override notes for Decommissioned cameras 48 & 49) to reach 520 exact rows
INSERT INTO Incident_Camera_Link (incident_id, camera_id, linked_by_operator_id, linked_at, camera_status_snapshot, relevance_note)
SELECT
    g AS incident_id,
    CASE WHEN g <= 18 THEN 48 ELSE 49 END AS camera_id,
    (g % 32) + 1 AS linked_by_operator_id,
    (SELECT reported_at + INTERVAL '15 minutes' FROM Incident WHERE incident_id = g),
    'Decommissioned',
    'Override approved by Shift Supervisor: post-incident physical pole inspection confirmed local SD cache recovery.'
FROM generate_series(1, 20) AS g;

-- 13. Evidence_Item (42 rows across incidents 1..35)
INSERT INTO Evidence_Item (incident_id, evidence_seq_no, evidence_type, storage_ref, checksum_hash, captured_at, custody_status)
SELECT
    ((g - 1) % 35) + 1 AS incident_id,
    ((g - 1) / 35) + 1 AS evidence_seq_no,
    (ARRAY['Video_Clip', 'Snapshot', 'Sensor_Log', 'Report'])[((g - 1) % 4) + 1],
    's3://city-shield-vault/2026/INC-' || LPAD((((g - 1) % 35) + 1)::TEXT, 4, '0') || '/item_' || g || '.mp4',
    ENCODE(SHA256(('city_shield_evidence_' || g)::BYTEA), 'hex'),
    TIMESTAMPTZ '2026-10-01 07:32:00+05' + (((g - 1) % 35 + 1) * INTERVAL '1 day 3 hours'),
    'Logged'
FROM generate_series(1, 42) AS g;

-- Advance custody status sequentially on first 20 items (BR-03 compliant)
UPDATE Evidence_Item SET custody_status = 'Verified' WHERE incident_id <= 20 AND evidence_seq_no = 1;
UPDATE Evidence_Item SET custody_status = 'Transferred' WHERE incident_id <= 10 AND evidence_seq_no = 1;

-- 14. Case_Referral (36 rows: strictly matched to Police Stations covering each Incident's zone hierarchy for BR-01)
INSERT INTO Case_Referral (incident_id, station_id, referred_at, acknowledged_at, referral_status, referral_notes)
SELECT
    i.incident_id,
    ps.station_id,
    i.reported_at + INTERVAL '20 minutes',
    CASE WHEN i.incident_id <= 24 THEN i.reported_at + INTERVAL '45 minutes' ELSE NULL END,
    CASE
        WHEN i.incident_id <= 10 THEN 'Resolved'
        WHEN i.incident_id <= 18 THEN 'Investigating'
        WHEN i.incident_id <= 24 THEN 'Acknowledged'
        ELSE 'Pending'
    END,
    'Jurisdiction-verified digital dossier & evidence hash manifest transmitted.'
FROM Incident i
JOIN LATERAL (
    -- Pick a valid station in the exact zone or an ancestor zone (satisfies BR-01)
    WITH RECURSIVE z_ancestors AS (
        SELECT zone_id, parent_zone_id FROM Jurisdiction_Zone WHERE zone_id = i.zone_id
        UNION ALL
        SELECT jz.zone_id, jz.parent_zone_id
        FROM Jurisdiction_Zone jz
        JOIN z_ancestors za ON jz.zone_id = za.parent_zone_id
    )
    SELECT p.station_id
    FROM Police_Station p
    JOIN z_ancestors za ON p.zone_id = za.zone_id
    ORDER BY p.zone_id DESC
    LIMIT 1
) ps ON TRUE
WHERE i.incident_id <= 30;

-- Add 6 secondary escalations to Division/HQ stations for critical cases (still valid ancestor zones under BR-01)
INSERT INTO Case_Referral (incident_id, station_id, referred_at, acknowledged_at, referral_status, referral_notes)
SELECT
    g,
    1, -- PS-LHR-HQ (City-level ancestor covering all Lahore zones)
    (SELECT reported_at + INTERVAL '2 hours' FROM Incident WHERE incident_id = g),
    (SELECT reported_at + INTERVAL '2 hours 30 minutes' FROM Incident WHERE incident_id = g),
    'Escalated',
    'Escalated to DIG Operations Central Desk due to high severity.'
FROM generate_series(1, 6) AS g;

COMMIT;