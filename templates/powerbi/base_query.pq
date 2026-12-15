// Kim-ETLstack | Power BI base query
// One per serving view. The query (table) name must equal the view name, e.g. fact_ticket for serve.fact_ticket.
// Nothing else in M: no column selection, renames, type changes or filters.
let
    Source = Sql.Database("<server-name>.database.windows.net", "<database-name>"),
    Data = Source{[Schema = "serve", Item = "fact_ticket"]}[Data]
in
    Data
