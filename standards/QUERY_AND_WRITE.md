# Query and write standard

## 1. Access

- Database access is its own task. Having a working credential, a `SELECT` at the start of a query, a read-intent flag, or a transaction that rolls back does **not** make an operation authorized or read-only.
- Prefer a separate read-only identity for querying. Before reading data, confirm the server, database and current identity. Stop if any is unclear or the identity has more rights than expected. Never test permissions by trying a write.
- Never read, print, copy or hash secret values. Don't weaken TLS or certificate checks.
- Default timeout 90 seconds, no automatic retries, at most 1,000 detail rows (and only when detail is needed). Compute aggregates over the full approved scope, never over a truncated sample presented as complete. Ask before broad scans or wide date ranges.
- Avoid dynamic SQL, unreviewed procedures, linked servers, `OPENQUERY`, `xp_` procedures and anything with unclear side effects.

## 2. Numbered queries

Every SQL or DAX query that returns data gets a unique ID (`S-` source, `T-` target, `D-` DAX + date + sequence) and a record: full query text, target, purpose, expected grain, run time, status, and the safe result or error. A changed query gets a new ID. Reading local files that return no business data needs no ID.

## 3. Pasted ID lists

Use [templates/sql/paste_ids_template.sql](../templates/sql/paste_ids_template.sql). IDs are text (leading zeros preserved). The first result set validates the input (count received, distinct, duplicates, invalid, over the limit) together with the target and identity; when the input is empty, invalid or over the limit, no business rows are returned.

## 4. Writes

Every write or state change is denied until the responsible owner approves **one exact frozen package**. That covers DDL, DML, temp or staging writes, procedures, jobs, permission changes, and indirect actions (a pipeline run or a refresh that writes). The package contains:

- package ID; complete SQL and its SHA-256;
- exact server, database, schema, objects and actions;
- allowed number of attempts (default 1);
- preconditions, expected assertions (row counts before and after), evidence to capture;
- stop conditions and the rollback or recovery plan.

Any change to bytes, target, objects, attempts or recovery needs a new approval. No automatic retry, cleanup or repair. A database approval does not authorize an ADF, Power BI or other action.

## 5. Source vs serving

The source system's own query output is the authority for source facts. The serving database and Power BI must not silently override it. When layers disagree, record the discrepancy with its source and time, and track it as an open item.
