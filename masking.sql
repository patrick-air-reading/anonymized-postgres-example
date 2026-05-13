-- Deterministic, one-way pseudonymization: same input + key always produces the same output.
-- Changing app.masking_key rotates all masked values without touching the real data.
CREATE OR REPLACE FUNCTION anon.mask_last_name(val TEXT) RETURNS TEXT AS $$
    SELECT substr(encode(hmac(val, current_setting('app.masking_key'), 'sha256'), 'hex'), 1, 10);
$$ LANGUAGE SQL STABLE;

CREATE OR REPLACE FUNCTION anon.mask_parent_email(val TEXT) RETURNS TEXT AS $$
    SELECT substr(encode(hmac(val, current_setting('app.masking_key'), 'sha256'), 'hex'), 1, 10);
$$ LANGUAGE SQL STABLE;

SECURITY LABEL FOR anon ON ROLE non_pii_user IS 'MASKED';
SECURITY LABEL FOR anon ON COLUMN students.last_name IS 'MASKED WITH FUNCTION anon.mask_last_name(last_name)';
SECURITY LABEL FOR anon ON COLUMN students.parent_email IS 'MASKED WITH FUNCTION anon.mask_parent_email(parent_email)';
