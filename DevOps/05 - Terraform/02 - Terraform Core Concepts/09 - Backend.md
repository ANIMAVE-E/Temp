# Backend

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-backend

Esha was the only cloud engineer at a logistics startup in Pune, working with three backend developers who had all learnt a little Terraform. The whole AWS setup, one VPC, 12 EC2 instances, an RDS database and two load balancers, lived in a Git repository. So did a file called `terraform.tfstate`, because nobody had told the team where else to put it.

One Thursday afternoon Esha and a developer named Rohit both ran `terraform apply` within a minute of each other from their own laptops. Each laptop had a slightly different copy of the state. Rohit pushed first, Esha resolved the Git conflict by keeping the copy from the local laptop, and Terraform quietly lost track of six EC2 instances. Those six servers kept running for three weeks and added about ₹38,000 to the bill before anyone noticed. While digging into it, Esha also found the RDS master password sitting in plain text inside the state file, visible to everyone with read access to the repo.

The fix was not a new tool. It was one small block of configuration called a **backend**, and this lesson builds exactly what Esha built.

![Map of this topic. At the top is Backend. Below it are six parts: the core idea, where state lives. The S3 backend, bucket, key and lockfile. Partial config, one file per environment. State locking, one apply at a time. Migrating state, local to remote safely. And interview questions, what they really ask.](../images/terraform-backend/1796030014969-544726132.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backend Actually Is

> 💡 **In one line**
> 
> A backend is the setting inside the `terraform` block that decides where Terraform stores its state file and how it locks that state, so every person and pipeline works from the same single copy.

Terraform keeps a state file that maps every resource in your code to a real object in the cloud, such as `aws_instance.web` to `i-0a3f1c9e7b2d45e10`. The backend answers two questions about that file: where does it live, and who is allowed to write to it right now.

If you never write a backend block, Terraform uses the **local backend**. State goes into `terraform.tfstate` in your working folder, with a `terraform.tfstate.backup` next to it. That is fine for learning on your own laptop. It breaks as soon as a second person or a CI pipeline touches the same infrastructure, which is exactly what happened to Esha.

> Your code describes what you want. Your state remembers what you have. The backend decides who can see and change that memory.

---

## 2. Why Local State Fails in a Team

| Problem with local or Git stored state | What it causes | How a remote backend fixes it |
|---|---|---|
| Each laptop has its own copy | Plans disagree, resources get orphaned | One shared copy that everyone reads |
| No locking | Two applies overwrite each other | A lock blocks the second run |
| State committed to Git | Passwords and keys leak to every reader | Encrypted storage with IAM access control |
| Laptop lost or disk wiped | Terraform forgets everything it built | Durable storage with version history |
| CI cannot see the state | Pipelines cannot run plan or apply | Runners read the same backend as people |

The state file holds every attribute Terraform knows, and that includes secrets such as generated database passwords. Marking a variable `sensitive` hides it from plan output, not from state. So the place where state lives needs the same care as a password vault.

---

## 3. How a Backend Works During a Run

With a remote backend, every command that can change state follows the same path. The lock is taken before state is read, and released only after the new state is safely written.

![Flow of one terraform apply with a remote backend, in two rows. First row: terraform apply runs on a laptop or CI runner, then it takes the lock by creating a .tflock object, highlighted in yellow, then it reads state from the S3 key. Second row: it calls cloud APIs to create, update or delete, then writes the new state as a new bucket version, highlighted in yellow, then releases the lock so the next run may start.](../images/terraform-backend/1796030040740-863835408.png)

*Lock, read, change, write, unlock. Every run that changes state follows this order.*

- **Storage:** the backend keeps the state file in a bucket, blob container or database instead of your disk.
- **Locking:** while one run holds the lock, any other run that wants to write is refused until it is released.
- **Local cache:** after `terraform init`, the folder `.terraform/` remembers which backend you configured. It never holds the real state for a remote backend.

---

## 4. Writing an S3 Backend

On AWS the standard choice is the `s3` backend. Since Terraform 1.10, S3 can lock state on its own with `use_lockfile = true`, using a small `.tflock` object next to the state. The older `dynamodb_table` argument still works but is deprecated, so new setups should use the lockfile.

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "shipfast-tfstate-ap-south-1"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*backend.tf for Esha's production network stack.*

- **bucket:** an S3 bucket that already exists. Terraform does not create it for you.
- **key:** the object path for this stack's state. Use a clear folder pattern like `env/component/terraform.tfstate` so each stack has its own file.
- **region:** where the bucket lives, here Mumbai.
- **encrypt:** turns on server side encryption for the state object.
- **use_lockfile:** turns on native S3 locking with a `.tflock` object.

The bucket itself is usually created once by a small separate Terraform stack, with versioning on so you can roll back a bad state write, and with all public access blocked.

```hcl
resource "aws_s3_bucket" "tfstate" {
  bucket = "shipfast-tfstate-ap-south-1"
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

*A one time bootstrap stack for the state bucket. It can keep its own state locally or be migrated later.*

> **Note**
> 
> A backend block cannot use variables, locals or data sources. Terraform needs the backend before it reads the rest of your code, so every value must be a literal or come from `-backend-config`.

---

## 5. Migrating From Local State to S3

Esha's real job was moving existing state without losing a single resource. Terraform has a built in path for this. The output below is from Terraform on a Linux laptop; your provider versions will differ.

1. **Freeze changes:** tell the team nobody runs apply until the move is done.
2. **Get the latest state:** make sure the local `terraform.tfstate` really is the newest copy, and keep a copy of it somewhere safe outside Git for the next hour.
3. **Add the backend block:** commit `backend.tf` with the S3 settings above.
4. **Run the migration:** `terraform init -migrate-state` and answer *yes* to copy the state.
5. **Prove nothing changed:** `terraform plan` must say *No changes*.
6. **Clean up:** delete the local state files, add `*.tfstate*` to `.gitignore` and remove state from the repo history if it held secrets.

```bash
terraform init -migrate-state
terraform plan
```

*Run inside the stack folder after adding backend.tf.*

```plaintext
Initializing the backend...
Do you want to copy existing state to the new backend?
  Pre-existing state was found while migrating the previous "local" backend to the
  newly configured "s3" backend. No existing state was found in the newly
  configured "s3" backend. Do you want to copy this state to the new "s3"
  backend? Enter "yes" to copy and "no" to start with an empty state.

  Enter a value: yes


Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Reusing version 6.20.0 of hashicorp/aws from the dependency lock file
- Using previously-installed hashicorp/aws v6.20.0

Terraform has been successfully initialized!

No changes. Your infrastructure matches the configuration.
```

If you change backend settings and do not want to copy anything, for example when pointing a fresh clone at an existing bucket, use `terraform init -reconfigure` instead. It forgets the old backend settings without migrating.

---

## 6. Partial Configuration for Many Environments

Because variables are not allowed in the backend block, teams keep the block nearly empty and pass the values at init time. This is called **partial configuration**.

```hcl
terraform {
  backend "s3" {}
}
```

*backend.tf stays the same in every environment.*

```hcl
bucket       = "shipfast-tfstate-ap-south-1"
key          = "prod/network/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true
```

*prod.s3.tfbackend holds the production values.*

```bash
terraform init -backend-config=prod.s3.tfbackend
terraform init -reconfigure -backend-config=staging.s3.tfbackend
```

*The second line switches the same folder to staging state.*

Pipelines love this pattern. The GitHub Actions or GitLab job picks the right `.tfbackend` file per environment, and the code stays identical.

---

## 7. Locking in Action

Two weeks after the migration, Esha and Rohit ran apply at the same minute again. This time only one of them could win.

![Two engineers run terraform apply at the same time. Esha runs apply at 3:02 PM and Rohit runs apply at 3:02 PM too. Both reach the lock check in S3, highlighted in yellow, which asks whether the .tflock object already exists. The first to arrive, Esha, holds the lock, the apply runs and state is saved, shown in black. The second, Rohit, gets a lock error, waits, then plans again.](../images/terraform-backend/1796030042244-986990293.png)

*The lock turns a silent state overwrite into a clear, harmless error.*

```plaintext
Acquiring state lock. This may take a few moments...

Error: Error acquiring the state lock

Error message: operation error S3: PutObject, https response error
StatusCode: 412, api error PreconditionFailed
Lock Info:
  ID:        7c1e9a52-3b4d-6f80-2a91-c5d8e7f0b316
  Path:      shipfast-tfstate-ap-south-1/prod/network/terraform.tfstate
  Operation: OperationTypeApply
  Who:       esha@esha-thinkpad
  Version:   1.17.2
  Created:   2026-11-12 09:32:14.118 +0000 UTC

Terraform acquires a state lock to protect the state from being written
by multiple users at the same time. Please resolve the issue above and try
again.
```

*What Rohit saw. The lock info says who holds it and since when.*

Rohit can wait with `terraform apply -lock-timeout=5m`, which retries for up to five minutes. If a run crashed and left a stale lock, and you have confirmed nobody is applying, remove it with the ID from the error.

```bash
terraform force-unlock 7c1e9a52-3b4d-6f80-2a91-c5d8e7f0b316
```

*Only after checking with the lock owner. Unlocking a live run is how state gets corrupted.*

> 💡 **What changed for Esha**
> 
> The same four people, the same laptops and the same code. The difference is that state now lives in one encrypted, versioned place, and Terraform refuses to let two runs write it at once. The orphaned servers problem could not happen again, and the database password was no longer sitting in Git.

---

## 8. Backends You Will Meet

| Backend | Where state lives | Locking | Typical user |
|---|---|---|---|
| local | terraform.tfstate on disk | Only on that one machine | Learning and quick experiments |
| s3 | An S3 object | use_lockfile, or DynamoDB (deprecated) | Teams on AWS |
| azurerm | A blob in an Azure Storage container | Blob lease, built in | Teams on Azure |
| gcs | An object in a Cloud Storage bucket | Built in | Teams on Google Cloud |
| cloud block | HCP Terraform or Terraform Enterprise workspace | Built in, plus run queue | Teams wanting managed runs and policy |
| pg, kubernetes, http | A Postgres table, a Kubernetes Secret, a REST endpoint | Supported, varies by backend | Special cases |

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "shipfasttfstate"
    container_name       = "tfstate"
    key                  = "prod/network.tfstate"
    use_azuread_auth     = true
  }
}
```

*The same idea on Azure. Use one backend block per stack; this is a separate example.*

---

## 9. Common Myths

**✅ Pros**

- Reality: Terraform never creates the bucket for you; you create it first, usually in a small bootstrap stack.
- Reality: a remote backend still needs locking turned on, such as use_lockfile on S3.
- Reality: state is stored in full, including sensitive values, so backend access must be tightly controlled.
- Reality: one stack, one key. Sharing a key between stacks makes them overwrite each other.

**❌ Cons**

- Myth: adding a backend block creates the storage automatically.
- Myth: any remote backend locks state by default.
- Myth: sensitive = true keeps secrets out of the state file.
- Myth: all environments can share one state file to keep things simple.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate to Git | Secrets leak and merges corrupt state | Use a remote backend and ignore *.tfstate* |
| Using var.env inside the backend block | init fails, variables are not allowed there | Use partial config with -backend-config files |
| State bucket without versioning | One bad write and history is gone | Enable versioning on the state bucket |
| Running force-unlock out of habit | Two runs write state together | Confirm the owner is not running first |
| Same key for staging and prod | One environment's apply wipes the other's state | Give each stack and environment its own key |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Terraform backend? | Where state is stored and how it is locked; local is the default |
| Why not keep state in Git? | No locking, merge conflicts, secrets in plain text |
| How does locking work on S3 today? | use_lockfile creates a .tflock object; DynamoDB locking is deprecated |
| Can a backend block use variables? | No; use partial configuration with -backend-config |
| How do you move from local to S3? | Add the block, terraform init -migrate-state, plan shows no changes |
| What is force-unlock for? | Removing a stale lock after a crash, only after confirming no run is active |

#### A weak answer and a strong one

> A backend is where Terraform keeps the state. We used S3 for it.

> A backend decides where state lives and how it is locked. Local is the default, which breaks for teams. On AWS I use the s3 backend with encrypt and use_lockfile, a versioned bucket with public access blocked, and one key per stack. Values come from per environment .tfbackend files because the block cannot take variables. At my last job I migrated a team off state in Git with terraform init -migrate-state and confirmed with a clean plan.

The strong answer covers storage, locking, security and a real migration. Expect a follow up on what to do when a lock gets stuck, so mention force-unlock and why it needs care.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

You can practise the whole flow for free, without any cloud account, using the local backend with a custom path.

```hcl
terraform {
  backend "local" {
    path = "state/dev.tfstate"
  }
}

resource "terraform_data" "demo" {
  input = "hello backend"
}
```

*main.tf in an empty folder. terraform_data is built in, so no provider download is needed.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`, then look inside `state/dev.tfstate`.
- **Step 2:** change the path to `state/new.tfstate` and run `terraform init -migrate-state`. Answer yes and confirm the new file appears.
- **Step 3:** run `terraform state pull` to print the state the backend now serves.
- **Step 4:** if you have an AWS free tier account, repeat it with an S3 bucket and `use_lockfile = true`, then run two applies in two terminals and watch the lock error.

#### Key Takeaways

- A backend decides where Terraform state lives and how it is locked; without one you get the local backend.
- For teams, use a remote backend: s3 on AWS, azurerm on Azure, gcs on Google Cloud, or the cloud block for HCP Terraform.
- On S3, turn on encrypt and use_lockfile, and keep the bucket versioned and private.
- Backend blocks cannot use variables, so pass per environment values with -backend-config.
- Move existing state with terraform init -migrate-state and prove it with a plan that shows no changes.
- Next up is **Provisioners (Concept)**, which explains how Terraform can run scripts on a machine after creating it, and why that should be a last resort.
