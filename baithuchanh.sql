

-- Câu 1: View hồ sơ người dùng công khai (ẩn phone)
DROP VIEW IF EXISTS v_user_public_profile;

CREATE VIEW v_user_public_profile AS
SELECT 
    username,
    email,
    created_at
FROM users;
-- Giải thích: View giúp ẩn dữ liệu nhạy cảm như số điện thoại.


-- Câu 2: View News Feed bài viết công khai
DROP VIEW IF EXISTS v_public_news_feed;

CREATE VIEW v_public_news_feed AS
SELECT 
    u.username AS author,
    p.content,
    p.created_at,
    (SELECT COUNT(*) FROM likes l WHERE l.post_id = p.id) AS like_count
FROM posts p
JOIN users u ON p.user_id = u.id
WHERE p.privacy = 'PUBLIC';
-- Giải thích: View gom JOIN + COUNT thành 1 truy vấn dễ dùng cho frontend.


-- Câu 3: View có CHECK OPTION để chặn INSERT/UPDATE không hợp lệ
DROP VIEW IF EXISTS v_public_posts;

CREATE VIEW v_public_posts AS
SELECT 
    id, 
    user_id, 
    content, 
    privacy, 
    created_at
FROM posts
WHERE privacy = 'PUBLIC'
WITH CHECK OPTION;
-- Giải thích: WITH CHECK OPTION bắt buộc mọi dữ liệu trong View phải có privacy='PUBLIC'

-- Kiểm tra INSERT sai (dự kiến bị lỗi)
-- INSERT INTO v_public_posts (user_id, content, privacy) VALUES (1, 'Bài riêng tư', 'PRIVATE');

-- Kiểm tra INSERT đúng
-- INSERT INTO v_public_posts (user_id, content, privacy) VALUES (1, 'Hello!', 'PUBLIC');


-- ===========================================
-- PHẦN B – EXPLAIN & INDEX
-- ===========================================

-- Câu 4: EXPLAIN truy vấn News Feed
EXPLAIN SELECT * 
FROM posts
WHERE privacy = 'PUBLIC'
ORDER BY created_at DESC;
-- Nhận xét: Nếu chưa có index, MySQL phải quét toàn bảng (FULL TABLE SCAN) + sắp xếp.


-- Câu 5: Tạo INDEX tối ưu truy vấn

-- Tăng tốc truy vấn News Feed
CREATE INDEX idx_posts_privacy_created_at
ON posts (privacy, created_at DESC);

-- Tăng tốc truy vấn lấy bài theo người dùng
CREATE INDEX idx_posts_user
ON posts (user_id);

-- EXPLAIN lại sau khi tạo index
EXPLAIN SELECT * 
FROM posts
WHERE privacy = 'PUBLIC'
ORDER BY created_at DESC;
-- Nhận xét: MySQL sử dụng index => giảm quét bảng + ORDER BY tối ưu

