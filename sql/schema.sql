-- Database schema for the Student Information System.
-- Applied by scripts/start.sh every time, so it must be idempotent.

CREATE TABLE IF NOT EXISTS students (
    id         INTEGER      PRIMARY KEY,
    name       VARCHAR(50)  NOT NULL,
    surname    VARCHAR(50)  NOT NULL,
    department VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_students_department ON students (department);
