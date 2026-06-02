-- ============================================================
-- social_schema.sql
-- Social Network Graph Schema
-- ============================================================

-- ------------------------------------------------------------
-- STEP 1: Drop in correct order
-- ------------------------------------------------------------
DROP TABLE IF EXISTS post_hashtags;
DROP TABLE IF EXISTS hashtags;
DROP TABLE IF EXISTS likes;
DROP TABLE IF EXISTS follows;
DROP TABLE IF EXISTS friendships;
DROP TABLE IF EXISTS posts;
DROP TABLE IF EXISTS users;

-- ------------------------------------------------------------
-- STEP 2: Create tables
-- ------------------------------------------------------------

CREATE TABLE users (
    id          BIGSERIAL       NOT NULL,
    username    VARCHAR(50)     NOT NULL,
    email       VARCHAR(150)    NOT NULL,
    bio         TEXT,
    joined_at   TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_users             PRIMARY KEY (id),
    CONSTRAINT uq_users_username    UNIQUE (username),
    CONSTRAINT uq_users_email       UNIQUE (email)
);

-- Self-referential: parent_id references posts.id
CREATE TABLE posts (
    id          BIGSERIAL       NOT NULL,
    author_id   BIGINT          NOT NULL,
    parent_id   BIGINT,                     -- NULL = top level post, NOT NULL = reply
    content     TEXT            NOT NULL,
    type        VARCHAR(10)     NOT NULL DEFAULT 'text',
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_posts             PRIMARY KEY (id),
    CONSTRAINT chk_posts_type       CHECK (type IN ('text', 'image', 'link')),
    CONSTRAINT fk_posts_author      FOREIGN KEY (author_id)
        REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_posts_parent      FOREIGN KEY (parent_id)
        REFERENCES posts (id)
        ON DELETE CASCADE           -- delete parent → delete all replies too
);

-- Bi-directional friendships
-- lower user_id is always in user_id_1 (enforced by CHECK)
CREATE TABLE friendships (
    user_id_1   BIGINT          NOT NULL,
    user_id_2   BIGINT          NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_friendships           PRIMARY KEY (user_id_1, user_id_2),
    CONSTRAINT chk_friendships_order    CHECK (user_id_1 < user_id_2),  -- canonical form
    CONSTRAINT chk_friendships_no_self  CHECK (user_id_1 <> user_id_2), -- no self-friendship
    CONSTRAINT fk_friendships_user1     FOREIGN KEY (user_id_1)
        REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_friendships_user2     FOREIGN KEY (user_id_2)
        REFERENCES users (id)
        ON DELETE CASCADE
);

-- Directional follows: user A follows user B
CREATE TABLE follows (
    follower_id BIGINT          NOT NULL,
    followee_id BIGINT          NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_follows               PRIMARY KEY (follower_id, followee_id),
    CONSTRAINT chk_follows_no_self      CHECK (follower_id <> followee_id),
    CONSTRAINT fk_follows_follower      FOREIGN KEY (follower_id)
        REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_follows_followee      FOREIGN KEY (followee_id)
        REFERENCES users (id)
        ON DELETE CASCADE
);

-- Each user can like a post once
CREATE TABLE likes (
    user_id     BIGINT          NOT NULL,
    post_id     BIGINT          NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_likes             PRIMARY KEY (user_id, post_id),
    CONSTRAINT fk_likes_user        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_likes_post        FOREIGN KEY (post_id)
        REFERENCES posts (id)
        ON DELETE CASCADE
);

CREATE TABLE hashtags (
    id      BIGSERIAL       NOT NULL,
    name    VARCHAR(100)    NOT NULL,
    slug    VARCHAR(100)    NOT NULL,

    CONSTRAINT pk_hashtags          PRIMARY KEY (id),
    CONSTRAINT uq_hashtags_name     UNIQUE (name),
    CONSTRAINT uq_hashtags_slug     UNIQUE (slug)
);

-- Junction table: posts ↔ hashtags
CREATE TABLE post_hashtags (
    post_id     BIGINT          NOT NULL,
    hashtag_id  BIGINT          NOT NULL,

    CONSTRAINT pk_post_hashtags         PRIMARY KEY (post_id, hashtag_id),
    CONSTRAINT fk_post_hashtags_post    FOREIGN KEY (post_id)
        REFERENCES posts (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_post_hashtags_hashtag FOREIGN KEY (hashtag_id)
        REFERENCES hashtags (id)
        ON DELETE CASCADE
);