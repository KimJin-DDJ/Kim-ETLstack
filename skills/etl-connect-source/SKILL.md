---
name: etl-connect-source
description: Use when connecting Azure Data Factory to a data source or target - SharePoint Online (list or file), SQL Server, MySQL, PostgreSQL, Azure SQL Database or Managed Instance, Blob/ADLS file drop, or a REST API. Produces linked service and dataset JSON from templates and a click-by-click guide, with secrets in Key Vault. Triggers - "connect SharePoint", "add a source", "linked service", "connect to MySQL". (Kim-ETLstack)
---

# Connect a source or target

Kit root: `{{KIT_ROOT}}`. Read `{{KIT_ROOT}}/docs/03_connect_sources.md` and `{{KIT_ROOT}}/standards/STUDIO_AND_RELEASE.md` first.

## Hard rules

- Never ask for, display, write or commit a password, key, token, client secret or connection string. Linked services use a **Key Vault secret reference** or the factory's **managed identity**. The user types secret values into Key Vault themselves.
- You draft JSON and instructions. The user (or an agent they explicitly authorize for that exact step) clicks Save, Test connection, Debug or Publish in ADF Studio. "Test connection" and "Preview data" read live data: only with the user's go, and never preview tables holding personal data.
- Record the real names (factory, linked service, Key Vault secret name, not its value) in `PROJECT_PROFILE.md`.

## Step 1: Identify the connection

Ask for: source type, where it runs (cloud or on-premises), how ADF will authenticate (managed identity, service principal, SQL login), and what object will be read (list name, folder/file pattern, schema.table, or a query).

Pick the matching recipe in `docs/03_connect_sources.md`:

| Source | Linked service template | Runtime |
|---|---|---|
| SharePoint Online list | `templates/adf/linkedService/ls_sharepoint_list.json` | Azure IR |
| SharePoint / OneDrive file (Excel, CSV) | `ls_graph_http.json` + token steps in `templates/adf/pipeline/pl_template_sharepoint_file.json` | Azure IR |
| SQL Server (on-premises) | `ls_sqlserver_source.json` | Self-hosted IR |
| MySQL | `ls_mysql_source.json` | Self-hosted or Azure IR |
| Azure SQL Database / Managed Instance (target) | `ls_azuresql_target.json` | Azure IR (managed VNet for MI) |
| Key Vault (required once) | `ls_keyvault.json` | Azure IR |

## Step 2: Draft

1. Copy the template into the project's ADF repository folder (`adf/linkedService/`, `adf/dataset/`). Replace only `<placeholders>`; keep the Key Vault reference shape.
2. Draft the dataset from `templates/adf/dataset/`. Name it `ds_<source>_<object>`.
3. Write a short guide for the user listing exactly what to create, in order: Key Vault secret (name only), access grant (for example "give the factory's managed identity *Get* on secrets"), then the linked service, then the dataset.

## Step 3: Verify, without data

- JSON parses; every `referenceName` resolves to a file in the repo.
- No literal secret, password, connection string or personal data appears in any file (grep for `password`, `Password=`, `AccountKey`, `secret":` with a literal value).
- Ask the user to run **Test connection** and report only the status text.

## Done means

- Linked service and dataset JSON are in the repo on a feature branch, with no secrets.
- The user has a numbered checklist for the Azure-side steps.
- PROJECT_PROFILE.md lists the connection and its auth method.
