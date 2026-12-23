---
name: etl-model
description: Use when deciding which SQL tables or views to create or change in the target database - staging tables, shared facts and dimensions, serving views - or when a view is slow. Applies reuse, then upgrade, then create; one grain and one writer per table. Triggers - "design the tables", "new fact table", "the view is slow", "add a column for the dashboard". (Kim-ETLstack)
---

# Design the data model

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/standards/SERVING_MODEL_DESIGN.md` and `{{KIT_ROOT}}/ARCHITECTURE.md`.

## Step 1: State the grain

For each thing the report counts, write one line: "one row per <entity> per <event/date>", the unique key, the date that assigns it to a period, and the source it comes from. If the user cannot answer, stop and ask; do not guess from column names.

## Step 2: Inventory what exists

List current objects in `stg`, `core` and `serve` (from the repo's `sql/` folder, or a metadata query the user runs: `/etl-query`). For each, note its grain, key and writer (which pipeline or procedure loads it).

## Step 3: Decide (write the reasoning down)

For each need, in this order:

1. **Reuse:** an existing object already has this grain and the fields.
2. **Upgrade:** an existing object has the grain but lacks a column or key; add it there, loaded by the same writer.
3. **Create:** only for a grain nothing has. Shared, neutral name (`core.fact_<event>`, `core.dim_<entity>`), no personal suffix.

Slow view? Find the slow step first. Per-row attributes go onto the existing fact during the load; member attributes go into the dimension; aggregates and rates become Power BI measures; thin views stay. Never materialize a view's output into a second table at the same grain.

## Step 4: Draft SQL

Use `{{KIT_ROOT}}/templates/sql/` in order (`00_schemas_and_roles` … `04_serve_views`). One file per object. Include grain and key comments at the top of each file, and a uniqueness check query.

## Step 5: Package for approval

Write a change package from `{{KIT_ROOT}}/templates/records/change-package.md`: objects checked for reuse, decision, exact SQL, expected row counts, rollback. Running DDL needs the user's explicit go for that exact package (see `standards/QUERY_AND_WRITE.md`).

## Done means

- Every new or changed object has grain, key, writer and consumers written down.
- No two objects share a grain.
- The DDL is drafted and not run.
