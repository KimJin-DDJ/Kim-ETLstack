# Root cause first

Applies whenever someone reports a problem: a wrong number, a missing row, a failed run, a slow view, or a report that looks odd. It applies at every layer (source, ADF, SQL, Power BI, deployment). The goal is to fix the cause once, at the layer where it starts, and not pile patches on the layers below it.

## 1. Before proposing any fix, write one line

```text
Root cause: <X>, because <Y>; belongs to <plan or design> at <phase>.
```

- **X** is the first layer where the data or behaviour goes wrong. Find it by comparing layers with numbered queries: source → staging → core → serving → Power BI. The first layer where the number changes is where the cause lives ([docs/07](../docs/07_operate_and_handover.md)).
- **Y** is the evidence, labelled `[verified: …]`, `[static reasoning]` or `[unverified]`.
- **Plan and phase** come from `TASK.md`, `DECISIONS.md` and the change packages (`templates/records/change-package.md`). Every part of the stack was built by some plan. Name it and say how far it got.

If you cannot fill in the line yet, the next step is a read-only check, not a fix.

## 2. Decide which of two cases it is

| Case | What it looks like | What to do |
|---|---|---|
| **The plan was only half carried out** | The design already covers this, but a later phase was never run: a view was built but the report was never rebound to it, a column was added but the load never fills it, a new table exists but the old writer still runs | Finish the remaining phase. Do not add new structure |
| **The plan itself has a gap** | The design never considered this case: a grain nobody defined, a value the rules don't map, a source change the design didn't expect | Fix the plan first: write the gap in `DECISIONS.md` or `TASK.md` as an open item or a proposal, agree it, then build |

A symptom often looks like the second case but is really the first. Check the plan's later phases before calling it a gap.

## 3. Surface fixes are the exception

A fix at a lower layer than the cause (a Power BI filter that hides bad rows, a `DISTINCT` that hides a duplicated grain, a hard-coded value) is allowed only when **all** of these hold:

1. The root-cause fix is blocked or far away. Say what blocks it.
2. The owner explicitly needs a short-term result.
3. The fix is labelled **temporary** where it lives (measure description, SQL comment, pipeline description), and `TASK.md` records:
   - which phase replaces it;
   - exactly what to undo when that phase lands.

An unlabelled surface fix becomes permanent by default. That is how a stack ends up with logic nobody can trace.

## 4. The "fix of a fix" check

If your design starts adding structure to repair the side effects of an earlier fix (a second view to undo a filter, a flag column to exempt rows from a workaround), stop. Ask first whether the earlier fix is still needed. Often the right move is to remove it and fix the cause.

## 5. Unverified premises add nothing

A risk, a timing assumption or a probability that is `[unverified]` can become a pre-check. It is never on its own a reason to add structure, approve a change or reject one.

## 6. Review checklist

When reviewing a fix (`/etl-review`), ask:

- Is the root-cause line written, with evidence labels?
- Does the fix sit at the layer named in the line?
- If it is the "half carried out" case, does it finish the phase rather than add something new?
- If it is a surface fix, is it labelled temporary, with the replacing phase and the undo steps in `TASK.md`?
- Does it repair an earlier fix? If so, was removing that earlier fix considered?

## Example (synthetic help-desk demo)

> "The open-tickets card shows 12 more tickets than the source system."
>
> Root cause: the card's measure still counts rows of the staging table, which holds one row per ticket *update*, because the report was never rebound to `serve.fact_ticket` (one row per ticket); belongs to the build plan, phase "Power BI on the serving views", which stopped halfway [verified: T-2027-01-15-03 grain check, 12 tickets with more than one staging row].
>
> Case: half carried out. Rebind the card to `serve.fact_ticket`, as the plan said. Do not add `DISTINCT` to the measure.
