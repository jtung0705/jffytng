-- Jeffery Tung
-- run JefferyTung_schema.sql first (re-run it before running this again,
-- the transactions change the data)
USE wedlocke_tracker;


SELECT 'type' AS table_name, COUNT(*) AS row_count FROM type
UNION ALL SELECT 'location', COUNT(*) FROM location
UNION ALL SELECT 'species', COUNT(*) FROM species
UNION ALL SELECT 'availability', COUNT(*) FROM availability
UNION ALL SELECT 'boss', COUNT(*) FROM boss
UNION ALL SELECT 'run', COUNT(*) FROM run
UNION ALL SELECT 'boss_battle', COUNT(*) FROM boss_battle
UNION ALL SELECT 'encounter', COUNT(*) FROM encounter
UNION ALL SELECT 'marriage', COUNT(*) FROM marriage
UNION ALL SELECT 'battle_party', COUNT(*) FROM battle_party;

-- all the bosses in story order
SELECT * FROM boss;

-- every run and how it ended
SELECT * FROM run;

-- 2. Queries

-- pokemon from run 1, what it was caught as vs what it is now
SELECT e.location_id, e.nickname, s1.species_name AS caught_as, s2.species_name AS currently, e.gender, e.level_met
FROM encounter AS e
JOIN species AS s1 ON s1.species_id = e.species_id
LEFT JOIN species AS s2 ON s2.species_id = e.current_species_id
WHERE e.run_id = 1;

-- run 1 marriages with both partners names
SELECT m.marriage_id, p1.nickname AS partner_1, p2.nickname AS partner_2, m.wedding_date, m.status
FROM marriage AS m
JOIN encounter AS p1 ON p1.run_id = m.run_id AND p1.location_id = m.partner_1_location_id
JOIN encounter AS p2 ON p2.run_id = m.run_id AND p2.location_id = m.partner_2_location_id
WHERE m.run_id = 1;

-- the party that beat wallace in run 1
SELECT e.nickname, s.species_name, bp.level_in_battle
FROM battle_party AS bp
JOIN encounter AS e ON e.run_id = bp.run_id AND e.location_id = bp.location_id
JOIN species AS s ON s.species_id = e.current_species_id
WHERE bp.run_id = 1 AND bp.boss_no = 22;

-- which boss ends the most runs
SELECT b.boss_name, COUNT(*) AS runs_ended
FROM run AS r
JOIN boss AS b ON b.boss_no = r.wipe_boss_no
GROUP BY b.boss_name
ORDER BY runs_ended DESC;

-- which species die the most (all runs)
SELECT s.species_name, COUNT(*) AS deaths
FROM encounter AS e
JOIN species AS s ON s.species_id = e.species_id
WHERE e.death_cause IS NOT NULL
GROUP BY s.species_name
HAVING COUNT(*) >= 2
ORDER BY deaths DESC;

-- runs that never caught anything on route 111 (NOT EXISTS like the study guide)
SELECT r.run_id, r.outcome
FROM run AS r
WHERE NOT EXISTS (SELECT * FROM encounter AS e
    WHERE e.run_id = r.run_id AND e.location_id = 'ROUTE_111' AND e.catch_result = 'Caught');


SELECT * FROM boss_battle WHERE run_id = 14;

START TRANSACTION;
INSERT INTO boss_battle (run_id, boss_no, fought_at, result)
VALUES (14, 12, '2026-12-03 19:00:00', 'Won');

INSERT INTO battle_party (run_id, boss_no, location_id, level_in_battle) VALUES
    (14, 12, 'ROUTE_101', 32),
    (14, 12, 'ROUTE_102', 33),
    (14, 12, 'ROUTE_117', 33),
    (14, 12, 'FIERY_PATH', 34);
COMMIT;


SELECT bb.boss_no, bb.result, bp.location_id, bp.level_in_battle
FROM boss_battle AS bb
JOIN battle_party AS bp ON bp.run_id = bb.run_id AND bp.boss_no = bb.boss_no
WHERE bb.run_id = 14 AND bb.boss_no = 12;


SELECT m.marriage_id, m.status, e.nickname, e.death_cause
FROM marriage AS m
JOIN encounter AS e ON e.run_id = m.run_id AND e.location_id = m.partner_2_location_id
WHERE m.marriage_id = 66;

START TRANSACTION;
UPDATE encounter
SET death_cause = 'Trainer', died_at = '2026-12-03 21:10:00'
WHERE run_id = 14 AND location_id = 'FIERY_PATH';

UPDATE marriage
SET status = 'Widowed'
WHERE marriage_id = 66;
COMMIT;


SELECT m.marriage_id, m.status, e.nickname, e.death_cause
FROM marriage AS m
JOIN encounter AS e ON e.run_id = m.run_id AND e.location_id = m.partner_2_location_id
WHERE m.marriage_id = 66;


START TRANSACTION;
INSERT INTO marriage (run_id, partner_1_location_id, partner_2_location_id, wedding_date)
VALUES (14, 'ROUTE_117', 'ROUTE_114', '2026-12-03 21:30:00');


SELECT * FROM marriage WHERE run_id = 14;

ROLLBACK;

SELECT * FROM marriage WHERE run_id = 14;

INSERT INTO boss (boss_no, boss_name, boss_role, badge_no, location_id, ace_level)
VALUES (21, 'Steven', 'Postgame', NULL, 'EVER_GRANDE_CITY', 78);
