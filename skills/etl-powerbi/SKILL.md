---
name: etl-powerbi
description: Use when connecting Power BI to the serving database, adding or editing measures, tables, relationships or visuals in a PBIP project, or reviewing a report for traceability. Triggers - "connect Power BI", "add a measure", "why is this number different", "PBIP change". (Kim-ETLstack)
---

# Power BI: connect, model, measure

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/standards/POWERBI_TRACEABILITY.md` and `{{KIT_ROOT}}/docs/06_power_bi.md`.

## Scope

You edit PBIP text files (TMDL, JSON) locally. Opening Desktop, refreshing, querying data and publishing are done by the user, or by you only after their explicit go for that action. Edited files stay UTF-8 without BOM.

## Step 1: Base tables

For each serving view the report uses, add one loaded, visible table named exactly like the view, whose M is only the connection and one navigation (`{{KIT_ROOT}}/templates/powerbi/base_query.pq`). No column selection, renames, type changes or filters in M.

## Step 2: Model

- State each table's grain and key. Relationships: dimension (one) → fact (many), single direction, unless a documented reason says otherwise.
- Never relate two facts directly; use shared dimensions.
- If a total multiplies rows, find the grain error. Do not hide it with `DISTINCT`.

## Step 3: Measures

- Put each measure on the base table whose grain fits.
- The formula shows the source columns and the material filters (status, blank handling, date scope). Avoid alias → alias → helper chains. See `templates/powerbi/measures_example.dax`.
- Aggregates, rates and running totals are measures. Do not build calculated tables to work around slow SQL; send that to `/etl-model`.

## Step 4: Checks

- Traceability: for every table, column and measure in scope, you can name its serving view and columns without opening Transform Data.
- Static: TMDL/JSON parse, references resolve, no BOM, the diff touches only the objects in scope.
- Regression plan: list slices (periods, categories, a few filter combinations) to compare before and after, not only the grand total.

Report the level reached: STATIC_SOURCE, DESKTOP_PRESENTATION, ENGINE_OR_REFRESH or BUSINESS_ACCEPTANCE. Static work never counts as a correct number.

## Done means

- Every new object traces to a serving view.
- The change package lists the affected visuals, measures and the regression slices.
- Nothing has been refreshed or published without the user's go.
