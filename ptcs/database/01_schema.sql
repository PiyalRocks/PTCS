-- =====================================================================
-- EduNest  |  Parent-Teacher Communication & Child Learning Progress System
-- File 1 of 3: DATABASE SCHEMA (MySQL 8 / MariaDB 10.4+)
-- Creates the database `ptcs` and all 15 tables.
-- Run:  mysql -u root -p < database/01_schema.sql
-- =====================================================================
-- Tables: user, classroom, student, link (parent<->student), attendance, skill,
--         assessment, activity, feedback, exam, result, message, announcement,
--         notification, approval_request (admin one-time approvals)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS ptcs CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ptcs;

SET FOREIGN_KEY_CHECKS = 0;
CREATE TABLE skill (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	name VARCHAR(60) NOT NULL, 
	tip TEXT, 
	PRIMARY KEY (id), 
	UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE user (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	name VARCHAR(100) NOT NULL, 
	email VARCHAR(120) NOT NULL, 
	password_hash VARCHAR(255) NOT NULL, 
	`role` VARCHAR(10) NOT NULL DEFAULT 'parent', 
	PRIMARY KEY (id), 
	UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE classroom (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	name VARCHAR(50) NOT NULL, 
	section VARCHAR(20) DEFAULT 'A', 
	teacher_id INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(teacher_id) REFERENCES user (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE message (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	sender_id INTEGER NOT NULL, 
	receiver_id INTEGER NOT NULL, 
	body TEXT NOT NULL, 
	sent DATETIME DEFAULT CURRENT_TIMESTAMP, 
	PRIMARY KEY (id), 
	FOREIGN KEY(sender_id) REFERENCES user (id), 
	FOREIGN KEY(receiver_id) REFERENCES user (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE notification (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	user_id INTEGER NOT NULL, 
	text VARCHAR(255) NOT NULL, 
	seen BOOL DEFAULT 0, 
	created DATETIME DEFAULT CURRENT_TIMESTAMP, 
	PRIMARY KEY (id), 
	FOREIGN KEY(user_id) REFERENCES user (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE announcement (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	class_id INTEGER NOT NULL, 
	title VARCHAR(150) NOT NULL, 
	body TEXT, 
	created DATETIME DEFAULT CURRENT_TIMESTAMP, 
	PRIMARY KEY (id), 
	FOREIGN KEY(class_id) REFERENCES classroom (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE exam (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	class_id INTEGER NOT NULL, 
	title VARCHAR(150) NOT NULL, 
	day DATE, 
	published BOOL DEFAULT 0, 
	PRIMARY KEY (id), 
	FOREIGN KEY(class_id) REFERENCES classroom (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE student (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	name VARCHAR(100) NOT NULL, 
	class_id INTEGER, 
	PRIMARY KEY (id), 
	FOREIGN KEY(class_id) REFERENCES classroom (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE activity (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	class_id INTEGER NOT NULL, 
	student_id INTEGER, 
	title VARCHAR(150) NOT NULL, 
	description TEXT, 
	due DATE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(class_id) REFERENCES classroom (id), 
	FOREIGN KEY(student_id) REFERENCES student (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE approval_request (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	admin_id INTEGER NOT NULL, 
	class_id INTEGER NOT NULL, 
	student_id INTEGER, 
	action VARCHAR(20) NOT NULL, 
	note VARCHAR(255), 
	status VARCHAR(10) DEFAULT 'pending', 
	created DATETIME DEFAULT CURRENT_TIMESTAMP, 
	decided DATETIME, 
	used_at DATETIME, 
	PRIMARY KEY (id), 
	FOREIGN KEY(admin_id) REFERENCES user (id), 
	FOREIGN KEY(class_id) REFERENCES classroom (id), 
	FOREIGN KEY(student_id) REFERENCES student (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE assessment (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	student_id INTEGER NOT NULL, 
	skill_id INTEGER NOT NULL, 
	score INTEGER NOT NULL, 
	note VARCHAR(255), 
	day DATE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(student_id) REFERENCES student (id), 
	FOREIGN KEY(skill_id) REFERENCES skill (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE attendance (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	student_id INTEGER NOT NULL, 
	day DATE NOT NULL, 
	status VARCHAR(10) NOT NULL, 
	PRIMARY KEY (id), 
	UNIQUE (student_id, day), 
	FOREIGN KEY(student_id) REFERENCES student (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE link (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	parent_id INTEGER NOT NULL, 
	student_id INTEGER NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(parent_id) REFERENCES user (id), 
	FOREIGN KEY(student_id) REFERENCES student (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE result (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	exam_id INTEGER NOT NULL, 
	student_id INTEGER NOT NULL, 
	marks FLOAT, 
	PRIMARY KEY (id), 
	FOREIGN KEY(exam_id) REFERENCES exam (id), 
	FOREIGN KEY(student_id) REFERENCES student (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE feedback (
	id INTEGER NOT NULL AUTO_INCREMENT, 
	activity_id INTEGER NOT NULL, 
	student_id INTEGER NOT NULL, 
	done BOOL DEFAULT 0, 
	comment TEXT, 
	teacher_reply TEXT, 
	created DATETIME DEFAULT CURRENT_TIMESTAMP, 
	PRIMARY KEY (id), 
	FOREIGN KEY(activity_id) REFERENCES activity (id), 
	FOREIGN KEY(student_id) REFERENCES student (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;
