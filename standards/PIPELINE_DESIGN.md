# Pipeline design standard

Applies to every Azure Data Factory pipeline in a Kim-ETLstack project. It grants no permission to run or publish anything; see [STUDIO_AND_RELEASE.md](STUDIO_AND_RELEASE.md).

## 1. Parent and child pipelines

- The **parent** (main) pipeline only orchestrates: `ExecutePipeline` activities and their dependencies.
- Put each independently meaningful unit (usually one source domain) in a **child** pipeline, so it can fail, re-run and be reviewed on its own. Don't split pipelines just for looks.
- For each child, write down: purpose, owner, typed parameters (with defaults and validation), target tables, grain and key, and what it must never receive (secrets, personal data in parameters).
- Keep a map: parent activity → child `referenceName` → purpose. Resolve every reference against the full factory definition; a reference that exists in JSON is not proof that the live factory has the same version.

## 2. The four stages

| Stage | Activity type | Writes | Contract |
|---|---|---|---|
| 1 Land | `Copy` | `stg.<source>_<object>` | Columns as-is; adds `_load_id`, `_loaded_at_utc`; the pre-copy script deletes exactly the window being loaded |
| 2 Clean | `Script` | `stg.<object>_clean` | Types, trims, blank → NULL, dedupe on the declared key, code normalization |
| 3 Model | `SqlServerStoredProcedure` (or `Script`) | `core.dim_*`, `core.fact_*` | Upsert on the key, dimensions before facts, one writer per table |
| 4 Serve | none (views) + optional validation `Script` | `serve.*` views | Thin; validation counts rows at the declared grain |

## 3. Load-window contract

For every flow, record:

- the source query or filter and its **date field**, timezone, and inclusive or exclusive bounds;
- the target pre-copy delete predicate, with the **same field, timezone and bounds**;
- load mode (full, windowed delete + insert, merge on key), null handling and ordering;
- replay behavior (running it twice gives the same result) and the recovery step.

Do not assume a fixed rolling window, and do not assume activities run in parallel; draw the real dependency arrows. If the source and target windows differ, explain why in the change package.

## 4. Failure semantics

A failed leaf activity already fails the pipeline. Do not re-implement that with If/Fail activities. Be careful with `Completed` and `Skipped` dependencies: they turn a failure into "handled" and hide it. Keep one domain's failure from blocking unrelated domains where you can.

## 5. Downstream refresh waits for every load

If the factory triggers a Power BI dataset refresh (a Web activity calling the Power BI REST API with the factory's managed identity), that activity must depend on **every** load it reports on, including each `ExecutePipeline` child. A refresh that only waits on some branches can publish half-loaded numbers. When you add a new child, add it to the refresh activity's `dependsOn` in the same change.

Write the same rule down for any other consumer (exports, Functions) the factory calls after the loads.

## 6. Changing an existing pipeline

- Change only the in-scope activities. Do not rename, re-wire or "tidy" neighbours.
- If the change replaces logic whose current output is the baseline, tabulate current vs target for each dimension: source, filters, entity scope, date floor, column mapping, types, merge points, write mode, writer count. Cite `file:line` or a query ID for the current side. Mark rows without evidence `[unverified]` and turn them into pre-checks.

## 7. Hard-coded values

Don't hard-code periods, period labels or dates in SQL inside activities (including pre-copy deletes). Pass them as pipeline parameters from the trigger, or derive them from a calendar table, so the next period's run doesn't silently load or delete the wrong window.

Don't filter the extract on a hard-coded list of categories either. When the source adds a value, its rows are skipped and no run fails. Load every category and let the model map unknown codes to `UNKNOWN`, where people can see them.

If rows were missed, fixing the filter is not enough: the daily window never goes back for them. Run the pipeline once with a window that starts at the oldest `updated_at` you missed. Split a large window into slices, and check in Monitor that no other run is active first.

## 8. Acceptance

Counts at the declared grain, zero duplicates on the key, zero rows outside the window, and no unexpected NULL keys, each from a numbered query. A green pipeline run alone does not show the data is correct.
