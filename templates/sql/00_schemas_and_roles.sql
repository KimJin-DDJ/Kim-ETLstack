/* Kim-ETLstack | 00_schemas_and_roles.sql
   Run once per target database, by an admin, after approval (it is a write).
   Creates the three layer schemas and least-privilege access for the factory and for Power BI.
   Replace <factory-name> with the Data Factory resource name (its managed identity has the same name).
   Replace <powerbi-reader-group> with an Entra group used by the Power BI dataset credential.
*/
IF SCHEMA_ID('stg')   IS NULL EXEC('CREATE SCHEMA stg');
IF SCHEMA_ID('core')  IS NULL EXEC('CREATE SCHEMA core');
IF SCHEMA_ID('serve') IS NULL EXEC('CREATE SCHEMA serve');
GO

-- Factory managed identity: writes stg and core, runs load procedures. No access to anything else.
CREATE USER [<factory-name>] FROM EXTERNAL PROVIDER;
GRANT SELECT, INSERT, UPDATE, DELETE, ALTER ON SCHEMA::stg  TO [<factory-name>];  -- ALTER needed for TRUNCATE
GRANT SELECT, INSERT, UPDATE, DELETE        ON SCHEMA::core TO [<factory-name>];
GRANT EXECUTE                               ON SCHEMA::stg  TO [<factory-name>];
GRANT EXECUTE                               ON SCHEMA::core TO [<factory-name>];
GO

-- Power BI and analysts: read the serving layer only.
CREATE USER [<powerbi-reader-group>] FROM EXTERNAL PROVIDER;
GRANT SELECT ON SCHEMA::serve TO [<powerbi-reader-group>];
GO
