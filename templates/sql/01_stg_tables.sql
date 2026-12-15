/* Kim-ETLstack | 01_stg_tables.sql  (Stage 1: land as-is)
   Demo domain: helpdesk tickets. Replace table and column names with your source's.
   Rule: columns keep source names and meaning; only load metadata is added.
*/

-- Grain: one row per source row in the load window (duplicates possible across windows; Stage 2 resolves).
CREATE TABLE stg.helpdesk_tickets (
    ticket_id        varchar(20)    NOT NULL,   -- text, keeps leading zeros
    requester_id     varchar(20)    NULL,
    category_code    varchar(20)    NULL,
    priority         varchar(10)    NULL,
    status           varchar(20)    NULL,
    created_at_utc   datetime2(0)   NULL,
    resolved_at_utc  datetime2(0)   NULL,
    updated_at_utc   datetime2(0)   NOT NULL,   -- the load-window field
    _load_id         varchar(64)    NOT NULL,   -- ADF pipeline run ID
    _loaded_at_utc   datetime2(0)   NOT NULL
);
CREATE INDEX ix_stg_helpdesk_tickets_updated ON stg.helpdesk_tickets (updated_at_utc);

-- Grain: one row per row of the SharePoint mapping file (full reload each run).
CREATE TABLE stg.sharepoint_category_mapping (
    category_code    nvarchar(50)   NULL,
    category_name    nvarchar(200)  NULL,
    team             nvarchar(100)  NULL
);
