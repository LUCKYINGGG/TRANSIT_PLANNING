-- Question 3 proposal

--Exploring tables
select feature_type_id, feature_name, category, applies_to
from feature_type
order by category, feature_name

--Total count by substracting the total with shelter from the total without
SELECT count(DISTINCT sf.stop_id) AS stops_with_shelter
FROM stop_feature sf
JOIN feature_type ft ON ft.feature_type_id = sf.feature_type_id
WHERE ft.feature_name = 'Heated Shelter';

SELECT count(*) FROM stop;

--the previous script results in 1029 = 1184 - 155

-- Stops without Shelter
SELECT s.stop_id, s.stop_code, s.stop_name
FROM stop s
LEFT JOIN stop_feature sf ON sf.stop_id = s.stop_id AND sf.feature_type_id = 9
WHERE sf.feature_type_id IS NULL
LIMIT 5;

-- Stops without lighting
SELECT s.stop_id, s.stop_code, s.stop_name
FROM stop s
LEFT JOIN stop_feature sf ON sf.stop_id = s.stop_id AND sf.feature_type_id = 14
WHERE sf.feature_type_id IS NULL
LIMIT 5;

-- Stops without Accessibility feature
SELECT s.stop_id, s.stop_code, s.stop_name
FROM stop s
LEFT JOIN stop_feature sf ON sf.stop_id = s.stop_id AND (sf.feature_type_id > 0 AND sf.feature_type_id < 9 )
WHERE sf.feature_type_id IS NULL
LIMIT 5;
