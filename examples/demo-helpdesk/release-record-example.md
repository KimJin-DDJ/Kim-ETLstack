# Release record: 2026-02-24 CHG-003 (synthetic example)

A filled copy of [`release-acceptance.md`](../../templates/records/release-acceptance.md). Everything here is invented: no such factory, run or commit exists.

**Change:** the extract filtered on `category_code IN ('ACC', 'HW', 'SW')`. The source had started to use `NET`, so network tickets were missing from the report and no run failed. The filter was removed and the missed tickets were loaded.

| Gate | Approved by / when | Done by / when | Result / reference |
|---|---|---|---|
| Save / Validate | Data lead, 02-24 09:10 | Analyst, 09:15 | No errors |
| Debug | Data lead, 09:20 | Analyst, 09:25 | Succeeded, run `demo-run-01`, window 2026-01-01 to 2026-03-01 |
| Merge (PR) | Data lead, 10:00 | Analyst, 10:05 | One file: `pl_helpdesk_load.json` |
| Publish (pending set reviewed: `pl_helpdesk_load`) | Data lead, 10:10 | Analyst, 10:12 | `adf_publish` names commit `demo-c3` |
| Trigger change | | | None |
| DB write (package ID, SHA-256) | | | None |
| Power BI publish | | | None; the scheduled refresh picks up the rows |

## Acceptance chain (highest level reached: 4)

1. Static: the diff removes one `WHERE` condition; references unchanged.
2. Run: `demo-run-01`, 2 min, 12 rows read, 12 written.
3. Reconciled: the same grouped count before and after (`T-2026-02-24-01`). Only the groups that were missing changed.

   | Category in `core.fact_ticket` | Before | After |
   |---|---|---|
   | ACC | 3 | 3 |
   | HW | 3 | 3 |
   | SW | 2 | 2 |
   | NET | 0 | 2 |
   | UNKNOWN | 0 | 1 |
   | **Total** | **8** | **11** |

   The extra `UNKNOWN` ticket has code `NET9`, which nobody knew about. The list had hidden it too.
4. Report checked: first scheduled run 02-25 06:00 UTC succeeded; the report shows 11 tickets, 7 resolved.
5. Accepted: waiting for the service manager.

## Snapshot after release

| Item | Value |
|---|---|
| Exported (date, time, timezone, by) | 2026-02-24 10:20 UTC, Analyst |
| Stored at (team location, not Git) | Team storage, `adf_snapshots/2026-02-24/` |
| Factory name as expected | yes, `adf-demo-helpdesk` |
| Commit named by `adf_publish` / commit of `sql/` | `demo-c3` / `demo-c1` |
| Object counts: pipelines, datasets, linked services, triggers | 3, 3, 4, 1 (same as last time) |
| Compared with | Snapshot of 2026-02-02 |
| Changed objects, all expected? | One: `pl_helpdesk_load`, the extract query. Yes |
| Unexpected or live-only objects, and why | None |
| Trigger state | `tr_daily_0600_utc` started |

## Discrepancies
None.
