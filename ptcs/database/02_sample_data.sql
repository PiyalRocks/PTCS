-- =====================================================================
-- EduNest | File 2 of 3: SAMPLE / DEMO DATA
-- Run AFTER 01_schema.sql:  mysql -u root -p ptcs < database/02_sample_data.sql
-- Demo logins:  admin@school.com / admin123
--               teacher@school.com / teacher123
--               parent@school.com / parent123
-- (Passwords are stored as hashes, never as plain text.)
-- =====================================================================
USE ptcs;

INSERT INTO skill (id, name, tip) VALUES
 (1,'Literacy','Read a picture book together for 15 minutes daily and ask the child to retell it.'),
 (2,'Numeracy','Count everyday objects (steps, fruits) and practise simple sorting games.'),
 (3,'Motor Skills','Try drawing, colouring, bead threading and playdough for 10 minutes a day.'),
 (4,'Social Skills','Arrange short group play and practise taking turns and saying please/thank you.');

INSERT INTO `user` (id, name, email, password_hash, role) VALUES
 (1,'Admin','admin@school.com','scrypt:32768:8:1$iwLRsLsxVW2Hts0i$f82754985ec2cb902b3ef389fd56cdc79c763a98c13092343bbdc118720e88bdbdc5d3850c6d290a65abadeddbfa1f3da3543f967537cc4b09d8e3eecdbe0195','admin'),
 (2,'Ms. Rahman','teacher@school.com','scrypt:32768:8:1$unNo3Brizx1OCDN5$3a7ae409199ad8275ef057572352586e5ac2364cdebdecd3eac2eae28fc2cb82158f9fb1046c254c3bb2d964967dcc0b876c2bd45bc44b9d52376a42e4797892','teacher'),
 (3,'Mr. Karim','parent@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent');

INSERT INTO classroom (id, name, section, teacher_id) VALUES (1,'Nursery','A',2);

INSERT INTO student (id, name, class_id) VALUES (1,'Ayaan Karim',1), (2,'Mira Das',1);

INSERT INTO link (parent_id, student_id) VALUES (3,1);

INSERT INTO assessment (student_id, skill_id, score, note, day) VALUES
 (1,1,55,'Needs help with letter sounds', CURDATE()),
 (1,2,80,'Counts to 20 well',            DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (1,3,70,'Good pencil grip',             DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (1,4,45,'Prefers to play alone',        DATE_SUB(CURDATE(), INTERVAL 3 DAY));

-- 30 days of attendance, SCHOOL DAYS ONLY. Weekend = Friday(4) and Saturday(5). For Sat+Sun use (5, 6).
INSERT INTO attendance (student_id, day, status)
SELECT 1, DATE_SUB(CURDATE(), INTERVAL n.i DAY),
       CASE WHEN n.i % 11 = 3 THEN 'Absent' WHEN n.i % 7 = 2 THEN 'Late' ELSE 'Present' END
FROM (SELECT 0 AS i UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20 UNION ALL SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL SELECT 24 UNION ALL SELECT 25 UNION ALL SELECT 26 UNION ALL SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29) n
WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL n.i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 2, DATE_SUB(CURDATE(), INTERVAL n.i DAY),
       CASE WHEN n.i % 13 = 5 THEN 'Absent' ELSE 'Present' END
FROM (SELECT 0 AS i UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20 UNION ALL SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23 UNION ALL SELECT 24 UNION ALL SELECT 25 UNION ALL SELECT 26 UNION ALL SELECT 27 UNION ALL SELECT 28 UNION ALL SELECT 29) n
WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL n.i DAY)) NOT IN (4, 5);

INSERT INTO assessment (student_id, skill_id, score, note, day) VALUES
 (1, 1, 52, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (1, 2, 70, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (1, 3, 62, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (1, 4, 42, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (1, 1, 48, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (1, 2, 60, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (1, 3, 55, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (1, 4, 40, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (1, 1, 40, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 21 DAY)),
 (1, 2, 50, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 22 DAY)),
 (1, 3, 45, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 23 DAY)),
 (1, 4, 35, 'Weekly check', DATE_SUB(CURDATE(), INTERVAL 24 DAY));

INSERT INTO activity (class_id, student_id, title, description, due) VALUES
 (1, NULL, 'Count 10 objects at home', 'Count toys or fruits.', DATE_ADD(CURDATE(), INTERVAL 3 DAY));

INSERT INTO announcement (class_id, title, body) VALUES
 (1, 'Parent-Teacher Meeting', 'Meeting next week at 10 AM in the school hall.');

-- Move any sample assessment that landed on a weekend back to Thursday.
UPDATE assessment SET day = DATE_SUB(day, INTERVAL CASE WEEKDAY(day) WHEN 4 THEN 1 WHEN 5 THEN 2 ELSE 0 END DAY);
