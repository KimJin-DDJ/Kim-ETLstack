# Start here: <project name> handover

Snapshot date: <YYYY-MM-DD> · Prepared by: <role> · Repository commit: <sha>

## What this is, in five lines
1. The question the reports answer, and for whom.
2. Sources → ADF → target database → Power BI (see 01_SYSTEM_MAP).
3. What runs on a schedule, and when.
4. What is stable, and what is in progress.
5. Who to ask for what (see 05_ACCESS_CHECKLIST).

## Day 1
- [ ] Request the access in 05_ACCESS_CHECKLIST.
- [ ] Clone the repository; read README, PROJECT_PROFILE, TASK, DECISIONS.
- [ ] Install the agent skills (Kim-ETLstack setup) and the project CLAUDE.md/AGENTS.md rules.

## Week 1
- [ ] Walk 01_SYSTEM_MAP end to end against the live factory (read only).
- [ ] Run the read-only inventory and grain checks (templates/sql/checks_inventory_and_reconcile.sql) under new query IDs.
- [ ] Read 06_OPEN_ITEMS_AND_STATUS and agree priorities with the business owner.

## Month 1
- [ ] Take one open item through the full loop: change package → review → gates → acceptance.
- [ ] Update this pack where it was wrong.

## Files
| File | Use it for |
|---|---|
| 01_SYSTEM_MAP | How data flows; where each piece lives |
| 02_PIPELINE_INVENTORY | Every pipeline, stage, linked service, trigger |
| 03_DATABASE_OBJECTS | Every stg/core/serve object: grain, key, writer, consumers |
| 04_DATA_DICTIONARY | Columns that matter, business terms, keys, pitfalls |
| 05_ACCESS_CHECKLIST | Roles to request and who grants them |
| 06_OPEN_ITEMS_AND_STATUS | What is unfinished and what to do first |
| 07_RUNBOOKS | Release gates, failure handling, daily closeout |
