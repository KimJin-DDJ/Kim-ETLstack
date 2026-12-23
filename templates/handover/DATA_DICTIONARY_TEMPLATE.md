# Data dictionary: <project>

Snapshot: <date> · Evidence labels: [verified: query ID or file] / [static reasoning] / [unverified]
This dictionary is a map, not proof. A file citation proves what the definition says; only a query ID proves what the data holds. A query result from the source overrides this page.

**Reading order for any table:** (1) grain: what is one row? (2) keys: what is unique, what joins to what? (3) type: how is it stored? (4) NULL: what does empty mean? (5) rule: where does a derived value come from?

## 1. Layers
Source → stg (land, clean) → core (facts, dims) → serve (views) → Power BI. One line on each layer's role.

## 2. Objects
| Object | Layer | Type | Grain (one row per …) | Key | Written by | Read by | Evidence |
|---|---|---|---|---|---|---|---|

## 3. Columns that matter
One table per object. Include only keys, dates that assign periods, status/category codes, and columns used in measures. How to fill each column:

- **Type:** as stored, plus PK or the table it joins to.
- **Meaning:** in business words, not the column name again. Flag personal data here.
- **Source → rule:** the source column, then what the load does to it. Write "unchanged" if nothing.
- **Values / NULL:** allowed values or format, and every meaning of NULL.
- **Evidence:** the file or query that supports the row.

### `<schema.object>`
| Column | Type | Meaning | Source → rule | Values / NULL | Evidence |
|---|---|---|---|---|---|
| `is_resolved` (sample row, delete) | bit | Counts as resolved in reports | `status`, `resolved_at_utc` → 1 only if status is `Resolved` and the time is present | 0 or 1. Never NULL | [verified: `sql/03_core_fact_ticket.sql`] |

## 4. Business terms
| Term | Definition (agreed) | Implemented where | Decided by / when |
|---|---|---|---|

## 5. Keys
| Join | Left key | Right key | Cardinality | Notes |
|---|---|---|---|---|

| Dedupe rule | Object | Key | Tie-break |
|---|---|---|---|

## 6. Known pitfalls and cross-layer differences
| Issue | Layers | Effect on numbers | What to do / tracked in |
|---|---|---|---|

## 7. Gaps
What no source answers yet, and the query or person that would answer it.
