CREATE DATABASE IF NOT EXISTS social_network_db;
USE social_network_db;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_posts_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_post_created_at
ON posts(created_at);

CREATE TABLE comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_comments_post
        FOREIGN KEY (post_id)
        REFERENCES posts(post_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_comments_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status VARCHAR(20) NOT NULL,

    PRIMARY KEY (user_id, friend_id),

    CONSTRAINT chk_friend_status
        CHECK (status IN ('pending', 'accepted')),

    CONSTRAINT chk_not_self_friend
        CHECK (user_id <> friend_id),

    CONSTRAINT fk_friends_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_friends_friend
        FOREIGN KEY (friend_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,

    PRIMARY KEY (user_id, post_id),

    CONSTRAINT fk_likes_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_likes_post
        FOREIGN KEY (post_id)
        REFERENCES posts(post_id)
        ON DELETE CASCADE
);

INSERT INTO users(username, password, email)
VALUES
('alice', '123456', 'alice@gmail.com'),
('bob', '123456', 'bob@gmail.com'),
('charlie', '123456', 'charlie@gmail.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Hello World'),
(2, 'My first post');

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Nice post'),
(1, 3, 'Great!');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1);

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending');	

CREATE VIEW vw_UserInfo AS
SELECT 
    user_id,    
    username,   
    email,    
    created_at  
FROM Users;

DROP VIEW IF EXISTS vw_PostStatistics;
CREATE VIEW vw_PostStatistics
AS
SELECT p.post_id, 
p.content AS Noi_dung_bai_viet, 
u.username AS Ten_nguoi_dang, 
COUNT(DISTINCT l.user_id) AS Tong_so_like, 
COUNT(DISTINCT c.comment_id) AS Tong_so_comment 

FROM posts p

JOIN users u
ON p.user_id = u.user_id
LEFT JOIN comments c
ON p.post_id = c.post_id
LEFT JOIN likes l
ON p.post_id = l.post_id
GROUP BY p.post_id, p.content, u.username;

SELECT * FROM vw_PostStatistics;


DELIMITER //
CREATE PROCEDURE RegisterUser(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    DECLARE email_count INT;
    SELECT COUNT(*) INTO email_count
    FROM users
    WHERE email = p_email;
    IF email_count = 0 THEN
        INSERT INTO users(username, password, email)
        VALUES(p_username, p_password, p_email);
    ELSE
        SELECT 'Email da duoc su dung' AS message;
    END IF;
END //
DELIMITER ;

CALL RegisterUser('Huy', 'huy123123123', 'huydaobang908@gmail.com');

DELIMITER //
CREATE PROCEDURE create_new_post(p_user_id INT, p_content TEXT, 
									OUT new_post_id INT)
BEGIN
	INSERT INTO posts(user_id, content)
    VALUES (p_user_id, p_content);

    SET new_post_id = LAST_INSERT_ID();
END //
DELIMITER ;

DELIMITER //
-- lấy ra id được hệ thống cấp tự động
CALL create_new_post(1, 'Siêu nhân bạc' ,@new_post_id);
SELECT @new_post_id;

DROP PROCEDURE sp_get_friends;
DELIMITER //
CREATE PROCEDURE sp_get_friends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    -- Lấy thông tin bạn bè đã chấp nhận kết bạn
    -- Cần kiểm tra cả hai chiều nếu mối quan hệ là song phương
    SELECT 
        u.user_id,
        u.username,
        u.email,
        f.status
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id 
      AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;

CALL sp_get_friends(1, 2, 0);

SELECT * FROM vw_userinfo;

SELECT * FROM vw_poststatistics;

-- Đăng ký user
CALL sp_register_user(
    'david',
    '123456',
    'david@gmail.com'
);

-- Test email trùng
CALL sp_register_user(
    'david2',
    '123456',
    'alice@gmail.com'
);

-- Đăng bài viết
CALL sp_create_post(
    1,
    'New post from Alice',
    @new_post_id
);

SELECT @new_post_id;

-- Phân trang bạn bè
CALL sp_get_friends(
    1,
    2,
    0
);
