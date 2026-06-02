# Social Network Schema — Design Rationale

## ON DELETE Rules — Every FK Explained

### posts
| FK | Rule | Reason |
|---|---|---|
| `author_id → users` | CASCADE | If a user deletes their account, all their posts go too |
| `parent_id → posts` | CASCADE | If a parent post is deleted, all replies are deleted too — orphaned replies make no sense |

### friendships
| FK | Rule | Reason |
|---|---|---|
| `user_id_1 → users` | CASCADE | If user is deleted, their friendships are deleted |
| `user_id_2 → users` | CASCADE | Same — friendship has no meaning without both users |

### follows
| FK | Rule | Reason |
|---|---|---|
| `follower_id → users` | CASCADE | Deleted user can no longer follow anyone |
| `followee_id → users` | CASCADE | Deleted user can no longer be followed |

### likes
| FK | Rule | Reason |
|---|---|---|
| `user_id → users` | CASCADE | Deleted user's likes are removed |
| `post_id → posts` | CASCADE | Deleted post's likes are removed |

### post_hashtags
| FK | Rule | Reason |
|---|---|---|
| `post_id → posts` | CASCADE | Deleted post loses its hashtag links |
| `hashtag_id → hashtags` | CASCADE | Deleted hashtag loses its post links |

---

## Self-Referential Friendship Constraint

Friendships are stored in canonical form:
the lower user_id is ALWAYS in user_id_1.

```sql
CONSTRAINT chk_friendships_order CHECK (user_id_1 < user_id_2)
```

This means:
- Alice (id=1) and Carol (id=3) → stored as (1, 3) ✅
- Storing (3, 1) is REJECTED by the database ✅
- No duplicate friendships possible ✅
- Querying is simple: WHERE user_id_1 = ? OR user_id_2 = ?

---

## Self-Referential Posts (Replies)

```sql
parent_id BIGINT REFERENCES posts (id) ON DELETE CASCADE
```

- `parent_id = NULL` → top level post
- `parent_id = X` → reply to post X
- ON DELETE CASCADE → deleting a post deletes all its replies
- This makes sense: a reply out of context is meaningless

---

## Follows vs Friendships

| | Follows | Friendships |
|---|---|---|
| Direction | One-way (A→B only) | Two-way (symmetric) |
| Storage | One row per follow | One row per pair |
| Example | Alice follows Bob, Bob may not follow Alice | Alice and Bob are friends (mutual) |
| Table | `follows` | `friendships` |