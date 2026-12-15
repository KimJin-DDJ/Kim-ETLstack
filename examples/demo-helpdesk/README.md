# Demo: helpdesk tickets (synthetic)

A small, invented example that runs end to end on the templates. All data here is synthetic.

**Question:** How many tickets do we resolve each month, per team, and how long does it take?

| Piece | File |
|---|---|
| Source table (operational DB) `dbo.tickets` | [`source_tickets.csv`](source_tickets.csv) |
| SharePoint Excel `category_mapping.xlsx` (sheet `mapping`) | [`source_category_mapping.csv`](source_category_mapping.csv) (save as .xlsx to try the SharePoint path) |
| Stage 1 to 4 SQL | [`templates/sql/01`–`04`](../../templates/sql/) |
| Pipelines | [`templates/adf/pipeline/`](../../templates/adf/pipeline/) |
| Measures | [`templates/powerbi/measures_example.dax`](../../templates/powerbi/measures_example.dax) |
| Data dictionary example | [`DATA_DICTIONARY.md`](DATA_DICTIONARY.md) |

## Try it without any source system

1. Create the target database and run SQL `00`–`04` (doc 04).
2. Load `source_tickets.csv` into `stg.helpdesk_tickets`, and `source_category_mapping.csv` into `stg.sharepoint_category_mapping` (SSMS **Import Flat File**, or an ADF Copy from Blob). Set `_load_id` to `manual` and `_loaded_at_utc` to the current time.
3. `EXEC stg.usp_clean_tickets '2026-01-01', '2026-03-01'; EXEC core.usp_load_dim_category; EXEC core.usp_load_fact_ticket; EXEC core.usp_assert_fact_ticket_grain;`
4. Check: `core.fact_ticket` has 11 rows (ticket `T-0003` appears twice in the source and dedupes to its latest update); `T-0011` has category `UNKNOWN` (code `NET9` isn't in the mapping).
5. Connect Power BI to `serve.fact_ticket` and `serve.dim_category` and add the measures.

Expected results: Tickets Created = 11, Tickets Resolved = 7. `T-0006` is marked Resolved but has no resolved time, so it does not count. `T-0003` is resolved in its latest version.
