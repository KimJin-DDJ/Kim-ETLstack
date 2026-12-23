---
name: etl-release
description: Use before saving, debugging, merging, publishing or triggering anything in Azure Data Factory, before running DDL/DML, or before publishing a Power BI report; also after a run, to collect evidence and reconcile counts. Triggers - "publish", "ready to release", "run the pipeline", "is it done", "check the run". (Kim-ETLstack)
---

# Release gate and acceptance

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/standards/STUDIO_AND_RELEASE.md` and `{{KIT_ROOT}}/standards/QUERY_AND_WRITE.md`.

## The gates (each needs its own explicit "go" from the user, in this chat)

| Gate | What happens | Before asking for go, show |
|---|---|---|
| Save / Validate | Definition stored on the feature branch | The diff and static check results |
| Debug | Runs against real data | Which activities, which window, expected row counts, side effects |
| Merge | Feature branch → collaboration branch | PR diff; nothing unrelated included |
| Publish | Live factory updated (`adf_publish`) | **Everything pending** in the publish set, not only your change |
| Trigger | Schedule starts, stops or changes | The trigger, its schedule, and what it starts |
| DB write | DDL/DML in the target database | Frozen SQL + SHA-256, target, expected assertions, rollback |
| PBI publish | Report goes to the Service | Workspace, dataset, affected pages |

Approval of one gate never implies another. An approval stops applying if any byte, target or scope changes. If the UI shows something the runbook did not expect (a different label, an extra option, an error or sign-in prompt), stop and record exact text in `records/discrepancies.md`. Never enter credentials or accept consent prompts.

## After a run: the acceptance chain

Report each level separately and claim only what you have:

1. **Static:** definitions checked.
2. **Run:** run ID, status, duration and rows read/written (no data values).
3. **Reconciled:** source vs target counts at the declared grain; duplicates = 0 on the key; rows outside the window = 0; no unexpected NULL keys. Use `/etl-query` for every check.
4. **Report checked:** refreshed Power BI matches the serving view on the regression slices.
5. **Accepted:** the named business owner said yes. Write the name and date in DECISIONS.md.

A green run is level 2. It does not show the data is right.

## On failure

Start at the failed activity. Capture only status, error category and safe metadata. Do not retry blindly: first establish whether a re-run is idempotent, which window it touches, and whether it can duplicate or delete rows. Re-run and rollback are separate gates.

## Done means

- `records/releases/<date>_<change>.md` (from `templates/records/release-acceptance.md`) holds each gate, who approved it, when, and the evidence level reached.
- After the last Publish of a batch: the live factory is exported, compared and recorded as in `{{KIT_ROOT}}/standards/STUDIO_AND_RELEASE.md` §8. Until then, say "snapshot is behind live", not "done".
