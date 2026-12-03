# Remote Backend

*Terraform › Backend*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-backend

Advik was a platform engineer at a GST billing software company in Hyderabad. The team of five ran everything on Azure: two AKS clusters, a PostgreSQL Flexible Server, virtual networks, Key Vaults and storage accounts, about 140 resources in Terraform. To avoid the classic problem of different state on different laptops, a senior engineer had set up a rule two years earlier. All Terraform runs happened on one shared Linux VM called `tf-box`. Everyone SSHed in, ran `terraform apply` there, and the single `terraform.tfstate` lived on its disk.

It mostly worked. People waited up to 40 minutes for each other on busy days, and the GitHub Actions pipeline could not run Terraform at all because it could not see the state. Then a cost cleanup script deleted every VM tagged `temporary`. The `tf-box` had carried that tag since its first day. The VM, its disk and the only copy of the state were gone in one minute.

Advik and two teammates spent three full days writing `import` blocks to rebuild state for all 140 resources by hand. During those days nobody could safely change production. The fix that followed was a **remote backend**, and this lesson walks through it step by step.

![Map of this topic. At the top is Remote Backend. Below it are six parts in two rows inside a dashed box. Top row: the core idea, state off one machine, in yellow. How a run works, authenticate, lock, read and write. Choosing a backend, azurerm, gcs, s3 and the cloud block. Bottom row: migrating state with init -migrate-state, in yellow. Sharing with CI, pipelines and terraform_remote_state. And interview questions, what they really ask, in grey.](../images/terraform-remote-backend/1796030382936-720890690.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Remote Backend Actually Is

> 💡 **In one line**
> 
> A remote backend is any Terraform backend that keeps the state file in shared, durable storage outside the machine running Terraform, such as an Azure Storage container, a GCS bucket, an S3 bucket or HCP Terraform, usually with locking so only one run can write at a time.

Terraform state maps each resource in your code to a real object in the cloud. With the local backend that map sits on one disk. With a remote backend it sits in a storage service that every engineer and every pipeline can reach, protected by the cloud provider's access control, encryption and durability.

Your daily commands do not change. You still run `terraform plan` and `terraform apply`. The only difference is where Terraform reads and writes the state, and that it asks the storage service for a lock first.

> A remote backend does not make Terraform smarter. It makes the state impossible to lose with one laptop, one VM or one bad Git merge.

---

## 2. What Changes When State Leaves Your Machine

| Concern | Local backend | Remote backend |
|---|---|---|
| Where state lives | A file on one disk | A storage service everyone can reach |
| Locking | OS file lock on that machine only | Shared lock, for example a blob lease |
| Losing the machine | State is gone | Nothing lost, storage is replicated |
| Access control | Whoever can read the folder | Cloud IAM or Entra ID roles |
| Encryption at rest | Only if the disk is encrypted | On by default in Azure, AWS and GCP storage |
| History | One .backup file | Blob versioning or bucket versioning |
| CI pipelines | Cannot see the state | Read the same state as people do |

One more difference surprises people. With a remote backend, Terraform does not write your state to the working folder. It downloads the state into memory, works on it, and uploads the new version. The only local file is `.terraform/terraform.tfstate`, and that holds the backend settings, not your resources.

---

## 3. How a Remote Backend Works During a Run

![Flow of one run on a remote backend in two rows. Top row from left to right: read the backend config saved by terraform init, then authenticate with Entra ID, IAM or OIDC, then take the lock, a blob lease or lock file, highlighted in yellow. Bottom row: download the state, held in memory only, then plan and apply by calling cloud APIs, then upload the new state and release the lock, shown in black.](../images/terraform-remote-backend/1796030384953-57645657.png)

*Every plan and apply follows this order, whichever remote backend you use.*

If anyone else holds the lock, the run stops before touching state. On Azure the lock is a lease on the state blob. When a teammate's apply is still running, a second run prints something like this; your IDs and times will differ.

```plaintext
Error: Error acquiring the state lock

Error message: state blob is already locked
Lock Info:
  ID:        3c2f8e9a-71d4-5b0e-a6c2-9f41d8e07b13
  Path:      tfstate/platform/prod.terraform.tfstate
  Operation: OperationTypeApply
  Who:       runner@fv-az1287-411
  Version:   1.14.3
  Created:   2026-11-27 08:41:12.503118 +0000 UTC
  Info:

Terraform acquires a state lock to protect the state from being written
by multiple users at the same time. Please resolve the issue above and try
again. For most commands, you can disable locking with the "-lock=false"
flag, but this is not recommended.
```

#### When a lock gets stuck

A lock stays behind if a run is killed halfway, for example a CI job cancelled during apply. First confirm that no run is active by checking the pipeline and asking the person named in `Who`. Only then remove it with the ID from the error.

```bash
terraform force-unlock 3c2f8e9a-71d4-5b0e-a6c2-9f41d8e07b13
```

> **Note**
> 
> `-lock-timeout=5m` tells Terraform to wait for a lock instead of failing at once. It is a good default in CI, where two pipelines may start a few seconds apart.

---

## 4. Choosing a Backend

Pick the backend that matches the cloud your team already uses. That way state sits behind the same identity system and audit logs as everything else.

| Backend | Where state lives | How locking works |
|---|---|---|
| azurerm | A blob in an Azure Storage container | Native blob lease |
| gcs | An object in a Google Cloud Storage bucket | Native lock file next to the state |
| s3 | An object in an Amazon S3 bucket | S3 lock file with use_lockfile; DynamoDB is the older way |
| cloud block | HCP Terraform or Terraform Enterprise workspace | Managed by the platform, runs can be remote |
| pg | A table in a PostgreSQL database | PostgreSQL advisory locks |
| kubernetes | A Secret in a Kubernetes namespace | A Lease object |
| http | Any REST endpoint you build | Optional LOCK and UNLOCK calls |

HCP Terraform is configured with a `cloud` block instead of a `backend` block. It stores state and can also run plans and applies on its own workers, which is more than a storage backend does.

```hcl
terraform {
  cloud {
    organization = "khata-labs"

    workspaces {
      name = "platform-prod"
    }
  }
}
```

---

## 5. Writing the Backend Block

This is the azurerm backend Advik wrote. It authenticates to storage with Microsoft Entra ID, so no storage account key is stored anywhere.

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod"
    storage_account_name = "stkhatatfstate01"
    container_name       = "tfstate"
    key                  = "platform/prod.terraform.tfstate"
    use_azuread_auth     = true
  }
}
```

*The key is the blob name inside the container. Each project or environment gets its own key.*

- **resource_group_name and storage_account_name:** where the storage account lives. Create it once, outside this project.
- **container_name:** the blob container that holds state files.
- **key:** the path of this state blob. Use a clear pattern like `project/environment.terraform.tfstate`.
- **use_azuread_auth:** use Entra ID tokens for blob access. The identity needs the Storage Blob Data Contributor role on the container.

Backend blocks are read before variables exist, so they cannot use `var`, `local` or any expression. To use one codebase for many environments, leave the block partly empty and pass the rest at init time. This is called **partial configuration**.

```hcl
terraform {
  backend "azurerm" {
    use_azuread_auth = true
  }
}
```

```hcl
resource_group_name  = "rg-tfstate-prod"
storage_account_name = "stkhatatfstate01"
container_name       = "tfstate"
key                  = "platform/prod.terraform.tfstate"
```

*Saved as `prod.azurerm.tfbackend`. A staging file sets a different key.*

```bash
terraform init -backend-config=prod.azurerm.tfbackend
```

---

## 6. Migrating Existing State to the Remote Backend

When a project already has local state, adding the backend block and running init again starts a migration. Terraform asks before copying anything. This is the prompt on Terraform 1.14 when moving from local to azurerm.

```bash
terraform init -migrate-state -backend-config=prod.azurerm.tfbackend
```

```plaintext
Initializing the backend...
Do you want to copy existing state to the new backend?
  Pre-existing state was found while migrating the previous "local" backend to the
  newly configured "azurerm" backend. No existing state was found in the newly
  configured "azurerm" backend. Do you want to copy this state to the new "azurerm"
  backend? Enter "yes" to copy and "no" to start with an empty state.

  Enter a value: yes

Successfully configured the backend "azurerm"! Terraform will automatically
use this backend unless the backend configuration changes.
```

Then prove the migration worked before you trust it.

```bash
terraform state list | wc -l
terraform plan -lock-timeout=60s
```

```plaintext
140

No changes. Your infrastructure matches the configuration.
```

Two flags are easy to confuse. `-migrate-state` copies state from the old backend to the new one. `-reconfigure` ignores the old backend completely and starts fresh, which is right only when there is nothing to copy. Once the plan is clean, move the old local file somewhere safe for a week and then delete it, so nobody runs against it by accident.

---

## 7. Sharing State With CI and Other Projects

![Sharing diagram. Three sources in one row at the top: Advik's laptop running terraform plan, a teammate's laptop running terraform apply, and a GitHub Actions runner using OIDC with no stored keys. All three point to one yellow box in the middle, the Azure Storage container holding one state blob plus a lease. Below it, in black, an app project reads outputs with terraform_remote_state.](../images/terraform-remote-backend/1796030386252-770608717.png)

*People, pipelines and other projects all read one copy of the truth.*

Here is the pipeline Advik added. GitHub Actions gets a short lived token through OIDC, and the same token works for the azurerm backend and the azurerm provider. No client secret is stored in the repository.

```yaml
name: terraform

on:
  pull_request:
    paths:
      - "infra/**"
  push:
    branches: [main]
    paths:
      - "infra/**"

permissions:
  id-token: write
  contents: read

jobs:
  plan:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra
    env:
      ARM_USE_OIDC: "true"
      ARM_CLIENT_ID: ${{ vars.AZURE_CLIENT_ID }}
      ARM_TENANT_ID: ${{ vars.AZURE_TENANT_ID }}
      ARM_SUBSCRIPTION_ID: ${{ vars.AZURE_SUBSCRIPTION_ID }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false -backend-config=prod.azurerm.tfbackend
      - run: terraform plan -input=false -lock-timeout=5m -out=tfplan
```

*`id-token: write` lets the job request an OIDC token. The ARM variables tell Terraform which app registration and subscription to use.*

Other projects can read this project's outputs without touching its code. The app team reads the AKS subnet ID like this.

```hcl
data "terraform_remote_state" "platform" {
  backend = "azurerm"

  config = {
    resource_group_name  = "rg-tfstate-prod"
    storage_account_name = "stkhatatfstate01"
    container_name       = "tfstate"
    key                  = "platform/prod.terraform.tfstate"
    use_azuread_auth     = true
  }
}

output "aks_subnet_id" {
  value = data.terraform_remote_state.platform.outputs.aks_subnet_id
}
```

*Only root module outputs are visible, but whoever can read the state blob can read every secret in it. Grant read access carefully.*

---

## 8. Advik's Setup, Done Properly

Advik rebuilt the process in one sprint so that losing any single machine could never hurt again.

1. **Create the state store once:** a storage account in its own resource group, with blob versioning, blob soft delete for 30 days and a delete lock on the resource group.
2. **Grant access by role:** Storage Blob Data Contributor for the CI identity and the platform team, read only for the app team.
3. **Add the backend block:** partial config with one `.tfbackend` file per environment.
4. **Migrate:** ran `terraform init -migrate-state`, checked 140 resources in `terraform state list` and a clean plan.
5. **Move runs to CI:** plans on every pull request, applies only from main after approval.
6. **Retire tf-box:** deleted the VM on purpose this time, after confirming nothing pointed at it.

> 💡 **What changed**
> 
> Nobody waits 40 minutes for a VM any more, and the pipeline sees the same state as every engineer. When someone later deleted a state blob by mistake while testing, soft delete brought it back in two minutes. The three day import marathon became something the team tells new joiners about.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: every engineer keeps running plan and apply as before; only the state location changes.
- Reality: locking depends on the backend type, so check what yours supports.
- Reality: a remote backend still stores secrets in the state, so storage access must be tight.
- Reality: backend blocks cannot use variables, so use partial config files instead.

**❌ Cons**

- Myth: a remote backend means changing the whole Terraform workflow.
- Myth: every remote backend locks state automatically.
- Myth: once state is remote, the secrets inside it are safe.
- Myth: you can put var.environment inside the backend block.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating the state bucket in the same project it stores | Destroying the project deletes its own state | Create the state store in a separate bootstrap project |
| Using -reconfigure when state exists | Terraform starts empty and plans to recreate everything | Use -migrate-state and check the plan |
| Putting storage keys in the backend block | Secrets end up in Git and in .terraform | Use Entra ID, IAM roles or OIDC |
| One key for every environment | Staging and prod overwrite each other | One key per project and environment |
| Force unlocking without checking | Two applies corrupt the state | Confirm no run is active, then force-unlock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use a remote backend? | Shared single state, locking, durability, access control, CI access |
| Can a backend block use variables? | No, use partial config with -backend-config files or flags |
| -migrate-state versus -reconfigure? | Copy existing state versus start fresh and ignore the old backend |
| How do you handle a stuck lock? | Confirm no active run, then terraform force-unlock with the lock ID |
| How does another project read outputs? | terraform_remote_state data source with the same backend config |

#### A weak answer and a strong one

> A remote backend stores the state in the cloud so the team can share it.

> A remote backend keeps state in shared storage like an Azure Storage container or an S3 bucket, so every engineer and pipeline works from one copy. Most also lock, for example azurerm with a blob lease, so two applies cannot collide. Backend blocks cannot use variables, so I use partial config files per environment, and I migrate with init -migrate-state and confirm with a clean plan. We moved 140 resources off a single VM that had held our only state file.

The strong answer names a real mechanism, a real limitation and a real migration, which is exactly where interviewers like to dig.

---

## 11. Try This Today

You can try a real remote backend for free on your laptop with Docker and the `pg` backend, which stores state in PostgreSQL.

```bash
docker run -d --name tfstate -e POSTGRES_PASSWORD=labpass -p 5432:5432 postgres:17
export PG_CONN_STR="postgres://postgres:labpass@localhost:5432/postgres?sslmode=disable"
```

*A throwaway database for a lab only. Never use a password like this for anything real.*

```hcl
terraform {
  backend "pg" {}
}

resource "terraform_data" "demo" {
  input = "remote state lab"
}
```

*The empty pg block reads its connection string from PG_CONN_STR.*

- **Run:** `terraform init` and `terraform apply`. Notice that no `terraform.tfstate` appears in the folder.
- **Look inside:** run `docker exec -it tfstate psql -U postgres -c 'select name from terraform_remote_state.states;'` to see the state row.
- **Share it:** copy the folder elsewhere, export the same variable, run `terraform plan` and see *No changes*.
- **Clean up:** `terraform destroy`, then `docker rm -f tfstate`.

---

## 12. Key Takeaways

- A remote backend keeps state in shared, durable storage, so losing a laptop or VM loses nothing.
- Runs authenticate, take a lock, download state into memory, apply and upload the new state.
- Pick the backend that matches your cloud: azurerm, gcs, s3, or the cloud block for HCP Terraform.
- Backend blocks cannot use variables; use partial configuration with .tfbackend files.
- Move existing state with terraform init -migrate-state and prove it with a clean plan.
- Next up is **S3 Backend**, which builds the most common remote backend on AWS step by step, with versioning, encryption, IAM permissions and S3 native locking.
