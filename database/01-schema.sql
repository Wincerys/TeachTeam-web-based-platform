-- TeachTeam database schema (MySQL 8).
--
-- Reconstructed from the queries in backend/src/controllers and
-- admin-dashboard/admin-backend/src. docker compose loads this file, then
-- 02-seed.sql, the first time the MySQL container starts with an empty volume.

CREATE TABLE IF NOT EXISTS users (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  first_name  VARCHAR(100) NOT NULL,
  last_name   VARCHAR(100) NOT NULL,
  username    VARCHAR(50)  NOT NULL UNIQUE,
  email       VARCHAR(255) NOT NULL UNIQUE,
  password    VARCHAR(255) NOT NULL,              -- bcrypt hash
  role        ENUM('tutor', 'lecturer', 'admin') NOT NULL,
  is_blocked  BOOLEAN NOT NULL DEFAULT FALSE,     -- set by the admin dashboard
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS courses (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  code        VARCHAR(20)  NOT NULL UNIQUE,
  name        VARCHAR(255) NOT NULL,
  description TEXT,
  is_active   BOOLEAN NOT NULL DEFAULT TRUE,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS applications (
  id                    INT AUTO_INCREMENT PRIMARY KEY,
  user_id               INT NOT NULL,
  name                  VARCHAR(255) NOT NULL,
  email                 VARCHAR(255) NOT NULL,
  availability          VARCHAR(20)  NOT NULL,     -- 'full-time' | 'part-time'
  course_code           VARCHAR(20)  NOT NULL,
  role                  VARCHAR(20)  NOT NULL,     -- 'tutor' | 'lab-assistant'
  experience            INT NULL,                  -- tutors
  qualifications        TEXT NULL,                 -- lab assistants
  phone_number          VARCHAR(50),
  emergency_contact     VARCHAR(255),
  emergency_phone       VARCHAR(50),
  preferred_hours       VARCHAR(100),
  transport             VARCHAR(50) NULL,
  previous_institutions TEXT,
  teaching_areas        TEXT,
  motivation            TEXT,
  `references`          TEXT,
  status                ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
  created_at            TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_application (user_id, course_code),
  CONSTRAINT fk_applications_user   FOREIGN KEY (user_id)     REFERENCES users(id)     ON DELETE CASCADE,
  CONSTRAINT fk_applications_course FOREIGN KEY (course_code) REFERENCES courses(code) ON UPDATE CASCADE ON DELETE CASCADE
);

-- The admin backend also creates this table on start-up if it is missing
CREATE TABLE IF NOT EXISTS course_assignments (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  course_id   INT NOT NULL,
  lecturer_id INT NOT NULL,
  semester    VARCHAR(20) NOT NULL,
  year        INT NOT NULL,
  created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_assignment (course_id, lecturer_id, semester, year),
  INDEX idx_course_id (course_id),
  INDEX idx_lecturer_id (lecturer_id),
  CONSTRAINT fk_course_assignments_course   FOREIGN KEY (course_id)   REFERENCES courses(id) ON DELETE CASCADE,
  CONSTRAINT fk_course_assignments_lecturer FOREIGN KEY (lecturer_id) REFERENCES users(id)   ON DELETE CASCADE
);
