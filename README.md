# Calgary transit data population | ENSF 608 Group 12

## Admin handoff

Run the entire 01_populate.sql on the team's PostgreSQL V004 application schema. Then run 02_verify.sql. On empty tables expect 158 added rows across 34 tables. On populated tables, the script matches existing keys and supplied values, resolves their database IDs for child records, and inserts missing records. The output shows matched, added, and total rows per table. Verification checks every sample record and writes only to temporary tables. A successful rerun reports zero additions.

If any table would exceed ten total records, an existing key has conflicting data, or multiple records match a key, the transaction fails. Existing application rows are preserved. If the SQL editor leaves a failed transaction open, run ROLLBACK before the next command. To keep the ten-row cap when incompatible rows already exist, use a separate project database with the V004 schema and empty application tables. The script makes no schema migrations.

## Census and disability references

Two persistent SQL views make published figures available alongside the original 34 application tables. The admin needs permission to create views in public. A previous version of the seed is supported. The final package reuses its 158 application rows and adds the views. Start with 01_populate.sql, then run 02_verify.sql. The two files are self-contained.

* itpms_census_2019_sample returns six rows, one per selected community. It contains the published population and gender totals plus five age bands built by summing adjacent source bands. In each row the five age totals sum to the population, as do the three gender totals. The final verification query joins the six 2019 figures to stop locations in the 2026 sample. These years represent different snapshots.
* itpms_disability_2022_reference returns two overlapping Calgary-wide survey rates. Each rate uses its own age denominator. They should not be added or applied as measured community counts. The existing demographic table uses explicitly fictional counts for demo queries involving age, sex and disability together.

Sources: City of Calgary, *2019 Civic Census Results*, “Age Distribution by Community” and “Gender Distribution by Community,” supplied in 2019-censusresultsbook.pdf. https://www.calgary.ca/content/dam/www/ca/city-clerks/documents/election-and-information-services/census2019/2019-censusresultsbook.pdf

City of Calgary, *Disability Population Profile 2022*, based on the Canadian Survey on Disability. https://www.calgary.ca/content/dam/www/csps/cns/documents/Disability-Population-Profile-2022.pdf

## What comes from Calgary

The supplied CT_GTFS.zip provides the operator name and telephone, both route numbers and full names, ten stop codes/names/coordinates and their source sequence numbers. For Monday November 16, 2026, we applied the calendar and exceptions, selected direction 0 and the most frequent ordered pattern for each route, then took its first five stops. The six trip times below are full-trip scheduled endpoints. Each schedule describes a three-departure window with equal spacing; its frequency is minutes between departures. Other service that day is outside this sample. Stop types and capacity classes are project mappings. Source: https://data.calgary.ca/d/npk7-z3bj

Community names and boundaries come from City of Calgary Community Districts. Each stop point matched exactly one polygon. Area is in square metres from UTM zone 12N; the community coordinates are representative interior points. The links describe stop locations, not resident walking access. Source: https://services1.arcgis.com/AVP60cs0Q9PEA8rH/ArcGIS/rest/services/Community_Districts/FeatureServer/0

Provider contact email: https://www.calgarytransit.com/news/easier-to-reach-us.html . The provider street field holds its published mailing-address line (PO Box 2100 Station M) and the corresponding postal code: https://ab.211.ca/record/1139746/ . Calgary Open Data attribution: contains information licensed under the Open Government Licence – City of Calgary, https://data.calgary.ca/d/u45n-7awa .

| Route | GTFS trip ID | Headsign | Scheduled departure | Scheduled arrival | Demo status |
|---|---|---|---|---|---|
| 1 | 75675219 | FOREST LAWN | 06:07:00 | 07:30:00 | Completed |
| 1 | 75675228 | FOREST LAWN | 06:23:00 | 07:48:00 | Scheduled |
| 1 | 75675237 | FOREST LAWN | 06:39:00 | 08:04:00 | Completed |
| 201 | 73885953 | TUSCANY | 06:04:00 | 07:06:00 | Completed |
| 201 | 73885954 | TUSCANY | 06:09:00 | 07:11:00 | Cancelled |
| 201 | 73885955 | TUSCANY | 06:14:00 | 07:16:00 | In Progress |

## Fictional classroom records and combinations

All people, individual accessibility needs, counts in the application demographic table, vehicles, features and their assignment/condition, incident reports, inspections, repairs, proposals and evaluations are synthetic. Trip statuses, actual times, passengers and fleet assignments are also synthetic. Treat trip outcomes as a staged classroom scenario and the demographic cells as examples, not census totals. No credentials are required for the sample accounts.

Examples include every trip status and early/on-time/late completed trips. Riders have multiple recorded needs or no recorded need; two riders share the Wheelchair value. The sample covers all seven accessibility-need values, all age groups, sex and disability categories, all seven incident categories and all four report statuses. Incidents target stops, trips or routes, including stop-plus-trip and stop-plus-route cases. Findings can have an order or remain unassigned. Orders cover both target types, four priorities and four statuses. Proposals cover all six types, five statuses and three evaluation outcomes, including a draft without evaluation. Coverage is representative; exhaustive cross-products exceed the ten-row limit.

## Expected rows per table

| Table | Rows |
|---|---:|
| app_user | 7 |
| employee | 4 |
| rider | 3 |
| rider_accessibility_need | 8 |
| planner | 2 |
| inspector | 1 |
| maintenance_worker | 1 |
| community | 6 |
| demographic | 10 |
| transport_mode | 2 |
| postal_area | 1 |
| provider | 1 |
| route | 2 |
| stop | 10 |
| route_serves_stop | 10 |
| community_stop | 10 |
| schedule | 2 |
| vehicle | 4 |
| trip | 6 |
| feature_type | 4 |
| vehicle_feature | 3 |
| stop_feature | 5 |
| incident_report | 7 |
| inspection | 4 |
| inspection_incident | 3 |
| inspection_note | 3 |
| maintenance_order | 4 |
| inspection_finding | 4 |
| planning_proposal | 6 |
| evaluation | 3 |
| evaluation_comment | 3 |
| proposal_community | 6 |
| proposal_route | 7 |
| proposal_stop | 6 |
| **Total** | **158** |
