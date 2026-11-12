BEGIN;

CREATE VIEW v_trip_delay AS
SELECT trip_id, schedule_id, service_date,
       round(extract(epoch FROM (actual_arrival - scheduled_arrival)) / 60) AS delay_min
FROM trip
WHERE actual_arrival IS NOT NULL;

INSERT INTO meta.schema_history (version, description, type, script, notes, execution_time_ms, success)
VALUES (2, 'Add view v_trip_delay (derived delay in minutes)', 'SQL',
        'V002__add_trip_delay_view.sql', NULL,
        (extract(epoch FROM clock_timestamp() - now()) * 1000)::int, true);

COMMIT;