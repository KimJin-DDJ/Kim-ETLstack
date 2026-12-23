---
name: etl-start
description: Use when starting a new reporting project with Kim-ETLstack, or when the project has no PROJECT_PROFILE.md yet. Interviews the user and sets up the project folder, profile, task file and decision log. Triggers - "start a new dashboard project", "set up Kim-ETLstack", "new pipeline project". (Kim-ETLstack)
---

# Start a project

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/ARCHITECTURE.md` before step 2.

## Step 1: Check where you are

- If `PROJECT_PROFILE.md` already exists in the working folder, read it and `TASK.md`, summarize the project in five lines, and stop. Suggest the next skill.
- Otherwise confirm with the user that this folder is the project's Git working copy (or will become one).

## Step 2: Interview (one question at a time, plain language)

Ask, and record the answers in your own words:

1. **The question.** Which decision will the dashboard support, and who looks at it? Push back if the answer is "show everything".
2. **The sources.** For each one: system type (SharePoint list or file, SQL Server, MySQL, PostgreSQL, CSV drop, API), who owns it, how often it changes, and whether it holds personal data.
3. **The grain.** For the main thing being counted: what is one row? What makes it unique? Which date decides the period it falls in?
4. **The target.** Is there an existing SQL database or Managed Instance? If not, default to Azure SQL Database (see ARCHITECTURE.md, "Target database choice").
5. **People and approvals.** Who approves database changes, ADF publish and Power BI publish? Who accepts the numbers?
6. **Constraints.** Deadlines, privacy rules, network limits (on-premises sources need a self-hosted integration runtime).

Do not ask for passwords, keys or connection strings. If the user offers one, tell them not to paste it, and to put it in Key Vault (see `/etl-connect-source`).

## Step 3: Write the project files

Create these from `{{KIT_ROOT}}/templates/project/`:

- `PROJECT_PROFILE.md`: the interview answers. Anything not confirmed stays `UNKNOWN`.
- `TASK.md`: a checklist of the build phases, matching docs 01–07 in the kit.
- `DECISIONS.md`: a decision log; record the target database choice and the grain as the first entries.
- `.gitignore`: copy `gitignore.txt`. If the project already has one, show the missing lines and add them only if the user agrees.
- The folder layout from `{{KIT_ROOT}}/docs/01_github_repo.md`.

Append `{{KIT_ROOT}}/CLAUDE.md.snippet` to the project's `CLAUDE.md` or `AGENTS.md` only if the user agrees.

## Step 4: Hand back

Show the user the profile in under fifteen lines, list the `UNKNOWN` items as questions for their stakeholders, and name the next step (usually `docs/02_adf_setup_and_git.md`, then `/etl-connect-source`).

## Done means

- PROJECT_PROFILE.md, TASK.md and DECISIONS.md exist; no secret or personal data is in them.
- Every unconfirmed fact is marked `UNKNOWN`.
- The user knows the next step.
