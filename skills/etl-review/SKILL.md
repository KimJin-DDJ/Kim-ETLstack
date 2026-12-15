---
name: etl-review
description: Use to review a change package or diff in a Kim-ETLstack project - ADF JSON, SQL scripts, PBIP/TMDL/DAX - against the kit's standards before it goes to the release gate. Triggers - "review this change", "check my pipeline", "is this measure right", "review before publish". (Kim-ETLstack)
---

# Review a change

Kit root: `{{KIT_ROOT}}`. Load only the standards that match the files changed:

| Changed | Standard |
|---|---|
| `adf/**` | `standards/PIPELINE_DESIGN.md`, `standards/STUDIO_AND_RELEASE.md` |
| `sql/**` | `standards/SERVING_MODEL_DESIGN.md`, `standards/QUERY_AND_WRITE.md` |
| `powerbi/**` | `standards/POWERBI_TRACEABILITY.md` |
| any query or record | `standards/OUTPUT_PRIVACY.md` |
| a fix for a reported problem | `standards/ROOT_CAUSE_FIRST.md` |

## Step 1: Get the diff

`git diff <base>...HEAD --stat`, then the full diff of the in-scope files. Note any file changed that the package did not list.

## Step 2: Check

- **Scope:** only the listed objects changed; no renamed or re-wired neighbours.
- **ADF:** source and target windows match; replay is safe; every `referenceName` resolves; no If/Fail scaffolding that hides failures; no secret literals.
- **SQL:** grain and key stated; uniqueness check present; reuse → upgrade → create reasoning written; one writer per table; DDL not yet run.
- **Power BI:** base table names equal view names; M is navigation only; measures show their source columns and filters; no fact-to-fact relationship; no `DISTINCT` masking a grain error; files UTF-8 without BOM.
- **Root cause (fixes only):** the one-line root-cause statement is written; the fix sits at that layer; a half-finished plan is finished rather than patched; any surface fix is labelled temporary, with the replacing phase and undo steps in `TASK.md`; a fix that repairs an earlier fix says why the earlier one is still needed.
- **Privacy:** no names, full IDs, emails, phones, or secrets anywhere in the diff or records.
- **Evidence:** every factual claim behind a decision is labelled [verified: file:line or query ID], [static reasoning] or [unverified]. An unverified claim may only become a pre-check, never a reason to approve or reject.

## Step 3: Report

List findings by severity, each with `path:line`, what is wrong, and the concrete failure it causes. Report "no findings" honestly rather than inventing minor ones. Do not fix anything unless the user asks.
