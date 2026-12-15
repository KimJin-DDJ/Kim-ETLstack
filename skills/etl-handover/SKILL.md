---
name: etl-handover
description: Use when someone is leaving or handing over a Kim-ETLstack project, or when a newcomer needs a start-here pack - builds the handover folder and data dictionary from the repository and records. Triggers - "handover", "I'm leaving", "onboard my successor", "data dictionary", "start-here doc". (Kim-ETLstack)
---

# Build a handover pack

Kit root: `{{KIT_ROOT}}`. Templates: `{{KIT_ROOT}}/templates/handover/`. Example: `{{KIT_ROOT}}/examples/demo-helpdesk/DATA_DICTIONARY.md`.

## Output (in `handover/`)

| File | Built from |
|---|---|
| `00_START_HERE.md` | Profile, TASK.md, this list. Tells the reader what to read on day 1, week 1 and month 1. |
| `01_SYSTEM_MAP.md` | ARCHITECTURE + the project's real sources, factory, database, reports |
| `02_PIPELINE_INVENTORY.md` | `adf/` JSON: linked services (type and auth only), triggers, pipelines by stage, Copy source → sink table |
| `03_DATABASE_OBJECTS.md` | `sql/` + metadata query results: schema.object, type, grain, key, writer, consumers |
| `04_DATA_DICTIONARY.md` | Source and model columns that matter, business terms, join and dedupe keys, known pitfalls |
| `05_ACCESS_CHECKLIST.md` | Roles and permissions needed (names of roles and groups, never credentials) and who grants them |
| `06_OPEN_ITEMS_AND_STATUS.md` | Open decisions and items, workstream status, suggested first two weeks |
| `07_RUNBOOKS.md` | Links to the release gate, failure handling and daily closeout |

## Rules

- Write only what a file, record or query result supports. Label every important statement [verified: source], [static reasoning] or [unverified].
- No secrets, no personal data, no real record values. Column descriptions use synthetic examples.
- Inventory from definitions is a snapshot: write the commit or export date at the top of each file.
- Link to the authoritative file instead of copying long status text, so the pack does not drift.

## Steps

1. Read PROJECT_PROFILE.md, TASK.md, DECISIONS.md and the open items list.
2. Build files 01–03 from the repository (definitions are facts about definitions, not about live state).
3. Draft 04 from the SQL and query records. List columns with no evidence under "Gaps".
4. Build 05–07.
5. Self-check: grep the folder for `@`, `password`, `Password=`, `AccountKey` and long digit strings; fix any hit.
6. Give the user a five-line summary and the gaps list to resolve with stakeholders.
