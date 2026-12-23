# Architecture

## The whole picture

Data, on every run:

```
┌──────────────┐    ┌───────────────── Azure Data Factory runs the stages ─────────────────┐    ┌──────────────┐
│ SOURCES      │    │ 1 LAND          2 CLEAN          3 MODEL            4 SERVE          │    │ POWER BI     │
│ SharePoint   │───▶│ copy as-is ───▶ fix types,  ───▶ shared facts  ───▶ thin views       │───▶│ base tables  │
│ SQL / MySQL  │    │                 dedupe           and dimensions     for reports      │    │ + measures   │
│ files / API  │    │ stg.*           stg.*_clean      core.*             serve.*          │    │              │
└──────────────┘    └──────────────── all four live in the target SQL database ────────────┘    └──────────────┘
```

Definitions, on every change:

```
GIT feature branch ──▶ pull request ──▶ main ──┬── adf/      ──▶ Publish ─────────────▶ live factory
                                               ├── sql/      ──▶ approved script ─────▶ target database
                                               └── powerbi/  ──▶ approved publish ────▶ report
records/ ◀── release record, query results, snapshot of the live factory ◀── after each release
```

- **Data** moves left to right: source, four stages, report.
- **Definitions** move from Git to the live systems, one approved step at a time.
- **Evidence** comes back into `records/`: query results, run IDs, and a snapshot after each release ([STUDIO_AND_RELEASE §8](standards/STUDIO_AND_RELEASE.md#8-snapshot-after-release)).

## Layers and who owns what

| Layer | Lives in | Holds | Must not hold |
|---|---|---|---|
| **Source** | SharePoint, operational database, files, APIs | The truth about what happened | Report logic |
| **Stage 1: Land** (`stg.<source>_<object>`) | Target SQL DB, written by ADF Copy | An as-is copy of the source rows for the load window, plus load metadata (`_load_id`, `_loaded_at_utc`) | Business rules, renamed meanings |
| **Stage 2: Clean** (`stg.<object>_clean`, or an in-place script) | Target SQL DB, written by ADF Script | Types fixed, blank → NULL, duplicates removed on a declared key, codes normalized | Joins across domains |
| **Stage 3: Model** (`core.fact_*`, `core.dim_*`) | Target SQL DB, written by a stored procedure or ADF Script | Shared facts at a declared grain, shared dimensions, surrogate or business keys, per-row derived attributes | Aggregates, report-specific filters, personal copies |
| **Stage 4: Serve** (`serve.*` views) | Target SQL DB | Thin views: column selection, approved joins, friendly names | Heavy logic (push it down to Stage 3) |
| **Power BI** | PBIP in Git | Base tables named exactly like the serving views, relationships, DAX measures, visuals | Re-implemented upstream joins, hidden business rules |

The rule that holds this together: **each fact has one writer, one grain, and one home.** If a view is slow, find the slow step and move per-row logic down into the fact the load already writes. Do not materialize the view's output into a second table at the same grain. See [standards/SERVING_MODEL_DESIGN.md](standards/SERVING_MODEL_DESIGN.md).

## Why four stages

- **Land as-is** gives you replay. When a number looks wrong, you can compare Stage 1 with the source without asking the source owner for another export.
- **Clean separately** keeps type and dedupe decisions in one place you can test.
- **Model once** means every dashboard counts the same thing the same way.
- **Serve thin** lets the report team change shape without touching loads.

Small projects can merge Stage 1 and Stage 2 (a Copy activity followed by a merge script). Keep Stage 3 and Stage 4 apart even when small.

## Orchestration pattern

```
Main pipeline (parent: orchestration only)
├── ExecutePipeline → pl_<domain>_load      (child per domain, independently re-runnable)
│     ├── Stage 1  Copy: source → stg.<source>_<object>      (pre-copy script deletes the same window it loads)
│     ├── Stage 2  Script: clean and merge into stg.<object>_clean
│     ├── Stage 3  Stored procedure: upsert core.dim_* then core.fact_*
│     └── Stage 4  (views need no load; optional Script to validate row counts)
└── ExecutePipeline → pl_<other_domain>_load
```

- One child pipeline per domain, so a failure in one domain does not block the others and each can be re-run alone.
- The source extraction window and the target delete window must use the same field, timezone and boundaries. See [standards/PIPELINE_DESIGN.md](standards/PIPELINE_DESIGN.md).
- Let a failed activity fail the pipeline. Do not add If/Fail scaffolding that turns failures into "handled".

### Common variants

- **Blob hop:** Stage 1 copies the source to CSV in Blob or ADLS first, then into `stg`. Useful when the source is slow or unreliable, or when files must be archived. Add a lifecycle rule so the files don't pile up.
- **Azure Function step:** a Function handles logic SQL is bad at (calling an API, classifying text). Treat it as its own component, with a data contract (input and output columns, grain) and its own build and deploy evidence.
- **Refresh from ADF:** a final Web activity asks Power BI to refresh the dataset. It must depend on every load before it ([PIPELINE_DESIGN §5](standards/PIPELINE_DESIGN.md)).

## Environments and source control

- ADF is connected to GitHub. Work on a feature branch, open a pull request into the collaboration branch (`main`), then **Publish**, which writes ARM templates to `adf_publish`. Saving, debugging, merging, publishing and starting a trigger are five separate actions, each with its own approval.
- SQL objects live in `sql/` as scripts, numbered in run order.
- Power BI lives in `powerbi/` as a PBIP project, so diffs are readable.
- Secrets live in Azure Key Vault. Linked services reference Key Vault secrets or use the factory's managed identity.

## Target database choice

| Option | Use when | Notes |
|---|---|---|
| **Azure SQL Database** (default) | New project, small team, cost matters | Serverless tier can pause when idle. Same T-SQL as the templates. |
| **Azure SQL Managed Instance** | Your organization already runs one, or you need cross-database queries or SQL Agent | Much higher fixed cost. The templates work unchanged. |
| SQL Server on-premises | Data cannot leave the network | Needs a self-hosted integration runtime for ADF, and a gateway for Power BI. |

## Evidence levels

Report the strongest level actually reached, and never imply a higher one:

1. **Static:** definitions and SQL inspected; syntax checked.
2. **Run:** an authorized pipeline run, with run ID and status.
3. **Reconciled:** source and target counts match at the declared grain, including duplicate and out-of-window checks.
4. **Report checked:** Power BI refreshed, and representative slices compared with the serving view.
5. **Accepted:** the named business owner accepted the numbers.
