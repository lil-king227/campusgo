-- =====================================================================
--  CampusGo - Campus Event Publishing and Registration System
--  Database schema (MySQL 8)
--
--  Tables 5.1 to 5.6 of the project proposal.
--  The number of registered students of an event is NOT stored in the
--  events table: it is always calculated by counting the rows of the
--  registrations table, which avoids inconsistent data.
--
--  Server version: run this file first, then 02_campusgo_data.sql
-- =====================================================================

-- The database itself is NOT created here: on a server it already exists
-- and the account usually has no right to create one. Connect to the
-- database first, then run this file.
--
-- (The local version of this file, 01_campusgo_schema.sql, creates the
-- database itself; use that one on your own computer.)

-- ---------------------------------------------------------------------
-- Table 5.2  organizations : clubs, departments and offices
-- (created before users because users.org_id references it)
-- ---------------------------------------------------------------------
CREATE TABLE organizations (
    org_id        INT          NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    name          VARCHAR(100) NOT NULL                 COMMENT 'Organization name, unique',
    type          ENUM('club','department','student_union','office') NOT NULL DEFAULT 'club',
    description   TEXT                                  COMMENT 'Short presentation',
    contact_email VARCHAR(100)                          COMMENT 'Contact email',
    status        ENUM('pending','approved') NOT NULL DEFAULT 'pending'
                                                        COMMENT 'Set by the administrator',
    PRIMARY KEY (org_id),
    UNIQUE KEY uq_org_name (name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- Table 5.1  users : accounts of all users
-- ---------------------------------------------------------------------
CREATE TABLE users (
    user_id       INT          NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    student_no    VARCHAR(20)  NOT NULL                COMMENT 'Student or staff number, unique',
    name          VARCHAR(50)  NOT NULL                COMMENT 'Full name',
    email         VARCHAR(100) NOT NULL                COMMENT 'Email, unique',
    password_hash VARCHAR(255) NOT NULL                COMMENT 'Password hashed with BCrypt',
    role          ENUM('student','organizer','admin') NOT NULL DEFAULT 'student',
    department    VARCHAR(80)                          COMMENT 'Department or school',
    org_id        INT          NULL                    COMMENT 'Organizers only',
    status        ENUM('active','pending','suspended') NOT NULL DEFAULT 'active',
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_users_student_no (student_no),
    UNIQUE KEY uq_users_email (email),
    KEY idx_users_role (role),
    CONSTRAINT fk_users_org FOREIGN KEY (org_id) REFERENCES organizations (org_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- Table 5.3  categories : event types used for filtering
-- ---------------------------------------------------------------------
CREATE TABLE categories (
    category_id INT         NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    name        VARCHAR(50) NOT NULL                COMMENT 'Category name, unique',
    color       VARCHAR(7)  NOT NULL DEFAULT '#495057' COMMENT 'Display color, e.g. #3B5BDB',
    PRIMARY KEY (category_id),
    UNIQUE KEY uq_cat_name (name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- Table 5.4  events : every event and its approval status
-- ---------------------------------------------------------------------
CREATE TABLE events (
    event_id      INT          NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    title         VARCHAR(150) NOT NULL                COMMENT 'Event title',
    description   TEXT                                 COMMENT 'Event details',
    category_id   INT          NOT NULL                COMMENT 'FK categories',
    org_id        INT          NOT NULL                COMMENT 'FK organizations',
    created_by    INT          NOT NULL                COMMENT 'FK users (organizer)',
    location      VARCHAR(150) NOT NULL                COMMENT 'Place of the event',
    start_time    DATETIME     NOT NULL,
    end_time      DATETIME     NOT NULL,
    reg_deadline  DATETIME     NOT NULL                COMMENT 'Registration deadline',
    capacity      INT          NOT NULL                COMMENT 'Maximum number of participants',
    status        ENUM('draft','pending','published','rejected','cancelled','finished')
                               NOT NULL DEFAULT 'draft',
    checkin_code  VARCHAR(10)                          COMMENT 'Code used at the entrance',
    approved_by   INT          NULL                    COMMENT 'FK users (administrator)',
    approved_at   DATETIME     NULL                    COMMENT 'Approval time',
    chat_closed_at DATETIME    NULL                    COMMENT 'Set when the organizer closes the group chat',
    PRIMARY KEY (event_id),
    KEY idx_events_status_start (status, start_time),
    KEY idx_events_category (category_id),
    KEY idx_events_org (org_id),
    CONSTRAINT fk_events_category FOREIGN KEY (category_id) REFERENCES categories (category_id),
    CONSTRAINT fk_events_org      FOREIGN KEY (org_id)      REFERENCES organizations (org_id),
    CONSTRAINT fk_events_creator   FOREIGN KEY (created_by)  REFERENCES users (user_id),
    CONSTRAINT fk_events_approver  FOREIGN KEY (approved_by) REFERENCES users (user_id)
        ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- Table 5.5  registrations : links students and events (many-to-many),
-- records the waiting list and the attendance.
-- A student can register only once per event (unique key).
-- ---------------------------------------------------------------------
CREATE TABLE registrations (
    reg_id        INT         NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    event_id      INT         NOT NULL                COMMENT 'FK events',
    user_id       INT         NOT NULL                COMMENT 'FK users',
    status        ENUM('registered','waitlisted','cancelled','attended','absent')
                              NOT NULL DEFAULT 'registered',
    waitlist_no   INT         NULL                    COMMENT 'Position on the waiting list',
    ticket_code   VARCHAR(12) NOT NULL                COMMENT 'Unique code shown as a QR code',
    registered_at DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    checked_in_at DATETIME    NULL                    COMMENT 'Check-in time',
    PRIMARY KEY (reg_id),
    UNIQUE KEY uq_reg_event_user (event_id, user_id),
    UNIQUE KEY uq_reg_ticket (ticket_code),
    KEY idx_reg_user (user_id),
    KEY idx_reg_status (event_id, status),
    CONSTRAINT fk_reg_event FOREIGN KEY (event_id) REFERENCES events (event_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_reg_user  FOREIGN KEY (user_id)  REFERENCES users (user_id)
        ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- Table 5.6  feedback : ratings and comments of students who attended
-- ---------------------------------------------------------------------
CREATE TABLE feedback (
    feedback_id INT          NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    event_id    INT          NOT NULL                COMMENT 'FK events',
    user_id     INT          NOT NULL                COMMENT 'FK users',
    rating      TINYINT      NOT NULL                COMMENT 'Score from 1 to 5',
    comment     VARCHAR(500)                         COMMENT 'Optional comment',
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (feedback_id),
    UNIQUE KEY uq_fb_event_user (event_id, user_id),
    CONSTRAINT ck_fb_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_fb_event FOREIGN KEY (event_id) REFERENCES events (event_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_fb_user  FOREIGN KEY (user_id)  REFERENCES users (user_id)
        ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- Notifications (supports requirement 19: in-site notifications for
-- approvals, reminders and waiting-list promotions)
-- ---------------------------------------------------------------------
CREATE TABLE notifications (
    notif_id   INT          NOT NULL AUTO_INCREMENT,
    user_id    INT          NOT NULL COMMENT 'FK users (receiver)',
    icon       VARCHAR(8)   NOT NULL DEFAULT '*',
    message    VARCHAR(255) NOT NULL,
    is_read    TINYINT(1)   NOT NULL DEFAULT 0,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (notif_id),
    KEY idx_notif_user (user_id, is_read),
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users (user_id)
        ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- event_messages : one group chat per event
-- ---------------------------------------------------------------------
CREATE TABLE event_messages (
    message_id  INT          NOT NULL AUTO_INCREMENT COMMENT 'Primary key',
    event_id    INT          NOT NULL                COMMENT 'FK events, the room',
    user_id     INT          NULL                    COMMENT 'FK users, NULL for a system message',
    content     VARCHAR(1000) NOT NULL               COMMENT 'Text of the message',
    reply_to_id INT          NULL                    COMMENT 'FK event_messages, the message answered',
    is_pinned   TINYINT(1)   NOT NULL DEFAULT 0      COMMENT 'Announcement shown on top',
    is_system   TINYINT(1)   NOT NULL DEFAULT 0      COMMENT 'Written by the system, not by a person',
    is_deleted  TINYINT(1)   NOT NULL DEFAULT 0      COMMENT 'Deleted messages keep their row',
    deleted_by  INT          NULL                    COMMENT 'FK users, who deleted it',
    deleted_at  DATETIME     NULL                    COMMENT 'Used by the automatic refresh',
    sent_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (message_id),
    KEY idx_msg_room (event_id, message_id),
    KEY idx_msg_deleted (event_id, deleted_at),
    CONSTRAINT fk_msg_event   FOREIGN KEY (event_id)    REFERENCES events (event_id) ON DELETE CASCADE,
    CONSTRAINT fk_msg_user    FOREIGN KEY (user_id)     REFERENCES users (user_id)   ON DELETE SET NULL,
    CONSTRAINT fk_msg_deleter FOREIGN KEY (deleted_by)  REFERENCES users (user_id)   ON DELETE SET NULL,
    CONSTRAINT fk_msg_reply   FOREIGN KEY (reply_to_id) REFERENCES event_messages (message_id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;

-- ---------------------------------------------------------------------
-- chat_reads : the last message each user has read, for the counter
-- ---------------------------------------------------------------------
CREATE TABLE chat_reads (
    event_id     INT NOT NULL COMMENT 'FK events',
    user_id      INT NOT NULL COMMENT 'FK users',
    last_read_id INT NOT NULL DEFAULT 0 COMMENT 'message_id of the last message read',
    PRIMARY KEY (event_id, user_id),
    CONSTRAINT fk_read_event FOREIGN KEY (event_id) REFERENCES events (event_id) ON DELETE CASCADE,
    CONSTRAINT fk_read_user  FOREIGN KEY (user_id)  REFERENCES users (user_id)   ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4;
