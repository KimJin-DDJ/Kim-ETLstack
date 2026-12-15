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

## Discrepancies
UI or behaviour that differed from the runbook: exact text, step, time, handling.
