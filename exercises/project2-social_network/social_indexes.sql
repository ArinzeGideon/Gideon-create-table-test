-- ============================================================
-- social_indexes.sql
-- ============================================================

-- 1. Find all posts by a user
CREATE INDEX idx_posts_author
    ON posts (author_id);

-- 2. Find all replies to a post
CREATE INDEX idx_posts_parent
    ON posts (parent_id)
    WHERE parent_id IS NOT NULL;

-- 3. Find all followers of a user
CREATE INDEX idx_follows_followee
    ON follows (followee_id);

-- 4. Find all users a person follows
CREATE INDEX idx_follows_follower
    ON follows (follower_id);

-- 5. Find all hashtags on a post
CREATE INDEX idx_post_hashtags_post
    ON post_hashtags (post_id);

-- 6. Find all posts with a specific hashtag
CREATE INDEX idx_post_hashtags_hashtag
    ON post_hashtags (hashtag_id);

-- 7. Find all likes on a post
CREATE INDEX idx_likes_post
    ON likes (post_id);

-- 8. Find all friendships for a user
--    (user can appear in either column)
CREATE INDEX idx_friendships_user2
    ON friendships (user_id_2);