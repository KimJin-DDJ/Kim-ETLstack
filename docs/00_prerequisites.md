# 00 Prerequisites

Portal and Studio labels change from time to time. If a screen differs from these guides, follow the closest matching option and write the difference in `records/discrepancies.md`, so the next person knows.

## Accounts and access

| You need | Why | Who usually grants it |
|---|---|---|
| Azure subscription, **Contributor** on one resource group | Create the factory, Key Vault and database | Your Azure admin |
| Rights to create an **Entra app registration**, or an admin who does it | SharePoint file or list access | Entra / M365 admin |
| SharePoint site access consent for the app (site-scoped, read only) | Read lists and files | SharePoint admin |
| A read-only login on each source database | Stage 1 extraction | Source system owner |
| GitHub account (or Azure DevOps) | Source control for everything | You / your org |
| Power BI Pro or PPU licence, and a workspace | Publish and share | Power BI admin |

If your organization has a separate test subscription, build there first.

## Software on your machine

| Tool | Use |
|---|---|
| Git | Version control |
| VS Code | Edit JSON, SQL and Markdown; review diffs |
| Power BI Desktop (with PBIP save enabled) | Build the report as text files |
| SQL client: SSMS, or VS Code with the MSSQL extension | Run approved SQL |
| An AI coding agent that reads `SKILL.md` skills | Drafting, checking, records |
| Self-hosted integration runtime (only for sources inside a private network) | Lets ADF reach on-premises databases |

## Cost, in one paragraph

Azure SQL Database serverless pauses when idle and is the cheapest serious option for a small team. Data Factory charges per activity run and data movement; a daily run of a few pipelines is usually small. Managed Instance has a high fixed monthly cost: use it only if your organization already runs one. Check the Azure pricing calculator for your region before you start, and set a budget alert on the resource group.

## Install the kit

See the [README](../README.md#install-with-your-agent). Then, in your project folder, run `/etl-start`.
