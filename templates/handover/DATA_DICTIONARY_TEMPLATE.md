# Data dictionary: <project>

Snapshot: <date> · Evidence labels: [verified: query ID or file] / [static reasoning] / [unverified]
This dictionary is a map, not proof. A query result from the source overrides it.

## 1. Layers
Source → stg (land, clean) → core (facts, dims) → serve (views) → Power BI. One line on each layer's role.

## 2. Objects
| Object | Layer | Type | Grain (one row per …) | Key | Written by | Read by | Evidence |
|---|---|---|---|---|---|---|---|

## 3. Columns that matter
Per object: only keys, dates that assign periods, status/category codes, and columns used in measures.

| Object.column | Type | Meaning | Allowed values / format | Nulls mean | Evidence |
|---|---|---|---|---|---|

## 4. Business terms
| Term | Definition (agreed) | Implemented where | Decided by / when |
|---|---|---|---|

## 5. Keys
| Join | Left key | Right key | Cardinality | Notes |
|---|---|---|---|---|

| Dedupe rule | Object | Key | Tie-break |
|---|---|---|---|

## 6. Known pitfalls and cross-layer differences
| Issue | Layers | Effect on numbers | Tracked in |
|---|---|---|---|

## 7. Gaps
What no source answers yet, and the query or person that would answer it.
