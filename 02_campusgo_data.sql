-- =====================================================================
--  CampusGo - test data
--  Run 01_campusgo_schema.sql first.
--
--  All dates are counted from today (CURDATE()), so the events are
--  always "upcoming" whenever the project is demonstrated.
--  The password of every account is: password
-- =====================================================================

USE campusgo;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- organizations
-- ---------------------------------------------------------------------
INSERT INTO organizations (org_id, name, type, description, contact_email, status) VALUES
(1, 'Student Union',                 'student_union', 'Central student organization of the university.',      'union@school.edu.cn',    'approved'),
(2, 'Computer Science Association',   'club',          'Workshops, contests and talks about software.',        'csa@school.edu.cn',      'approved'),
(3, 'Basketball Club',                'club',          'Training sessions and inter-college matches.',         'basket@school.edu.cn',   'approved'),
(4, 'Volunteer Association',          'club',          'Volunteer services on campus and in the city.',        'volunteer@school.edu.cn','approved'),
(5, 'Career Center',                  'office',        'Career guidance, CV clinics and company visits.',      'career@school.edu.cn',   'approved'),
(6, 'International Students Club',    'club',          'Cultural exchange between local and foreign students.','isc@school.edu.cn',      'approved'),
-- two organizations still waiting for the administrator (approvals page)
(7, 'Robotics Club',                  'club',          'New club for robot building and competitions.',        'robotics@school.edu.cn', 'pending'),
(8, 'Debate Society',                 'club',          'English and Chinese debate training.',                 'debate@school.edu.cn',   'pending');

-- ---------------------------------------------------------------------
-- categories (the colors are the ones used in the prototype)
-- ---------------------------------------------------------------------
INSERT INTO categories (category_id, name, color) VALUES
(1, 'Academic',       '#3B5BDB'),
(2, 'Sports',         '#0F9D8A'),
(3, 'Culture & Arts', '#D6336C'),
(4, 'Volunteer',      '#2F9E44'),
(5, 'Career',         '#E8590C'),
(6, 'Club',           '#7048E8');

-- ---------------------------------------------------------------------
-- users : the hash below is BCrypt("password")
-- ---------------------------------------------------------------------
SET @pw = '$2a$10$nZpVltrY7jaDSpQ2UzvibuzKBvSZdVaor8Jf/GMfaJTAOlskzyPFO';

INSERT INTO users (user_id, student_no, name, email, password_hash, role, department, org_id, status) VALUES
-- administrator
( 1, 'ADM001',     'Administrator',  'admin@school.edu.cn',    @pw, 'admin',     'Student Affairs Office',      NULL, 'active'),
-- organizers (one for each approved organization)
( 2, 'T2019012',   'Li Na',          'lina@school.edu.cn',     @pw, 'organizer', 'Computer Science',               2, 'active'),
( 3, 'T2018044',   'Yang Lei',       'yanglei@school.edu.cn',  @pw, 'organizer', 'Student Affairs Office',         1, 'active'),
( 4, 'T2020071',   'Zhou Tao',       'zhoutao@school.edu.cn',  @pw, 'organizer', 'Physical Education',             3, 'active'),
( 5, 'T2017019',   'Xu Jing',        'xujing@school.edu.cn',   @pw, 'organizer', 'Student Affairs Office',         4, 'active'),
( 6, 'T2016003',   'Wang Fang',      'wangfang@school.edu.cn', @pw, 'organizer', 'Career Center',                  5, 'active'),
( 7, 'T2021058',   'Omar Traore',    'omar@school.edu.cn',     @pw, 'organizer', 'Foreign Languages',              6, 'active'),
-- students shown in the participant list of the prototype
( 8, '2024012345', 'Zhang Wei',      'zhangwei@school.edu.cn', @pw, 'student',   'Computer Science',            NULL, 'active'),
( 9, '2024013310', 'Li Mei',         'limei@school.edu.cn',    @pw, 'student',   'Software Engineering',        NULL, 'active'),
(10, '2024018872', 'Ahmed Saleh',    'ahmed@school.edu.cn',    @pw, 'student',   'Software Engineering',        NULL, 'active'),
(11, '2023011207', 'Chen Hao',       'chenhao@school.edu.cn',  @pw, 'student',   'Mathematics',                 NULL, 'active'),
(12, '2024019931', 'Fatima Bello',   'fatima@school.edu.cn',   @pw, 'student',   'International Business',      NULL, 'active'),
(13, '2023010056', 'Wang Jun',       'wangjun@school.edu.cn',  @pw, 'student',   'Mechanical Engineering',      NULL, 'active'),
(14, '2024012788', 'Liu Yang',       'liuyang@school.edu.cn',  @pw, 'student',   'Computer Science',            NULL, 'active'),
(15, '2024017640', 'Moussa Diallo',  'moussa@school.edu.cn',   @pw, 'student',   'Computer Science',            NULL, 'active'),
-- a suspended account, for the user management page
(16, '2024099999', 'Spam Account 01','spam01@school.edu.cn',   @pw, 'student',   'Unknown',                     NULL, 'suspended'),
-- two organizer accounts waiting for approval
(17, 'T2022090',   'Zhao Kai',       'zhaokai@school.edu.cn',  @pw, 'organizer', 'Mechanical Engineering',         7, 'pending'),
(18, 'T2022091',   'Sun Lin',        'sunlin@school.edu.cn',   @pw, 'organizer', 'Foreign Languages',              8, 'pending');

-- ---------------------------------------------------------------------
-- a table of numbers 1..1000, used to create the other test rows
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp_seq;
CREATE TABLE tmp_seq (n INT PRIMARY KEY);
INSERT INTO tmp_seq (n)
SELECT a.i + b.i * 10 + c.i * 100 + 1
FROM      (SELECT 0 i UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4
           UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a
CROSS JOIN (SELECT 0 i UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4
           UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b
CROSS JOIN (SELECT 0 i UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4
           UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) c;

-- ---------------------------------------------------------------------
-- 300 more students, so that popular events can really be full
-- ---------------------------------------------------------------------
INSERT INTO users (student_no, name, email, password_hash, role, department, status)
SELECT CONCAT('2024', LPAD(100000 + n, 6, '0')),
       CONCAT(ELT(1 + n % 20,
                  'Zhang','Wang','Li','Zhao','Chen','Liu','Yang','Huang','Wu','Zhou',
                  'Xu','Sun','Ma','Zhu','Hu','Guo','He','Gao','Lin','Luo'),
              ' ',
              ELT(1 + (n DIV 20) % 20,
                  'Wei','Fang','Min','Jie','Lei','Na','Hao','Yan','Tao','Jing',
                  'Xin','Bo','Qing','Ling','Peng','Mei','Kai','Yu','Dan','Hui')),
       CONCAT('s2024', LPAD(100000 + n, 6, '0'), '@school.edu.cn'),
       @pw,
       'student',
       ELT(1 + n % 6, 'Computer Science', 'Software Engineering', 'Mathematics',
                      'Mechanical Engineering', 'International Business', 'Foreign Languages'),
       'active'
FROM tmp_seq WHERE n <= 300;

-- ---------------------------------------------------------------------
-- events (the twelve events of the prototype)
-- ---------------------------------------------------------------------
INSERT INTO events (event_id, title, description, category_id, org_id, created_by, location,
                    start_time, end_time, reg_deadline, capacity, status, checkin_code,
                    approved_by, approved_at) VALUES
(1, 'AI & Web Development Workshop',
    'Hands-on workshop: build a small JSP web app and connect it to an AI API. Bring your laptop with JDK and Tomcat installed.',
    1, 2, 2, 'Lab Building, Room 305',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 2 DAY), INTERVAL 14 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 2 DAY), INTERVAL 17 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 1 DAY), INTERVAL 22 HOUR),
    60, 'published', 'A7K2', 1, DATE_SUB(NOW(), INTERVAL 6 DAY)),

(2, 'Inter-College Basketball Final',
    'The season final between the School of Information Engineering and the School of Mechanical Engineering. Come and support your team!',
    2, 3, 4, 'Main Gymnasium',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 3 DAY), INTERVAL 19 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 3 DAY), INTERVAL 21 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 3 DAY), INTERVAL 12 HOUR),
    300, 'published', 'B3M9', 1, DATE_SUB(NOW(), INTERVAL 9 DAY)),

(3, 'International Food Festival',
    'Students from 20 countries share dishes and music from home. Full? Join the waiting list: seats free up often.',
    3, 6, 7, 'Central Square',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 5 DAY), INTERVAL 11 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 5 DAY), INTERVAL 16 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 4 DAY), INTERVAL 20 HOUR),
    120, 'published', 'C4P1', 1, DATE_SUB(NOW(), INTERVAL 11 DAY)),

(4, 'Library Volunteer Day',
    'Help reorganize the reading rooms and welcome new students. Volunteer hours are counted.',
    4, 4, 5, 'University Library',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 1 DAY), INTERVAL 9 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 1 DAY), INTERVAL 12 HOUR),
    DATE_ADD(CURDATE(), INTERVAL 20 HOUR),
    25, 'published', 'D8L5', 1, DATE_SUB(NOW(), INTERVAL 7 DAY)),

(5, 'Resume & Interview Clinic',
    'Get your CV reviewed by HR professionals and practice a mock interview.',
    5, 5, 6, 'Career Center, Hall B',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 2 DAY), INTERVAL 15 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 2 DAY), INTERVAL 17 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 2 DAY), INTERVAL 10 HOUR),
    40, 'published', 'E2R7', 1, DATE_SUB(NOW(), INTERVAL 5 DAY)),

(6, 'Photography Club Night Walk',
    'Learn night photography around campus. Phones are welcome.',
    6, 1, 3, 'East Gate',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 8 DAY), INTERVAL 19 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 8 DAY), INTERVAL 21 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 7 DAY), INTERVAL 18 HOUR),
    30, 'published', 'F6T3', 1, DATE_SUB(NOW(), INTERVAL 4 DAY)),

(7, 'Database Design Contest',
    'Teams of 3 design an ER model and SQL schema for a real case. Prizes for the top 3 teams.',
    1, 2, 2, 'Lab Building, Room 201',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 12 DAY), INTERVAL 14 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 12 DAY), INTERVAL 18 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 10 DAY), INTERVAL 22 HOUR),
    80, 'published', 'G9D4', 1, DATE_SUB(NOW(), INTERVAL 3 DAY)),

(8, 'Autumn Charity Run',
    '5 km charity run. All registration fees go to rural school libraries.',
    2, 1, 3, 'Campus Track',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 15 DAY), INTERVAL 8 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 15 DAY), INTERVAL 11 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 13 DAY), INTERVAL 20 HOUR),
    500, 'published', 'H5C8', 1, DATE_SUB(NOW(), INTERVAL 12 DAY)),

-- two events that are already over: they give the past events, the
-- attendance rate and the ratings
(9, 'Chinese Calligraphy Workshop',
    'Introduction to brush calligraphy.',
    3, 6, 7, 'Arts Building, Room 102',
    DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 14 HOUR),
    DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 5 DAY), INTERVAL 16 HOUR),
    DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 6 DAY), INTERVAL 20 HOUR),
    30, 'finished', 'J1W6', 1, DATE_SUB(NOW(), INTERVAL 20 DAY)),

(10, 'Java Coding Bootcamp',
    'Intensive Java review session.',
    1, 2, 2, 'Lab Building, Room 305',
    DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 9 DAY), INTERVAL 9 HOUR),
    DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 9 DAY), INTERVAL 12 HOUR),
    DATE_ADD(DATE_SUB(CURDATE(), INTERVAL 10 DAY), INTERVAL 20 HOUR),
    50, 'finished', 'K7J2', 1, DATE_SUB(NOW(), INTERVAL 25 DAY)),

-- waiting for the administrator (approvals page)
(11, 'Hackathon: Smart Campus',
    '48-hour hackathon on smart campus ideas.',
    1, 2, 2, 'Innovation Center',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 20 DAY), INTERVAL 9 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 21 DAY), INTERVAL 17 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 18 DAY), INTERVAL 20 HOUR),
    100, 'pending', 'L3H9', NULL, NULL),

-- still a draft of the organizer
(12, 'Web Security Talk',
    'How web apps get hacked, and how to protect them.',
    1, 2, 2, 'Lecture Hall 2',
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 9 DAY), INTERVAL 15 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 9 DAY), INTERVAL 17 HOUR),
    DATE_ADD(DATE_ADD(CURDATE(), INTERVAL 8 DAY), INTERVAL 20 HOUR),
    150, 'draft', 'M8S4', NULL, NULL);

-- ---------------------------------------------------------------------
-- twenty events of the five months before: they fill the statistics of
-- the administrator (participation per month, popular events, ratings)
-- ---------------------------------------------------------------------
INSERT INTO events (title, description, category_id, org_id, created_by, location,
                    start_time, end_time, reg_deadline, capacity, status, checkin_code,
                    approved_by, approved_at)
SELECT CONCAT(ELT(1 + n % 8, 'Study Skills Seminar', 'Campus Clean-up Day', 'Table Tennis Cup',
                             'Poetry Evening', 'Internship Fair', 'Board Game Night',
                             'Python Study Group', 'Dance Workshop'),
              ' (', DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL (1 + (n - 1) DIV 4) MONTH), '%b'), ')'),
       'Regular activity of the semester.',
       -- the type, the club and the place go together with the title
       ELT(1 + n % 8, 1, 4, 2, 3, 5, 6, 1, 3),
       ELT(1 + n % 8, 1, 4, 3, 6, 5, 1, 2, 6),
       ELT(ELT(1 + n % 8, 1, 4, 3, 6, 5, 1, 2, 6), 3, 2, 4, 5, 6, 7),
       ELT(1 + n % 8, 'Lecture Hall 1', 'Central Square', 'Main Gymnasium',
                      'Arts Building, Room 102', 'Student Center', 'Student Center',
                      'Lab Building, Room 201', 'Main Gymnasium'),
       DATE_ADD(DATE_ADD(DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL (1 + (n - 1) DIV 4) MONTH), '%Y-%m-01'),
                         INTERVAL (n * 7) % 25 DAY), INTERVAL 14 HOUR),
       DATE_ADD(DATE_ADD(DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL (1 + (n - 1) DIV 4) MONTH), '%Y-%m-01'),
                         INTERVAL (n * 7) % 25 DAY), INTERVAL 17 HOUR),
       DATE_ADD(DATE_ADD(DATE_FORMAT(DATE_SUB(CURDATE(), INTERVAL (1 + (n - 1) DIV 4) MONTH), '%Y-%m-01'),
                         INTERVAL ((n * 7) % 25) - 1 DAY), INTERVAL 20 HOUR),
       30 + (n % 5) * 20,
       'finished',
       CONCAT('P', LPAD(n, 3, '0')),
       1,
       DATE_SUB(NOW(), INTERVAL 60 DAY)
FROM tmp_seq WHERE n <= 20;

-- ---------------------------------------------------------------------
-- registrations
-- tmp_student numbers the students 1, 2, 3... so that each event can
-- take a different group of them.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp_student;
CREATE TABLE tmp_student (rn INT AUTO_INCREMENT PRIMARY KEY, user_id INT);
INSERT INTO tmp_student (user_id)
SELECT user_id FROM users WHERE role = 'student' AND status = 'active' ORDER BY user_id;

DROP TABLE IF EXISTS tmp_target;
CREATE TABLE tmp_target (event_id INT, cnt INT, start_rn INT);
-- cnt = how many students register, start_rn = which group of students
INSERT INTO tmp_target (event_id, cnt, start_rn) VALUES
(1,  53,  0),   -- 52 registered + 1 cancelled, capacity 60
(2, 214, 30),
(3, 120,  5),   -- full (capacity 120), Zhang Wei is left out so he can be on the waiting list
(4,  18, 60),
(5,  31, 90),
(6,   9,120),
(7,  37,140),
(8, 268, 20),
(9,  30,  0),   -- past event, capacity 30
(10, 46,  0);   -- past event, capacity 50

-- the events of the months before are filled between 60% and 95%
INSERT INTO tmp_target (event_id, cnt, start_rn)
SELECT event_id,
       FLOOR(capacity * (60 + (event_id * 13) % 36) / 100),
       (event_id * 37) % 300
FROM events WHERE event_id > 12;

SET @pool = (SELECT COUNT(*) FROM tmp_student);

INSERT INTO registrations (event_id, user_id, status, ticket_code, registered_at)
SELECT t.event_id,
       s.user_id,
       'registered',
       CONCAT('CG-', UPPER(CONV(46656 + t.event_id * 500 + q.n, 10, 36))),
       DATE_SUB(NOW(), INTERVAL (q.n % 240) + 1 HOUR)
FROM tmp_target t
JOIN tmp_seq q ON q.n <= t.cnt
JOIN tmp_student s ON s.rn = ((t.start_rn + q.n - 1) % @pool) + 1;

-- one student cancelled his place for event 1 (seat free again)
UPDATE registrations SET status = 'cancelled'
WHERE event_id = 1 AND user_id = 13;

-- event 3 is full, so three students are waiting
INSERT INTO registrations (event_id, user_id, status, waitlist_no, ticket_code, registered_at) VALUES
(3, (SELECT user_id FROM tmp_student WHERE rn = 200), 'waitlisted', 1, 'CG-W001', DATE_SUB(NOW(), INTERVAL 30 HOUR)),
(3, (SELECT user_id FROM tmp_student WHERE rn = 201), 'waitlisted', 2, 'CG-W002', DATE_SUB(NOW(), INTERVAL 26 HOUR)),
(3, 8,                                                'waitlisted', 3, 'CG-W003', DATE_SUB(NOW(), INTERVAL 20 HOUR));

-- the past events were checked in at the entrance: about one student
-- out of eleven did not come
UPDATE registrations r
JOIN events e ON e.event_id = r.event_id
SET r.status = IF((r.user_id + e.event_id) % 11 = 0, 'absent', 'attended'),
    r.checked_in_at = IF((r.user_id + e.event_id) % 11 = 0, NULL,
                         DATE_ADD(e.start_time, INTERVAL (r.user_id % 25) MINUTE))
WHERE e.status = 'finished' AND r.status = 'registered';

-- the tickets of the demonstration student, with the codes of the prototype
UPDATE registrations SET ticket_code = 'CG-7Q4K' WHERE event_id = 1  AND user_id = 8;
UPDATE registrations SET ticket_code = 'CG-2M8A' WHERE event_id = 9  AND user_id = 8;
UPDATE registrations SET ticket_code = 'CG-9X1P' WHERE event_id = 10 AND user_id = 8;

-- ---------------------------------------------------------------------
-- feedback : only students who attended, average about 4.6 / 5
-- (Zhang Wei did not rate the calligraphy workshop yet, so the stars
--  are still waiting for him on the "My events" page)
-- ---------------------------------------------------------------------
INSERT INTO feedback (event_id, user_id, rating, comment, created_at)
SELECT r.event_id,
       r.user_id,
       ELT(1 + (r.user_id % 5), 5, 4, 5, 5, 4),
       ELT(1 + (r.user_id % 4), 'Very useful, thank you!', 'Good session, a bit short.',
                                'Very well organized.', NULL),
       DATE_ADD(r.checked_in_at, INTERVAL 1 DAY)
FROM registrations r
JOIN events e ON e.event_id = r.event_id
WHERE e.status = 'finished'
  AND r.status = 'attended'
  AND (r.user_id + r.event_id) % 3 = 0
  AND NOT (r.event_id = 9 AND r.user_id = 8);

-- Zhang Wei rated the Java bootcamp 5 stars (the calligraphy workshop
-- is still waiting for his stars on the "My events" page)
INSERT INTO feedback (event_id, user_id, rating, comment, created_at) VALUES
(10, 8, 5, 'Exactly what I needed before the exam.', DATE_SUB(NOW(), INTERVAL 8 DAY))
ON DUPLICATE KEY UPDATE rating = 5;

-- ---------------------------------------------------------------------
-- notifications
-- ---------------------------------------------------------------------
INSERT INTO notifications (user_id, icon, message, is_read, created_at) VALUES
(8, '⏰', 'AI & Web Development Workshop starts in 2 days.',              0, DATE_SUB(NOW(), INTERVAL 1 HOUR)),
(8, '⭐', 'Rate the Chinese Calligraphy Workshop you attended.',          0, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, '✓',  'Your event "Database Design Contest" was approved.',           0, DATE_SUB(NOW(), INTERVAL 3 HOUR)),
(2, '👥', '52 of 60 seats taken for AI & Web Development Workshop.',      0, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(1, '📝', '"Hackathon: Smart Campus" is waiting for approval.',           0, DATE_SUB(NOW(), INTERVAL 20 MINUTE)),
(1, '🏢', '2 new organizer accounts to review.',                          0, DATE_SUB(NOW(), INTERVAL 2 HOUR));

-- ---------------------------------------------------------------------
-- a few messages, so the rooms are not empty during the demonstration
-- ---------------------------------------------------------------------
INSERT INTO event_messages (event_id, user_id, content, is_pinned, is_system, sent_at) VALUES
(1, 2,    'Welcome everybody! Please install JDK 17 and Tomcat before Thursday, we start coding at 14:00 sharp.', 1, 0, DATE_SUB(NOW(), INTERVAL 30 HOUR)),
(1, 8,    'Is an old laptop enough for the workshop?',                      0, 0, DATE_SUB(NOW(), INTERVAL 28 HOUR)),
(1, 2,    'Yes, anything that runs Eclipse is fine.',                       0, 0, DATE_SUB(NOW(), INTERVAL 27 HOUR)),
(1, 9,    'Can we come in pairs or is it one laptop per student?',          0, 0, DATE_SUB(NOW(), INTERVAL 5 HOUR)),
(1, NULL, 'The event is full: 52 of 60 seats are taken.',                   0, 1, DATE_SUB(NOW(), INTERVAL 4 HOUR)),
(2, 4,    'Doors open at 18:30. Wear your college colours!',                1, 0, DATE_SUB(NOW(), INTERVAL 20 HOUR)),
(2, 11,   'Is there a bus back to the north campus after the match?',       0, 0, DATE_SUB(NOW(), INTERVAL 9 HOUR)),
(3, 7,    'The cooking teams start at 09:00, visitors from 11:00.',         1, 0, DATE_SUB(NOW(), INTERVAL 40 HOUR)),
(3, 10,   'I can bring a second rice cooker if that helps.',                0, 0, DATE_SUB(NOW(), INTERVAL 12 HOUR));

-- one answer to another message, to show the reply feature
INSERT INTO event_messages (event_id, user_id, content, reply_to_id, sent_at)
SELECT 1, 2, 'One laptop per student please, the exercises are individual.', message_id,
       DATE_SUB(NOW(), INTERVAL 3 HOUR)
FROM event_messages WHERE event_id = 1 AND content LIKE 'Can we come in pairs%' LIMIT 1;

-- one deleted message, to show how moderation looks
INSERT INTO event_messages (event_id, user_id, content, is_deleted, deleted_by, deleted_at, sent_at) VALUES
(2, 16, 'BUY CHEAP TICKETS HERE www.example.com', 1, 1, DATE_SUB(NOW(), INTERVAL 7 HOUR),
        DATE_SUB(NOW(), INTERVAL 8 HOUR));

-- ---------------------------------------------------------------------
-- the helper tables are not part of the system
-- ---------------------------------------------------------------------
DROP TABLE tmp_seq;
DROP TABLE tmp_student;
DROP TABLE tmp_target;

-- ---------------------------------------------------------------------
-- check that everything is there
-- ---------------------------------------------------------------------
SELECT e.event_id, e.title, e.status, e.capacity,
       SUM(r.status IN ('registered','attended','absent')) AS taken,
       SUM(r.status = 'waitlisted')                        AS waiting
FROM events e LEFT JOIN registrations r ON r.event_id = e.event_id
GROUP BY e.event_id ORDER BY e.event_id;

SELECT role, status, COUNT(*) AS users FROM users GROUP BY role, status;
SELECT COUNT(*) AS registrations FROM registrations;
SELECT COUNT(*) AS feedback, ROUND(AVG(rating), 2) AS average_rating FROM feedback;
