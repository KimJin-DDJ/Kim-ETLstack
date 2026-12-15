# Data dictionary: demo helpdesk (synthetic example)

Snapshot: 2026-12-14 · Evidence labels: [verified: query ID or file] / [static reasoning] / [unverified]
This dictionary is a map, not proof. A query result from the source overrides it.

## 1. Layers
`dbo.tickets` (ticketing DB) and `category_mapping.xlsx` (SharePoint) → `stg` (as-is copy, then cleaned) → `core` (one fact, one dimension) → `serve` (thin views) → Power BI report "Helpdesk monthly".

## 2. Objects
| Object | Layer | Type | Grain (one row per …) | Key | Written by | Read by | Evidence |
|---|---|---|---|---|---|---|---|
| `dbo.tickets` | Source | table | ticket version as stored by the source | `ticket_id` | Ticketing app | ADF `S1_Land_tickets` | [unverified: confirm with source owner whether history rows exist] |
| `stg.helpdesk_tickets` | Stage 1 | table | source row in a load window | none (duplicates allowed) | `S1_Land_tickets` | `stg.usp_clean_tickets` | [verified: templates/sql/01_stg_tables.sql] |
| `stg.tickets_clean` | Stage 2 | table | ticket | `ticket_id` (PK) | `stg.usp_clean_tickets` | `core.usp_load_fact_ticket` | [verified: 02_clean_procs.sql] |
| `stg.sharepoint_category_mapping` | Stage 1 | table | row of the mapping sheet | none | `S1_Land_category_mapping` | `core.usp_load_dim_category` | [verified: 01_stg_tables.sql] |
| `core.dim_category` | Stage 3 | table | category | `category_code` (PK) | `core.usp_load_dim_category` | `serve.dim_category` | [verified: 03_core_model.sql] |
| `core.fact_ticket` | Stage 3 | table | ticket | `ticket_id` (PK) | `core.usp_load_fact_ticket` | `serve.fact_ticket` | [verified: 03_core_model.sql] |
| `serve.fact_ticket` | Stage 4 | view | ticket | `ticket_id` | DDL only | Power BI `fact_ticket` | [verified: 04_serve_views.sql] |
| `serve.dim_category` | Stage 4 | view | category | `category_code` | DDL only | Power BI `dim_category` | [verified: 04_serve_views.sql] |

## 3. Columns that matter
| Object.column | Type | Meaning | Allowed values / format | NULL means | Evidence |
|---|---|---|---|---|---|
| `fact_ticket.ticket_id` | varchar(20) | Ticket number shown to users | `T-` + 4 digits; text, keeps leading zeros | never NULL | [verified: grain check T-2026-12-14-03] |
| `fact_ticket.category_code` | nvarchar(50) | Category, upper-cased | codes in `dim_category`; `UNKNOWN` if missing or unmapped | never NULL | [verified: usp_assert_fact_ticket_grain] |
| `fact_ticket.status` | varchar(20) | Source status at the latest update | `Open`, `In Progress`, `Resolved` | not reported by source | [unverified: full value list from source owner] |
| `fact_ticket.created_date` | date | Period assignment: a ticket belongs to the month it was created | | created time missing | [static reasoning: derived in usp_load_fact_ticket] |
| `fact_ticket.resolved_at_utc` | datetime2 | When the ticket was resolved, UTC | | not resolved, or source did not record it | [verified: source_tickets.csv] |
| `fact_ticket.is_resolved` | bit | Resolved for reporting | 1 only if `status = 'Resolved'` **and** `resolved_at_utc` present | n/a | [verified: DECISIONS D-003] |
| `fact_ticket.resolution_hours` | decimal(9,2) | Hours from created to resolved | ≥ 0 | not resolved, or resolved before created (bad data) | [static reasoning] |
| `fact_ticket.requester_key` | varchar(20) | Internal requester key | never shown; not in `serve` | | [verified: 04_serve_views.sql] |

## 4. Business terms
| Term | Definition (agreed) | Implemented where | Decided by / when |
|---|---|---|---|
| Ticket | One request in the ticketing system, counted once at its latest version | `core.fact_ticket` grain | Service manager, 2026-01-10 (D-002) |
| Resolved ticket | Status `Resolved` with a resolved time | `is_resolved` | Service manager, 2026-01-10 (D-003) |
| Month | Calendar month of `created_date`, UTC | `created_date` | D-004 |
| Team | Owning team of the ticket's category, from the SharePoint mapping | `dim_category.team` | Team leads (mapping owners) |

## 5. Keys
| Join | Left key | Right key | Cardinality | Notes |
|---|---|---|---|---|
| fact → category | `fact_ticket.category_code` | `dim_category.category_code` | many-to-one | Unknown member keeps every fact row joinable |

| Dedupe rule | Object | Key | Tie-break |
|---|---|---|---|
| Latest version wins | `stg.tickets_clean` | `ticket_id` | `updated_at_utc` desc, then `_loaded_at_utc` desc |
| One row per code | `core.dim_category` | `category_code` (trimmed, upper) | `MAX(name)` (should never tie; tie = mapping file error) |

## 6. Known pitfalls and cross-layer differences
| Issue | Layers | Effect on numbers | Tracked in |
|---|---|---|---|
| Source sends lower-case codes (`sw`) | source → stg | Unmapped category if not upper-cased | Fixed in clean proc; O-002 asks the source to validate input |
| Tickets marked Resolved without a time | source | Not counted as resolved; ~1 in 10 in sample | O-003 with source owner |
| Unknown codes (`NET9`) | SharePoint mapping | Shown as "Unknown" team | Mapping owners notified monthly |

## 7. Gaps
- Full list of status values and whether `Closed` also exists → query S-2026-12-15-01 on the source (pending).
- Does the source keep history rows, or overwrite in place? → source owner.
