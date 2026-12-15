/* Kim-ETLstack | 02_clean_procs.sql  (Stage 2: clean)
   Grain of stg.tickets_clean: one row per ticket_id. Rule: the latest updated_at_utc wins.
   Idempotent: running it twice for the same window gives the same table.
*/
CREATE TABLE stg.tickets_clean (
    ticket_id        varchar(20)   NOT NULL CONSTRAINT pk_stg_tickets_clean PRIMARY KEY,
    requester_id     varchar(20)   NULL,
    category_code    varchar(20)   NULL,
    priority         varchar(10)   NULL,
    status           varchar(20)   NULL,
    created_at_utc   datetime2(0)  NULL,
    resolved_at_utc  datetime2(0)  NULL,
    updated_at_utc   datetime2(0)  NOT NULL
);
GO

CREATE OR ALTER PROCEDURE stg.usp_clean_tickets
    @window_start_utc datetime2(0),
    @window_end_utc   datetime2(0)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;

    WITH ranked AS (
        SELECT
            LTRIM(RTRIM(ticket_id))                         AS ticket_id,
            NULLIF(LTRIM(RTRIM(requester_id)), '')          AS requester_id,
            UPPER(NULLIF(LTRIM(RTRIM(category_code)), ''))  AS category_code,
            NULLIF(LTRIM(RTRIM(priority)), '')              AS priority,
            NULLIF(LTRIM(RTRIM(status)), '')                AS status,
            created_at_utc, resolved_at_utc, updated_at_utc,
            ROW_NUMBER() OVER (PARTITION BY LTRIM(RTRIM(ticket_id))
                               ORDER BY updated_at_utc DESC, _loaded_at_utc DESC) AS rn
        FROM stg.helpdesk_tickets
        WHERE updated_at_utc >= @window_start_utc
          AND updated_at_utc <  @window_end_utc
          AND NULLIF(LTRIM(RTRIM(ticket_id)), '') IS NOT NULL
    )
    MERGE stg.tickets_clean AS t
    USING (SELECT * FROM ranked WHERE rn = 1) AS s
       ON t.ticket_id = s.ticket_id
    WHEN MATCHED AND s.updated_at_utc >= t.updated_at_utc THEN UPDATE SET
        requester_id = s.requester_id, category_code = s.category_code, priority = s.priority,
        status = s.status, created_at_utc = s.created_at_utc, resolved_at_utc = s.resolved_at_utc,
        updated_at_utc = s.updated_at_utc
    WHEN NOT MATCHED BY TARGET THEN INSERT
        (ticket_id, requester_id, category_code, priority, status, created_at_utc, resolved_at_utc, updated_at_utc)
        VALUES (s.ticket_id, s.requester_id, s.category_code, s.priority, s.status, s.created_at_utc, s.resolved_at_utc, s.updated_at_utc);
END;
GO
