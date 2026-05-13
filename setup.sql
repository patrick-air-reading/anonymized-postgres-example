CREATE TABLE districts (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL
);


CREATE TABLE schools (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    address VARCHAR(255) NOT NULL,
    district_id INTEGER NOT NULL,
    FOREIGN KEY (district_id) REFERENCES districts(id)
);


CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    parent_email VARCHAR(100) UNIQUE NOT NULL,
    school_id INTEGER NOT NULL,
    FOREIGN KEY (school_id) REFERENCES schools(id)
);

INSERT INTO districts (name) VALUES ('District A'), ('District B'), ('District C');

INSERT INTO schools (name, address, district_id) VALUES 
    ('School D', '123 Main St', 1),
    ('School E', '456 Oak Ave', 2),
    ('School F', '789 Pine Rd', 2);

INSERT INTO students (first_name, last_name, date_of_birth, parent_email, school_id) VALUES
    ('Olivia', 'Smith', '2010-01-01', 'mom.smith@example.com', 1),
    ('Liam', 'Parker', '2011-02-02', 'dad.parker@example.com', 2);


-- PostgreSQL Anonymizer setup
ALTER DATABASE example_db SET anon.transparent_dynamic_masking TO true;
CREATE EXTENSION IF NOT EXISTS anon CASCADE;
CREATE EXTENSION IF NOT EXISTS pgcrypto;
SELECT anon.init();

-- Secret key used to pseudonymize values. Change this before use.
ALTER DATABASE example_db SET app.masking_key TO 'changeme';

CREATE USER teacher_1 WITH PASSWORD 'teacher_1';
GRANT CONNECT ON DATABASE example_db TO teacher_1;
GRANT pg_read_all_data TO teacher_1;

-- Deterministic, one-way pseudonymization: same input + key always produces the same output.
-- Changing app.masking_key rotates all masked values without touching the real data.
CREATE OR REPLACE FUNCTION anon.mask_last_name(val TEXT) RETURNS TEXT AS $$
    SELECT substr(encode(hmac(val, current_setting('app.masking_key'), 'sha256'), 'hex'), 1, 10);
$$ LANGUAGE SQL STABLE;

SECURITY LABEL FOR anon ON ROLE teacher_1 IS 'MASKED';
SECURITY LABEL FOR anon ON COLUMN students.last_name IS 'MASKED WITH FUNCTION anon.mask_last_name(last_name)';