# 05 Build the pipeline

Use `/etl-pipeline`. This page explains what it builds.

## Shape

```
pl_main  (parent, orchestration only; window passed in by the trigger)
├── pl_template_sharepoint_file   reference data: SharePoint Excel → stg → core.dim_category
└── pl_template_domain_load       one domain: source DB → stg → clean → core.fact → validate
```

Templates: [`templates/adf/pipeline/`](../templates/adf/pipeline/), trigger [`tr_daily_0600_utc.json`](../templates/adf/trigger/tr_daily_0600_utc.json).

## Stage by stage (domain load)

| Stage | Activity | Key setting | Why |
|---|---|---|---|
| 1 Land | Copy `S1_Land_<object>` | Source query filters `updated_at >= start AND < end`; sink **pre-copy script** deletes the same window | Re-running the same window gives the same rows |
| 2 Clean | Stored procedure `stg.usp_clean_<object>` | One row per key; latest update wins | Dedupe once, in one place |
| 3 Model | Stored procedure `core.usp_load_<fact>` | Merge on key; dimension before fact | One writer per table |
| 4 Validate | Script calling `core.usp_assert_<fact>_grain` | Throws on duplicates or orphan keys | A wrong grain fails the run loudly |

## Add a new source object

1. `/etl-model`: decide whether it is a new grain or an upgrade of an existing table.
2. Create the `stg` table and the clean/load procedure changes (SQL package; approval to run).
3. Copy `pl_template_domain_load.json` to `adf/pipeline/pl_<domain>_load.json`; rename the `name` inside to match the file name; change the source query, target table and procedure names.
4. Add an `ExecutePipeline` for it in `pl_main`.
5. Static checks: JSON parses; every `referenceName` exists; windows match; the diff touches only intended files.
6. `/etl-release`: Save → Debug on a short window → reconcile → PR → Publish → (trigger change if needed).

## Other source types

The domain template reads SQL Server. For another source, change only the Copy activity's `source` block and its input dataset; keep the window, the pre-copy delete and the later stages.

- **MySQL** (`ds_mysql_source`): `"source": { "type": "MySqlSource", "query": "SELECT ... WHERE updated_at >= '@{pipeline().parameters.window_start_utc}' AND updated_at < '@{pipeline().parameters.window_end_utc}'" }`. The window strings have no `Z` suffix, so MySQL `DATETIME` accepts them. Check which timezone the source stores (doc 03).
- **SharePoint list** (`ds_sharepoint_list`, parameter `list_name`): `"source": { "type": "SharePointOnlineListSource", "query": "$filter=Modified ge datetime'@{pipeline().parameters.window_start_utc}'" }`. Small reference lists are often simpler to copy in full on every run, with a `TRUNCATE` pre-copy script instead of a windowed delete.

Check each source's property names against the current Microsoft connector page before you publish; record what you used in `PROJECT_PROFILE.md`.

## The window

The trigger passes `window_start_utc` / `window_end_utc` as UTC text in the form `yyyy-MM-ddTHH:mm:ss`, with no `Z` suffix, so SQL Server and MySQL both read it as a plain date-time. The template uses the previous three days (one day plus a two-day overlap for late updates). The windowed delete makes the overlap safe. Pick your own window from how late source rows can change, and write it in DECISIONS.md. For a backfill, run `pl_main` manually with a wider window as an approved Debug or trigger run.

## What the agent will not do on its own

Debug, Publish, start a trigger, or run SQL against your database. It drafts, checks and records; you approve each gate.
