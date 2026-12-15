# Serving model standard: reuse before create

Applies to any serving database that feeds BI reports (Azure SQL Database, Managed Instance, a warehouse). It decides where a table, column, view or calculation should live. It grants no write permission; writes follow [QUERY_AND_WRITE.md](QUERY_AND_WRITE.md).

## Goal

A small set of shared facts and dimensions, plus thin views, arranged as a star. The failure this prevents: several people each building their own copy of the same table.

## A. Reuse before create

Check these in order before proposing any new object:

1. **Reuse.** If an existing fact or dimension already has the grain and fields, read it. Do not build a parallel object at the same grain.
2. **Upgrade.** If an existing object is missing something, add it there: a column, a key, a load step.
3. **Create only for a new grain.** A new object is justified only when no existing object has its grain. Make it shared, with a neutral name and no personal suffix.
4. **Merge, then retire.** Merge duplicates into one object. Retire the others only after every consumer has been re-pointed and accepted, preferably after a quarantine (rename or move to a separate schema) instead of an immediate drop.
5. **One writer per table.** Converge to a single writer before upgrading a table; otherwise another load can wipe or mismatch the new columns.

Every create package states which existing objects were checked and why none could be upgraded.

## B. Where logic goes when a view is slow

First measure or identify the slow step and what it computes. Then:

| The slow step computes | Put it in |
|---|---|
| A per-row attribute at the grain of an existing fact | New column(s) on that fact, computed during the load. First choice. |
| An attribute of a dimension member | The shared dimension; the fact stores only the key. |
| An aggregate, rate, running total or filter-context result | A Power BI measure, computed at query time. |
| A grain no existing object has | A new shared fact or dimension (A3). |
| Column selection or a simple approved join | Keep the thin view. |

Power BI calculated tables and columns are recomputed on every refresh and use model memory. Use them only for light, report-specific shaping, never to fix slow serving logic.

## The common mistake

A slow view chain gets "fixed" by materializing its output into a new table. That table has the same grain as an existing fact, so now there are two copies of the same rows, two loads, and two sources that can drift apart. The right fix puts the per-row columns on the existing fact and the member attributes in the dimension.

## Naming

`stg.<source>_<object>`, `stg.<object>_clean`, `core.dim_<entity>`, `core.fact_<event>`, `serve.<subject>`; procedures `core.usp_load_<object>`. Lower snake case. No personal names, initials or version suffixes in object names; versions live in Git.
