---
name: etl-pipeline
description: Use when building or changing an Azure Data Factory pipeline - adding a dataset to the load, creating a domain child pipeline, changing a load window, or wiring Stage 1 (land) to Stage 4 (serve). Generates ADF JSON from the four-stage template. Triggers - "build the pipeline", "add this table to ADF", "change the load window", "new child pipeline". (Kim-ETLstack)
---

# Build or change a pipeline

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/standards/PIPELINE_DESIGN.md`, `{{KIT_ROOT}}/standards/STUDIO_AND_RELEASE.md` and `{{KIT_ROOT}}/docs/05_build_pipeline.md`.

## Step 0: Know the live state

The JSON in Git is the definition on that branch. It is not proof of what runs in production. Ask the user which branch is the collaboration branch and when the factory was last published. Read the actual pipeline JSON before editing; resolve every `ExecutePipeline` `referenceName` to its child.

## Step 1: Write the load contract (before any JSON)

Fill this table in the change package:

| Item | Value |
|---|---|
| Source object / query and its date field | |
| Extraction window (field, timezone, inclusive/exclusive bounds) | |
| Target table and pre-copy delete predicate (same field, same bounds) | |
| Load mode (full / windowed delete+insert / merge on key) | |
| Grain and key at target | |
| Replay: what happens if it runs twice | |
| Downstream objects affected | |

If you are replacing something that already runs, add a column for current versus target behavior, cite the file and line for the current side, and mark anything without evidence as `[unverified]`.

## Step 2: Generate

Start from `{{KIT_ROOT}}/templates/adf/pipeline/pl_template_domain_load.json` (database source) or `pl_template_sharepoint_file.json` (file source):

- Stage 1 `Copy`: source dataset → `stg.<source>_<object>`; the pre-copy script deletes exactly the window being loaded.
- Stage 2 `Script`: clean and merge (types, blank → NULL, dedupe on the declared key).
- Stage 3 `SqlServerStoredProcedure`: upsert `core.dim_*`, then `core.fact_*`.
- Stage 4: views need no load. Add a validation `Script` that counts rows at the declared grain.
- Register the child in the parent with `ExecutePipeline`, `waitOnCompletion: true`. Do not add If/Fail wrappers; a failed activity already fails the run.

Change only the activities in scope. Never rename, re-wire or edit other activities.

## Step 3: Static checks

- JSON parses; every `referenceName` (dataset, linked service, pipeline, procedure) exists.
- Source and target windows match: same field, timezone and bounds.
- `git diff` touches only the intended files and activities.

## Step 4: Hand over to release

Hand off to `/etl-release`. Save, Debug, PR merge, Publish and Trigger are separate steps; each needs the user's explicit go.

## Done means

- The change package has a filled load contract, the JSON diff, the static check results, and an acceptance plan (expected counts, duplicate and out-of-window checks).
- Nothing has been run or published by you.
