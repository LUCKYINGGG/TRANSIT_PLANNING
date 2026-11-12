# Database migrations

This folder holds every change made to the ITPMS database after the baseline.

The goal: any team member can see **who changed what, and when**, and anyone can rebuild the same database from the files in this repository.

## How it works

- `schema/baseline_from_sqlserver.sql` creates the 34 tables. It is version 1.
- Every later change is one numbered SQL file in this folder.
- Each file ends by adding one row to `meta.schema_history`, the log of applied changes.
- Running the baseline and then every file here, in number order, gives the same database as the cloud server (Neon).

## Rules

1. **No changes by hand.** Do not change the structure of the cloud database directly. Every change is a file in this folder.
2. **Claim your number.** Before writing, tell the team which version number you are taking, so two people never use the same one.
3. **Test locally first.** Run the file on your own PostgreSQL copy until it works without errors.
4. **Push before you apply.** The file must be on GitHub before it is run on the cloud server, so the script named in the log can always be found.
5. **Never edit an applied file.** Once a file has run on the cloud server it is frozen. To fix a mistake, write a new migration with the next number.
6. **One change per file.** Keep each migration small, so the log stays easy to read.

The log only records changes made through these files. A change made by hand leaves no row, and nobody else will know about it.

## File names

| File | Meaning |
|---|---|
| `V002_add_trip_delay_view.sql` | Version 2, applies the change |
| `U002_add_trip_delay_view.sql` | Undo file for version 2 (optional) |
| `TEMPLATE.sql` | Starting point for a new migration |

`V` or `U`, a three-digit version, one underscore, then a short name in lower_snake_case. The file name must match the `script` value written to the log exactly.

## Writing a migration

1. Find the next free version number on the cloud server:

   ```sql
   SELECT max(version) + 1 AS next_version FROM meta.schema_history;
   ```

2. Tell the team you are taking that number.
3. Copy `TEMPLATE.sql` and rename the copy, for example `V003_add_route_number_unique.sql`.
4. Fill in the header comment, your change, and the log row (see the table below).
5. Run it on your local copy and check that your row appears in `meta.schema_history`.
6. Push the file to GitHub.
7. Run the same file once on the cloud server and check the log again.

Every file is wrapped in `BEGIN;` and `COMMIT;`. If any statement fails, nothing is changed and no log row is written.

## The 10 columns of `meta.schema_history`

| Column | Filled by | What goes in |
|---|---|---|
| `installed_rank` | Automatic | Running number. Never include it. |
| `version` | You | The version number of the file. |
| `description` | You | One sentence saying what the file changes. |
| `type` | You | `'SQL'` for a change, `'UNDO'` for an undo file. `'BASELINE'` is used only by the baseline. |
| `script` | You | The exact file name. |
| `notes` | You (optional) | Why the change was made, or `NULL`. |
| `installed_by` | Automatic | The login that ran the file. |
| `installed_on` | Automatic | Date and time the file ran. |
| `execution_time_ms` | Formula | Copy the formula from `TEMPLATE.sql` unchanged. It measures the time since `BEGIN`. |
| `success` | You | Always `true`. A failed file is rolled back and writes no row. |

## Seeing what has changed

Run this on the cloud server to see every applied change, oldest first:

```sql
SELECT version, type, description, script, installed_by, installed_on
FROM meta.schema_history
ORDER BY installed_rank;
```

To read exactly what a change did, open the file named in the `script` column.

## Catching up your local copy

1. Run the query above on the cloud server and on your local copy.
2. Note which versions the cloud server has that your local copy does not.
3. Run those files on your local copy, in version order.

## Setting up a local copy

1. Create an empty database named `neondb` on your own PostgreSQL 18 server. The baseline checks the name and stops if it is different.
2. Run `schema/baseline_from_sqlserver.sql`.
3. Run every `V` file in this folder, in version order.

## Before running anything on the cloud server

- Check the connection shown in your query tab. It must be the cloud server, and the file must already have passed on your local copy.
- Never run `DROP`, `TRUNCATE` or `DELETE` statements on the cloud server outside a reviewed migration file.
