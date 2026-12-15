# 02 Create the Data Factory and connect it to Git

## Create the resources (Azure portal)

1. **Resource group:** one per project and environment, for example `rg-<project>-dev`.
2. **Key Vault:** in the resource group; permission model **Azure role-based access control**.
3. **Data Factory:** in the same region. On the Git configuration tab choose **Configure Git later** (you connect it below).
4. After the factory is created, open **Identity**: the system-assigned managed identity is on by default. Note its name (same as the factory).
5. In Key Vault → **Access control (IAM)** → add role assignment **Key Vault Secrets User** → member: the factory's managed identity.

## Connect Git (ADF Studio)

1. Open the factory → **Launch Studio**.
2. **Manage** (toolbox icon) → **Git configuration** → **Configure**.
3. Repository type **GitHub** (or Azure DevOps Git); authorize; pick your repository.
4. **Collaboration branch:** `main`. **Publish branch:** `adf_publish`. **Root folder:** `/adf`.
5. **Import existing resources:** yes, if the factory already has content you want to keep.
6. Save. From now on, Studio edits are saved to the branch you select at the top left.

## How work moves

| You do | What happens | Gate |
|---|---|---|
| Edit on `feature/x`, **Save** | JSON committed to `feature/x` | Save |
| **Debug** | Runs the pipeline on real data | Debug (needs go) |
| **Create pull request** → merge into `main` | Definition reviewed and merged | Merge |
| **Publish** (from `main`) | Live factory updated; ARM templates written to `adf_publish` | Publish (review the full pending list) |
| Trigger **Start** | Scheduled runs begin | Trigger |

Your agent can draft and check JSON locally in `adf/` on a feature branch and push it. Studio picks up the branch. The agent never clicks Debug, Publish or Trigger without your explicit go.

## Integration runtimes

- **AutoResolveIntegrationRuntime** (Azure IR) reaches cloud services: SharePoint, Graph, Azure SQL.
- For a private-network source: **Manage → Integration runtimes → New → Self-Hosted**, install it on a machine that can reach the source, register it with the key shown (enter the key yourself; never paste it into chat), and name it in the linked service's `connectVia`.
- For a Managed Instance target with a private endpoint, use a managed virtual network IR and approve the managed private endpoint.
