# 06 Power BI

## Set up the project as text
1. Power BI Desktop → **Options → Preview features** → enable **Power BI Project (.pbip) save option** (and TMDL, if offered).
2. **File → Save as → Power BI project** into `powerbi/<report>/` in your repository.
3. Commit the PBIP folders; the `.gitignore` from doc 01 keeps caches out.

## Connect to the serving views
1. **Get data → Azure SQL database** → server and database → **Import** → sign in with your Entra account.
2. Select only `serve.*` views. Name each query exactly like its view (`fact_ticket`, `dim_category`).
3. Open **Advanced editor** for each: it must be connection + one navigation only ([`base_query.pq`](../templates/powerbi/base_query.pq)). Remove any auto-generated steps that rename columns or change types; fix types in the view instead.

## Model
- Relationships: `dim_category[category_code]` (one) → `fact_ticket[category_code]` (many), single direction.
- Add a date table if you need time intelligence, and relate it to the fact's period date (`created_date`).
- Never relate two facts directly.

## Measures
Write them with `/etl-powerbi`; examples in [`measures_example.dax`](../templates/powerbi/measures_example.dax). Each formula names its source columns and filters.

## Before publishing
- Traceability check: click each table, column and measure; can you name the serving view and columns?
- Regression slices: compare a few category × month cells with a numbered SQL query on the serving view, not only the total.
- Publish to the workspace (with your go). In the Service, set the dataset credential (OAuth2 / Entra) and a scheduled refresh **after** the ADF trigger time.
