---
name: etl-closeout
description: Use at the end of a work session or day in a Kim-ETLstack project, or when work is interrupted - updates TASK.md, DECISIONS.md, open items and knowledge notes so the next person (or session) can pick up. Triggers - "close out", "wrap up for today", "end of day", "save where we are". (Kim-ETLstack)
---

# Close out the day

## Step 1: What changed

Run `git status` and `git diff --stat`. List the work done this session: files changed, queries run (IDs), gates passed, decisions made.

## Step 2: Update only what is affected

- `TASK.md`: tick finished items; for each open item write the next concrete step and what it waits on.
- `DECISIONS.md`: one entry per decision: date, decision, who decided, evidence link.
- Snapshot: if something was published and `{{KIT_ROOT}}/standards/STUDIO_AND_RELEASE.md` §8 is not finished, keep it open in `TASK.md`.
- Open items: add new questions; close answered ones with a link to the answer.
- `knowledge/`: if you learned something reusable (a source quirk, a definition, a UI label that differs from the docs), add it to the matching note with its source.
- Standards: if a lesson applies to every project, propose the change to the kit's standard (`{{KIT_ROOT}}/standards/`) as a separate note; do not edit the standard silently.

## Step 3: Privacy and secrets check

Grep changed files for emails, long digit strings, `password`, `Password=`, `AccountKey`, `SharedAccessSignature`, `encryptedCredential`. Remove any hit before anything is committed.

## Step 4: Git

Show the user the exact files to commit and a proposed message. Commit and push only after their explicit go for that commit.

## Done means

- Someone else could continue tomorrow from TASK.md alone.
- No secret or personal data is in the changed files.
