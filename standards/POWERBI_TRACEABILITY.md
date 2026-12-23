# Power BI traceability standard

Goal: anyone can click a table, column or measure in the Data pane and say which serving view and columns it comes from, without opening Transform Data.

## 1. Base tables

For every serving object the report uses, load one visible table **named exactly like the object**. Its M is the connection plus one navigation and nothing else:

```powerquery
let
    Source = Sql.Database("<server>", "<database>"),
    Data = Source{[Schema="serve", Item="<view_name>"]}[Data]
in
    Data
```

No column selection, renames, type changes or row filters in M. If shaping is needed, do it upstream in the view, or in DAX where the formula bar shows it.

## 2. Shaping order

1. Use the base table as it is.
2. Light shaping for a visual: DAX (measure, calculated column or table) referencing the base table, with a business name and a description naming the source.
3. A Power Query *Reference* only when DAX cannot do it. Never a second database navigation. Describe the base and the operation.
4. Heavy, reused or governed joins and business rules belong upstream (Stage 3 or Stage 4), through `/etl-model`.

A derived table and its base table may each relate to shared dimensions, but never to each other.

## 3. Measures

- Put each measure on the base table whose grain fits.
- The formula shows the source columns and material conditions: status, approval, blank handling, date scope.
- Meaningful component measures are fine. Cosmetic chains like `Total_fix → Total → Eligible_v2 → Is_Eligible` are not.
- Refactors keep the confirmed status, grain, filter and blank behavior, and are checked against before/after slices.

```dax
Resolved Tickets =
CALCULATE (
    COUNTROWS ( 'fact_ticket' ),
    'fact_ticket'[status] = "Resolved",
    NOT ISBLANK ( 'fact_ticket'[resolved_at_utc] )
)
```

## 4. Model

- State grain, key, uniqueness, cardinality and filter direction for each relationship.
- Do not relate two facts directly. Do not rebuild an upstream join in the model.
- If a total multiplies, find the grain error; never hide it with `DISTINCT`.

## 5. Validation levels (report the one you reached)

1. `STATIC_SOURCE`: files, syntax, references and diff inspected.
2. `DESKTOP_PRESENTATION`: Desktop opened, visuals interacted with; numbers not asserted.
3. `ENGINE_OR_REFRESH`: refresh or DAX evaluation completed; status recorded.
4. `BUSINESS_ACCEPTANCE`: named owner accepted the metrics and regression slices.

None implies another. A matching grand total alone is not a regression check.

## 6. PBIP hygiene

Keep PBIP in Git. Edited TMDL/JSON files are UTF-8 without BOM. Touch only the in-scope objects; avoid broad re-serialization. New report text is in the project's working language, and existing identifiers are not renamed for style.
