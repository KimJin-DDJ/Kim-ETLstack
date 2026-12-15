# 03 Connect sources and the target

Golden rule: **secrets live in Key Vault, and only you type them there.** Linked services reference the secret by name. The agent never sees the value.

Templates: [`templates/adf/linkedService/`](../templates/adf/linkedService/) and [`templates/adf/dataset/`](../templates/adf/dataset/). Copy one into `adf/linkedService/` on a feature branch, replace the `<placeholders>`, commit, then open it in Studio.

## Key Vault (once)
Template `ls_keyvault.json`. Requires the role assignment from doc 02.

## Target: Azure SQL Database or Managed Instance
Template `ls_azuresql_target.json` (managed identity, no secret).
1. Set yourself (or an Entra group) as the server's **Microsoft Entra admin**.
2. Run [`templates/sql/00_schemas_and_roles.sql`](../templates/sql/00_schemas_and_roles.sql) after approval. It creates the factory's database user with rights to `stg` and `core` only, and read-only access to `serve` for Power BI.
3. Server **Networking**: allow Azure services, or use a private endpoint per your organization's rules.

## Source: SQL Server inside a private network
Template `ls_sqlserver_source.json`.
1. Ask the source owner for a **read-only login** limited to the tables you need.
2. Store its password in Key Vault (**Secrets → Generate/Import**), with a name such as `src-sqlserver-ro-password`.
3. Install the self-hosted integration runtime (doc 02) and name it in `connectVia`.

## Source: MySQL
Template `ls_mysql_source.json` (connector version 2). Same pattern: read-only user, password in Key Vault, self-hosted IR if private. Watch for MySQL `datetime` values without a timezone: write down which timezone they are in.

## Source: SharePoint list
Template `ls_sharepoint_list.json`.
1. An Entra admin creates an **app registration** and grants it site-scoped access (`Sites.Selected`) to that one site, read only.
2. Store the app's certificate (preferred) or secret in Key Vault.
3. Microsoft has been changing how SharePoint app-only access works (the old SharePoint add-in/ACS model was retired in 2026). Check the current ADF "SharePoint Online List" connector page for the credential types it supports before you configure it, and record what you used in `PROJECT_PROFILE.md`.

## Source: Excel or CSV file in SharePoint / OneDrive
Templates `ls_graph_http.json`, `ds_sharepoint_excel.json`, pipeline `pl_template_sharepoint_file.json`.
1. Same app registration as above, with Microsoft Graph `Sites.Selected` (application) permission and access granted to the site.
2. Store the client secret in Key Vault.
3. Find the site ID (Graph Explorer: `GET https://graph.microsoft.com/v1.0/sites/<tenant>.sharepoint.com:/sites/<site>` and use the `id`), and the file path inside the document library.
4. Use `.xlsx` files. ADF's Excel format cannot read the older `.xls` format over HTTP; ask the file owner to save it as `.xlsx`.
5. The pipeline reads the secret with the factory identity, gets a short-lived token, and downloads the file. The token steps are marked **secure input/output**, so tokens never appear in run history.

## Datasets
One per source object or per parameterized family. Name them `ds_<source>_<object>`. The Stage 1 sink uses the parameterized `ds_target_table`.

## Check, without reading data
- Open the linked service in Studio → **Test connection** (with your go) → note only the status.
- Do not use **Preview data** on tables that hold personal data.
