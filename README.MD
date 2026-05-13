# PG ANON

Proof of concept example of Postgres Database with anonymized columns.

Two postgres users exist, `postgres:postgres` and `teacher_1:teacher_1`.  The `postgres` user sees the real data for the `students.last_name` column, but the `teacher_1` user sees anonymized data for the `students.last_name` column.