-- ============================================================
--  Online Voting System – Database Schema
--  Database: votingdb
--  Author  : Antigravity
-- ============================================================

CREATE DATABASE IF NOT EXISTS votingdb
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE votingdb;

-- ─────────────────────────────────────────────
-- Table: users
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id         INT          NOT NULL AUTO_INCREMENT,
    name       VARCHAR(120) NOT NULL,
    email      VARCHAR(180) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    age        INT          NOT NULL,
    voter_id   VARCHAR(60)  NOT NULL UNIQUE,
    gender     ENUM('Male','Female','Other') NOT NULL,
    has_voted  TINYINT(1)   NOT NULL DEFAULT 0,
    created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

-- ─────────────────────────────────────────────
-- Table: admin
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS admin (
    id       INT          NOT NULL AUTO_INCREMENT,
    username VARCHAR(80)  NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Default admin credentials  admin / Admin@123
INSERT IGNORE INTO admin (username, password) VALUES ('admin', 'Admin@123');

-- ─────────────────────────────────────────────
-- Table: candidates
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS candidates (
    id     INT          NOT NULL AUTO_INCREMENT,
    name   VARCHAR(120) NOT NULL,
    party  VARCHAR(120) NOT NULL,
    symbol VARCHAR(120) NOT NULL,
    photo  VARCHAR(255)          DEFAULT 'default.png',
    PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Sample candidates
INSERT IGNORE INTO candidates (name, party, symbol) VALUES
  ('Alice Johnson',  'Progressive Party',   'Star'),
  ('Bob Martinez',   'Liberty Alliance',    'Eagle'),
  ('Carol Williams', 'United Front',        'Torch');

-- ─────────────────────────────────────────────
-- Table: votes
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS votes (
    id           INT      NOT NULL AUTO_INCREMENT,
    user_id      INT      NOT NULL,
    candidate_id INT      NOT NULL,
    voted_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_user_vote (user_id),
    FOREIGN KEY (user_id)      REFERENCES users(id)      ON DELETE CASCADE,
    FOREIGN KEY (candidate_id) REFERENCES candidates(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─────────────────────────────────────────────
-- Table: election_status
-- ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS election_status (
    id     INT                  NOT NULL AUTO_INCREMENT,
    status ENUM('OPEN','CLOSED') NOT NULL DEFAULT 'CLOSED',
    PRIMARY KEY (id)
) ENGINE=InnoDB;

-- Seed a single row
INSERT IGNORE INTO election_status (id, status) VALUES (1, 'CLOSED');
