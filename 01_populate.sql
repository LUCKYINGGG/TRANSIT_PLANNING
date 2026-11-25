-- ITPMS V004. Source and scenario details are in the accompanying notes.
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL search_path TO pg_catalog, public;
LOCK TABLE public.app_user, public.employee, public.rider, public.rider_accessibility_need, public.planner, public.inspector, public.maintenance_worker, public.community, public.demographic, public.transport_mode, public.postal_area, public.provider, public.route, public.stop, public.route_serves_stop, public.community_stop, public.schedule, public.vehicle, public.trip, public.feature_type, public.vehicle_feature, public.stop_feature, public.incident_report, public.inspection, public.inspection_incident, public.inspection_note, public.maintenance_order, public.inspection_finding, public.planning_proposal, public.evaluation, public.evaluation_comment, public.proposal_community, public.proposal_route, public.proposal_stop IN SHARE ROW EXCLUSIVE MODE;
CREATE TEMP TABLE ct_ids (parent_table text, sample_id int, database_id int,
    PRIMARY KEY (parent_table, sample_id)) ON COMMIT DROP;
CREATE TEMP TABLE ct_result (table_name text PRIMARY KEY, matched int, added int, total int) ON COMMIT DROP;

-- app_user
DO $$
DECLARE
    rec public.app_user%ROWTYPE;
    found_row public.app_user%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.app_user, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Asha', 'Demo', 'asha@itpms.example', '!disabled', '2026-10-01'),
    (-2, 'Eli', 'Demo', 'eli@itpms.example', '!disabled', '2026-10-01'),
    (-3, 'Sam', 'Demo', 'sam@itpms.example', '!disabled', '2026-10-01'),
    (-4, 'Jo', 'Demo', 'jo@itpms.example', '!disabled', '2026-10-01'),
    (-5, 'Mira', 'Demo', 'mira@itpms.example', '!disabled', '2026-10-01'),
    (-6, 'Kai', 'Demo', 'kai@itpms.example', '!disabled', '2026-10-01'),
    (-7, 'Lee', 'Demo', 'lee@itpms.example', '!disabled', '2026-10-01')
        ) AS v(user_id, first_name, last_name, email, password_hash, registered_at)
    LOOP
        source_id := rec.user_id;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.app_user x WHERE x.email = rec.email;
            IF ROW(found_row.first_name, found_row.last_name, found_row.email, found_row.password_hash, found_row.registered_at) IS DISTINCT FROM ROW(rec.first_name, rec.last_name, rec.email, rec.password_hash, rec.registered_at) THEN
                RAISE EXCEPTION 'Existing app_user record disagrees with the sample (key %). No changes committed.', ROW(rec.email);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.app_user (first_name, last_name, email, password_hash, registered_at)
                VALUES (rec.first_name, rec.last_name, rec.email, rec.password_hash, rec.registered_at) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous app_user sample key (%).', ROW(rec.email);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('app_user', source_id, found_row.user_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.app_user;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'app_user would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('app_user', matches, additions, total_rows);
END $$;

-- employee
DO $$
DECLARE
    rec public.employee%ROWTYPE;
    found_row public.employee%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.employee, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'DEMO-E1'),
    (-2, 'DEMO-E2'),
    (-3, 'DEMO-E3'),
    (-4, 'DEMO-E4')
        ) AS v(user_id, employee_number)
    LOOP
        source_id := rec.user_id;
        IF rec.user_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.user_id FROM pg_temp.ct_ids
            WHERE parent_table = 'app_user' AND sample_id = rec.user_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.employee x WHERE x.user_id = rec.user_id;
            IF ROW(found_row.user_id, found_row.employee_number) IS DISTINCT FROM ROW(rec.user_id, rec.employee_number) THEN
                RAISE EXCEPTION 'Existing employee record disagrees with the sample (key %). No changes committed.', ROW(rec.user_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.employee (user_id, employee_number)
                VALUES (rec.user_id, rec.employee_number) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous employee sample key (%).', ROW(rec.user_id);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('employee', source_id, found_row.user_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.employee;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'employee would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('employee', matches, additions, total_rows);
END $$;

-- rider
DO $$
DECLARE
    rec public.rider%ROWTYPE;
    found_row public.rider%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.rider, to_jsonb(v))).*
        FROM (VALUES
    (-5, 'Mira D.'),
    (-6, 'Kai D.'),
    (-7, 'Lee D.')
        ) AS v(user_id, display_name)
    LOOP
        source_id := rec.user_id;
        IF rec.user_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.user_id FROM pg_temp.ct_ids
            WHERE parent_table = 'app_user' AND sample_id = rec.user_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.rider x WHERE x.user_id = rec.user_id;
            IF ROW(found_row.user_id, found_row.display_name) IS DISTINCT FROM ROW(rec.user_id, rec.display_name) THEN
                RAISE EXCEPTION 'Existing rider record disagrees with the sample (key %). No changes committed.', ROW(rec.user_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.rider (user_id, display_name)
                VALUES (rec.user_id, rec.display_name) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous rider sample key (%).', ROW(rec.user_id);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('rider', source_id, found_row.user_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.rider;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'rider would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('rider', matches, additions, total_rows);
END $$;

-- rider_accessibility_need
DO $$
DECLARE
    rec public.rider_accessibility_need%ROWTYPE;
    found_row public.rider_accessibility_need%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.rider_accessibility_need, to_jsonb(v))).*
        FROM (VALUES
    (-5, 'Wheelchair'),
    (-6, 'Mobility Aid'),
    (-5, 'Visual Impairment'),
    (-6, 'Hearing Impairment'),
    (-5, 'Cognitive Support'),
    (-6, 'Service Animal'),
    (-5, 'Stroller'),
    (-6, 'Wheelchair')
        ) AS v(rider_id, accessibility_need)
    LOOP
        IF rec.rider_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.rider_id FROM pg_temp.ct_ids
            WHERE parent_table = 'rider' AND sample_id = rec.rider_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.rider_accessibility_need x WHERE x.rider_id = rec.rider_id AND x.accessibility_need = rec.accessibility_need;
            IF ROW(found_row.rider_id, found_row.accessibility_need) IS DISTINCT FROM ROW(rec.rider_id, rec.accessibility_need) THEN
                RAISE EXCEPTION 'Existing rider_accessibility_need record disagrees with the sample (key %). No changes committed.', ROW(rec.rider_id, rec.accessibility_need);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.rider_accessibility_need (rider_id, accessibility_need)
                VALUES (rec.rider_id, rec.accessibility_need) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous rider_accessibility_need sample key (%).', ROW(rec.rider_id, rec.accessibility_need);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.rider_accessibility_need;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'rider_accessibility_need would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('rider_accessibility_need', matches, additions, total_rows);
END $$;

-- planner
DO $$
DECLARE
    rec public.planner%ROWTYPE;
    found_row public.planner%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.planner, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Network Planning'),
    (-2, 'Accessibility Planning')
        ) AS v(user_id, planning_department)
    LOOP
        source_id := rec.user_id;
        IF rec.user_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.user_id FROM pg_temp.ct_ids
            WHERE parent_table = 'employee' AND sample_id = rec.user_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.planner x WHERE x.user_id = rec.user_id;
            IF ROW(found_row.user_id, found_row.planning_department) IS DISTINCT FROM ROW(rec.user_id, rec.planning_department) THEN
                RAISE EXCEPTION 'Existing planner record disagrees with the sample (key %). No changes committed.', ROW(rec.user_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.planner (user_id, planning_department)
                VALUES (rec.user_id, rec.planning_department) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous planner sample key (%).', ROW(rec.user_id);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('planner', source_id, found_row.user_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.planner;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'planner would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('planner', matches, additions, total_rows);
END $$;

-- inspector
DO $$
DECLARE
    rec public.inspector%ROWTYPE;
    found_row public.inspector%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.inspector, to_jsonb(v))).*
        FROM (VALUES
    (-3, 'DEMO-C1', '2027-12-31')
        ) AS v(user_id, certification_number, certification_expiry)
    LOOP
        source_id := rec.user_id;
        IF rec.user_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.user_id FROM pg_temp.ct_ids
            WHERE parent_table = 'employee' AND sample_id = rec.user_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.inspector x WHERE x.user_id = rec.user_id;
            IF ROW(found_row.user_id, found_row.certification_number, found_row.certification_expiry) IS DISTINCT FROM ROW(rec.user_id, rec.certification_number, rec.certification_expiry) THEN
                RAISE EXCEPTION 'Existing inspector record disagrees with the sample (key %). No changes committed.', ROW(rec.user_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.inspector (user_id, certification_number, certification_expiry)
                VALUES (rec.user_id, rec.certification_number, rec.certification_expiry) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous inspector sample key (%).', ROW(rec.user_id);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('inspector', source_id, found_row.user_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.inspector;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'inspector would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('inspector', matches, additions, total_rows);
END $$;

-- maintenance_worker
DO $$
DECLARE
    rec public.maintenance_worker%ROWTYPE;
    found_row public.maintenance_worker%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.maintenance_worker, to_jsonb(v))).*
        FROM (VALUES
    (-4, 'Maintenance technician')
        ) AS v(user_id, job_title)
    LOOP
        source_id := rec.user_id;
        IF rec.user_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.user_id FROM pg_temp.ct_ids
            WHERE parent_table = 'employee' AND sample_id = rec.user_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.maintenance_worker x WHERE x.user_id = rec.user_id;
            IF ROW(found_row.user_id, found_row.job_title) IS DISTINCT FROM ROW(rec.user_id, rec.job_title) THEN
                RAISE EXCEPTION 'Existing maintenance_worker record disagrees with the sample (key %). No changes committed.', ROW(rec.user_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.maintenance_worker (user_id, job_title)
                VALUES (rec.user_id, rec.job_title) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous maintenance_worker sample key (%).', ROW(rec.user_id);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('maintenance_worker', source_id, found_row.user_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.maintenance_worker;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'maintenance_worker would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('maintenance_worker', matches, additions, total_rows);
END $$;

-- community
DO $$
DECLARE
    rec public.community%ROWTYPE;
    found_row public.community%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.community, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'BOWNESS', 5631618.97, 51.083364, -114.1884266),
    (-2, 'SOMERSET', 2188213.0, 50.8989034, -114.0813854),
    (-3, 'SHAWNESSY', 3649753.68, 50.9034287, -114.0741338),
    (-4, 'SHAWNEE SLOPES', 1250743.35, 50.9262019, -114.0858249),
    (-5, 'CANYON MEADOWS', 3081136.62, 50.9409503, -114.08202),
    (-6, 'SOUTHWOOD', 2666151.96, 50.9585501, -114.0832047)
        ) AS v(community_id, community_name, area_m2, latitude, longitude)
    LOOP
        source_id := rec.community_id;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.community x WHERE x.community_name = rec.community_name;
            IF ROW(found_row.community_name, found_row.area_m2, found_row.latitude, found_row.longitude) IS DISTINCT FROM ROW(rec.community_name, rec.area_m2, rec.latitude, rec.longitude) THEN
                RAISE EXCEPTION 'Existing community record disagrees with the sample (key %). No changes committed.', ROW(rec.community_name);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.community (community_name, area_m2, latitude, longitude)
                VALUES (rec.community_name, rec.area_m2, rec.latitude, rec.longitude) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous community sample key (%).', ROW(rec.community_name);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('community', source_id, found_row.community_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.community;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'community would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('community', matches, additions, total_rows);
END $$;

-- demographic
DO $$
DECLARE
    rec public.demographic%ROWTYPE;
    found_row public.demographic%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.demographic, to_jsonb(v))).*
        FROM (VALUES
    (-1, '0-14', 'Female', 'With Disability', 18),
    (-2, '0-14', 'Male', 'Without Disability', 19),
    (-3, '15-24', 'Other', 'With Disability', 20),
    (-4, '15-24', 'Female', 'Without Disability', 21),
    (-5, '25-44', 'Male', 'With Disability', 22),
    (-6, '25-44', 'Other', 'Without Disability', 23),
    (-1, '45-64', 'Female', 'With Disability', 24),
    (-2, '45-64', 'Male', 'Without Disability', 25),
    (-3, '65+', 'Other', 'With Disability', 26),
    (-4, '65+', 'Female', 'Without Disability', 27)
        ) AS v(community_id, age_group, sex, disability_status, population_count)
    LOOP
        IF rec.community_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.community_id FROM pg_temp.ct_ids
            WHERE parent_table = 'community' AND sample_id = rec.community_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.demographic x WHERE x.community_id = rec.community_id AND x.age_group = rec.age_group AND x.sex = rec.sex AND x.disability_status = rec.disability_status;
            IF ROW(found_row.community_id, found_row.age_group, found_row.sex, found_row.disability_status, found_row.population_count) IS DISTINCT FROM ROW(rec.community_id, rec.age_group, rec.sex, rec.disability_status, rec.population_count) THEN
                RAISE EXCEPTION 'Existing demographic record disagrees with the sample (key %). No changes committed.', ROW(rec.community_id, rec.age_group, rec.sex, rec.disability_status);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.demographic (community_id, age_group, sex, disability_status, population_count)
                VALUES (rec.community_id, rec.age_group, rec.sex, rec.disability_status, rec.population_count) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous demographic sample key (%).', ROW(rec.community_id, rec.age_group, rec.sex, rec.disability_status);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.demographic;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'demographic would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('demographic', matches, additions, total_rows);
END $$;

-- transport_mode
DO $$
DECLARE
    rec public.transport_mode%ROWTYPE;
    found_row public.transport_mode%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.transport_mode, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Local Bus', 'Low'),
    (-2, 'Light Rail Transit (LRT)', 'High')
        ) AS v(mode_id, mode_name, capacity_class)
    LOOP
        source_id := rec.mode_id;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.transport_mode x WHERE x.mode_name = rec.mode_name;
            IF ROW(found_row.mode_name, found_row.capacity_class) IS DISTINCT FROM ROW(rec.mode_name, rec.capacity_class) THEN
                RAISE EXCEPTION 'Existing transport_mode record disagrees with the sample (key %). No changes committed.', ROW(rec.mode_name);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.transport_mode (mode_name, capacity_class)
                VALUES (rec.mode_name, rec.capacity_class) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous transport_mode sample key (%).', ROW(rec.mode_name);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('transport_mode', source_id, found_row.mode_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.transport_mode;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'transport_mode would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('transport_mode', matches, additions, total_rows);
END $$;

-- postal_area
DO $$
DECLARE
    rec public.postal_area%ROWTYPE;
    found_row public.postal_area%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.postal_area, to_jsonb(v))).*
        FROM (VALUES
    ('T2P 2M5', 'Calgary', 'AB')
        ) AS v(postal_code, city, province)
    LOOP
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.postal_area x WHERE x.postal_code = rec.postal_code;
            IF ROW(found_row.postal_code, found_row.city, found_row.province) IS DISTINCT FROM ROW(rec.postal_code, rec.city, rec.province) THEN
                RAISE EXCEPTION 'Existing postal_area record disagrees with the sample (key %). No changes committed.', ROW(rec.postal_code);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.postal_area (postal_code, city, province)
                VALUES (rec.postal_code, rec.city, rec.province) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous postal_area sample key (%).', ROW(rec.postal_code);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.postal_area;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'postal_area would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('postal_area', matches, additions, total_rows);
END $$;

-- provider
DO $$
DECLARE
    rec public.provider%ROWTYPE;
    found_row public.provider%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.provider, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Calgary Transit', 'TransitContact@calgary.ca', '403-262-1000', 'PO Box 2100 Station M', 'T2P 2M5')
        ) AS v(provider_id, provider_name, contact_email, contact_phone, street, postal_code)
    LOOP
        source_id := rec.provider_id;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.provider x WHERE x.provider_name = rec.provider_name;
            IF ROW(found_row.provider_name, found_row.contact_email, found_row.contact_phone, found_row.street, found_row.postal_code) IS DISTINCT FROM ROW(rec.provider_name, rec.contact_email, rec.contact_phone, rec.street, rec.postal_code) THEN
                RAISE EXCEPTION 'Existing provider record disagrees with the sample (key %). No changes committed.', ROW(rec.provider_name);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.provider (provider_name, contact_email, contact_phone, street, postal_code)
                VALUES (rec.provider_name, rec.contact_email, rec.contact_phone, rec.street, rec.postal_code) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous provider sample key (%).', ROW(rec.provider_name);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('provider', source_id, found_row.provider_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.provider;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'provider would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('provider', matches, additions, total_rows);
END $$;

-- route
DO $$
DECLARE
    rec public.route%ROWTYPE;
    found_row public.route%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.route, to_jsonb(v))).*
        FROM (VALUES
    (-1, '1', 'Bowness/Forest Lawn', 'Active', -1, -1),
    (-2, '201', 'Red Line - Somerset - Bridlewood/Tuscany CTrain', 'Active', -2, -1)
        ) AS v(route_id, route_number, route_name, route_status, mode_id, provider_id)
    LOOP
        source_id := rec.route_id;
        IF rec.mode_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.mode_id FROM pg_temp.ct_ids
            WHERE parent_table = 'transport_mode' AND sample_id = rec.mode_id;
        END IF;
        IF rec.provider_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.provider_id FROM pg_temp.ct_ids
            WHERE parent_table = 'provider' AND sample_id = rec.provider_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.route x WHERE x.provider_id = rec.provider_id AND x.route_number = rec.route_number;
            IF ROW(found_row.route_number, found_row.route_name, found_row.route_status, found_row.mode_id, found_row.provider_id) IS DISTINCT FROM ROW(rec.route_number, rec.route_name, rec.route_status, rec.mode_id, rec.provider_id) THEN
                RAISE EXCEPTION 'Existing route record disagrees with the sample (key %). No changes committed.', ROW(rec.provider_id, rec.route_number);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.route (route_number, route_name, route_status, mode_id, provider_id)
                VALUES (rec.route_number, rec.route_name, rec.route_status, rec.mode_id, rec.provider_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous route sample key (%).', ROW(rec.provider_id, rec.route_number);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('route', source_id, found_row.route_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.route;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'route would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('route', matches, additions, total_rows);
END $$;

-- stop
DO $$
DECLARE
    rec public.stop%ROWTYPE;
    found_row public.stop%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.stop, to_jsonb(v))).*
        FROM (VALUES
    (-11, '5027', 'Bowness Terminal NW', 'Bus Stop', 51.095732, -114.219119),
    (-12, '8805', 'EB 48 AV NW @ 88 ST NW', 'Bus Stop', 51.095819, -114.21532),
    (-13, '6739', 'SB 85 ST NW @ 48 AV NW', 'Bus Stop', 51.095466, -114.211084),
    (-14, '5028', 'SB 85 ST NW @ 46 AV NW', 'Bus Stop', 51.093739, -114.211074),
    (-15, '8807', 'EB Bowness RD @ 85 ST NW', 'Bus Stop', 51.091478, -114.210196),
    (-21, '9390', 'NB Somerset - Bridlewood CTrain Station', 'LRT Station', 50.89876, -114.068687),
    (-22, '9391', 'NB Shawnessy CTrain Station', 'LRT Station', 50.910769, -114.070508),
    (-23, '9261', 'NB Fish Creek - Lacombe CTrain Station', 'LRT Station', 50.923698, -114.073153),
    (-24, '9262', 'NB Canyon Meadows CTrain Station', 'LRT Station', 50.936411, -114.069679),
    (-25, '6801', 'NB Anderson CTrain Station', 'LRT Station', 50.954258, -114.074394)
        ) AS v(stop_id, stop_code, stop_name, stop_type, latitude, longitude)
    LOOP
        source_id := rec.stop_id;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.stop x WHERE x.stop_code = rec.stop_code;
            IF ROW(found_row.stop_code, found_row.stop_name, found_row.stop_type, found_row.latitude, found_row.longitude) IS DISTINCT FROM ROW(rec.stop_code, rec.stop_name, rec.stop_type, rec.latitude, rec.longitude) THEN
                RAISE EXCEPTION 'Existing stop record disagrees with the sample (key %). No changes committed.', ROW(rec.stop_code);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.stop (stop_code, stop_name, stop_type, latitude, longitude)
                VALUES (rec.stop_code, rec.stop_name, rec.stop_type, rec.latitude, rec.longitude) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous stop sample key (%).', ROW(rec.stop_code);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('stop', source_id, found_row.stop_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.stop;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'stop would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('stop', matches, additions, total_rows);
END $$;

-- route_serves_stop
DO $$
DECLARE
    rec public.route_serves_stop%ROWTYPE;
    found_row public.route_serves_stop%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.route_serves_stop, to_jsonb(v))).*
        FROM (VALUES
    (-1, 1, -11),
    (-1, 2, -12),
    (-1, 3, -13),
    (-1, 4, -14),
    (-1, 5, -15),
    (-2, 1, -21),
    (-2, 2, -22),
    (-2, 3, -23),
    (-2, 4, -24),
    (-2, 5, -25)
        ) AS v(route_id, stop_sequence, stop_id)
    LOOP
        IF rec.route_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.route_id FROM pg_temp.ct_ids
            WHERE parent_table = 'route' AND sample_id = rec.route_id;
        END IF;
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.route_serves_stop x WHERE x.route_id = rec.route_id AND x.stop_sequence = rec.stop_sequence;
            IF ROW(found_row.route_id, found_row.stop_sequence, found_row.stop_id) IS DISTINCT FROM ROW(rec.route_id, rec.stop_sequence, rec.stop_id) THEN
                RAISE EXCEPTION 'Existing route_serves_stop record disagrees with the sample (key %). No changes committed.', ROW(rec.route_id, rec.stop_sequence);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.route_serves_stop (route_id, stop_sequence, stop_id)
                VALUES (rec.route_id, rec.stop_sequence, rec.stop_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous route_serves_stop sample key (%).', ROW(rec.route_id, rec.stop_sequence);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.route_serves_stop;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'route_serves_stop would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('route_serves_stop', matches, additions, total_rows);
END $$;

-- community_stop
DO $$
DECLARE
    rec public.community_stop%ROWTYPE;
    found_row public.community_stop%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.community_stop, to_jsonb(v))).*
        FROM (VALUES
    (-1, -11),
    (-1, -12),
    (-1, -13),
    (-1, -14),
    (-1, -15),
    (-2, -21),
    (-3, -22),
    (-4, -23),
    (-5, -24),
    (-6, -25)
        ) AS v(community_id, stop_id)
    LOOP
        IF rec.community_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.community_id FROM pg_temp.ct_ids
            WHERE parent_table = 'community' AND sample_id = rec.community_id;
        END IF;
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.community_stop x WHERE x.community_id = rec.community_id AND x.stop_id = rec.stop_id;
            IF ROW(found_row.community_id, found_row.stop_id) IS DISTINCT FROM ROW(rec.community_id, rec.stop_id) THEN
                RAISE EXCEPTION 'Existing community_stop record disagrees with the sample (key %). No changes committed.', ROW(rec.community_id, rec.stop_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.community_stop (community_id, stop_id)
                VALUES (rec.community_id, rec.stop_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous community_stop sample key (%).', ROW(rec.community_id, rec.stop_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.community_stop;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'community_stop would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('community_stop', matches, additions, total_rows);
END $$;

-- schedule
DO $$
DECLARE
    rec public.schedule%ROWTYPE;
    found_row public.schedule%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.schedule, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Weekday', 16, '06:07:00', '06:39:00', '2026-11-16', '2026-11-16', -1),
    (-2, 'Weekday', 5, '06:04:00', '06:14:00', '2026-11-16', '2026-11-16', -2)
        ) AS v(schedule_id, day_type, frequency, start_time, end_time, effective_start, effective_end, route_id)
    LOOP
        source_id := rec.schedule_id;
        IF rec.route_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.route_id FROM pg_temp.ct_ids
            WHERE parent_table = 'route' AND sample_id = rec.route_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.schedule x WHERE x.route_id = rec.route_id AND x.day_type = rec.day_type AND x.start_time = rec.start_time AND x.effective_start = rec.effective_start;
            IF ROW(found_row.day_type, found_row.frequency, found_row.start_time, found_row.end_time, found_row.effective_start, found_row.effective_end, found_row.route_id) IS DISTINCT FROM ROW(rec.day_type, rec.frequency, rec.start_time, rec.end_time, rec.effective_start, rec.effective_end, rec.route_id) THEN
                RAISE EXCEPTION 'Existing schedule record disagrees with the sample (key %). No changes committed.', ROW(rec.route_id, rec.day_type, rec.start_time, rec.effective_start);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.schedule (day_type, frequency, start_time, end_time, effective_start, effective_end, route_id)
                VALUES (rec.day_type, rec.frequency, rec.start_time, rec.end_time, rec.effective_start, rec.effective_end, rec.route_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous schedule sample key (%).', ROW(rec.route_id, rec.day_type, rec.start_time, rec.effective_start);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('schedule', source_id, found_row.schedule_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.schedule;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'schedule would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('schedule', matches, additions, total_rows);
END $$;

-- vehicle
DO $$
DECLARE
    rec public.vehicle%ROWTYPE;
    found_row public.vehicle%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.vehicle, to_jsonb(v))).*
        FROM (VALUES
    (-10, 'DEMO-10', 2020, 'Hybrid', 'In Service', 'Standard Bus', 32, 18, -1, -1),
    (-12, 'DEMO-12', 2020, 'Hybrid', 'In Service', 'Standard Bus', 32, 18, -1, -1),
    (-20, 'DEMO-20', 2020, 'Electric', 'In Service', 'Light Rail Vehicle', 60, 100, -1, -2),
    (-22, 'DEMO-22', 2020, 'Electric', 'In Service', 'Light Rail Vehicle', 60, 100, -1, -2)
        ) AS v(vehicle_id, fleet_number, model_year, fuel_type, vehicle_status, vehicle_type, seating_capacity, standing_capacity, provider_id, mode_id)
    LOOP
        source_id := rec.vehicle_id;
        IF rec.provider_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.provider_id FROM pg_temp.ct_ids
            WHERE parent_table = 'provider' AND sample_id = rec.provider_id;
        END IF;
        IF rec.mode_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.mode_id FROM pg_temp.ct_ids
            WHERE parent_table = 'transport_mode' AND sample_id = rec.mode_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.vehicle x WHERE x.fleet_number = rec.fleet_number;
            IF ROW(found_row.fleet_number, found_row.model_year, found_row.fuel_type, found_row.vehicle_status, found_row.vehicle_type, found_row.seating_capacity, found_row.standing_capacity, found_row.provider_id, found_row.mode_id) IS DISTINCT FROM ROW(rec.fleet_number, rec.model_year, rec.fuel_type, rec.vehicle_status, rec.vehicle_type, rec.seating_capacity, rec.standing_capacity, rec.provider_id, rec.mode_id) THEN
                RAISE EXCEPTION 'Existing vehicle record disagrees with the sample (key %). No changes committed.', ROW(rec.fleet_number);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.vehicle (fleet_number, model_year, fuel_type, vehicle_status, vehicle_type, seating_capacity, standing_capacity, provider_id, mode_id)
                VALUES (rec.fleet_number, rec.model_year, rec.fuel_type, rec.vehicle_status, rec.vehicle_type, rec.seating_capacity, rec.standing_capacity, rec.provider_id, rec.mode_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous vehicle sample key (%).', ROW(rec.fleet_number);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('vehicle', source_id, found_row.vehicle_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.vehicle;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'vehicle would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('vehicle', matches, additions, total_rows);
END $$;

-- trip
DO $$
DECLARE
    rec public.trip%ROWTYPE;
    found_row public.trip%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.trip, to_jsonb(v))).*
        FROM (VALUES
    (-10, '2026-11-16', 'Completed', '2026-11-16 06:07:00', '2026-11-16 07:30:00', '2026-11-16 06:07:00', '2026-11-16 07:38:00', 24, -1, -10),
    (-11, '2026-11-16', 'Scheduled', '2026-11-16 06:23:00', '2026-11-16 07:48:00', NULL, NULL, NULL, -1, NULL),
    (-12, '2026-11-16', 'Completed', '2026-11-16 06:39:00', '2026-11-16 08:04:00', '2026-11-16 06:39:00', '2026-11-16 08:02:00', 26, -1, -12),
    (-20, '2026-11-16', 'Completed', '2026-11-16 06:04:00', '2026-11-16 07:06:00', '2026-11-16 06:04:00', '2026-11-16 07:06:00', 24, -2, -20),
    (-21, '2026-11-16', 'Cancelled', '2026-11-16 06:09:00', '2026-11-16 07:11:00', NULL, NULL, NULL, -2, NULL),
    (-22, '2026-11-16', 'In Progress', '2026-11-16 06:14:00', '2026-11-16 07:16:00', '2026-11-16 06:14:00', NULL, 26, -2, -22)
        ) AS v(trip_id, service_date, trip_status, scheduled_departure, scheduled_arrival, actual_departure, actual_arrival, passenger_count, schedule_id, vehicle_id)
    LOOP
        source_id := rec.trip_id;
        IF rec.schedule_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.schedule_id FROM pg_temp.ct_ids
            WHERE parent_table = 'schedule' AND sample_id = rec.schedule_id;
        END IF;
        IF rec.vehicle_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.vehicle_id FROM pg_temp.ct_ids
            WHERE parent_table = 'vehicle' AND sample_id = rec.vehicle_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.trip x WHERE x.schedule_id = rec.schedule_id AND x.service_date = rec.service_date AND x.scheduled_departure = rec.scheduled_departure;
            IF ROW(found_row.service_date, found_row.trip_status, found_row.scheduled_departure, found_row.scheduled_arrival, found_row.actual_departure, found_row.actual_arrival, found_row.passenger_count, found_row.schedule_id, found_row.vehicle_id) IS DISTINCT FROM ROW(rec.service_date, rec.trip_status, rec.scheduled_departure, rec.scheduled_arrival, rec.actual_departure, rec.actual_arrival, rec.passenger_count, rec.schedule_id, rec.vehicle_id) THEN
                RAISE EXCEPTION 'Existing trip record disagrees with the sample (key %). No changes committed.', ROW(rec.schedule_id, rec.service_date, rec.scheduled_departure);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.trip (service_date, trip_status, scheduled_departure, scheduled_arrival, actual_departure, actual_arrival, passenger_count, schedule_id, vehicle_id)
                VALUES (rec.service_date, rec.trip_status, rec.scheduled_departure, rec.scheduled_arrival, rec.actual_departure, rec.actual_arrival, rec.passenger_count, rec.schedule_id, rec.vehicle_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous trip sample key (%).', ROW(rec.schedule_id, rec.service_date, rec.scheduled_departure);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('trip', source_id, found_row.trip_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.trip;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'trip would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('trip', matches, additions, total_rows);
END $$;

-- feature_type
DO $$
DECLARE
    rec public.feature_type%ROWTYPE;
    found_row public.feature_type%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.feature_type, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Boarding ramp', 'Accessibility', 'VEHICLE'),
    (-2, 'Platform lighting', 'Safety', 'STOP'),
    (-3, 'Shelter', 'Comfort', 'STOP'),
    (-4, 'Information screen', 'Information', 'BOTH')
        ) AS v(feature_type_id, feature_name, category, applies_to)
    LOOP
        source_id := rec.feature_type_id;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.feature_type x WHERE x.feature_name = rec.feature_name;
            IF ROW(found_row.feature_name, found_row.category, found_row.applies_to) IS DISTINCT FROM ROW(rec.feature_name, rec.category, rec.applies_to) THEN
                RAISE EXCEPTION 'Existing feature_type record disagrees with the sample (key %). No changes committed.', ROW(rec.feature_name);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.feature_type (feature_name, category, applies_to)
                VALUES (rec.feature_name, rec.category, rec.applies_to) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous feature_type sample key (%).', ROW(rec.feature_name);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('feature_type', source_id, found_row.feature_type_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.feature_type;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'feature_type would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('feature_type', matches, additions, total_rows);
END $$;

-- vehicle_feature
DO $$
DECLARE
    rec public.vehicle_feature%ROWTYPE;
    found_row public.vehicle_feature%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.vehicle_feature, to_jsonb(v))).*
        FROM (VALUES
    (-10, -1),
    (-10, -4),
    (-20, -4)
        ) AS v(vehicle_id, feature_type_id)
    LOOP
        IF rec.vehicle_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.vehicle_id FROM pg_temp.ct_ids
            WHERE parent_table = 'vehicle' AND sample_id = rec.vehicle_id;
        END IF;
        IF rec.feature_type_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.feature_type_id FROM pg_temp.ct_ids
            WHERE parent_table = 'feature_type' AND sample_id = rec.feature_type_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.vehicle_feature x WHERE x.vehicle_id = rec.vehicle_id AND x.feature_type_id = rec.feature_type_id;
            IF ROW(found_row.vehicle_id, found_row.feature_type_id) IS DISTINCT FROM ROW(rec.vehicle_id, rec.feature_type_id) THEN
                RAISE EXCEPTION 'Existing vehicle_feature record disagrees with the sample (key %). No changes committed.', ROW(rec.vehicle_id, rec.feature_type_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.vehicle_feature (vehicle_id, feature_type_id)
                VALUES (rec.vehicle_id, rec.feature_type_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous vehicle_feature sample key (%).', ROW(rec.vehicle_id, rec.feature_type_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.vehicle_feature;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'vehicle_feature would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('vehicle_feature', matches, additions, total_rows);
END $$;

-- stop_feature
DO $$
DECLARE
    rec public.stop_feature%ROWTYPE;
    found_row public.stop_feature%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.stop_feature, to_jsonb(v))).*
        FROM (VALUES
    (-11, -2, 1, 'Good', '2026-11-18'),
    (-12, -2, 1, 'Fair', '2026-11-18'),
    (-13, -3, 1, 'Poor', '2026-11-18'),
    (-14, -3, 1, 'Critical', '2026-11-18'),
    (-15, -4, 1, NULL, '2026-11-18')
        ) AS v(stop_id, feature_type_id, quantity, feature_condition, last_updated)
    LOOP
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        IF rec.feature_type_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.feature_type_id FROM pg_temp.ct_ids
            WHERE parent_table = 'feature_type' AND sample_id = rec.feature_type_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.stop_feature x WHERE x.stop_id = rec.stop_id AND x.feature_type_id = rec.feature_type_id;
            IF ROW(found_row.stop_id, found_row.feature_type_id, found_row.quantity, found_row.feature_condition, found_row.last_updated) IS DISTINCT FROM ROW(rec.stop_id, rec.feature_type_id, rec.quantity, rec.feature_condition, rec.last_updated) THEN
                RAISE EXCEPTION 'Existing stop_feature record disagrees with the sample (key %). No changes committed.', ROW(rec.stop_id, rec.feature_type_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.stop_feature (stop_id, feature_type_id, quantity, feature_condition, last_updated)
                VALUES (rec.stop_id, rec.feature_type_id, rec.quantity, rec.feature_condition, rec.last_updated) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous stop_feature sample key (%).', ROW(rec.stop_id, rec.feature_type_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.stop_feature;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'stop_feature would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('stop_feature', matches, additions, total_rows);
END $$;

-- incident_report
DO $$
DECLARE
    rec public.incident_report%ROWTYPE;
    found_row public.incident_report%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.incident_report, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Safety', '2026-11-17', 'Platform lamp flickered.', 'Resolved', -5, -11, NULL, NULL),
    (-2, 'Delay', '2026-11-17', 'Late arrival reported.', 'Submitted', -6, NULL, -10, NULL),
    (-3, 'Accessibility', '2026-11-17', 'Boarding assistance requested.', 'Under Review', -7, NULL, NULL, -1),
    (-4, 'Damage', '2026-11-17', 'Damaged sign observed at stop.', 'Under Review', -5, -12, -12, NULL),
    (-5, 'Cleanliness', '2026-11-17', 'Litter around waiting area.', 'Submitted', -6, -13, NULL, -1),
    (-6, 'Crowding', '2026-11-17', 'Crowded carriage reported.', 'Submitted', -7, NULL, -20, NULL),
    (-7, 'Other', '2026-11-17', 'Duplicate information request.', 'Rejected', -5, -14, NULL, NULL)
        ) AS v(incident_id, incident_category, reported_at, description, report_status, rider_id, stop_id, trip_id, route_id)
    LOOP
        source_id := rec.incident_id;
        IF rec.rider_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.rider_id FROM pg_temp.ct_ids
            WHERE parent_table = 'rider' AND sample_id = rec.rider_id;
        END IF;
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        IF rec.trip_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.trip_id FROM pg_temp.ct_ids
            WHERE parent_table = 'trip' AND sample_id = rec.trip_id;
        END IF;
        IF rec.route_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.route_id FROM pg_temp.ct_ids
            WHERE parent_table = 'route' AND sample_id = rec.route_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.incident_report x WHERE x.rider_id = rec.rider_id AND x.reported_at = rec.reported_at AND x.description = rec.description;
            IF ROW(found_row.incident_category, found_row.reported_at, found_row.description, found_row.report_status, found_row.rider_id, found_row.stop_id, found_row.trip_id, found_row.route_id) IS DISTINCT FROM ROW(rec.incident_category, rec.reported_at, rec.description, rec.report_status, rec.rider_id, rec.stop_id, rec.trip_id, rec.route_id) THEN
                RAISE EXCEPTION 'Existing incident_report record disagrees with the sample (key %). No changes committed.', ROW(rec.rider_id, rec.reported_at, rec.description);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.incident_report (incident_category, reported_at, description, report_status, rider_id, stop_id, trip_id, route_id)
                VALUES (rec.incident_category, rec.reported_at, rec.description, rec.report_status, rec.rider_id, rec.stop_id, rec.trip_id, rec.route_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous incident_report sample key (%).', ROW(rec.rider_id, rec.reported_at, rec.description);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('incident_report', source_id, found_row.incident_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.incident_report;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'incident_report would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('incident_report', matches, additions, total_rows);
END $$;

-- inspection
DO $$
DECLARE
    rec public.inspection%ROWTYPE;
    found_row public.inspection%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.inspection, to_jsonb(v))).*
        FROM (VALUES
    (-1, '2026-11-18', 'Incident Response', 'Fair', -3, -11),
    (-2, '2026-11-18', 'Routine', 'Good', -3, -12),
    (-3, '2026-11-18', 'Follow-up', 'Poor', -3, -11),
    (-4, '2026-11-18', 'Accessibility Audit', 'Critical', -3, -14)
        ) AS v(inspection_id, inspection_date, inspection_type, overall_condition, inspector_id, stop_id)
    LOOP
        source_id := rec.inspection_id;
        IF rec.inspector_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.inspector_id FROM pg_temp.ct_ids
            WHERE parent_table = 'inspector' AND sample_id = rec.inspector_id;
        END IF;
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.inspection x WHERE x.inspector_id = rec.inspector_id AND x.stop_id = rec.stop_id AND x.inspection_date = rec.inspection_date AND x.inspection_type = rec.inspection_type;
            IF ROW(found_row.inspection_date, found_row.inspection_type, found_row.overall_condition, found_row.inspector_id, found_row.stop_id) IS DISTINCT FROM ROW(rec.inspection_date, rec.inspection_type, rec.overall_condition, rec.inspector_id, rec.stop_id) THEN
                RAISE EXCEPTION 'Existing inspection record disagrees with the sample (key %). No changes committed.', ROW(rec.inspector_id, rec.stop_id, rec.inspection_date, rec.inspection_type);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.inspection (inspection_date, inspection_type, overall_condition, inspector_id, stop_id)
                VALUES (rec.inspection_date, rec.inspection_type, rec.overall_condition, rec.inspector_id, rec.stop_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous inspection sample key (%).', ROW(rec.inspector_id, rec.stop_id, rec.inspection_date, rec.inspection_type);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('inspection', source_id, found_row.inspection_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.inspection;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'inspection would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('inspection', matches, additions, total_rows);
END $$;

-- inspection_incident
DO $$
DECLARE
    rec public.inspection_incident%ROWTYPE;
    found_row public.inspection_incident%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.inspection_incident, to_jsonb(v))).*
        FROM (VALUES
    (-1, -1),
    (-3, -1),
    (-2, -4)
        ) AS v(inspection_id, incident_id)
    LOOP
        IF rec.inspection_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.inspection_id FROM pg_temp.ct_ids
            WHERE parent_table = 'inspection' AND sample_id = rec.inspection_id;
        END IF;
        IF rec.incident_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.incident_id FROM pg_temp.ct_ids
            WHERE parent_table = 'incident_report' AND sample_id = rec.incident_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.inspection_incident x WHERE x.inspection_id = rec.inspection_id AND x.incident_id = rec.incident_id;
            IF ROW(found_row.inspection_id, found_row.incident_id) IS DISTINCT FROM ROW(rec.inspection_id, rec.incident_id) THEN
                RAISE EXCEPTION 'Existing inspection_incident record disagrees with the sample (key %). No changes committed.', ROW(rec.inspection_id, rec.incident_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.inspection_incident (inspection_id, incident_id)
                VALUES (rec.inspection_id, rec.incident_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous inspection_incident sample key (%).', ROW(rec.inspection_id, rec.incident_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.inspection_incident;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'inspection_incident would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('inspection_incident', matches, additions, total_rows);
END $$;

-- inspection_note
DO $$
DECLARE
    rec public.inspection_note%ROWTYPE;
    found_row public.inspection_note%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.inspection_note, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Lamp failed during testing.'),
    (-1, 'Checked the adjacent fixture.'),
    (-3, 'Repeat visit after repair.')
        ) AS v(inspection_id, note)
    LOOP
        IF rec.inspection_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.inspection_id FROM pg_temp.ct_ids
            WHERE parent_table = 'inspection' AND sample_id = rec.inspection_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.inspection_note x WHERE x.inspection_id = rec.inspection_id AND x.note = rec.note;
            IF ROW(found_row.inspection_id, found_row.note) IS DISTINCT FROM ROW(rec.inspection_id, rec.note) THEN
                RAISE EXCEPTION 'Existing inspection_note record disagrees with the sample (key %). No changes committed.', ROW(rec.inspection_id, rec.note);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.inspection_note (inspection_id, note)
                VALUES (rec.inspection_id, rec.note) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous inspection_note sample key (%).', ROW(rec.inspection_id, rec.note);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.inspection_note;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'inspection_note would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('inspection_note', matches, additions, total_rows);
END $$;

-- maintenance_order
DO $$
DECLARE
    rec public.maintenance_order%ROWTYPE;
    found_row public.maintenance_order%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.maintenance_order, to_jsonb(v))).*
        FROM (VALUES
    (-1, '2026-11-18', 'Replace faulty lamp.', 'High', 'Completed', '2026-11-19', -11, NULL, -4),
    (-2, '2026-11-18', 'Inspect ramp.', 'Urgent', 'In Progress', NULL, NULL, -10, -4),
    (-3, '2026-11-18', 'Assess shelter.', 'Medium', 'Open', NULL, -14, NULL, -4),
    (-4, '2026-11-18', 'Duplicate equipment request.', 'Low', 'Cancelled', NULL, NULL, -20, -4)
        ) AS v(order_id, order_date, description, priority, order_status, date_completed, stop_id, vehicle_id, maintenance_worker_id)
    LOOP
        source_id := rec.order_id;
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        IF rec.vehicle_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.vehicle_id FROM pg_temp.ct_ids
            WHERE parent_table = 'vehicle' AND sample_id = rec.vehicle_id;
        END IF;
        IF rec.maintenance_worker_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.maintenance_worker_id FROM pg_temp.ct_ids
            WHERE parent_table = 'maintenance_worker' AND sample_id = rec.maintenance_worker_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.maintenance_order x WHERE x.maintenance_worker_id = rec.maintenance_worker_id AND x.order_date = rec.order_date AND x.description = rec.description;
            IF ROW(found_row.order_date, found_row.description, found_row.priority, found_row.order_status, found_row.date_completed, found_row.stop_id, found_row.vehicle_id, found_row.maintenance_worker_id) IS DISTINCT FROM ROW(rec.order_date, rec.description, rec.priority, rec.order_status, rec.date_completed, rec.stop_id, rec.vehicle_id, rec.maintenance_worker_id) THEN
                RAISE EXCEPTION 'Existing maintenance_order record disagrees with the sample (key %). No changes committed.', ROW(rec.maintenance_worker_id, rec.order_date, rec.description);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.maintenance_order (order_date, description, priority, order_status, date_completed, stop_id, vehicle_id, maintenance_worker_id)
                VALUES (rec.order_date, rec.description, rec.priority, rec.order_status, rec.date_completed, rec.stop_id, rec.vehicle_id, rec.maintenance_worker_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous maintenance_order sample key (%).', ROW(rec.maintenance_worker_id, rec.order_date, rec.description);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('maintenance_order', source_id, found_row.order_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.maintenance_order;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'maintenance_order would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('maintenance_order', matches, additions, total_rows);
END $$;

-- inspection_finding
DO $$
DECLARE
    rec public.inspection_finding%ROWTYPE;
    found_row public.inspection_finding%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.inspection_finding, to_jsonb(v))).*
        FROM (VALUES
    (-1, 1, 'Lamp failure.', 'High', 'Resolved', -2, -1),
    (-1, 2, 'Minor surface mark.', 'Low', 'Dismissed', NULL, NULL),
    (-4, 1, 'Shelter repair needed.', 'Critical', 'Open', -3, -3),
    (-3, 1, 'Review platform edge.', 'Medium', 'Open', NULL, NULL)
        ) AS v(inspection_id, finding_number, description, severity, finding_status, feature_type_id, order_id)
    LOOP
        IF rec.inspection_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.inspection_id FROM pg_temp.ct_ids
            WHERE parent_table = 'inspection' AND sample_id = rec.inspection_id;
        END IF;
        IF rec.feature_type_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.feature_type_id FROM pg_temp.ct_ids
            WHERE parent_table = 'feature_type' AND sample_id = rec.feature_type_id;
        END IF;
        IF rec.order_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.order_id FROM pg_temp.ct_ids
            WHERE parent_table = 'maintenance_order' AND sample_id = rec.order_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.inspection_finding x WHERE x.inspection_id = rec.inspection_id AND x.finding_number = rec.finding_number;
            IF ROW(found_row.inspection_id, found_row.finding_number, found_row.description, found_row.severity, found_row.finding_status, found_row.feature_type_id, found_row.order_id) IS DISTINCT FROM ROW(rec.inspection_id, rec.finding_number, rec.description, rec.severity, rec.finding_status, rec.feature_type_id, rec.order_id) THEN
                RAISE EXCEPTION 'Existing inspection_finding record disagrees with the sample (key %). No changes committed.', ROW(rec.inspection_id, rec.finding_number);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.inspection_finding (inspection_id, finding_number, description, severity, finding_status, feature_type_id, order_id)
                VALUES (rec.inspection_id, rec.finding_number, rec.description, rec.severity, rec.finding_status, rec.feature_type_id, rec.order_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous inspection_finding sample key (%).', ROW(rec.inspection_id, rec.finding_number);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.inspection_finding;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'inspection_finding would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('inspection_finding', matches, additions, total_rows);
END $$;

-- planning_proposal
DO $$
DECLARE
    rec public.planning_proposal%ROWTYPE;
    found_row public.planning_proposal%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.planning_proposal, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Demo Stop Upgrade', 'Stop Upgrade', '2026-11-02', 'Approved', -1),
    (-2, 'Demo Frequency Change', 'Frequency Change', '2026-11-02', 'Under Evaluation', -1),
    (-3, 'Demo New Stop', 'New Stop', '2026-11-02', 'Rejected', -1),
    (-4, 'Demo New Route', 'New Route', '2026-11-02', 'Draft', -1),
    (-5, 'Demo Route Change', 'Route Change', '2026-11-02', 'Submitted', -1),
    (-6, 'Demo Accessibility Upgrade', 'Accessibility Upgrade', '2026-11-02', 'Approved', -1)
        ) AS v(proposal_id, title, proposal_type, proposed_date, proposal_status, planner_id)
    LOOP
        source_id := rec.proposal_id;
        IF rec.planner_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.planner_id FROM pg_temp.ct_ids
            WHERE parent_table = 'planner' AND sample_id = rec.planner_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.planning_proposal x WHERE x.planner_id = rec.planner_id AND x.proposed_date = rec.proposed_date AND x.title = rec.title;
            IF ROW(found_row.title, found_row.proposal_type, found_row.proposed_date, found_row.proposal_status, found_row.planner_id) IS DISTINCT FROM ROW(rec.title, rec.proposal_type, rec.proposed_date, rec.proposal_status, rec.planner_id) THEN
                RAISE EXCEPTION 'Existing planning_proposal record disagrees with the sample (key %). No changes committed.', ROW(rec.planner_id, rec.proposed_date, rec.title);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.planning_proposal (title, proposal_type, proposed_date, proposal_status, planner_id)
                VALUES (rec.title, rec.proposal_type, rec.proposed_date, rec.proposal_status, rec.planner_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous planning_proposal sample key (%).', ROW(rec.planner_id, rec.proposed_date, rec.title);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('planning_proposal', source_id, found_row.proposal_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.planning_proposal;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'planning_proposal would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('planning_proposal', matches, additions, total_rows);
END $$;

-- evaluation
DO $$
DECLARE
    rec public.evaluation%ROWTYPE;
    found_row public.evaluation%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.evaluation, to_jsonb(v))).*
        FROM (VALUES
    (-1, '2026-11-10', 77, 10000, 'Recommended', -1, -2),
    (-2, '2026-11-10', 59, 20000, 'Recommended with Changes', -2, -2),
    (-3, '2026-11-10', 41, 30000, 'Not Recommended', -3, -2)
        ) AS v(evaluation_id, evaluation_date, accessibility_score, estimated_cost, evaluation_result, proposal_id, planner_id)
    LOOP
        source_id := rec.evaluation_id;
        IF rec.proposal_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.proposal_id FROM pg_temp.ct_ids
            WHERE parent_table = 'planning_proposal' AND sample_id = rec.proposal_id;
        END IF;
        IF rec.planner_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.planner_id FROM pg_temp.ct_ids
            WHERE parent_table = 'planner' AND sample_id = rec.planner_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.evaluation x WHERE x.proposal_id = rec.proposal_id AND x.planner_id = rec.planner_id AND x.evaluation_date = rec.evaluation_date;
            IF ROW(found_row.evaluation_date, found_row.accessibility_score, found_row.estimated_cost, found_row.evaluation_result, found_row.proposal_id, found_row.planner_id) IS DISTINCT FROM ROW(rec.evaluation_date, rec.accessibility_score, rec.estimated_cost, rec.evaluation_result, rec.proposal_id, rec.planner_id) THEN
                RAISE EXCEPTION 'Existing evaluation record disagrees with the sample (key %). No changes committed.', ROW(rec.proposal_id, rec.planner_id, rec.evaluation_date);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.evaluation (evaluation_date, accessibility_score, estimated_cost, evaluation_result, proposal_id, planner_id)
                VALUES (rec.evaluation_date, rec.accessibility_score, rec.estimated_cost, rec.evaluation_result, rec.proposal_id, rec.planner_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous evaluation sample key (%).', ROW(rec.proposal_id, rec.planner_id, rec.evaluation_date);
        END;
        INSERT INTO pg_temp.ct_ids VALUES ('evaluation', source_id, found_row.evaluation_id);
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.evaluation;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'evaluation would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('evaluation', matches, additions, total_rows);
END $$;

-- evaluation_comment
DO $$
DECLARE
    rec public.evaluation_comment%ROWTYPE;
    found_row public.evaluation_comment%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.evaluation_comment, to_jsonb(v))).*
        FROM (VALUES
    (-1, 'Keep the boarding area clear.'),
    (-2, 'Revise peak-hour intervals.'),
    (-3, 'Access benefit is insufficient.')
        ) AS v(evaluation_id, comment_text)
    LOOP
        IF rec.evaluation_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.evaluation_id FROM pg_temp.ct_ids
            WHERE parent_table = 'evaluation' AND sample_id = rec.evaluation_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.evaluation_comment x WHERE x.evaluation_id = rec.evaluation_id AND x.comment_text = rec.comment_text;
            IF ROW(found_row.evaluation_id, found_row.comment_text) IS DISTINCT FROM ROW(rec.evaluation_id, rec.comment_text) THEN
                RAISE EXCEPTION 'Existing evaluation_comment record disagrees with the sample (key %). No changes committed.', ROW(rec.evaluation_id, rec.comment_text);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.evaluation_comment (evaluation_id, comment_text)
                VALUES (rec.evaluation_id, rec.comment_text) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous evaluation_comment sample key (%).', ROW(rec.evaluation_id, rec.comment_text);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.evaluation_comment;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'evaluation_comment would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('evaluation_comment', matches, additions, total_rows);
END $$;

-- proposal_community
DO $$
DECLARE
    rec public.proposal_community%ROWTYPE;
    found_row public.proposal_community%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.proposal_community, to_jsonb(v))).*
        FROM (VALUES
    (-1, -1),
    (-2, -2),
    (-3, -1),
    (-4, -2),
    (-5, -1),
    (-6, -2)
        ) AS v(proposal_id, community_id)
    LOOP
        IF rec.proposal_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.proposal_id FROM pg_temp.ct_ids
            WHERE parent_table = 'planning_proposal' AND sample_id = rec.proposal_id;
        END IF;
        IF rec.community_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.community_id FROM pg_temp.ct_ids
            WHERE parent_table = 'community' AND sample_id = rec.community_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.proposal_community x WHERE x.proposal_id = rec.proposal_id AND x.community_id = rec.community_id;
            IF ROW(found_row.proposal_id, found_row.community_id) IS DISTINCT FROM ROW(rec.proposal_id, rec.community_id) THEN
                RAISE EXCEPTION 'Existing proposal_community record disagrees with the sample (key %). No changes committed.', ROW(rec.proposal_id, rec.community_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.proposal_community (proposal_id, community_id)
                VALUES (rec.proposal_id, rec.community_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous proposal_community sample key (%).', ROW(rec.proposal_id, rec.community_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.proposal_community;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'proposal_community would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('proposal_community', matches, additions, total_rows);
END $$;

-- proposal_route
DO $$
DECLARE
    rec public.proposal_route%ROWTYPE;
    found_row public.proposal_route%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.proposal_route, to_jsonb(v))).*
        FROM (VALUES
    (-1, -1),
    (-2, -2),
    (-3, -1),
    (-4, -2),
    (-5, -1),
    (-6, -2),
    (-1, -2)
        ) AS v(proposal_id, route_id)
    LOOP
        IF rec.proposal_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.proposal_id FROM pg_temp.ct_ids
            WHERE parent_table = 'planning_proposal' AND sample_id = rec.proposal_id;
        END IF;
        IF rec.route_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.route_id FROM pg_temp.ct_ids
            WHERE parent_table = 'route' AND sample_id = rec.route_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.proposal_route x WHERE x.proposal_id = rec.proposal_id AND x.route_id = rec.route_id;
            IF ROW(found_row.proposal_id, found_row.route_id) IS DISTINCT FROM ROW(rec.proposal_id, rec.route_id) THEN
                RAISE EXCEPTION 'Existing proposal_route record disagrees with the sample (key %). No changes committed.', ROW(rec.proposal_id, rec.route_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.proposal_route (proposal_id, route_id)
                VALUES (rec.proposal_id, rec.route_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous proposal_route sample key (%).', ROW(rec.proposal_id, rec.route_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.proposal_route;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'proposal_route would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('proposal_route', matches, additions, total_rows);
END $$;

-- proposal_stop
DO $$
DECLARE
    rec public.proposal_stop%ROWTYPE;
    found_row public.proposal_stop%ROWTYPE;
    source_id int;
    matches int := 0;
    additions int := 0;
    total_rows int;
BEGIN
    FOR rec IN SELECT (jsonb_populate_record(NULL::public.proposal_stop, to_jsonb(v))).*
        FROM (VALUES
    (-1, -11),
    (-2, -21),
    (-3, -11),
    (-4, -21),
    (-5, -11),
    (-6, -21)
        ) AS v(proposal_id, stop_id)
    LOOP
        IF rec.proposal_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.proposal_id FROM pg_temp.ct_ids
            WHERE parent_table = 'planning_proposal' AND sample_id = rec.proposal_id;
        END IF;
        IF rec.stop_id IS NOT NULL THEN
            SELECT database_id INTO STRICT rec.stop_id FROM pg_temp.ct_ids
            WHERE parent_table = 'stop' AND sample_id = rec.stop_id;
        END IF;
        BEGIN
            SELECT x.* INTO STRICT found_row FROM public.proposal_stop x WHERE x.proposal_id = rec.proposal_id AND x.stop_id = rec.stop_id;
            IF ROW(found_row.proposal_id, found_row.stop_id) IS DISTINCT FROM ROW(rec.proposal_id, rec.stop_id) THEN
                RAISE EXCEPTION 'Existing proposal_stop record disagrees with the sample (key %). No changes committed.', ROW(rec.proposal_id, rec.stop_id);
            END IF;
            matches := matches + 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                INSERT INTO public.proposal_stop (proposal_id, stop_id)
                VALUES (rec.proposal_id, rec.stop_id) RETURNING * INTO found_row;
                additions := additions + 1;
            WHEN TOO_MANY_ROWS THEN
                RAISE EXCEPTION 'Ambiguous proposal_stop sample key (%).', ROW(rec.proposal_id, rec.stop_id);
        END;
    END LOOP;
    SELECT count(*) INTO total_rows FROM public.proposal_stop;
    IF total_rows > 10 THEN
        RAISE EXCEPTION 'proposal_stop would contain % rows (limit 10). No changes committed.', total_rows;
    END IF;
    INSERT INTO pg_temp.ct_result VALUES ('proposal_stop', matches, additions, total_rows);
END $$;

SELECT * FROM pg_temp.ct_result ORDER BY table_name;

DO $reference$
BEGIN
    IF to_regclass('public.itpms_census_2019_sample') IS NULL THEN
        CREATE VIEW public.itpms_census_2019_sample AS
SELECT * FROM (VALUES
    ('BOWNESS', 2019, 11132, 5566, 5547, 19, 1747, 1049, 3758, 2949, 1629),
    ('CANYON MEADOWS', 2019, 7606, 3786, 3820, 0, 1152, 829, 2223, 2170, 1232),
    ('SHAWNEE SLOPES', 2019, 1906, 1022, 884, 0, 228, 156, 382, 520, 620),
    ('SHAWNESSY', 2019, 9354, 4648, 4686, 20, 1502, 1212, 2653, 2778, 1209),
    ('SOMERSET', 2019, 8522, 4299, 4214, 9, 1530, 1111, 2469, 2437, 975),
    ('SOUTHWOOD', 2019, 6227, 3113, 3114, 0, 994, 775, 1984, 1685, 789)
) AS published(community_name, census_year, population, female, male, other, age_0_14, age_15_24, age_25_44, age_45_64, age_65_plus);
        COMMENT ON VIEW public.itpms_census_2019_sample IS 'ITPMS classroom reference 0e89b91c5ad5a62d';
    ELSIF obj_description(to_regclass('public.itpms_census_2019_sample'), 'pg_class') IS DISTINCT FROM 'ITPMS classroom reference 0e89b91c5ad5a62d' THEN
        RAISE EXCEPTION 'Existing object itpms_census_2019_sample differs from this package. Import rolled back.';
    END IF;
END $reference$;

DO $reference$
BEGIN
    IF to_regclass('public.itpms_disability_2022_reference') IS NULL THEN
        CREATE VIEW public.itpms_disability_2022_reference AS
SELECT * FROM (VALUES
    ('Calgary', 2022, '15 and older', 24),
    ('Calgary', 2022, '15 to 64', 21)
) AS published(geography, survey_year, age_range, prevalence_percent);
        COMMENT ON VIEW public.itpms_disability_2022_reference IS 'ITPMS classroom reference 6c249ef2048aa10d';
    ELSIF obj_description(to_regclass('public.itpms_disability_2022_reference'), 'pg_class') IS DISTINCT FROM 'ITPMS classroom reference 6c249ef2048aa10d' THEN
        RAISE EXCEPTION 'Existing object itpms_disability_2022_reference differs from this package. Import rolled back.';
    END IF;
END $reference$;

COMMIT;
