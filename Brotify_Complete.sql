

-- PHASE 1-2: 


CREATE DATABASE IF NOT EXISTS brotify;
USE brotify;

CREATE TABLE user_account (
    Account_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Username       VARCHAR(50)  NOT NULL,
    Password       VARCHAR(255) NOT NULL,   
    Role           ENUM('Admin','User')      NOT NULL DEFAULT 'User',
    Account_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_username UNIQUE (Username)
);


CREATE TABLE genre (
    Genre_ID      INT AUTO_INCREMENT PRIMARY KEY,
    Genre_Name    VARCHAR(50) NOT NULL,
    Display_Color VARCHAR(7)  NOT NULL DEFAULT '#808080',
    CONSTRAINT uq_genre_name UNIQUE (Genre_Name)
);

CREATE TABLE song (
    Song_ID      INT AUTO_INCREMENT PRIMARY KEY,
    Genre_ID     INT NOT NULL,
    Uploaded_By  INT NOT NULL,
    Title        VARCHAR(150) NOT NULL,
    Artist       VARCHAR(150) NOT NULL,
    Duration_Sec INT NOT NULL,
    Cover_URL    VARCHAR(500) NOT NULL,
    Audio_URL    VARCHAR(500) NOT NULL,
    Added_On     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_song_duration CHECK (Duration_Sec > 0),
    CONSTRAINT chk_song_text CHECK (TRIM(Title) <> '' AND TRIM(Artist) <> ''
                                AND TRIM(Cover_URL) <> '' AND TRIM(Audio_URL) <> ''),
    CONSTRAINT fk_song_genre FOREIGN KEY (Genre_ID)
        REFERENCES genre(Genre_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_song_uploader FOREIGN KEY (Uploaded_By)
        REFERENCES user_account(Account_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_song_title (Title),
    INDEX idx_song_artist (Artist)
);


CREATE TABLE liked_song (
    Like_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Account_ID INT NOT NULL,
    Song_ID    INT NOT NULL,
    Liked_On   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_account_song UNIQUE (Account_ID, Song_ID),
    CONSTRAINT fk_like_account FOREIGN KEY (Account_ID)
        REFERENCES user_account(Account_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_like_song FOREIGN KEY (Song_ID)
        REFERENCES song(Song_ID) ON UPDATE CASCADE ON DELETE CASCADE
);


INSERT INTO user_account (Username, Password, Role, Account_Status) VALUES
    ('admin', '$2b$10$Zr1qHq0aV8mWk3xTn5LdUeJ7sYb2PcG9hXoRtA4vNfKiEwMlSdQ6u', 'Admin', 'Active');

INSERT INTO genre (Genre_Name, Display_Color) VALUES
    ('Pop',       '#FF4081'),
    ('Rock',      '#E53935'),
    ('Hip-Hop',   '#8E24AA'),
    ('Punjabi',   '#FB8C00'),
    ('Classical', '#3949AB'),
    ('Lo-fi',     '#00897B');

SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'brotify' AND REFERENCED_TABLE_NAME IS NOT NULL;

SELECT COUNT(*) AS Liked_Count FROM liked_song WHERE Account_ID = 1;

SELECT g.Genre_Name, COUNT(s.Song_ID) AS Song_Count
FROM genre g
LEFT JOIN song s ON s.Genre_ID = g.Genre_ID
GROUP BY g.Genre_ID, g.Genre_Name;

SELECT s.Song_ID, s.Title, s.Artist, g.Genre_Name
FROM song s
JOIN genre g ON g.Genre_ID = s.Genre_ID
WHERE s.Title      LIKE CONCAT('%', 'neon', '%')
   OR s.Artist     LIKE CONCAT('%', 'neon', '%')
   OR g.Genre_Name LIKE CONCAT('%', 'neon', '%');


-- PHASE 3: NORMALIZATION

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE liked_song;
TRUNCATE TABLE song;
TRUNCATE TABLE genre;
TRUNCATE TABLE user_account;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO user_account (Username, Password, Role, Account_Status) VALUES
    ('admin',   '$2b$10$Zr1qHq0aV8mWk3xTn5LdUeJ7sYb2PcG9hXoRtA4vNfKiEwMlSdQ6u', 'Admin', 'Active'),
    ('asha_k',  '$2b$10$aB3cD4eF5gH6iJ7kL8mN9uOpQrStUvWxYz0123456789AbCdEfGhI', 'User',  'Active'),
    ('rohan_s', '$2b$10$pQ9rS8tU7vW6xY5zA4bC3dEfGhIjKlMnOpQrStUvWxYz012345678', 'User',  'Active'),
    ('meera_p', '$2b$10$mN2oP3qR4sT5uV6wX7yZ8aBcDeFgHiJkLmNoPqRsTuVwXyZ012345', 'User',  'Active'),
    ('karan_d', '$2b$10$kL1mN2oP3qR4sT5uV6wX7yZ8aBcDeFgHiJkLmNoPqRsTuVwXyZ0123', 'User',  'Inactive');


INSERT INTO genre (Genre_Name, Display_Color) VALUES
    ('Pop',       '#FF4081'),
    ('Rock',      '#E53935'),
    ('Hip-Hop',   '#8E24AA'),
    ('Punjabi',   '#FB8C00'),
    ('Classical', '#3949AB'),
    ('Lo-fi',     '#00897B');


INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL, Added_On) VALUES
    (1, 1, 'Neon Skyline',      'Aria Vale',        214, '/covers/neon_skyline.jpg',  '/audio/neon_skyline.mp3',  '2026-10-01 10:15:00'),
    (1, 1, 'Golden Hour Drive', 'Luna Reyes',       198, '/covers/golden_hour.jpg',   '/audio/golden_hour.mp3',   '2026-10-01 10:20:00'),
    (2, 1, 'Broken Amplifier',  'The Static Roads', 252, '/covers/broken_amp.jpg',    '/audio/broken_amp.mp3',    '2026-10-02 09:05:00'),
    (2, 1, 'Midnight Highway',  'Iron Meadow',      276, '/covers/midnight_hwy.jpg',  '/audio/midnight_hwy.mp3',  '2026-10-02 09:12:00'),
    (3, 1, 'City Lights Cipher','MC Orbit',         205, '/covers/city_cipher.jpg',   '/audio/city_cipher.mp3',   '2026-10-03 14:30:00'),
    (4, 1, 'Khet Di Dhun',      'Harman Sandhu',    231, '/covers/khet_di_dhun.jpg',  '/audio/khet_di_dhun.mp3',  '2026-10-04 11:00:00'),
    (4, 1, 'Sunset Bhangra',    'Jeet Dhillon',     189, '/covers/sunset_bhangra.jpg','/audio/sunset_bhangra.mp3','2026-10-04 11:10:00'),
    (5, 1, 'Raga Dawn',         'Pt. Anand Rao',    412, '/covers/raga_dawn.jpg',     '/audio/raga_dawn.mp3',     '2026-10-05 08:00:00');


INSERT INTO liked_song (Account_ID, Song_ID, Liked_On) VALUES
    (2, 1, '2026-10-06 18:00:00'), (2, 3, '2026-10-06 18:05:00'),
    (2, 6, '2026-10-07 19:30:00'), (2, 8, '2026-10-08 07:45:00'),
    (3, 1, '2026-10-06 20:10:00'), (3, 2, '2026-10-06 20:15:00'),
    (3, 3, '2026-10-07 21:00:00'), (3, 5, '2026-10-09 22:20:00'),
    (4, 1, '2026-10-08 12:00:00'), (4, 6, '2026-10-08 12:10:00'),
    (4, 7, '2026-10-08 12:15:00'), (5, 4, '2026-10-09 16:40:00');


CREATE VIEW v_brotify_ur AS
SELECT ua.Account_ID, ua.Username, ua.Password, ua.Role, ua.Account_Status,
       ls.Like_ID, ls.Song_ID, ls.Liked_On,
       s.Genre_ID, g.Genre_Name, g.Display_Color, s.Uploaded_By,
       s.Title, s.Artist, s.Duration_Sec, s.Cover_URL, s.Audio_URL, s.Added_On
FROM liked_song ls
JOIN user_account ua ON ua.Account_ID = ls.Account_ID
JOIN song s          ON s.Song_ID     = ls.Song_ID
JOIN genre g         ON g.Genre_ID    = s.Genre_ID;


SELECT CONSTRAINT_NAME, TABLE_NAME, COLUMN_NAME, REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'brotify' AND REFERENCED_TABLE_NAME IS NOT NULL;


SELECT 'user_account' AS table_name, COUNT(*) AS total_rows FROM user_account
UNION ALL SELECT 'genre',      COUNT(*) FROM genre
UNION ALL SELECT 'song',       COUNT(*) FROM song
UNION ALL SELECT 'liked_song', COUNT(*) FROM liked_song;


SELECT s.Song_ID, s.Title, s.Artist, g.Genre_Name, ua.Username AS Uploaded_By
FROM song s
JOIN genre g         ON g.Genre_ID    = s.Genre_ID
JOIN user_account ua ON ua.Account_ID = s.Uploaded_By
ORDER BY s.Song_ID;


SELECT ls.Like_ID, ua.Username, s.Title, g.Genre_Name, ls.Liked_On
FROM liked_song ls
JOIN user_account ua ON ua.Account_ID = ls.Account_ID
JOIN song s          ON s.Song_ID     = ls.Song_ID
JOIN genre g         ON g.Genre_ID    = s.Genre_ID
ORDER BY ua.Username, ls.Liked_On;


SELECT g.Genre_Name, COUNT(s.Song_ID) AS Song_Count
FROM genre g
LEFT JOIN song s ON s.Genre_ID = g.Genre_ID
GROUP BY g.Genre_ID, g.Genre_Name
ORDER BY g.Genre_ID;


SELECT ua.Username, ua.Role, COUNT(ls.Like_ID) AS Liked_Count
FROM user_account ua
LEFT JOIN liked_song ls ON ls.Account_ID = ua.Account_ID
GROUP BY ua.Account_ID, ua.Username, ua.Role
ORDER BY ua.Account_ID;

SELECT s.Title, s.Artist, COUNT(*) AS Total_Likes
FROM song s
JOIN liked_song ls ON ls.Song_ID = s.Song_ID
GROUP BY s.Song_ID, s.Title, s.Artist
ORDER BY Total_Likes DESC, s.Title
LIMIT 4;


SELECT (SELECT COUNT(*) FROM liked_song)                 AS liked_song_rows,
       (SELECT COUNT(*) FROM v_brotify_ur)               AS rebuilt_rows,
       (SELECT COUNT(DISTINCT Like_ID) FROM v_brotify_ur) AS distinct_like_ids;


SELECT Like_ID, Account_ID, Username, Song_ID, Title, Genre_ID, Genre_Name, Uploaded_By
FROM v_brotify_ur
ORDER BY Like_ID
LIMIT 3;


-- PHASE 4: CURSORS, PROCEDURES, FUNCTIONS AND TRIGGERS



CREATE TABLE genre_report (
    Report_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Genre_ID     INT,
    Genre_Name   VARCHAR(50),
    Song_Count   INT,
    Total_Likes  INT,
    Popularity   VARCHAR(20),
    Generated_On DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_library_summary (
    Summary_ID    INT AUTO_INCREMENT PRIMARY KEY,
    Account_ID    INT,
    Username      VARCHAR(50),
    Liked_Count   INT,
    Total_Seconds INT,
    Listener_Tier VARCHAR(20),
    Generated_On  DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE account_audit_log (
    Log_ID     INT AUTO_INCREMENT PRIMARY KEY,
    Account_ID INT,
    Old_Role   VARCHAR(10),
    New_Role   VARCHAR(10),
    Old_Status VARCHAR(10),
    New_Status VARCHAR(10),
    Changed_On DATETIME DEFAULT CURRENT_TIMESTAMP
);


SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE liked_song;
TRUNCATE TABLE song;
TRUNCATE TABLE genre;
TRUNCATE TABLE user_account;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO user_account (Username, Password, Role, Account_Status) VALUES
('admin', 'admin123', 'Admin', 'Active'),
('anya',  'pass123',  'User',  'Active'),
('rohan', 'pass123',  'User',  'Active'),
('meera', 'pass123',  'User',  'Active'),
('karan', 'pass123',  'User',  'Active');

INSERT INTO genre (Genre_Name, Display_Color) VALUES
('Pop', '#FF5C8A'), ('Rock', '#E63946'), ('Hip-Hop', '#F4A261'),
('Electronic', '#2A9D8F'), ('Classical', '#8D99AE');

INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL) VALUES
(1, 1, 'Midnight Drive',  'Luna Ray',   215, 'covers/1.jpg', 'audio/1.mp3'),
(1, 1, 'Sunrise Waves',   'Luna Ray',   198, 'covers/2.jpg', 'audio/2.mp3'),
(2, 1, 'Thunder Road',    'Iron Echo',  243, 'covers/3.jpg', 'audio/3.mp3'),
(3, 1, 'City Lights',     'Kavi Beats', 187, 'covers/4.jpg', 'audio/4.mp3'),
(4, 1, 'Neon Pulse',      'Synth Wave', 260, 'covers/5.jpg', 'audio/5.mp3'),
(2, 1, 'Broken Strings',  'Iron Echo',  305, 'covers/6.jpg', 'audio/6.mp3');

INSERT INTO liked_song (Account_ID, Song_ID) VALUES
(2, 1), (2, 2), (2, 3), (2, 5),
(3, 1), (3, 3),
(4, 1);


 
-- CURSOR 1

DELIMITER $$
CREATE PROCEDURE sp_generate_genre_report()
BEGIN
    DECLARE v_genre_id   INT;
    DECLARE v_genre_name VARCHAR(50);
    DECLARE v_song_count INT DEFAULT 0;
    DECLARE v_like_count INT DEFAULT 0;
    DECLARE v_label      VARCHAR(20);
    DECLARE v_done       INT DEFAULT 0;

    DECLARE cur_genre CURSOR FOR
        SELECT Genre_ID, Genre_Name FROM genre ORDER BY Genre_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR: genre report failed, changes rolled back' AS Message;
    END;

    START TRANSACTION;
    DELETE FROM genre_report WHERE Report_ID > 0;

    OPEN cur_genre;
    read_loop: LOOP
        FETCH cur_genre INTO v_genre_id, v_genre_name;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT COUNT(*) INTO v_song_count
        FROM song WHERE Genre_ID = v_genre_id;

        SELECT COUNT(*) INTO v_like_count
        FROM liked_song ls
        JOIN song s ON s.Song_ID = ls.Song_ID
        WHERE s.Genre_ID = v_genre_id;

        IF v_song_count = 0 THEN
            SET v_label = 'No Songs';
        ELSEIF v_like_count >= 4 THEN
            SET v_label = 'Hot';
        ELSEIF v_like_count >= 1 THEN
            SET v_label = 'Warm';
        ELSE
            SET v_label = 'Cold';
        END IF;

        INSERT INTO genre_report (Genre_ID, Genre_Name, Song_Count, Total_Likes, Popularity)
        VALUES (v_genre_id, v_genre_name, v_song_count, v_like_count, v_label);
    END LOOP;
    CLOSE cur_genre;

    COMMIT;

    SELECT Genre_Name, Song_Count, Total_Likes, Popularity
    FROM genre_report
    ORDER BY Total_Likes DESC, Genre_Name;
END$$
DELIMITER ;
CALL sp_generate_genre_report();


-- CURSOR 2

DELIMITER $$
CREATE PROCEDURE sp_generate_user_library_summary(OUT p_users_processed INT)
BEGIN
    DECLARE v_account_id INT;
    DECLARE v_username   VARCHAR(50);
    DECLARE v_liked      INT DEFAULT 0;
    DECLARE v_seconds    INT DEFAULT 0;
    DECLARE v_tier       VARCHAR(20);
    DECLARE v_done       INT DEFAULT 0;

    DECLARE cur_user CURSOR FOR
        SELECT Account_ID, Username
        FROM user_account
        WHERE Role = 'User' AND Account_Status = 'Active'
        ORDER BY Account_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_users_processed = -1;
    END;

    SET p_users_processed = 0;

    START TRANSACTION;
    DELETE FROM user_library_summary WHERE Summary_ID > 0;

    OPEN cur_user;
    user_loop: LOOP
        FETCH cur_user INTO v_account_id, v_username;
        IF v_done = 1 THEN
            LEAVE user_loop;
        END IF;

        SELECT COUNT(ls.Like_ID), COALESCE(SUM(s.Duration_Sec), 0)
        INTO v_liked, v_seconds
        FROM liked_song ls
        JOIN song s ON s.Song_ID = ls.Song_ID
        WHERE ls.Account_ID = v_account_id;

        IF v_liked = 0 THEN
            SET v_tier = 'Newcomer';
        ELSEIF v_liked <= 2 THEN
            SET v_tier = 'Casual';
        ELSE
            SET v_tier = 'Power';
        END IF;

        INSERT INTO user_library_summary
            (Account_ID, Username, Liked_Count, Total_Seconds, Listener_Tier)
        VALUES (v_account_id, v_username, v_liked, v_seconds, v_tier);

        SET p_users_processed = p_users_processed + 1;
    END LOOP;
    CLOSE cur_user;

    COMMIT;
END$$
DELIMITER ;


CALL sp_generate_user_library_summary(@processed);
SELECT @processed AS Users_Processed;
SELECT Username, Liked_Count, Total_Seconds, Listener_Tier
FROM user_library_summary
ORDER BY Liked_Count DESC;



-- PROCEDURE 1: 

DELIMITER $$
CREATE PROCEDURE sp_add_song(
    IN  p_admin_id INT,
    IN  p_genre_id INT,
    IN  p_title    VARCHAR(150),
    IN  p_artist   VARCHAR(100),
    IN  p_duration INT,
    IN  p_cover    VARCHAR(255),
    IN  p_audio    VARCHAR(255),
    OUT p_song_id  INT,
    OUT p_status   VARCHAR(255)
)
proc: BEGIN
    DECLARE v_role         VARCHAR(10);
    DECLARE v_acct_status  VARCHAR(10);
    DECLARE v_genre_exists INT DEFAULT 0;
    DECLARE v_found        INT DEFAULT 1;
    DECLARE v_msg          TEXT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_song_id = NULL;
        SET p_status  = CONCAT('FAILED: ', v_msg);
    END;

    SET p_song_id = NULL;
    SET p_status  = '';

    IF TRIM(COALESCE(p_title, ''))  = '' OR TRIM(COALESCE(p_artist, '')) = ''
       OR TRIM(COALESCE(p_cover, '')) = '' OR TRIM(COALESCE(p_audio, '')) = '' THEN
        SET p_status = 'FAILED: title, artist, cover URL and audio URL are required';
        LEAVE proc;
    END IF;

    IF p_duration IS NULL OR p_duration <= 0 THEN
        SET p_status = 'FAILED: duration must be a positive number of seconds';
        LEAVE proc;
    END IF;

    SELECT Role, Account_Status INTO v_role, v_acct_status
    FROM user_account WHERE Account_ID = p_admin_id;

    IF v_found = 0 THEN
        SET p_status = 'FAILED: account does not exist';
        LEAVE proc;
    END IF;
    IF v_role <> 'Admin' OR v_acct_status <> 'Active' THEN
        SET p_status = 'FAILED: only an active Admin can add songs';
        LEAVE proc;
    END IF;

    SELECT COUNT(*) INTO v_genre_exists FROM genre WHERE Genre_ID = p_genre_id;
    IF v_genre_exists = 0 THEN
        SET p_status = 'FAILED: genre does not exist';
        LEAVE proc;
    END IF;

    START TRANSACTION;
    INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL)
    VALUES (p_genre_id, p_admin_id, TRIM(p_title), TRIM(p_artist), p_duration, TRIM(p_cover), TRIM(p_audio));
    SET p_song_id = LAST_INSERT_ID();
    COMMIT;

    SET p_status = 'SUCCESS: song added to catalog';
END proc$$
DELIMITER ;


CALL sp_add_song(1, 5, 'Moonlight Sonata', 'L. Beethoven', 360, 'covers/7.jpg', 'audio/7.mp3', @song_id, @status);
SELECT @song_id AS Song_ID, @status AS Status;

CALL sp_add_song(2, 5, 'Fake Song', 'Nobody', 100, 'c.jpg', 'a.mp3', @song_id, @status);
SELECT @song_id AS Song_ID, @status AS Status;

CALL sp_add_song(1, 99, 'Ghost Track', 'Nobody', 100, 'c.jpg', 'a.mp3', @song_id, @status);
SELECT @song_id AS Song_ID, @status AS Status;

CALL sp_add_song(1, 5, 'Silent Track', 'Nobody', -5, 'c.jpg', 'a.mp3', @song_id, @status);
SELECT @song_id AS Song_ID, @status AS Status;



-- PROCEDURE 2

DELIMITER $$
CREATE PROCEDURE sp_toggle_like(
    IN  p_account_id  INT,
    IN  p_song_id     INT,
    OUT p_action      VARCHAR(255),
    OUT p_total_likes INT
)
proc: BEGIN
    DECLARE v_acct_status VARCHAR(10);
    DECLARE v_song_exists INT DEFAULT 0;
    DECLARE v_like_id     INT;
    DECLARE v_found       INT DEFAULT 1;
    DECLARE v_msg         TEXT;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_action      = CONCAT('FAILED: ', v_msg);
        SET p_total_likes = NULL;
    END;

    SET p_action      = '';
    SET p_total_likes = NULL;

    SELECT Account_Status INTO v_acct_status
    FROM user_account WHERE Account_ID = p_account_id;

    IF v_found = 0 THEN
        SET p_action = 'FAILED: account does not exist';
        LEAVE proc;
    END IF;
    IF v_acct_status <> 'Active' THEN
        SET p_action = 'FAILED: account is inactive';
        LEAVE proc;
    END IF;

    SELECT COUNT(*) INTO v_song_exists FROM song WHERE Song_ID = p_song_id;
    IF v_song_exists = 0 THEN
        SET p_action = 'FAILED: song does not exist';
        LEAVE proc;
    END IF;

    
    SET v_found = 1;
    SELECT Like_ID INTO v_like_id
    FROM liked_song
    WHERE Account_ID = p_account_id AND Song_ID = p_song_id;

    START TRANSACTION;
    IF v_found = 1 THEN
        DELETE FROM liked_song WHERE Like_ID = v_like_id;
        SET p_action = 'UNLIKED';
    ELSE
        INSERT INTO liked_song (Account_ID, Song_ID) VALUES (p_account_id, p_song_id);
        SET p_action = 'LIKED';
    END IF;
    COMMIT;

    SELECT COUNT(*) INTO p_total_likes
    FROM liked_song WHERE Account_ID = p_account_id;
END proc$$
DELIMITER ;


CALL sp_toggle_like(4, 3, @action, @total);
SELECT @action AS Action, @total AS Total_Likes;

CALL sp_toggle_like(4, 3, @action, @total);
SELECT @action AS Action, @total AS Total_Likes;

CALL sp_toggle_like(5, 99, @action, @total);
SELECT @action AS Action, @total AS Total_Likes;

CALL sp_toggle_like(99, 1, @action, @total);
SELECT @action AS Action, @total AS Total_Likes;



-- FUNCTION 1

DELIMITER $$
CREATE FUNCTION fn_format_duration(p_seconds INT)
RETURNS VARCHAR(12)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_hours   INT;
    DECLARE v_minutes INT;
    DECLARE v_secs    INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'Invalid';

    IF p_seconds IS NULL OR p_seconds <= 0 THEN
        RETURN 'Invalid';
    END IF;

    SET v_hours   = p_seconds DIV 3600;
    SET v_minutes = (p_seconds MOD 3600) DIV 60;
    SET v_secs    = p_seconds MOD 60;

    IF v_hours > 0 THEN
        RETURN CONCAT(v_hours, ':', LPAD(v_minutes, 2, '0'), ':', LPAD(v_secs, 2, '0'));
    END IF;

    RETURN CONCAT(v_minutes, ':', LPAD(v_secs, 2, '0'));
END$$
DELIMITER ;


SELECT Title, Artist, Duration_Sec, fn_format_duration(Duration_Sec) AS Length
FROM song
WHERE Song_ID <= 6
ORDER BY Song_ID;

SELECT fn_format_duration(3725) AS Long_Track,
       fn_format_duration(0)    AS Zero_Value,
       fn_format_duration(NULL) AS Null_Value;



-- FUNCTION 2

DELIMITER $$
CREATE FUNCTION fn_user_like_count(p_account_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_count  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN -1;

    IF p_account_id IS NULL THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM user_account WHERE Account_ID = p_account_id;

    IF v_exists = 0 THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM liked_song WHERE Account_ID = p_account_id;

    RETURN v_count;
END$$
DELIMITER ;


SELECT Account_ID, Username, fn_user_like_count(Account_ID) AS Liked_Songs
FROM user_account
ORDER BY Account_ID;

SELECT Username FROM user_account
WHERE Role = 'User' AND fn_user_like_count(Account_ID) >= 2;

SELECT fn_user_like_count(99) AS Missing_Account;



-- TRIGGER 1

DELIMITER $$
CREATE TRIGGER trg_song_before_insert
BEFORE INSERT ON song
FOR EACH ROW
BEGIN
    DECLARE v_role   VARCHAR(10);
    DECLARE v_status VARCHAR(10);

    IF COALESCE(TRIM(NEW.Title), '')     = '' OR COALESCE(TRIM(NEW.Artist), '')    = ''
    OR COALESCE(TRIM(NEW.Cover_URL), '') = '' OR COALESCE(TRIM(NEW.Audio_URL), '') = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Title, Artist, Cover URL and Audio URL cannot be blank';
    END IF;

    IF NEW.Duration_Sec IS NULL OR NEW.Duration_Sec <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Duration_Sec must be greater than zero';
    END IF;

    SELECT Role, Account_Status INTO v_role, v_status
    FROM user_account
    WHERE Account_ID = NEW.Uploaded_By;

    IF v_role IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Uploader account does not exist';
    END IF;
    IF v_role <> 'Admin' OR v_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only an active Admin can add songs to the catalog';
    END IF;

    SET NEW.Title     = TRIM(NEW.Title);
    SET NEW.Artist    = TRIM(NEW.Artist);
    SET NEW.Cover_URL = TRIM(NEW.Cover_URL);
    SET NEW.Audio_URL = TRIM(NEW.Audio_URL);
END$$
DELIMITER ;


INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL)
VALUES (1, 2, 'Listener Upload', 'Someone', 120, 'c.jpg', 'a.mp3');

INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL)
VALUES (1, 1, 'Bad Length', 'Someone', -10, 'c.jpg', 'a.mp3');

INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL)
VALUES (1, 1, 'No Audio', 'Someone', 120, 'c.jpg', '   ');

INSERT INTO song (Genre_ID, Uploaded_By, Title, Artist, Duration_Sec, Cover_URL, Audio_URL)
VALUES (1, 1, '   Padded Title   ', 'Test Artist', 150, 'c.jpg', 'a.mp3');

SELECT Song_ID, CONCAT('[', Title, ']') AS Stored_Title, Artist
FROM song WHERE Artist = 'Test Artist';

DELETE FROM song WHERE Artist = 'Test Artist' AND Song_ID > 0;



-- TRIGGER 2

DELIMITER $$
CREATE TRIGGER trg_user_before_update
BEFORE UPDATE ON user_account
FOR EACH ROW
BEGIN
    DECLARE v_other_admins INT DEFAULT 0;

    IF COALESCE(TRIM(NEW.Username), '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username cannot be blank';
    END IF;
    IF COALESCE(NEW.Password, '') = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password cannot be blank';
    END IF;

    IF LOWER(TRIM(NEW.Username)) = 'admin' AND NEW.Role = 'User' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'The username admin is reserved for Admin accounts';
    END IF;

    
    IF OLD.Role = 'Admin' AND OLD.Account_Status = 'Active'
       AND (NEW.Role <> 'Admin' OR NEW.Account_Status <> 'Active') THEN

        SELECT COUNT(*) INTO v_other_admins
        FROM user_account
        WHERE Role = 'Admin' AND Account_Status = 'Active'
          AND Account_ID <> OLD.Account_ID;

        IF v_other_admins = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Cannot demote or deactivate the last active Admin';
        END IF;
    END IF;

  
    IF OLD.Role <> NEW.Role OR OLD.Account_Status <> NEW.Account_Status THEN
        INSERT INTO account_audit_log
            (Account_ID, Old_Role, New_Role, Old_Status, New_Status)
        VALUES
            (OLD.Account_ID, OLD.Role, NEW.Role, OLD.Account_Status, NEW.Account_Status);
    END IF;
END$$
DELIMITER ;


UPDATE user_account SET Account_Status = 'Inactive' WHERE Account_ID = 1;

UPDATE user_account SET Username = 'Admin' WHERE Account_ID = 5;

UPDATE user_account SET Account_Status = 'Inactive' WHERE Account_ID = 5;
UPDATE user_account SET Account_Status = 'Active'   WHERE Account_ID = 5;

SELECT Account_ID, Old_Role, New_Role, Old_Status, New_Status FROM account_audit_log;
