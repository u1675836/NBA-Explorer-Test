-- =============================================================
-- NBA Stats Explorer - Database Script (MySQL / MariaDB)
-- Creates the database, 7 tables, and selected NBA data.
-- Run in phpMyAdmin (Import tab) or: mysql -u root -p < nba_stats_explorer.sql
-- =============================================================

DROP DATABASE IF EXISTS nba_stats_explorer;
CREATE DATABASE nba_stats_explorer CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nba_stats_explorer;

-- -------------------------------------------------------------
-- 1. User  (login, roles)
-- -------------------------------------------------------------
CREATE TABLE `User` (
    UserID        INT AUTO_INCREMENT PRIMARY KEY,
    Username      VARCHAR(50)  NOT NULL UNIQUE,
    PasswordHash  VARCHAR(255) NOT NULL,              -- from PHP password_hash()
    Role          ENUM('admin','fan') NOT NULL DEFAULT 'fan',
    IsActive      TINYINT(1)   NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- 2. Team
-- -------------------------------------------------------------
CREATE TABLE Team (
    TeamID    INT AUTO_INCREMENT PRIMARY KEY,
    TeamName  VARCHAR(100) NOT NULL UNIQUE,
    Location  VARCHAR(100) NOT NULL,
    Arena     VARCHAR(100)
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- 3. Player
-- -------------------------------------------------------------
CREATE TABLE Player (
    PlayerID     INT AUTO_INCREMENT PRIMARY KEY,
    Name         VARCHAR(100) NOT NULL,
    Age          TINYINT UNSIGNED CHECK (Age BETWEEN 17 AND 50),
    TeamID       INT NULL,
    Position     ENUM('PG','SG','SF','PF','C') NOT NULL,
    Nationality  VARCHAR(60),
    CONSTRAINT fk_player_team FOREIGN KEY (TeamID)
        REFERENCES Team(TeamID) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- 4. Season
-- -------------------------------------------------------------
CREATE TABLE Season (
    SeasonID   INT AUTO_INCREMENT PRIMARY KEY,
    Year       VARCHAR(9) NOT NULL UNIQUE,            -- e.g. '2025-26'
    StartDate  DATE NOT NULL,
    EndDate    DATE NOT NULL,
    CHECK (EndDate > StartDate)
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- 5. PlayerStats  (one row per player per season)
-- -------------------------------------------------------------
CREATE TABLE PlayerStats (
    StatsID          INT AUTO_INCREMENT PRIMARY KEY,
    PlayerID         INT NOT NULL,
    SeasonID         INT NOT NULL,
    PointsPerGame    DECIMAL(4,1) NOT NULL DEFAULT 0 CHECK (PointsPerGame   >= 0),
    AssistsPerGame   DECIMAL(4,1) NOT NULL DEFAULT 0 CHECK (AssistsPerGame  >= 0),
    ReboundsPerGame  DECIMAL(4,1) NOT NULL DEFAULT 0 CHECK (ReboundsPerGame >= 0),
    StealsPerGame    DECIMAL(4,1) NOT NULL DEFAULT 0 CHECK (StealsPerGame   >= 0),
    BlocksPerGame    DECIMAL(4,1) NOT NULL DEFAULT 0 CHECK (BlocksPerGame   >= 0),
    UNIQUE KEY uq_player_season (PlayerID, SeasonID),
    CONSTRAINT fk_ps_player FOREIGN KEY (PlayerID)
        REFERENCES Player(PlayerID) ON DELETE CASCADE,
    CONSTRAINT fk_ps_season FOREIGN KEY (SeasonID)
        REFERENCES Season(SeasonID) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- 6. TeamStats  (one row per team per season)
-- WinPercentage is calculated automatically from Wins and Losses.
-- -------------------------------------------------------------
CREATE TABLE TeamStats (
    TeamStatsID    INT AUTO_INCREMENT PRIMARY KEY,
    TeamID         INT NOT NULL,
    SeasonID       INT NOT NULL,
    Wins           TINYINT UNSIGNED NOT NULL DEFAULT 0,
    Losses         TINYINT UNSIGNED NOT NULL DEFAULT 0,
    WinPercentage  DECIMAL(4,3) AS
        (IF(Wins + Losses = 0, 0, Wins / (Wins + Losses))) STORED,
    UNIQUE KEY uq_team_season (TeamID, SeasonID),
    CONSTRAINT fk_ts_team FOREIGN KEY (TeamID)
        REFERENCES Team(TeamID) ON DELETE CASCADE,
    CONSTRAINT fk_ts_season FOREIGN KEY (SeasonID)
        REFERENCES Season(SeasonID) ON DELETE CASCADE
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- 7. FavoritePlayer  (each fan's own list)
-- -------------------------------------------------------------
CREATE TABLE FavoritePlayer (
    FavoriteID  INT AUTO_INCREMENT PRIMARY KEY,
    UserID      INT NOT NULL,
    PlayerID    INT NOT NULL,
    Note        VARCHAR(255),
    DateAdded   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_user_player (UserID, PlayerID),     -- no duplicate favorites
    CONSTRAINT fk_fav_user FOREIGN KEY (UserID)
        REFERENCES `User`(UserID) ON DELETE CASCADE,
    CONSTRAINT fk_fav_player FOREIGN KEY (PlayerID)
        REFERENCES Player(PlayerID) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =============================================================
-- NBA DATA SNAPSHOT: December 2, 2026 (regular season)
-- Selected players and teams; not a complete league dataset.
-- 2026-27: https://www.basketball-reference.com/leagues/NBA_2027_per_game.html
-- https://www.basketball-reference.com/leagues/NBA_2027_standings.html
-- 2025-26: https://www.basketball-reference.com/leagues/NBA_2026_per_game.html
-- https://www.basketball-reference.com/leagues/NBA_2026_standings.html
-- Season dates: https://pr.nba.com/2026-27-nba-regular-season-schedule
-- 2024-25 rows retained from original sample, not independently verified.
-- Player.TeamID is current team, including in historical views.
-- WARNING: this script drops the existing database; back up before importing.
-- =============================================================

-- Test users (passwords hashed with PHP password_hash):
--   bsmith / mysecret  -> admin
--   pjones / acrobat   -> fan
INSERT INTO `User` (Username, PasswordHash, Role) VALUES
('bsmith', '$2y$10$.GGaljN2U1iMPpEp5ffVv.YDrRk1jn7wIiHH7dt.Br/a23naQ4/Qe', 'admin'),
('pjones', '$2y$10$EdK0nxF1VCjtdObB/Yp0t.b.XiEL6ZCOtomSqoZbPRbTmJGDmcfNi', 'fan');

INSERT INTO Team (TeamName, Location, Arena) VALUES
('Utah Jazz', 'Salt Lake City, UT', 'Delta Center'),
('Denver Nuggets', 'Denver, CO', 'Ball Arena'),
('Boston Celtics', 'Boston, MA', 'TD Garden'),
('Los Angeles Lakers', 'Los Angeles, CA', 'Crypto.com Arena'),
('Golden State Warriors', 'San Francisco, CA', 'Chase Center'),
('Philadelphia 76ers', 'Philadelphia, PA', NULL),
('Oklahoma City Thunder', 'Oklahoma City, OK', NULL),
('San Antonio Spurs', 'San Antonio, TX', NULL),
('Miami Heat', 'Miami, FL', NULL),
('Minnesota Timberwolves', 'Minneapolis, MN', NULL),
('New York Knicks', 'New York, NY', NULL),
('Houston Rockets', 'Houston, TX', NULL);

INSERT INTO Season (Year, StartDate, EndDate) VALUES
('2024-25', '2024-10-22', '2025-04-13'),
('2025-26', '2025-10-21', '2026-04-12'),
('2026-27', '2026-10-20', '2027-04-11');

INSERT INTO Player (Name, Age, TeamID, Position, Nationality) VALUES
('Lauri Markkanen', 29, 1, 'PF', 'Finland'),
('Nikola Jokić', 31, 2, 'C', 'Serbia'),
('Jayson Tatum', 28, 3, 'SF', 'USA'),
('LeBron James', 41, 6, 'PF', 'USA'),
('Stephen Curry', 38, 5, 'PG', 'USA'),
('Keyonte George', 23, 1, 'PG', 'USA'),
('Luka Dončić', 27, 4, 'PG', 'Slovenia'),
('Shai Gilgeous-Alexander', 28, 7, 'PG', 'Canada'),
('Victor Wembanyama', 22, 8, 'C', 'France'),
('Giannis Antetokounmpo', 31, 9, 'PF', 'Greece'),
('Anthony Edwards', 25, 10, 'SG', 'USA'),
('Jamal Murray', 29, 2, 'PG', 'Canada'),
('Jalen Brunson', 30, 11, 'PG', 'USA'),
('Alperen Şengün', 24, 12, 'C', 'Türkiye'),
('Jaylen Brown', 30, 6, 'SF', 'USA'),
('Kevin Durant', 38, 12, 'SF', 'USA');

INSERT INTO PlayerStats (PlayerID, SeasonID, PointsPerGame, AssistsPerGame, ReboundsPerGame, StealsPerGame, BlocksPerGame) VALUES
(2, 2, 27.7, 10.7, 12.9, 1.4, 0.8),
(7, 2, 33.5, 8.3, 7.7, 1.6, 0.5),
(8, 2, 31.1, 6.6, 4.3, 1.4, 0.8),
(10, 2, 27.6, 5.4, 9.8, 0.9, 0.7),
(11, 2, 28.8, 3.7, 5, 1.4, 0.8),
(15, 2, 28.7, 5.1, 6.9, 1, 0.4),
(2, 1, 29.6, 10.2, 12.7, 1.8, 0.6),
(4, 1, 24.4, 8.2, 7.8, 1, 0.6),
(5, 1, 24.5, 6, 4.4, 1.1, 0.4),
(1, 3, 18, 2, 6.8, 0.6, 0.6),
(2, 3, 24.1, 8.9, 11.2, 1.6, 0.9),
(3, 3, 26, 6.9, 7.2, 1, 0.6),
(4, 3, 17.5, 6.8, 6.9, 1.1, 0.6),
(5, 3, 27.8, 3.9, 3.7, 0.9, 0.1),
(6, 3, 21, 6.5, 4, 1, 0.2),
(7, 3, 36.3, 7.9, 6.6, 2, 0.6),
(8, 3, 32, 5, 4.1, 0.9, 0.9),
(9, 3, 31, 3.2, 12.5, 1.5, 3.8),
(10, 3, 28.4, 5.2, 12.8, 0.9, 1.1),
(11, 3, 33.3, 3.5, 4.8, 2, 0.8),
(12, 3, 26.6, 5.2, 4.6, 1.3, 0.9),
(13, 3, 25.3, 6, 3.1, 0.8, 0.3),
(14, 3, 22.1, 7.2, 8.9, 0.9, 0.9),
(15, 3, 21.4, 3.4, 6, 1.3, 0.4),
(16, 3, 21, 3.8, 5.4, 0.5, 0.8);

INSERT INTO TeamStats (TeamID, SeasonID, Wins, Losses) VALUES
(1, 2, 22, 60),
(2, 2, 54, 28),
(3, 2, 56, 26),
(4, 2, 53, 29),
(5, 2, 37, 45),
(6, 2, 45, 37),
(7, 2, 64, 18),
(8, 2, 62, 20),
(9, 2, 43, 39),
(10, 2, 49, 33),
(11, 2, 53, 29),
(12, 2, 52, 30),
(1, 3, 5, 17),
(2, 3, 11, 9),
(3, 3, 14, 8),
(4, 3, 17, 5),
(5, 3, 11, 10),
(6, 3, 18, 5),
(7, 3, 11, 11),
(8, 3, 18, 5),
(9, 3, 13, 7),
(10, 3, 17, 6),
(11, 3, 12, 10),
(12, 3, 17, 5),
(1, 1, 17, 65),
(2, 1, 50, 32),
(3, 1, 61, 21),
(4, 1, 50, 32),
(5, 1, 48, 34);

-- pjones's favorites (UserID 2)
INSERT INTO FavoritePlayer (UserID, PlayerID, Note) VALUES
(2, 1, 'Jazz star - watch every game'),
(2, 2, 'Best passing big man');

-- =============================================================
-- HELPFUL VIEWS (used by the read/compare pages)
-- =============================================================
CREATE VIEW vw_player_season_stats AS
SELECT p.PlayerID, p.Name, p.Position, t.TeamName, s.Year AS Season,
       ps.PointsPerGame, ps.AssistsPerGame, ps.ReboundsPerGame,
       ps.StealsPerGame, ps.BlocksPerGame
FROM PlayerStats ps
JOIN Player p      ON p.PlayerID = ps.PlayerID
LEFT JOIN Team t   ON t.TeamID   = p.TeamID
JOIN Season s      ON s.SeasonID = ps.SeasonID;

CREATE VIEW vw_team_season_stats AS
SELECT t.TeamID, t.TeamName, s.Year AS Season,
       ts.Wins, ts.Losses, ts.WinPercentage
FROM TeamStats ts
JOIN Team t   ON t.TeamID   = ts.TeamID
JOIN Season s ON s.SeasonID = ts.SeasonID;

-- =============================================================
-- APP USER (least privilege) - the PHP app connects as this user,
-- not as root. Change the password before using it.
-- =============================================================
-- CREATE USER 'nba_app'@'localhost' IDENTIFIED BY 'ChangeThisPassword!';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON nba_stats_explorer.* TO 'nba_app'@'localhost';
-- FLUSH PRIVILEGES;
