# 07 Operate and hand over

## Daily / weekly
- ADF **Monitor**: check the last runs of `pl_main`. On failure, follow [STUDIO_AND_RELEASE §6](../standards/STUDIO_AND_RELEASE.md): start at the failed activity, capture safe metadata only, and work out re-run safety before re-running.
- Power BI Service: check that the refresh after the ADF run succeeded.
- Weekly: run the grain and reconciliation checks under new query IDs.
- End of each work session: `/etl-closeout` updates TASK, DECISIONS and knowledge notes.

## Alerts (recommended)
In the factory, **Monitor → Alerts & metrics → New alert rule**: failed pipeline runs, emailed to a team mailbox. Add a budget alert on the resource group.

## When something looks wrong in a report

Full rule: [standards/ROOT_CAUSE_FIRST.md](../standards/ROOT_CAUSE_FIRST.md).
1. Find the plan and phase it belongs to (TASK.md, DECISIONS.md). Is it unfinished planned work, or a gap in the plan?
2. Compare layers with numbered queries: source → stg → core → serve → Power BI. The first layer where the number changes is where the cause is.
3. Fix at that layer. Don't patch a downstream layer to hide an upstream problem unless it is an explicit, temporary workaround with its removal step written down.

## Hand over
Run `/etl-handover`. It builds `handover/` from the repository and records (start-here, system map, pipeline inventory, database objects, data dictionary, access checklist, open items, runbooks). Review the gaps list with the business owner before you leave. Example: [`examples/demo-helpdesk/DATA_DICTIONARY.md`](../examples/demo-helpdesk/DATA_DICTIONARY.md).
