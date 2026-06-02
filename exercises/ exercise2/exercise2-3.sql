CREATE TABLE student_course_grades (
    student_id  BIGINT          NOT NULL,
    course_id   BIGINT          NOT NULL,
    grade       NUMERIC(5, 2)   NOT NULL,
    graded_at   TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    notes       TEXT,

    CONSTRAINT pk_student_course_grades
        PRIMARY KEY (student_id, course_id),
    CONSTRAINT chk_scg_grade
        CHECK (grade BETWEEN 0 AND 100),
    CONSTRAINT fk_scg_student
        FOREIGN KEY (student_id)
        REFERENCES students (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_scg_course
        FOREIGN KEY (course_id)
        REFERENCES courses (id)
        ON DELETE CASCADE
);


CREATE TABLE students (
    id      BIGSERIAL       NOT NULL,
    name    VARCHAR(100)    NOT NULL,

    CONSTRAINT pk_students PRIMARY KEY (id)
);

CREATE TABLE courses (
    id      BIGSERIAL       NOT NULL,
    title   VARCHAR(150)    NOT NULL,

    CONSTRAINT pk_courses PRIMARY KEY (id)
);


CREATE TABLE exam_attempts (
    id              BIGSERIAL       NOT NULL,
    student_id      BIGINT          NOT NULL,
    course_id       BIGINT          NOT NULL,
    attempt_number  INT             NOT NULL,
    score           NUMERIC(5, 2)   NOT NULL,
    attempted_at    TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_exam_attempts
        PRIMARY KEY (id),
    CONSTRAINT uq_exam_attempts_attempt
        UNIQUE (student_id, course_id, attempt_number),
    CONSTRAINT chk_ea_score
        CHECK (score BETWEEN 0 AND 100),
    CONSTRAINT chk_ea_attempt_number
        CHECK (attempt_number > 0),
    CONSTRAINT fk_ea_student
        FOREIGN KEY (student_id)
        REFERENCES students (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_ea_course
        FOREIGN KEY (course_id)
        REFERENCES courses (id)
        ON DELETE CASCADE
);


-- Seed
INSERT INTO students (name) VALUES ('Alice'), ('Bob');
INSERT INTO courses (title) VALUES ('Math'), ('Physics');

-- Insert grades
INSERT INTO student_course_grades (student_id, course_id, grade)
VALUES (1, 1, 88.5);

-- Try inserting duplicate grade for same student + course → should FAIL
INSERT INTO student_course_grades (student_id, course_id, grade)
VALUES (1, 1, 90.0);
-- ERROR: duplicate key value violates unique constraint "pk_student_course_grades"

-- Insert multiple exam attempts — all should succeed
INSERT INTO exam_attempts (student_id, course_id, attempt_number, score)
VALUES
    (1, 1, 1, 55.0),
    (1, 1, 2, 70.0),
    (1, 1, 3, 85.0);

-- Try duplicate attempt number → should FAIL
INSERT INTO exam_attempts (student_id, course_id, attempt_number, score)
VALUES (1, 1, 3, 90.0);
-- ERROR: duplicate key value violates unique constraint "uq_exam_attempts_attempt"

