---
name: etl-query
description: Use whenever a SQL or DAX query will return data - checking counts, profiling a source, reconciling source vs target, investigating a wrong number, or pulling records for a list of IDs. Writes a numbered, privacy-safe query for the user to run and records the result. Triggers - "write a query", "check the counts", "how many", "look up these IDs". (Kim-ETLstack)
---

# Numbered, privacy-safe queries

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/standards/QUERY_AND_WRITE.md` and `{{KIT_ROOT}}/standards/OUTPUT_PRIVACY.md`.

## Rules

- **You write; the user runs** (unless they have given you a read-only connection and an explicit go for this query). A `SELECT` prefix does not make a query safe to run.
- **Every query gets an ID** with an environment prefix: `S` for the source, `T` for the target database, `D` for DAX. Example: `T-2027-01-15-03`. A changed query gets a new ID.
- **Aggregates first.** If row-level output is needed, replace identifiers with `'#' + LOWER(LEFT(CONVERT(varchar(64), HASHBYTES('SHA2_256', CAST(<key> AS varchar(100))), 2), 10))` (T-SQL; see `standards/OUTPUT_PRIVACY.md` for MySQL and Python) and never return names, emails or phone numbers. The display token is never a join key.
- **One query per file**, ready to paste, with a header comment: ID, target, purpose, expected grain, expected result shape.
- **ID lists:** follow `templates/sql/paste_ids_template.sql`. The first result set validates the input (count, duplicates, invalid values) before any business data appears.
- **Cost:** no unbounded scans of large tables without the user's OK; add a date window.

## Step 1: Draft

Write `records/queries/<ID>.sql` (or `.dax`). State what result would confirm or refute the question.

## Step 2: Record the result

When the user pastes the result back, save `records/queries/<ID>_result.md`: run time, status, row count, the safe result or the error text. If the pasted result contains personal data, do not repeat it; ask the user to re-run the masked version.

## Step 3: Interpret

Separate what the result shows from what it suggests. The source query result beats documents, data dictionaries and old SQL. A mismatch between layers gets recorded in `DECISIONS.md` (or the open items list), not silently "fixed" downstream.
