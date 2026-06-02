CREATE TABLE "UserData" (
    "ID" SERIAL PRIMARY KEY,
    "EmailAddress" VARCHAR(100),
    "JoinDate" TIMESTAMP,
    "isActive" BOOLEAN,
    deptId INT,
    UNIQUE("EmailAddress")
);

CREATE TABLE user_data (
    id            BIGSERIAL       NOT NULL,
    email_address VARCHAR(100)    NOT NULL,
    join_date     TIMESTAMPTZ     NOT NULL,
    is_active     BOOLEAN         NOT NULL DEFAULT FALSE,
    dept_id       BIGINT,

    CONSTRAINT pk_user_data         PRIMARY KEY (id),
    CONSTRAINT uq_user_data_email   UNIQUE (email_address)
);

