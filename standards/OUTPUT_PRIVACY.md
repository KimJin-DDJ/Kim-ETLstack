# Output privacy standard

Applies to everything an AI agent can see or write: query results, notes, CSVs, screenshots, logs, records, knowledge files and snapshots. It does not require removing personal fields from the production data flow; it limits what reaches the agent and shared files.

## Rules

1. **Aggregates first.** Answer with counts, sums and distributions whenever that answers the question.
2. **No direct identifiers in agent-visible output:** names, full IDs (student, employee, customer, account numbers), emails, phone numbers, addresses, or other details that let someone identify a person.
3. **Display token for detail rows:** `#` + the first 10 hex characters of SHA-256 of the internal key.
   - Hash the key's text as single-byte/UTF-8 characters and write the hex in lower case, so every engine gives the same token for the same key:
     - T-SQL: `'#' + LOWER(LEFT(CONVERT(varchar(64), HASHBYTES('SHA2_256', CAST(<key> AS varchar(100))), 2), 10))`. Cast to `varchar`, not `nvarchar`: `nvarchar` hashes UTF-16 bytes and gives a different token. For keys with non-ASCII characters, use a UTF-8 collation.
     - MySQL: `CONCAT('#', LEFT(SHA2(CAST(<key> AS CHAR), 256), 10))`.
     - Python: `'#' + hashlib.sha256(str(key).encode('utf-8')).hexdigest()[:10]`.
   - Keep NULL or blank keys as missing; don't hash them.
   - Check for collisions when it matters.
   - The token is for display only, never for joins, dedupe or relationships. Inside the database, use the full key.
   - A token is pseudonymous, not anonymous: still keep row-level output small.
4. **Two query modes.** `AGENT_MASKED`: safe for the agent to run or read. `OWNER_LOCAL_VIEW`: a separate query file the named data owner runs and views locally; the agent never runs it, opens its output or captures it with tools. Whether local-view queries are allowed at all is the project's decision.
5. **If personal data shows up anyway** (pasted by a user, in an error message): don't repeat it, don't save it, and ask for the masked version.
6. **Secrets** (passwords, keys, tokens, connection strings, SAS URLs) never appear in output, files, commits or chat.

## Self-check before saving or committing

Search changed files for `@`, runs of 8 or more digits, `password`, `Password=`, `AccountKey`, `SharedAccessSignature`, `client_secret`. Every hit is either removed or explained as synthetic.
