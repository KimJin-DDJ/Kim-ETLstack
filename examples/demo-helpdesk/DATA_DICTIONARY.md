# Data dictionary: demo helpdesk (synthetic example)

Snapshot: 2026-12-23 · Evidence labels: [verified: query ID or file] / [static reasoning] / [unverified]
This dictionary is a map, not proof. A file citation proves what the definition says; only a query ID proves what the data holds. A query result from the source overrides this page.

Files cited below: `01`–`04` are in [`templates/sql/`](../../templates/sql/); the CSVs are in this folder. People and dates in §4 are invented.

## How to read a schema

Read a table in this order. Example: `core.fact_ticket`, shortened from [`03_core_model.sql`](../../templates/sql/03_core_model.sql).

```sql
-- Grain: one row per ticket. Key: ticket_id.                        (1) grain
CREATE TABLE core.fact_ticket (
    ticket_id         varchar(20)   NOT NULL  PRIMARY KEY,        -- (2) key
    category_code     nvarchar(50)  NOT NULL,                     -- (2) joins to core.dim_category
    status            varchar(20)   NULL,                         -- (3) type  (4) NULL allowed
    resolved_at_utc   datetime2(0)  NULL,                         -- (4) NULL has a meaning
    resolution_hours  decimal(9,2)  NULL,                         -- (5) derived: which rule?
    is_resolved       bit           NOT NULL                      -- (5) derived: which rule?
);
```

1. **Grain: what is one row?** Here, one ticket at its latest version. Until you know this, do not count anything.
2. **Keys: what is unique, and what joins to what?** `ticket_id` cannot repeat. `category_code` points to one row in `core.dim_category`, so joining to it never multiplies tickets.
3. **Type: how is it stored?** The type does not tell you the meaning. Keep identifiers as text, even when they look like numbers, or leading zeros disappear. The `_utc` suffix states the timezone.
4. **NULL: what does "empty" mean?** `resolved_at_utc` is NULL when the ticket is not resolved yet, or when the source forgot to record it. Write down every meaning.
5. **Rule: where does a derived value come from?** The schema shows that `is_resolved` exists, not how it is decided. Find the procedure that writes the table and put the rule in the dictionary.

## 1. Layers
`dbo.tickets` (ticketing DB) and `category_mapping.xlsx` (SharePoint) → `stg` (as-is copy, then cleaned) → `core` (one fact, one dimension) → `serve` (thin views) → Power BI report "Helpdesk monthly".

## 2. Objects
| Object | Layer | Type | Grain (one row per …) | Key | Written by | Read by | Evidence |
|---|---|---|---|---|---|---|---|
| `dbo.tickets` | Source | table | ticket version as stored by the source | `ticket_id` + `updated_at_utc` | Ticketing app | ADF `S1_Land_tickets` | [unverified: the sample has two versions of one ticket; confirm with the source owner] |
| `stg.helpdesk_tickets` | Stage 1 | table | source row in a load window | none (duplicates allowed) | `S1_Land_tickets` | `stg.usp_clean_tickets` | [verified: `01_stg_tables.sql`] |
| `stg.sharepoint_category_mapping` | Stage 1 | table | row of the mapping sheet | none | `S1_Land_category_mapping` | `core.usp_load_dim_category` | [verified: `01_stg_tables.sql`] |
| `stg.tickets_clean` | Stage 2 | table | ticket | `ticket_id` (PK) | `stg.usp_clean_tickets` | `core.usp_load_fact_ticket` | [verified: `02_clean_procs.sql`] |
| `core.dim_category` | Stage 3 | table | category | `category_code` (PK) | `core.usp_load_dim_category` | `serve.dim_category` | [verified: `03_core_model.sql`] |
| `core.fact_ticket` | Stage 3 | table | ticket | `ticket_id` (PK) | `core.usp_load_fact_ticket` | `serve.fact_ticket` | [verified: `03_core_model.sql`] |
| `serve.fact_ticket` | Stage 4 | view | ticket | `ticket_id` | DDL only | Power BI `fact_ticket` | [verified: `04_serve_views.sql`] |
| `serve.dim_category` | Stage 4 | view | category | `category_code` | DDL only | Power BI `dim_category` | [verified: `04_serve_views.sql`] |

## 3. Columns that matter
All rows describe `core.fact_ticket`. Mark personal data in **Meaning**.

| Column | Type | Meaning | Source → rule | Values / NULL | Evidence |
|---|---|---|---|---|---|
| `ticket_id` | varchar(20), PK | Ticket number shown to users | `dbo.tickets.ticket_id` → trimmed; one row kept per ticket, latest `updated_at_utc` | `T-` + 4 digits. Never NULL: blank IDs are dropped in Stage 2 | [verified: `02_clean_procs.sql`] |
| `category_code` | nvarchar(50), joins to `dim_category` | Category of the ticket | `dbo.tickets.category_code` → trimmed, upper-cased; a code missing from the mapping becomes `UNKNOWN` | Codes in `dim_category`. Never NULL | [verified: `02_clean_procs.sql`, `03_core_model.sql`] |
| `status` | varchar(20) | Source status at the latest update | `dbo.tickets.status` → trimmed; blank becomes NULL | Sample has `Open`, `In Progress`, `Resolved`. NULL = not reported | [verified: rule in `02_clean_procs.sql`]; [unverified: full value list] |
| `created_date` | date | The month a ticket belongs to | `dbo.tickets.created_at_utc` → date part, UTC | NULL = created time missing in the source | [verified: `03_core_model.sql`] |
| `resolved_at_utc` | datetime2(0) | When the ticket was resolved, UTC | `dbo.tickets.resolved_at_utc` → unchanged | NULL = not resolved, or the source did not record it (`T-0006`) | [verified: `source_tickets.csv`] |
| `is_resolved` | bit | Counts as resolved in reports | `status`, `resolved_at_utc` → 1 only if status is `Resolved` **and** the time is present | 0 or 1. Never NULL | [verified: `03_core_model.sql`] |
| `resolution_hours` | decimal(9,2) | Hours from created to resolved | `created_at_utc`, `resolved_at_utc` → minutes between them ÷ 60 | ≥ 0. NULL = no resolved time, no created time, or resolved before created (bad data) | [verified: `03_core_model.sql`] |
| `requester_key` | varchar(20) | Who asked. **Personal data:** never displayed | `dbo.tickets.requester_id` → trimmed | Not exposed in `serve`. NULL = blank in the source | [verified: `04_serve_views.sql`] |

## 4. Business terms
| Term | Definition (agreed) | Implemented where | Decided by / when |
|---|---|---|---|
| Ticket | One request in the ticketing system, counted once at its latest version | Grain of `core.fact_ticket` | Service manager, 2026-01-10 |
| Resolved ticket | Status `Resolved` with a resolved time | `is_resolved` | Service manager, 2026-01-10 |
| Month | Calendar month of `created_date`, UTC | `created_date` | Service manager, 2026-01-10 |
| Team | Owning team of the ticket's category, from the SharePoint mapping | `dim_category.team` | Team leads (mapping owners) |

In your project, link each row to its entry in `DECISIONS.md`.

## 5. Keys
| Join | Left key | Right key | Cardinality | Notes |
|---|---|---|---|---|
| fact → category | `fact_ticket.category_code` | `dim_category.category_code` | many-to-one | Unknown member keeps every fact row joinable |

| Dedupe rule | Object | Key | Tie-break |
|---|---|---|---|
| Latest version wins | `stg.tickets_clean` | `ticket_id` | `updated_at_utc` desc, then `_loaded_at_utc` desc |
| One row per code | `core.dim_category` | `category_code` (trimmed, upper) | `MAX(name)` (should never tie; tie = mapping file error) |

## 6. Known pitfalls and cross-layer differences
| Issue | Layers | Effect on numbers | What to do |
|---|---|---|---|
| Source sends lower-case codes (`sw`) | source → stg | Unmapped category if not upper-cased | Handled in the clean procedure; ask the source to validate input |
| Tickets marked Resolved without a time (`T-0006`) | source | Status says 8 resolved, the report says 7 | Ask the source owner to complete the time |
| Code missing from the mapping (`NET9`) | SharePoint mapping | Category "Unknown", team "Unassigned" | Tell the mapping owners. Once mapped, the next load corrects it |

## 7. Gaps
- Full list of status values, and whether `Closed` also exists: needs a query on the source.
- Whether the source keeps history rows or overwrites in place: ask the source owner.
