# 01 GitHub repository

One repository holds the whole project. ADF writes its JSON into `adf/` by itself once connected (doc 02).

## Layout

```
<project>/
├── README.md                 what this is, how to run it
├── AGENTS.md / CLAUDE.md     agent rules (paste CLAUDE.md.snippet)
├── PROJECT_PROFILE.md        facts about this project (no secrets)
├── TASK.md                   checklist and status
├── DECISIONS.md              decisions and open items
├── adf/                      ADF Git root folder (pipeline/, dataset/, linkedService/, trigger/ …)
├── sql/                      numbered DDL and procedures: 00_schemas.sql, 01_stg_*.sql …
├── powerbi/                  PBIP project(s)
├── records/
│   ├── queries/              <ID>.sql and <ID>_result.md
│   ├── changes/              change packages
│   ├── releases/             release and acceptance records
│   └── discrepancies.md      UI or behaviour that differed from the docs
├── adf_snapshots/            live factory exports, one folder per date (ignored by Git)
├── knowledge/                sourced notes: source quirks, definitions
└── handover/                 built by /etl-handover
```

## Steps

1. On GitHub: **New repository** → private → add a README → create.
2. Clone it: `git clone <url>` and open the folder in VS Code.
3. Create the folders above (empty folders need a `.gitkeep` file).
4. Copy [`templates/project/gitignore.txt`](../templates/project/gitignore.txt) to the project root as `.gitignore`, before the first commit. It keeps secrets, live factory exports, Power BI caches and local data out of Git.
5. Protect `main`: **Settings → Branches → Add rule** → require a pull request before merging.
6. Run `/etl-start` in the folder to create the profile, task and decision files.

## Branch habits

- Work on `feature/<short-name>`; merge to `main` by pull request.
- ADF creates and owns `adf_publish` when you publish. Never edit it by hand.
- Commit messages say what changed and why. Query results with personal data never go into Git.
