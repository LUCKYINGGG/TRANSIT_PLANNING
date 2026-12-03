INSERT INTO app_user (user_id, first_name, last_name, email, phone, registered_at, password_hash)
OVERRIDING SYSTEM VALUE
VALUES (9001, 'Ana', 'Lopez', 'ana.lopez@itpms.test', '403-555-0199', '2026-11-01 09:00', 'x');

SELECT * FROM app_user ORDER BY registered_at DESC;

DELETE  FROM app_user WHERE user_id = 9001;

-- DERIVED
SELECT * FROM v_community;

-- UPDATE
SELECT * FROM vehicle ORDER BY vehicle_id;
BEGIN;
UPDATE public.vehicle SET model_year= 2026 where vehicle_id = 1 ; 

SELECT * FROM vehicle ORDER BY vehicle_id;

Rollback;

Select * FROM v_planning_proposal;
