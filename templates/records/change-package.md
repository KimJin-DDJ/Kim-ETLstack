# Change package: <ID> <short title>

| Field | Value |
|---|---|
| Date / author | |
| Layer(s) | ADF / SQL / Power BI |
| Branch and base commit | |
| Related decision or open item | |
| Status | DRAFT / READY FOR REVIEW / APPROVED (by, date) / RELEASED |

## 1. Why
The question or defect, in two or three sentences. If it is a reported problem: which plan and phase it belongs to, and whether this is the root-cause fix or a temporary workaround (if temporary: what replaces it and what must be removed later).

## 2. Reuse check (SQL / model changes)
Existing objects checked, their grain, and why each could or could not be reused or upgraded.

## 3. Load contract (ADF changes)
| Item | Current [evidence] | Target |
|---|---|---|
| Source object / query, date field | | |
| Extraction window (timezone, bounds) | | |
| Target table, pre-copy delete predicate | | |
| Load mode, replay behaviour | | |
| Grain and key | | |
| Writers of the target table | | |

## 4. Exact changes
Files and objects, with the diff or the frozen SQL plus SHA-256.

## 5. Static checks done
Parse, references, scope of diff, privacy grep, BOM check (PBIP).

## 6. Acceptance plan
Numbered queries with expected results: counts at grain, duplicates = 0, out-of-window = 0, regression slices in Power BI.

## 7. Gates needed
Save / Debug / Merge / Publish / Trigger / DB write / PBI publish: which ones, in which order, and the stop point.

## 8. Rollback
Exact steps and how to verify them.

## Evidence labels
Mark each factual claim: [verified: file:line or query ID] / [static reasoning] / [unverified]. Unverified claims become pre-checks.
