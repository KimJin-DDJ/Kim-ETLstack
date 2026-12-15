# ADF Studio operation and release standard

## 1. Evidence classes are different things

Keep them apart in every record: Git definitions, exported snapshots (ARM/JSON), Studio observations, run records, downstream data results, and business acceptance. Write down where each came from (path or URL, branch, commit or export ID, time and timezone). A JSON export is a point-in-time snapshot. Editing it locally fixes nothing in the live factory.

## 2. Gates

Each is a separate action that needs its own explicit approval naming the factory, objects, action, branch/version and where to stop:

1. Edit and **Save** (feature branch) / **Validate**
2. **Debug** (runs against real data)
3. **Pull request / merge** into the collaboration branch
4. **Publish** (writes `adf_publish`, changes the live factory)
5. **Trigger** start, stop, schedule change, or "Trigger now"
6. **Re-run** or **rollback**

Approval of one gate never covers another, and a previous task's approval never carries over. If anything changes after approval (a byte of SQL, a name, the branch), the approval no longer applies.

## 3. Runbooks and discrepancies

Write the runbook first: expected UI labels, options, defaults and values for each step. Before every write action, compare the screen with the runbook. On any mismatch (different label, missing or extra option, unexpected state, error, sign-in, MFA or consent prompt): **stop**, record the exact visible text, step, object and time in `records/discrepancies.md`, and ask. Only a label mapping already recorded there may resolve a naming difference.

Never type credentials, tokens or connection strings, and never approve sign-in, MFA or consent prompts on the user's behalf.

## 4. Before Publish

Open the pending changes list. Publish includes everything pending on the collaboration branch, including other people's work. Name every item in it and get approval for the whole set.

## 5. SQL pasted into Studio

When SQL goes into a Script activity or dataset query, paste the exact frozen block (with its version and SHA-256 recorded in the change package), then read it back from the saved JSON and compare byte for byte. Editors can auto-indent typed SQL; paste instead of typing.

## 6. Failure and recovery

Start at the failed activity. Capture status, duration, safe row counts and a scrubbed error message, never data rows or payloads containing personal data. Before any re-run, establish idempotency, side effects, the window touched, and duplicate or deletion risk. Rollback names the version, target, restore action, verification and stop condition, and is its own gate.

## 7. Release record

`records/releases/<date>_<change>.md`: each gate, approver, time, result, run ID, and the acceptance level reached (see [ARCHITECTURE.md](../ARCHITECTURE.md), "Evidence levels").
