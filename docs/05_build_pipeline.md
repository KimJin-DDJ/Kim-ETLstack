# 05 Build the pipeline

Use `/etl-pipeline`. This page explains what it builds.

## Shape

```
pl_main  (parent, orchestration only; window passed in by the trigger)
├── pl_template_sharepoint_file   reference data: SharePoint Excel → stg → core.dim_category
└── pl_template_domain_load       one domain: source DB → stg → clean → core.fact → validate
```

Templates: [`templates/adf/pipeline/`](../templates/adf/pipeline/), trigger [`tr_daily_0600_utc.json`](../templates/adf/trigger/tr_daily_0600_utc.json).

## The four stages (domain load)

This is what one pipeline run does. To see real rows change at each stage, follow the three tickets in the [demo](../examples/demo-helpdesk/README.md#follow-three-tickets-from-source-to-report).

| Stage | Activity | Key setting | Why |
|---|---|---|---|
| 1 Land | Copy `S1_Land_<object>` | Source query filters `updated_at >= start AND < end`; sink **pre-copy script** deletes the same window | Re-running the same window gives the same rows |
| 2 Clean | Stored procedure `stg.usp_clean_<object>` | One row per key; latest update wins | Dedupe once, in one place |
| 3 Model | Stored procedure `core.usp_load_<fact>` | Merge on key; dimension before fact | One writer per table |
| Check | Script calling `core.usp_assert_<fact>_grain` | Throws on duplicates or orphan keys | A wrong grain fails the run loudly |

Stage 4 (Serve) is the `serve.*` views. They need no load, so the pipeline has a check in that place instead.

## From a new source to a finished release

This is what you do around the pipeline, in order. Connect the source first ([doc 03](03_connect_sources.md)). Every step marked **go** needs its own approval ([gates](../standards/STUDIO_AND_RELEASE.md#2-gates)).

| Step | Do this | Done when |
|---|---|---|
| **Prepare** | | |
| 1 Load contract | Write down the date field, timezone, window, grain, key, and what happens if it runs twice (`/etl-pipeline`) | The extract and the pre-copy delete use the same field and bounds |
| 2 Baseline | Run one grouped count on the current table, over all history. Skip it on a first build | The result is saved under a query ID |
| 3 SQL objects (**go**) | Create or alter the `stg` table, procedures, `core` table and `serve` view | The objects exist, and the live pipeline still works with them |
| **Build and test** | | |
| 4 Pipeline JSON | Build land → clean → model → check from the template, on a feature branch | Static checks pass (below) |
| 5 Debug (**go**) | Run a short window. This writes real data | The run succeeds; no duplicate keys |
| 6 Compare | Run the step 2 query again, unchanged | Only the groups you meant to change have changed |
| **Release** | | |
| 7 Merge (**go**) | Pull request into `main` | The diff holds only the intended files |
| 8 Publish (**go**) | Review the full pending list, then Publish | `adf_publish` names the commit you approved |
| 9 Trigger (**go**) | Start or change the trigger. In a Git-connected factory a trigger change also takes effect only after Publish | Studio shows the intended state in live mode |
| **Close** | | |
| 10 Snapshot | Export the live ARM template and compare it ([STUDIO_AND_RELEASE §8](../standards/STUDIO_AND_RELEASE.md#8-snapshot-after-release)) | Every difference is explained |
| 11 First scheduled run | Check Monitor and the Power BI refresh, then run the acceptance query | Run succeeded **and** the numbers reconcile |
| 12 Records | Update the release record, data dictionary and `TASK.md` | Nothing is left open |

**Step 3 can break the running pipeline.** The live version calls the new procedures as soon as you deploy them. Add only things the old version can ignore (a nullable column, a parameter with a default). If that is not possible, stop the trigger until step 8 is done; that is its own approval.

### Building the JSON (step 4)

1. `/etl-model`: decide whether it is a new grain or an upgrade of an existing table.
2. Copy `pl_template_domain_load.json` to `adf/pipeline/pl_<domain>_load.json`; rename the `name` inside to match the file name; change the source query, target table and procedure names.
3. Add an `ExecutePipeline` for it in `pl_main`.
4. Static checks: JSON parses; every `referenceName` exists; windows match; the diff touches only intended files.
5. Hand over to `/etl-release` for the steps that need a go.

## Other source types

The domain template reads SQL Server. For another source, change only the Copy activity's `source` block and its input dataset; keep the window, the pre-copy delete and the later stages.

- **MySQL** (`ds_mysql_source`): `"source": { "type": "MySqlSource", "query": "SELECT ... WHERE updated_at >= '@{pipeline().parameters.window_start_utc}' AND updated_at < '@{pipeline().parameters.window_end_utc}'" }`. The window strings have no `Z` suffix, so MySQL `DATETIME` accepts them. Check which timezone the source stores (doc 03).
- **SharePoint list** (`ds_sharepoint_list`, parameter `list_name`): `"source": { "type": "SharePointOnlineListSource", "query": "$filter=Modified ge datetime'@{pipeline().parameters.window_start_utc}'" }`. Small reference lists are often simpler to copy in full on every run, with a `TRUNCATE` pre-copy script instead of a windowed delete.

Check each source's property names against the current Microsoft connector page before you publish; record what you used in `PROJECT_PROFILE.md`.

## The window

The trigger passes `window_start_utc` / `window_end_utc` as UTC text in the form `yyyy-MM-ddTHH:mm:ss`, with no `Z` suffix, so SQL Server and MySQL both read it as a plain date-time. The template uses the previous three days (one day plus a two-day overlap for late updates). The windowed delete makes the overlap safe. Pick your own window from how late source rows can change, and write it in DECISIONS.md. For a backfill, run `pl_main` manually with a wider window as an approved Debug or trigger run: see [PIPELINE_DESIGN §7](../standards/PIPELINE_DESIGN.md#7-hard-coded-values).

## What the agent will not do on its own

Debug, Publish, start a trigger, or run SQL against your database. It drafts, checks and records; you approve each gate.
