-- =====================================================================
-- EduNest | File 5: EXTRA MAKE-BELIEVE DATA (more classes, students, parents,
--           assessments, attendance, activities, exams, messages ...)
-- Run AFTER 01_schema.sql and 02_sample_data.sql:
--     mysql -u root -p ptcs < database/05_extra_sample_data.sql
-- Run it ONCE (it uses fixed ids). To start again: 03_reset.sql, then 01, 02, 05.
-- Everything here is invented. New logins use the SAME demo passwords:
--     teacher2@school.com / teacher123
--     akter@school.com, chowdhury@school.com, sultana@school.com, islam@school.com,
--     begum@school.com, das@school.com, hossain@school.com, roy@school.com,
--     khan@school.com   -> all with  parent123
-- Weekend = Friday(4) and Saturday(5). For Sat+Sun change NOT IN (4, 5) and the UPDATEs at the end.
-- =====================================================================
USE ptcs;

-- ---------- Users: 1 new teacher + 9 new parents ----------
INSERT INTO `user` (id, name, email, password_hash, `role`) VALUES
 (4,'Mr. Hasan','teacher2@school.com','scrypt:32768:8:1$unNo3Brizx1OCDN5$3a7ae409199ad8275ef057572352586e5ac2364cdebdecd3eac2eae28fc2cb82158f9fb1046c254c3bb2d964967dcc0b876c2bd45bc44b9d52376a42e4797892','teacher'),
 (5,'Mrs. Akter','akter@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (6,'Mr. Chowdhury','chowdhury@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (7,'Ms. Sultana','sultana@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (8,'Mr. Islam','islam@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (9,'Mrs. Begum','begum@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (10,'Mr. Das','das@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (11,'Mr. Hossain','hossain@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (12,'Mrs. Roy','roy@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent'),
 (13,'Mr. Khan','khan@school.com','scrypt:32768:8:1$Mp5uYs2TQuaa24Jz$88039973315a9902d7b8658e16a92f8d2bf044ec679d539aa62d64cc995fd7657858cdb577216e0b8b555b72ecb30517fbfe616987ecc8e4e10cb83b12a0bd35','parent');

-- ---------- Classes (class 1 Nursery A already exists) ----------
INSERT INTO classroom (id, name, section, teacher_id) VALUES
 (2,'Nursery','B',4),
 (3,'KG-1','A',2);

-- ---------- Students (ids 1-2 already exist) ----------
INSERT INTO student (id, name, class_id) VALUES
 (3,'Tania Akter',1),
 (4,'Sami Chowdhury',1),
 (5,'Nabila Sultana',2),
 (6,'Arif Islam',2),
 (7,'Zara Begum',2),
 (8,'Rayan Hossain',3),
 (9,'Ishita Roy',3),
 (10,'Fahim Khan',3),
 (11,'Lamia Akter',3);

-- ---------- Parent <-> child links (Mrs. Akter has two children) ----------
INSERT INTO link (parent_id, student_id) VALUES
 (5,3),
 (5,11),
 (6,4),
 (7,5),
 (8,6),
 (9,7),
 (10,2),
 (11,8),
 (12,9),
 (13,10);

-- ---------- Assessments: 3 check-ups (now, 1 week ago, 2 weeks ago) x 4 skills per new child ----------
INSERT INTO assessment (student_id, skill_id, score, note, day) VALUES
 (3,1,72,'Retells stories well',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (3,2,78,'Counts to 20 confidently',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (3,3,85,'Enjoys colouring',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (3,4,66,'Shy with new friends',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (3,1,68,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (3,2,72,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (3,3,80,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (3,4,60,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (3,1,60,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (3,2,65,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (3,3,75,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (3,4,55,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (4,1,45,'Still learning letters',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (4,2,52,'Sorts shapes well',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (4,3,58,'Shaky when cutting with scissors',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (4,4,70,'Waits for his/her turn',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (4,1,42,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (4,2,50,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (4,3,55,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (4,4,66,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (4,1,38,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (4,2,45,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (4,3,50,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (4,4,60,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (5,1,88,'Recognises most letter sounds',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (5,2,90,'Needs practice with numbers 11-20',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (5,3,76,'Threads beads easily',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (5,4,82,'Shares toys happily',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (5,1,84,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (5,2,86,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (5,3,72,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (5,4,80,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (5,1,80,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (5,2,82,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (5,3,70,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (5,4,75,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (6,1,58,'Enjoys story time',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (6,2,64,'Good at simple patterns',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (6,3,50,'Holds pencil correctly',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (6,4,40,'Plays well in a group',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (6,1,55,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (6,2,60,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (6,3,46,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (6,4,38,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (6,1,50,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (6,2,55,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (6,3,40,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (6,4,35,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (7,1,92,'Needs help with blending sounds',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (7,2,95,'Counts to 20 confidently',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (7,3,88,'Enjoys colouring',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (7,4,90,'Shy with new friends',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (7,1,90,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (7,2,92,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (7,3,85,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (7,4,88,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (7,1,86,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (7,2,90,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (7,3,82,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (7,4,85,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (8,1,65,'Retells stories well',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (8,2,70,'Sorts shapes well',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (8,3,74,'Shaky when cutting with scissors',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (8,4,78,'Waits for his/her turn',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (8,1,62,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (8,2,66,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (8,3,70,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (8,4,75,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (8,1,58,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (8,2,62,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (8,3,66,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (8,4,70,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (9,1,80,'Still learning letters',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (9,2,76,'Needs practice with numbers 11-20',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (9,3,84,'Threads beads easily',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (9,4,86,'Shares toys happily',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (9,1,78,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (9,2,72,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (9,3,80,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (9,4,84,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (9,1,74,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (9,2,70,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (9,3,78,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (9,4,80,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (10,1,50,'Recognises most letter sounds',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (10,2,48,'Good at simple patterns',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (10,3,62,'Holds pencil correctly',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (10,4,55,'Plays well in a group',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (10,1,48,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (10,2,44,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (10,3,58,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (10,4,52,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (10,1,44,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (10,2,40,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (10,3,55,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (10,4,50,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY)),
 (11,1,70,'Enjoys story time',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (11,2,60,'Counts to 20 confidently',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (11,3,68,'Enjoys colouring',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (11,4,82,'Shy with new friends',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (11,1,66,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 7 DAY)),
 (11,2,56,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 8 DAY)),
 (11,3,64,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 9 DAY)),
 (11,4,80,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 10 DAY)),
 (11,1,62,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 14 DAY)),
 (11,2,52,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 15 DAY)),
 (11,3,60,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 16 DAY)),
 (11,4,76,'Weekly check',DATE_SUB(CURDATE(), INTERVAL 17 DAY));

-- ---------- Attendance: last 30 days, school days only, for the 9 new children ----------
CREATE TEMPORARY TABLE tmp_n (i INT NOT NULL);
INSERT INTO tmp_n (i) VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23),(24),(25),(26),(27),(28),(29);
INSERT INTO attendance (student_id, day, status)
SELECT 3, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 9 = 4 THEN 'Absent' WHEN i % 6 = 1 THEN 'Late' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 4, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 7 = 2 THEN 'Absent' WHEN i % 5 = 3 THEN 'Late' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 5, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 17 = 6 THEN 'Absent' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 6, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 8 = 1 THEN 'Absent' WHEN i % 4 = 2 THEN 'Late' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 7, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 21 = 10 THEN 'Absent' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 8, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 10 = 5 THEN 'Absent' WHEN i % 7 = 4 THEN 'Late' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 9, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 15 = 3 THEN 'Absent' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 10, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 6 = 0 THEN 'Absent' WHEN i % 5 = 2 THEN 'Late' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
INSERT INTO attendance (student_id, day, status)
SELECT 11, DATE_SUB(CURDATE(), INTERVAL i DAY),
       CASE WHEN i % 12 = 7 THEN 'Absent' WHEN i % 9 = 5 THEN 'Late' ELSE 'Present' END
FROM tmp_n WHERE WEEKDAY(DATE_SUB(CURDATE(), INTERVAL i DAY)) NOT IN (4, 5);
DROP TEMPORARY TABLE tmp_n;

-- ---------- Activities (id 1 already exists). student_id NULL = whole class ----------
INSERT INTO activity (id, class_id, student_id, title, description, due) VALUES
 (2,1,NULL,'Draw your family','Draw everyone at home and name each person.',DATE_ADD(CURDATE(), INTERVAL 4 DAY)),
 (3,1,1,'Letter sounds A to E','Practise the sounds of A, B, C, D, E for 10 minutes each evening.',DATE_ADD(CURDATE(), INTERVAL 2 DAY)),
 (4,2,NULL,'Shape hunt at home','Find 5 round things and 5 square things at home.',DATE_ADD(CURDATE(), INTERVAL 5 DAY)),
 (5,2,6,'Share and take turns','Play one turn-taking game with a sibling or friend.',DATE_ADD(CURDATE(), INTERVAL 6 DAY)),
 (6,3,NULL,'Write numbers 1 to 20','Write the numbers neatly in your notebook.',DATE_ADD(CURDATE(), INTERVAL 3 DAY)),
 (7,3,NULL,'Rhyme time','Learn the rhyme from class and recite it to your family.',DATE_SUB(CURDATE(), INTERVAL 2 DAY));

-- ---------- Parent feedback on activities (teacher_reply NULL = not answered yet) ----------
INSERT INTO feedback (activity_id, student_id, done, comment, teacher_reply, created) VALUES
 (1,1,1,'Ayaan counted 10 toys and loved it.','Well done Ayaan! Try counting to 15 next.',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (2,3,1,'Tania drew all five of us.','Lovely drawing, Tania! Thank you for sharing.',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (3,1,0,'Ayaan finds some sounds hard. Any tips?',NULL,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (4,5,1,'Nabila found 7 round things!','Excellent work, Nabila!',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (6,8,1,'Rayan finished all the numbers.','Great handwriting, Rayan.',DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (6,9,0,'Ishita was unwell, can she submit tomorrow?',NULL,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (7,10,1,'Fahim recited the rhyme to his grandmother.','He did it perfectly in class too!',DATE_SUB(CURDATE(), INTERVAL 1 DAY));

-- ---------- Exams and results (published = 1 means parents can see the marks) ----------
INSERT INTO exam (id, class_id, title, day, published) VALUES
 (1,1,'Term 1 Assessment',DATE_SUB(CURDATE(), INTERVAL 20 DAY),1),
 (2,1,'Mid-Term Check',DATE_ADD(CURDATE(), INTERVAL 10 DAY),0),
 (3,2,'Term 1 Assessment',DATE_SUB(CURDATE(), INTERVAL 20 DAY),1),
 (4,3,'Term 1 Assessment',DATE_SUB(CURDATE(), INTERVAL 18 DAY),1),
 (5,3,'Maths Quiz',DATE_ADD(CURDATE(), INTERVAL 8 DAY),0);

INSERT INTO result (exam_id, student_id, marks) VALUES
 (1,1,68),
 (1,2,74),
 (1,3,81),
 (1,4,49),
 (3,5,90),
 (3,6,55),
 (3,7,95),
 (4,8,72),
 (4,9,83),
 (4,10,58),
 (4,11,77);

-- ---------- Announcements ----------
INSERT INTO announcement (class_id, title, body, created) VALUES
 (1,'Sports Day','Sports Day is on the coming Thursday. Please send your child in sports shoes.',DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (2,'Story Week','This week our class reads one new story every day. Ask your child about it!',DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (3,'Art Exhibition','Children will show their drawings on Sunday at 11 AM. Parents are welcome.',DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (3,'Fee Reminder','Please pay the monthly fee before the 10th of this month.',DATE_SUB(CURDATE(), INTERVAL 0 DAY));

-- ---------- Messages (sender / receiver are user ids) ----------
INSERT INTO message (sender_id, receiver_id, body, sent) VALUES
 (3,2,'Good morning Ms. Rahman. Ayaan is struggling with letter sounds. Can we practise at home?',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 3 DAY), '09:10:00')),
 (2,3,'Good morning Mr. Karim. Yes, please read a picture book together for 15 minutes daily.',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 3 DAY), '11:40:00')),
 (3,2,'Thank you, we will start tonight.',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 3 DAY), '12:05:00')),
 (5,2,'Assalamu alaikum. Tania will be absent tomorrow because of a doctor visit.',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 2 DAY), '08:30:00')),
 (2,5,'Wa alaikum assalam. No problem, I hope she is fine. Please send a note when she returns.',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 2 DAY), '09:00:00')),
 (7,4,'Hello Mr. Hasan, how is Nabila doing in class?',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:15:00')),
 (4,7,'She is doing very well and helps other children. Her Numeracy score is high.',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '13:20:00')),
 (8,4,'Arif is shy with other children. What can we do?',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '14:45:00')),
 (4,8,'Short group play at home with cousins will help. We are also working on it in class.',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 0 DAY), '09:05:00')),
 (12,2,'Ishita was unwell, so she could not finish the numbers. May she submit tomorrow?',TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 0 DAY), '10:30:00'));

-- ---------- Notifications (seen = 0 shows as unread) ----------
INSERT INTO notification (user_id, text, seen, created) VALUES
 (3,'New activity: Letter sounds A to E',0,DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (3,'Ms. Rahman replied to your feedback',1,DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (5,'New announcement: Sports Day',0,DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (5,'New activity: Draw your family',1,DATE_SUB(CURDATE(), INTERVAL 3 DAY)),
 (7,'Exam results published: Term 1 Assessment',0,DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (8,'New activity: Share and take turns',0,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (11,'Exam results published: Term 1 Assessment',1,DATE_SUB(CURDATE(), INTERVAL 2 DAY)),
 (12,'New announcement: Art Exhibition',0,DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (13,'Ms. Rahman replied to your feedback',0,DATE_SUB(CURDATE(), INTERVAL 1 DAY)),
 (2,'Parent feedback received: Letter sounds A to E',0,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (2,'New message from Mrs. Roy',0,DATE_SUB(CURDATE(), INTERVAL 0 DAY)),
 (4,'New message from Mr. Islam',1,DATE_SUB(CURDATE(), INTERVAL 1 DAY));

-- ---------- Admin approval requests (pending / approved / denied / used) ----------
INSERT INTO approval_request (admin_id, class_id, student_id, action, note, status, created, decided, used_at) VALUES
 (1,1,NULL,'attendance','Fix attendance mistake from last Sunday','approved',DATE_SUB(CURDATE(), INTERVAL 2 DAY),DATE_SUB(CURDATE(), INTERVAL 1 DAY),NULL),
 (1,3,NULL,'exam','Create the Maths Quiz','used',DATE_SUB(CURDATE(), INTERVAL 5 DAY),DATE_SUB(CURDATE(), INTERVAL 4 DAY),DATE_SUB(CURDATE(), INTERVAL 4 DAY)),
 (1,2,6,'assess','Add a missing skill check for Arif','pending',DATE_SUB(CURDATE(), INTERVAL 0 DAY),NULL,NULL),
 (1,3,9,'results','Enter marks for Ishita','denied',DATE_SUB(CURDATE(), INTERVAL 3 DAY),DATE_SUB(CURDATE(), INTERVAL 2 DAY),NULL);

-- ---------- Keep school dates off the weekend (Friday=4, Saturday=5 -> move back to Thursday) ----------
UPDATE assessment SET day = DATE_SUB(day, INTERVAL CASE WEEKDAY(day) WHEN 4 THEN 1 WHEN 5 THEN 2 ELSE 0 END DAY) WHERE student_id >= 3;
UPDATE exam SET day = DATE_SUB(day, INTERVAL CASE WEEKDAY(day) WHEN 4 THEN 1 WHEN 5 THEN 2 ELSE 0 END DAY) WHERE id >= 1;
UPDATE activity SET due = DATE_SUB(due, INTERVAL CASE WEEKDAY(due) WHEN 4 THEN 1 WHEN 5 THEN 2 ELSE 0 END DAY) WHERE id >= 2;
