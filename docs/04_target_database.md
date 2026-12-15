# 04 Target database

## Create (Azure SQL Database)
Portal → **SQL databases → Create**. Choose **Serverless** compute, a small max vCore, and auto-pause. Authentication: **Microsoft Entra-only**, with you or a group as admin. Pick backup redundancy per your organization's rules.

## Schemas and access
Run [`templates/sql/00_schemas_and_roles.sql`](../templates/sql/00_schemas_and_roles.sql) as an approved write package (see [standards/QUERY_AND_WRITE.md](../standards/QUERY_AND_WRITE.md)).

| Schema | Holds | Who writes | Who reads |
|---|---|---|---|
| `stg` | Landed and cleaned copies | Factory identity | Factory, engineers |
| `core` | Shared facts and dimensions | Factory identity (via procedures) | Engineers, `serve` views |
| `serve` | Thin views for reports | Engineers via approved DDL | Power BI, analysts |

## Build the objects
Design first with `/etl-model`, then commit one SQL file per object under `sql/`, numbered in run order:

| File | Template |
|---|---|
| `01_stg_*.sql` | [`01_stg_tables.sql`](../templates/sql/01_stg_tables.sql) |
| `02_clean_*.sql` | [`02_clean_procs.sql`](../templates/sql/02_clean_procs.sql) |
| `03_core_*.sql` | [`03_core_model.sql`](../templates/sql/03_core_model.sql) |
| `04_serve_*.sql` | [`04_serve_views.sql`](../templates/sql/04_serve_views.sql) |

Every object file starts with a comment stating its grain, key and writer. Running any of them is a database write: one frozen package, one approval.

## Checks you will reuse
[`checks_inventory_and_reconcile.sql`](../templates/sql/checks_inventory_and_reconcile.sql): object inventory, column list, grain check, stage-by-stage reconciliation. For questions about specific records, use [`paste_ids_template.sql`](../templates/sql/paste_ids_template.sql).
