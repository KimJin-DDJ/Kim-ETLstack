/* Kim-ETLstack | 04_serve_views.sql  (Stage 4: thin serving views)
   Power BI loads each view as a base table with the same name.
   Views select columns and do approved simple joins only. Aggregates and rates are DAX measures.
*/
CREATE OR ALTER VIEW serve.fact_ticket AS
SELECT
    f.ticket_id,
    f.category_code,
    f.priority,
    f.status,
    f.created_at_utc,
    f.resolved_at_utc,
    f.created_date,
    f.resolution_hours,
    f.is_resolved
    -- requester_key deliberately not exposed: the report does not need it.
FROM core.fact_ticket AS f;
GO

CREATE OR ALTER VIEW serve.dim_category AS
SELECT category_code, category_name, team
FROM core.dim_category;
GO
