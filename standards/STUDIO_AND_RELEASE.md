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

## 8. Snapshot after release

This section is the only home of the snapshot rule. Everything else links here.

**Why.** Git shows what was approved. Only the live factory shows what is running. Someone can change the live factory without Git, for example with a script or in live mode. An export after each release gives you dated evidence of what was live, and a way to notice such changes.

**When.** After the last Publish of a release batch. A small change on its own is a batch. If a later fix is published, export again. Until the export is checked, `TASK.md` says "snapshot is behind live", and the release is not done.

**How (ADF).**

1. In ADF Studio, switch from the Git branch to **live mode** (top left). In Git mode the export comes from the branch you are on, not from what is running.
2. **Manage → ARM template → Export ARM template.** The browser downloads a zip.
3. Unzip it into a new folder, `adf_snapshots/<YYYY-MM-DD>/`. Never overwrite an older one.
4. Check the factory name, the object counts, and that every child pipeline the parent calls is there.
5. Compare by resource type and name, then by content. Your agent can do this locally; it reports names, never connection details.
   - **First snapshot:** compare with `ARMTemplateForFactory.json` on `adf_publish`. Explain each difference and record the ones you accept, such as a publish time or an object that exists only in live.
   - **Later snapshots:** compare with the previous snapshot. Only the objects in this release should have changed.
6. Fill in the snapshot block of the release record ([template](../templates/records/release-acceptance.md), [example](../examples/demo-helpdesk/release-record-example.md)).

An unexpected difference is a finding: someone or something changed the factory outside this process. Find out what before you publish again.

**Where to keep it.** An export can contain encrypted credential text and internal resource names. Keep it out of `main` (the [ignore template](../templates/project/gitignore.txt) does this) and store it in a team location with restricted access. A copy on one laptop has no backup, and a successor cannot open it. Git holds only the record: date and location.

**What it is not.**

- Not a rollback. To go back, revert the pull request and Publish again; SQL and data need their own repair (§6).
- Not the whole system. It has no secrets, run history or data, and none of the SQL procedures and views in the database. Record the commit of `sql/` next to it.
- Not today's state. It is true for the moment you exported it.

**Other tools.** The same habit applies to any tool: after each release, export the live definition, compare it with what you approved, and record the result.
