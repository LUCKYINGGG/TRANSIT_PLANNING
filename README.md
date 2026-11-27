# Inclusive Transit Planning and Management System

ENSF 608 Database Project — Group 12

## Overview

The proposed system is an Inclusive Transit Planning and Management System for city transit planners, inspectors, transit staff, and riders. Planners use the system to identify communities with limited public-transit access, compare community population characteristics with available service, and create proposals for new or improved routes, stops, and transit infrastructure. Transit staff and inspectors manage routes, stops, schedules, vehicles, inspections, maintenance activities, and service conditions. Riders are be able to view transit information and submit safety, accessibility, maintenance, or service reports.
The system operationalizes target 11.2 through indicator 11.2.1: the proportion of the population with convenient access to public transport by sex, age, and persons with disabilities. The UN Extended Report 2026 shows that access rose only from 51.5% to 60.4% between 2020 and 2025, and that low-capacity modes provide 78% of it.

## Planned Features

- **Transit planning:** Compare community population characteristics with available service and propose new or improved routes, stops, and transit infrastructure.
- **Service management:** Manage routes, stops, schedules, trips, vehicles, and service conditions.
- **Safety and maintenance:** Record inspections, findings, stop features, and maintenance orders.
- **Rider reporting:** Allow riders to view transit information and submit safety, accessibility, maintenance, or service reports.
- **Evaluation:** Assess planning proposals and transit-access improvements.

## Database Scope

The database will manage five main categories of information:

- Transit network: transport modes, operators, routes, stops, schedules, and trips.
- Community and population: communities and population groups by characteristics such as age, sex, and differently abled status.
- Management: service status, route schedules, trips, and route service information.
- Safety and maintenance: stop features, inspections, inspection findings, rider incident reports, and maintenance orders.
- Planning and evaluation: proposals for transit improvements and evaluations of completed or proposed changes.

## Team Responsibilities

| Role                          | Team member(s)                                         | Reviewer(s)                                  |
| ----------------------------- | ------------------------------------------------------ | -------------------------------------------- |
| Conceptual database modelling | Fernando Javier Rios Lucia, Tirth Shaileshkumar Parmar | Yug Dipakkumar Patel                         |
| Logical database modelling    | Yug Dipakkumar Patel, Tirth Shaileshkumar Parmar       | Fernando Javier Rios Lucia                   |
| Database implementation       | Gautam Patel, Yug Dipakkumar Patel, Ying Tao           | Tirth Shaileshkumar Parmar                   |
| Data population               | Tirth Shaileshkumar Parmar, Yug Dipakkumar Patel       | Ying Tao                                     |
| Query development             | Gautam Patel, Ying Tao                                 | Tirth Shaileshkumar Parmar                   |
| Normalization                 | Gautam Patel, Ying Tao, Yug Dipakkumar Patel           | Fernando Javier Rios Lucia                   |
| Database testing              | Fernando Javier Rios Lucia, Tirth Shaileshkumar Parmar | Gautam Patel, Yug Dipakkumar Patel, Ying Tao |
| Documentation                 | All team members                                       | N/A                                          |
| Project management            | All team members                                       | N/A                                          |

## Repository structure

| Folder                     | Contents                                                                            |
| -------------------------- | ----------------------------------------------------------------------------------- |
| `docs/`                    | Proposal, ER diagram, logical model, normalization report, final presentation       |
| `src/database/schema/`     | Create the database and the baseline schema (34 tables, version 1)                  |
| `src/database/migrations/` | Numbered changes after the baseline with their undo files                           |
| `src/database/seed/`       | Seed data from Calgary and business rules checks                                    |
| `src/database/queries/`    | Queries Q01–Q18, the INSERT/UPDATE/DELETE demo, and the document with their outputs |
| `src/scripts/`             | build_calgary_seed.py                                                               |
| `data/calgary_open_data/`  | Data used by the seed script                                                        |
| `tests/`                   | Constraint tests and their results                                                  |

## How to build the database

Requirements: PostgreSQL 18, the PostGIS extension and pgAdmin 4.

1. Create an empty database named `neondb` (`schema/00_create_database.sql`, or in pgAdmin). The scripts check this name.
2. Run `schema/baseline_from_sqlserver.sql` (version 1).
3. Run `migrations/V002` to the last version in number order.
4. Run `seed/01_...` to `seed/07_...` in order, then `seed/99_check_seed.sql`. Every row must say `ok = true`.
5. Enable PostGIS (needed by Q01 and Q02 only) `CREATE EXTENSION IF NOT EXISTS postgis;`.
6. Run any file in `queries/`.

## Known limitations

1. **The `stop` table has no attribute that says whether a stop exists or is only planned.**
   Unlike `route`, which has `route_status` (Planned, Active, ...), every row in `stop` is treated as an existing stop.
   Example: stop `7190` (stop_id 837, EB Symons Valley PY @ Evanspark BV NW) appears in `proposal_stop` for proposal 3 (New Route) and proposal 4 (Accessibility Upgrade). It is an existing stop served by route 115, but nothing in `stop` says so, so it can be mistaken for a proposed stop.
   Impact: a planned stop cannot be stored, so a `New Stop` proposal can only be linked to an existing nearby stop, and the planned stop's location is not recorded.
   Future work: add a `stop_status` attribute (for example Active / Planned), as `route` already has with `route_status`.
