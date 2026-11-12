# Migrations

This folder has all the changes we make to the ITPMS database after the first setup (the baseline).

We are doing this so everyone in the team can check who changed what in the database and when. Also anyone can build the same database again just by running the files from this repo.

## How it works

- `schema/baseline_from_sqlserver.sql` creates the 34 tables. This is version 1.
- Any change after that is a new numbered SQL file in this folder.
- At the end of each file there is an INSERT that adds one row to `meta.schema_history`. That table is our log book.
- If you run the baseline and then all the files here in order, you get the same database as the one on Neon.

## Rules we follow

1. Don't change tables directly on Neon. Make a file here for it.
2. Before you start, tell the group which version number you are taking, so two people don't pick the same number.
3. Run your file on your local PostgreSQL first and fix it until there is no error.
4. Push the file to GitHub before you run it on Neon.
5. If a file was already run on Neon, don't edit it. Make a new file with the next number to fix it.
6. Keep one change in one file.

If someone changes the database by hand, there will be no row in the log and the rest of us won't know about it.

## File names

- `V002_add_trip_delay_view.sql` - version 2, makes the change
- `U002_add_trip_delay_view.sql` - undo for version 2 (optional)
- `TEMPLATE.sql` - copy this to start a new migration

Format is `V` (or `U` for undo), 3 digit version number, underscore, then a short name in small letters. The name in the `script` column of the log should be the same as the file name.

## Steps to add a migration

1. Check the next free version number on Neon:

   ```sql
   SELECT max(version) + 1 AS next_version FROM meta.schema_history;
   ```

2. Message the group that you are taking that number.
3. Copy `TEMPLATE.sql` and rename it, for example `V003_add_route_number_unique.sql`.
4. Fill the comment at the top, write your change, and fill the log row (columns are explained below).
5. Run it on your local database and check that your row is in `meta.schema_history`.
6. Push the file to GitHub.
7. Run the same file one time on Neon and check the log again.

Every file starts with `BEGIN;` and ends with `COMMIT;`. So if something fails in the middle, nothing is changed and no row is added to the log.

## Columns in meta.schema_history

There are 10 columns. Some are filled automatically and some we have to write.

| Column | Who fills it | What to put |
|---|---|---|
| `installed_rank` | auto | Running number, don't write it in the INSERT. |
| `version` | you | Version number of your file. |
| `description` | you | One line about what the file changes. |
| `type` | you | `'SQL'` for a normal change, `'UNDO'` for an undo file. `'BASELINE'` is only for the baseline. |
| `script` | you | The file name. |
| `notes` | you | Reason for the change, or `NULL` if nothing to add. |
| `installed_by` | auto | The login that ran the file. |
| `installed_on` | auto | Date and time when it ran. |
| `execution_time_ms` | formula | Keep the formula from `TEMPLATE.sql` as it is. It gives the time since `BEGIN`. |
| `success` | you | Always `true`. If the file fails it is rolled back, so there is no row anyway. |

## Check what has changed

Run this on Neon. It shows all the changes, oldest first:

```sql
SELECT version, type, description, script, installed_by, installed_on
FROM meta.schema_history
ORDER BY installed_rank;
```

If you want to see what a change actually did, open the file from the `script` column.

## Update your local database

1. Run the query above on Neon and on your local database.
2. See which versions are on Neon but not in your local one.
3. Run those files locally, in version order.

## Local setup

1. Create an empty database called `neondb` on your PostgreSQL 18. The baseline checks this name and stops if it is something else.
2. Run `schema/baseline_from_sqlserver.sql`.
3. Run all the `V` files from this folder in version order.

## Be careful on Neon

- Before you press run, look at which connection the query tab is using. Only run a file on Neon after it worked locally.
- Don't run `DROP`, `TRUNCATE` or `DELETE` on Neon unless it is inside a migration file that the team has checked.
