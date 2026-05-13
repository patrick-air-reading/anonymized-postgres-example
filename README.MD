# anonymized-postgres-example

Proof of concept example of Postgres Database with anonymized columns using [PostgreSQL Anonymizer](https://postgresql-anonymizer.readthedocs.io/en/stable/).

Two postgres users exist, `administrator:password_1` and `non_pii_user:password_2`.  The `administrator` user sees the real data for the `students.last_name` column, but the `non_pii_user` user sees anonymized data for the `students.last_name` column.

## Getting started

1. `docker compose up --build`
2. `psql postgresql://administrator:password_1@127.0.0.1:5432/example_db -c "select * from students;"`
    a. Data is not anonymized
3. `psql postgresql://non_pii_user:password_2@127.0.0.1:5432/example_db -c "select * from students;"`
    a. Data IS anonymized.