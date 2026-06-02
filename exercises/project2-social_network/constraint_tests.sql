-- ============================================================
-- constraint_tests.sql
-- Verify all constraints work correctly
-- ============================================================

-- Seed data for tests
INSERT INTO users (username, email) VALUES
    ('alice', 'alice@test.com'),  -- id = 1
    ('bob',   'bob@test.com'),    -- id = 2
    ('carol', 'carol@test.com');  -- id = 3

INSERT INTO posts (author_id, content, type) VALUES
    (1, 'Hello world!', 'text'),  -- id = 1
    (2, 'Hi there!',    'text');  -- id = 2

-- ============================================================
-- TEST 1: Cannot insert friendship where user_id_1 > user_id_2
-- ============================================================
-- Should FAIL: violates chk_friendships_order
INSERT INTO friendships (user_id_1, user_id_2)
VALUES (3, 1);
-- ERROR: new row violates check constraint "chk_friendships_order"

-- Should SUCCEED: user_id_1 < user_id_2
INSERT INTO friendships (user_id_1, user_id_2)
VALUES (1, 3);

-- ============================================================
-- TEST 2: Cannot insert a self-friendship
-- ============================================================
-- Should FAIL: violates chk_friendships_no_self
INSERT INTO friendships (user_id_1, user_id_2)
VALUES (1, 1);
-- ERROR: new row violates check constraint "chk_friendships_no_self"

-- ============================================================
-- TEST 3: Cannot like the same post twice
-- ============================================================
INSERT INTO likes (user_id, post_id) VALUES (1, 1);

-- Should FAIL: violates pk_likes
INSERT INTO likes (user_id, post_id) VALUES (1, 1);
-- ERROR: duplicate key value violates unique constraint "pk_likes"

-- ============================================================
-- TEST 4: Cannot follow yourself
-- ============================================================
-- Should FAIL: violates chk_follows_no_self
INSERT INTO follows (follower_id, followee_id)
VALUES (1, 1);
-- ERROR: new row violates check constraint "chk_follows_no_self"

-- Should SUCCEED: alice follows bob
INSERT INTO follows (follower_id, followee_id)
VALUES (1, 2);