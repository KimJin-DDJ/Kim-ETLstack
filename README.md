# Kim-ETLstack

**English** · [简体中文](README.zh-CN.md)

**Trace every number in Power BI.** Give your coding agent 10 skills, 7 engineering standards and a working set of templates for Azure Data Factory, SQL and Power BI.

Why does a report show **7 resolved tickets** when the source says **8**? In the [synthetic helpdesk example](examples/demo-helpdesk/), 12 rows represent 11 tickets. The latest version of each ticket wins. Eight have a resolved status, but one has no resolution time. The [DAX measure](templates/powerbi/measures_example.dax) counts seven. You can follow the calculation back to the [CSV](examples/demo-helpdesk/source_tickets.csv).

## Install with your agent

Paste this into Codex, Google Antigravity or Claude Code with local file and terminal access.

```text
Install Kim-ETLstack from https://github.com/KimJin-DDJ/Kim-ETLstack following the README. Verify all 10 skills locally.
```

### Local setup for agents and humans

1. Use Git to clone the kit into a permanent folder. Keep it there. Installed skills reference its guides and templates by absolute path.
2. Confirm the agent's skills directory. The commands below use `~/.agents/skills`. For Claude Code, omit the directory flag to use `~/.claude/skills`.
3. **Stop if any folder name in [skills/](skills/) already exists at the destination.** Setup replaces matching folders. Back them up or choose another directory before proceeding. Keep setup local. Do not sign in to Azure, access databases or deploy resources.

**Windows · PowerShell**

```powershell
git clone https://github.com/KimJin-DDJ/Kim-ETLstack.git "$HOME/Kim-ETLstack"
& "$HOME/Kim-ETLstack/setup.ps1" -SkillsDir "$HOME/.agents/skills"
```

**macOS / Linux · Bash**

```bash
git clone https://github.com/KimJin-DDJ/Kim-ETLstack.git "$HOME/Kim-ETLstack"
bash "$HOME/Kim-ETLstack/setup.sh" --skills-dir "$HOME/.agents/skills"
```

Check that each of the 10 installed folders contains a `SKILL.md` with the local kit path in place of `{{KIT_ROOT}}`. Restart the agent and ask it to list the available ETL skills. To uninstall, rerun the same setup command with `-Uninstall` or `--uninstall`. This removes matching folders, including local edits.

## Try a first project

Open an empty project folder and ask your agent to do the following.

```text
Use etl-start to plan a helpdesk dashboard using the sample CSVs. Explain how to reconcile the ticket counts at each stage. Work locally and ask me before making changes.
```

To see the numbers for yourself, run [seed.sql](examples/demo-helpdesk/seed.sql) in an empty test database and [follow three tickets](examples/demo-helpdesk/README.md#follow-three-tickets-from-source-to-report) from source to report.

| Stage | Where to look | What to check |
| --- | --- | --- |
| Land | [Staging tables](templates/sql/01_stg_tables.sql) | Preserve all 12 source rows and load metadata. |
| Clean | [Cleaning procedures](templates/sql/02_clean_procs.sql) | Keep the latest update for each of the 11 tickets. |
| Model | [Core model](templates/sql/03_core_model.sql) | Keep one fact per ticket and map unmatched categories to UNKNOWN. |
| Serve | [Serving views](templates/sql/04_serve_views.sql) | Trace the report’s 7 resolved tickets to the timestamp rule. |

## Find what you need

| Question | Read |
| --- | --- |
| How does it all fit together? | [Architecture](ARCHITECTURE.md#the-whole-picture) |
| How do I read a schema and describe a column? | [Example data dictionary](examples/demo-helpdesk/DATA_DICTIONARY.md#how-to-read-a-schema) and [template](templates/handover/DATA_DICTIONARY_TEMPLATE.md) |
| What are the steps from a new source to a finished release? | [ADF pipeline guide](docs/05_build_pipeline.md#from-a-new-source-to-a-finished-release) |
| What do I keep after each release? | [Snapshot rule](standards/STUDIO_AND_RELEASE.md#8-snapshot-after-release) and [example record](examples/demo-helpdesk/release-record-example.md) |

## Choose a skill

| Skill | Use it to |
| --- | --- |
| [etl-start](skills/etl-start/SKILL.md) | Define the question, sources and approval process. |
| [etl-connect-source](skills/etl-connect-source/SKILL.md) | Plan a connection and keep secrets out of chat and Git. |
| [etl-model](skills/etl-model/SKILL.md) | Check which facts and dimensions can be reused. |
| [etl-pipeline](skills/etl-pipeline/SKILL.md) | Adapt the [ADF templates](templates/adf/) to a dataset. |
| [etl-powerbi](skills/etl-powerbi/SKILL.md) | Build traceable Power BI queries and measures. |
| [etl-query](skills/etl-query/SKILL.md) | Write a numbered SQL or DAX query and record the evidence. |
| [etl-review](skills/etl-review/SKILL.md) | Review changes against the [standards](standards/). |
| [etl-release](skills/etl-release/SKILL.md) | Check approval, run evidence and reconciliation before release. |
| [etl-handover](skills/etl-handover/SKILL.md) | Draft a data dictionary and onboarding guide. |
| [etl-closeout](skills/etl-closeout/SKILL.md) | Update tasks, decisions and project notes. |

## Build your own pipeline

Start with the [architecture](ARCHITECTURE.md). Follow the guides in order or jump to the layer you need.

[Prerequisites](docs/00_prerequisites.md) · [GitHub](docs/01_github_repo.md) · [ADF and Git](docs/02_adf_setup_and_git.md) · [Sources](docs/03_connect_sources.md) · [Target database](docs/04_target_database.md) · [Pipeline](docs/05_build_pipeline.md) · [Power BI](docs/06_power_bi.md) · [Operations](docs/07_operate_and_handover.md)

Review the [optional project instructions](CLAUDE.md.snippet) and adjust the kit path before adding them to your project. The standards guide agent behavior. Enforce access with your own permissions, keep personal data out of query output and require explicit approval for writes, publishing and refreshes. Validate templates in your environment before production use: the SQL has been syntax-checked but not yet run on a database engine, and the ADF templates have not yet been imported into a live factory.

[MIT License](LICENSE)
