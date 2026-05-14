CREATE DATABASE social_network;
USE social_network;

-- Câu 3:
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20),
    PRIMARY KEY (user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

-- Câu 4.1 REQ-01
CREATE VIEW vw_UserInfo AS
SELECT user_id, username, email, created_at
FROM users;

-- Câu 4.1 REQ-02
CREATE VIEW vw_PostStatistics AS
SELECT p.post_id, p.content, u.username AS author,
       COUNT(DISTINCT l.user_id) AS total_likes,
       COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
LEFT JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
GROUP BY p.post_id, p.content, u.username;

DELIMITER //

-- Câu 4.2 REQ-03
CREATE PROCEDURE RegisterUser(IN varUsername VARCHAR(50), IN varPassword VARCHAR(255), IN varEmail VARCHAR(100))
BEGIN
    INSERT INTO users(username, password, email)
    VALUES (varUsername, varPassword, varEmail);
END //

-- Câu 4.2 REQ-04
CREATE PROCEDURE CreatePost(IN varUserID INT, IN varContent TEXT)
BEGIN
    INSERT INTO posts(user_id, content)
    VALUES (varUserID, varContent);
    SELECT post_id, content FROM posts WHERE user_id = varUserID ORDER BY post_id DESC LIMIT 1;
END //

-- Câu 4.2 REQ-05
CREATE PROCEDURE GetFriends(IN varUserID INT)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id = varUserID AND f.status = 'accepted';
END //

DELIMITER ;

-- Câu 5.1 REQ-06
CREATE INDEX idx_post_created_at ON posts(created_at);

-- Câu 5.2 Đã được xử lí ở các phần bên trên