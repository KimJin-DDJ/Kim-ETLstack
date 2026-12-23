# Demo: helpdesk tickets (synthetic)

A small, invented example that uses the kit's SQL templates. All data here is synthetic.

**Question:** How many tickets do we resolve each month, per team, and how long does it take?

| Piece | File |
|---|---|
| Source table (operational DB) `dbo.tickets` | [`source_tickets.csv`](source_tickets.csv) |
| SharePoint Excel `category_mapping.xlsx` (sheet `mapping`) | [`source_category_mapping.csv`](source_category_mapping.csv) (save as .xlsx to try the SharePoint path) |
| Both files as SQL inserts | [`seed.sql`](seed.sql) |
| Stage 1 to 4 SQL | [`templates/sql/01`–`04`](../../templates/sql/) |
| Pipelines | [`templates/adf/pipeline/`](../../templates/adf/pipeline/) |
| Measures | [`templates/powerbi/measures_example.dax`](../../templates/powerbi/measures_example.dax) |
| Data dictionary example, with how to read a schema | [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md) |
| Release record example, with a snapshot | [`release-record-example.md`](release-record-example.md) |

## Try it without a source system or a data factory

You need one empty test database (Azure SQL Database, or SQL Server 2016 SP1 or later). Do not use a shared or production database.

1. From [`00_schemas_and_roles.sql`](../../templates/sql/00_schemas_and_roles.sql), run only the three `IF SCHEMA_ID …` lines. Skip the users and grants: they need a data factory and a Power BI group.
2. Run [`01`](../../templates/sql/01_stg_tables.sql), [`02`](../../templates/sql/02_clean_procs.sql), [`03`](../../templates/sql/03_core_model.sql) and [`04`](../../templates/sql/04_serve_views.sql), in that order, once.
3. Run [`seed.sql`](seed.sql). It loads the rows, runs Stage 2 and 3 for 2026-01-01 to 2026-03-01, and prints actual and expected counts. You can run it again.
4. Connect Power BI to `serve.fact_ticket` and `serve.dim_category` and add the measures: Tickets Created = 11, Tickets Resolved = 7.

If you run the ADF pipeline instead, set `window_end_utc` to `2026-03-01T00:00:00`. The template's default window is January only, which gives 7 rows, 6 tickets and 4 resolved.

The scripts have been checked for T-SQL syntax and traced by hand. They have not yet been run on a database engine; if a count differs from the expected one, please open an issue.

## Row counts to expect

| Stage | Object | Rows | Why it changes |
|---|---|---|---|
| Source | `source_tickets.csv` | 12 | |
| 1 Land | `stg.helpdesk_tickets` | 12 | Copied as-is |
| 2 Clean | `stg.tickets_clean` | 11 | `T-0003` has two versions; the latest stays |
| 3 Model | `core.fact_ticket` | 11 | One row per ticket. Nothing is dropped for a bad category |
| 4 Serve | `serve.fact_ticket` | 11 | Same rows, fewer columns |
| Power BI | `Tickets Resolved` | 7 | Eight have status `Resolved`; one has no resolved time |

## Follow three tickets from source to report

| Stage | `T-0003`: two versions | `T-0006`: no resolved time | `T-0011`: unmapped category |
|---|---|---|---|
| Source and 1 Land | Two rows: `sw`, `Open`, updated 01-07; and `SW`, `Resolved`, updated 01-09 | `HW`, `Resolved`, resolved time empty | `NET9`, `Open` |
| 2 Clean | One row: `SW`, `Resolved`. The latest `updated_at_utc` wins and codes are upper-cased | Unchanged; the empty time is NULL | Unchanged: `NET9` |
| 3 Model | `created_date` 2026-01-07, `resolution_hours` 49.50, `is_resolved` 1 | `resolution_hours` NULL, `is_resolved` 0 | `category_code` becomes `UNKNOWN`, `is_resolved` 0 |
| 4 Serve | Same values, without `requester_key` | Same | Joins to the `UNKNOWN` row of `serve.dim_category` |
| Power BI | Created and resolved once, in January, team Applications | Created, not resolved, team Field support | Created, team Unassigned |

Each rule has one home, so a question about a number leads to one file:

- Which version of a ticket wins: [`02_clean_procs.sql`](../../templates/sql/02_clean_procs.sql).
- What counts as resolved, and what happens to an unmapped code: [`03_core_model.sql`](../../templates/sql/03_core_model.sql).
