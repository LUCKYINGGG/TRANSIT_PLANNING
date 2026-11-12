BEGIN;

DROP VIEW v_trip_delay;

INSERT INTO meta.schema_history (version, description, type, script, notes, execution_time_ms, success)
VALUES (2, 'Undo: drop view v_trip_delay', 'UNDO',
        'U002__add_trip_delay_view.sql', NULL,
        (extract(epoch FROM clock_timestamp() - now()) * 1000)::int, true);

COMMIT;