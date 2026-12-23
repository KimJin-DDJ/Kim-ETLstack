# Release record: <date> <change ID>

| Gate | Approved by / when | Done by / when | Result / reference |
|---|---|---|---|
| Save / Validate | | | |
| Debug | | | run ID |
| Merge (PR) | | | PR link |
| Publish (pending set reviewed: list every item) | | | |
| Trigger change | | | |
| DB write (package ID, SHA-256) | | | |
| Power BI publish | | | workspace / dataset |

## Acceptance chain (highest level reached: __)

1. Static: …
2. Run: run ID, status, duration, rows read/written
3. Reconciled: query IDs and results (counts at grain, duplicates, out-of-window, NULL keys)
4. Report checked: regression slices compared
5. Accepted: name, date, what exactly was accepted

## Snapshot after release
Rule and steps: `standards/STUDIO_AND_RELEASE.md` §8 in the kit. The release is not done until this block is filled.

| Item | Value |
|---|---|
| Exported (date, time, timezone, by) | |
| Stored at (team location, not Git) | |
| Factory name as expected | yes / no |
| Commit named by `adf_publish` / commit of `sql/` | |
| Object counts: pipelines, datasets, linked services, triggers | |
| Compared with | `adf_publish` (first time) / snapshot of <date> |
| Changed objects, all expected? | |
| Unexpected or live-only objects, and why | |
| Trigger state | |

## Discrepancies
UI or behaviour that differed from the runbook: exact text, step, time, handling.
