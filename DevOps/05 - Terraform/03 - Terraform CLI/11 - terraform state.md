# terraform state

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-state

Harsh was the only DevOps engineer at a logistics startup in Pune that moved about 40,000 parcels a day. All of its AWS infrastructure, around 140 resources, lived in one Terraform folder. Over a long weekend Harsh cleaned the code up: the PostgreSQL database, its subnet group and its security group went into a neat `modules/database` folder. The code looked lovely. Then Harsh ran `terraform plan`.

The plan said **3 to add, 0 to change, 3 to destroy**. One of the three things to destroy was `aws_db_instance.orders`, the production database holding 80 GB of order history and every delivery promise the company had made that week. Nothing about the database had changed. Only its address in the code had moved. Harsh closed the laptop, made some chai and realised it was time to understand the one file that decides what Terraform thinks it owns: the state.

![Map of this topic. At the top is terraform state. Below it are six parts: what state is, Terraform's memory. Inside the file, serial, lineage and resources. Reading state, list, show and pull. Moving and removing, with mv, rm, moved and removed. Remote state and locks, S3 with a lockfile. And interview questions, what they really ask.](../images/terraform-terraform-state/1796029766932-409635137.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform State Actually Is

> 💡 **In one line**
> 
> Terraform state is a JSON file that records which real infrastructure objects belong to which resource addresses in your code, along with their last known attributes, so Terraform can work out what to create, change or destroy.

Your `.tf` files describe what you want. AWS knows what exists. Neither of them knows the link between the two. When your code says `aws_db_instance.orders`, how does Terraform know that means the database with the ID `orders-prod` and not some other database in the account? The state file holds that mapping.

By default the state lives in a file called `terraform.tfstate` in your working folder. In real teams it lives in a **remote backend** such as an S3 bucket, Azure Blob Storage, Google Cloud Storage or HCP Terraform. The `terraform state` command is the toolkit for reading and carefully editing that state without touching any real infrastructure.

> Terraform does not manage your cloud. It manages its state, and then makes the cloud match.

---

## 2. How Plan and Apply Use State

Every plan compares three things: your code, the state, and the real world. The state tells Terraform which objects to refresh, the refresh brings in real values from the cloud APIs, and the difference between that and your code becomes the plan.

![How state is used. In the first row, your .tf files, what you want, and the state file, what Terraform manages, both feed into terraform plan, which compares all three. Plan then reads the real AWS account, refreshed by API calls. Then terraform apply makes changes, and finally a new state is written and the serial goes up by one.](../images/terraform-terraform-state/1796029768075-178625382.png)

*The state is the link between your code and the real cloud. Plan reads it, apply rewrites it.*

- **Mapping:** each resource address such as `aws_s3_bucket.invoices` points to a real ID.
- **Metadata:** dependencies between resources and which provider manages each one, so Terraform can destroy things in the right order even after you delete them from code.
- **Performance:** on large setups Terraform can trust cached values with `-refresh=false` instead of calling the API for every resource.
- **Outputs:** values from `output` blocks are stored so other configurations can read them.

This also explains Harsh's scary plan. The state had an object at `aws_db_instance.orders`. The code now only had `module.database.aws_db_instance.orders`. Terraform matches by address, so it concluded the old one should be destroyed and a new one created.

---

## 3. Inside the State File

You should never edit the state by hand, but you should know what is in it. This is a trimmed version of a real state file pulled from a backend:

```json
{
  "version": 4,
  "terraform_version": "1.17.2",
  "serial": 212,
  "lineage": "5b1f0c2e-8d4a-4f63-9a1e-2c7d9b0e4f18",
  "outputs": {},
  "resources": [
    {
      "mode": "managed",
      "type": "aws_db_instance",
      "name": "orders",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [
        {
          "schema_version": 2,
          "attributes": {
            "identifier": "orders-prod",
            "engine": "postgres",
            "instance_class": "db.t4g.medium"
          }
        }
      ]
    }
  ]
}
```

*Trimmed for reading. A real database entry has dozens more attributes.*

| Field | What it means | Why you care |
|---|---|---|
| version | Format of the state file itself | Version 4 is the current format |
| terraform_version | Terraform version that last wrote it | Older binaries may refuse to read it |
| serial | Goes up by one on every write | Terraform refuses to push an older serial over a newer one |
| lineage | Unique ID set when the state was created | Stops you mixing up two different states |
| resources | Every managed and data resource with attributes | This is the mapping Terraform relies on |

> **Note**
> 
> State stores attributes in plain text, including things like database passwords and private keys if a resource returns them. Treat the state file as a secret: encrypt the bucket, restrict IAM access and never commit terraform.tfstate to Git.

---

## 4. Reading State Safely

These commands only read. Run them freely. The outputs below are from Harsh's production folder with an S3 backend; your addresses will differ.

#### terraform state list

```bash
terraform state list
terraform state list module.database
```

*Lists every resource address in state. Pass an address prefix to filter.*

```plaintext
aws_instance.api[0]
aws_instance.api[1]
aws_s3_bucket.invoices
aws_security_group.api
module.database.aws_db_instance.orders
module.database.aws_db_subnet_group.orders
module.database.aws_security_group.db
```

#### terraform state show

```bash
terraform state show aws_s3_bucket.invoices
```

*Prints the stored attributes of one resource in HCL style.*

```plaintext
# aws_s3_bucket.invoices:
resource "aws_s3_bucket" "invoices" {
    arn                         = "arn:aws:s3:::pune-logi-invoices-prod"
    bucket                      = "pune-logi-invoices-prod"
    bucket_domain_name          = "pune-logi-invoices-prod.s3.amazonaws.com"
    force_destroy               = false
    id                          = "pune-logi-invoices-prod"
    object_lock_enabled         = false
    region                      = "ap-south-1"
    tags                        = {
        "team" = "platform"
    }
}
```

#### terraform state pull

```bash
terraform state pull > backup-$(date +%Y%m%d-%H%M).tfstate
jq '.serial, (.resources | length)' backup-*.tfstate
```

*Downloads the current remote state to stdout. Saving it to a file is the cheapest insurance you will ever buy.*

```plaintext
212
41
```

The second number is 41, not 140, because `resources` counts resource blocks. A block with `count` or `for_each` appears once and holds many instances. For machine readable output, `terraform show -json` gives the same information in a stable documented format that scripts can depend on.

---

## 5. Moving Resources: state mv and moved Blocks

When you rename a resource or move it into a module, the real object has not changed, only its address. You tell Terraform about the new address in one of two ways.

#### The command way: terraform state mv

```bash
terraform state mv -dry-run aws_db_instance.orders module.database.aws_db_instance.orders
terraform state mv aws_db_instance.orders module.database.aws_db_instance.orders
```

*Preview first with -dry-run, then move. This rewrites the state immediately.*

```plaintext
Would move "aws_db_instance.orders" to "module.database.aws_db_instance.orders"
Move "aws_db_instance.orders" to "module.database.aws_db_instance.orders"
Successfully moved 1 object(s).
```

#### The code way: a moved block

```hcl
moved {
  from = aws_db_instance.orders
  to   = module.database.aws_db_instance.orders
}
```

*Put this in any .tf file. Terraform applies the move during the next plan and apply.*

The `moved` block is the better choice for teams. It goes through code review, it shows up clearly in the plan, and it works for every workspace and every colleague who runs the code later. `state mv` changes one state right now and leaves no trace in Git. Keep moved blocks around for a while after the apply, especially in shared modules, because other users of the module may not have applied yet.

```plaintext
Terraform will perform the following actions:

  # aws_db_instance.orders has moved to module.database.aws_db_instance.orders
    resource "aws_db_instance" "orders" {
        id                                    = "db-7XQ2M4KJH3ZP5RLD6VB8NCTWYE"
        # (61 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

*The plan Harsh wanted to see: a move, and nothing destroyed.*

---

## 6. Removing and Adopting: rm, removed and import

Sometimes you want Terraform to stop managing something *without deleting it*. Harsh had an old `legacy_reports` bucket that the analytics team now owned through their own tooling.

```bash
terraform state rm -dry-run aws_s3_bucket.legacy_reports
terraform state rm aws_s3_bucket.legacy_reports
```

*Removes the object from state only. The bucket in AWS is untouched.*

```plaintext
Would remove aws_s3_bucket.legacy_reports
Removed aws_s3_bucket.legacy_reports
Successfully removed 1 resource instance(s).
```

If you then forget to delete the resource block from your code, the next plan will try to create a brand new bucket with the same name. The code way avoids that trap, because you replace the resource block with a `removed` block:

```hcl
removed {
  from = aws_s3_bucket.legacy_reports

  lifecycle {
    destroy = false
  }
}
```

*Terraform forgets the bucket on the next apply and leaves it running in AWS.*

The opposite direction is adoption. A bucket created by hand in the console can be brought under Terraform with an `import` block. Run `terraform plan` and the plan shows it as an import, not a create.

```hcl
import {
  to = aws_s3_bucket.invoices
  id = "pune-logi-invoices-prod"
}

resource "aws_s3_bucket" "invoices" {
  bucket = "pune-logi-invoices-prod"
}
```

*The import block says which real object maps to which address. You can also run terraform plan -generate-config-out=generated.tf to draft the resource block.*

---

## 7. Remote State, Locking and Recovery

A state file on one laptop is a disaster waiting to happen. Two people apply at the same time, or the laptop dies, and the mapping is gone. Production state belongs in a remote backend with locking.

```hcl
terraform {
  backend "s3" {
    bucket       = "pune-logi-tfstate"
    key          = "prod/core/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*use_lockfile makes the S3 backend lock with a .tflock object in the same bucket. Older setups used a DynamoDB table, which is now deprecated.*

Turn on **bucket versioning** too. If the state ever gets corrupted, you can restore yesterday's version from S3. While one person runs apply, anyone else gets a lock error instead of a race:

```plaintext
Error: Error acquiring the state lock

Error message: operation error S3: PutObject, https response error
StatusCode: 412, api error PreconditionFailed
Lock Info:
  ID:        8c1f6a2e-3b7d-4e19-a6c5-0f2d9e8b7a41
  Path:      pune-logi-tfstate/prod/core/terraform.tfstate
  Operation: OperationTypeApply
  Who:       ritika@build-runner-02
  Version:   1.17.2
  Created:   2026-11-28 09:14:07.512 +0000 UTC
```

*This is good news. The lock just stopped two applies from fighting over one state.*

If a CI job crashed and left a stale lock, confirm nobody is really running anything, then release it with `terraform force-unlock 8c1f6a2e-3b7d-4e19-a6c5-0f2d9e8b7a41`. Two more commands exist for rare situations: `terraform state push` uploads a local file over the remote state, and `terraform state replace-provider` rewrites provider addresses after a provider moves namespace. Both deserve a backup and a second pair of eyes.

> 💡 **The rule Harsh now follows**
> 
> Prefer changing state through code: moved, removed and import blocks go through review and show up in a plan. Reach for terraform state mv, rm and push only when code cannot express the change, and always pull a backup first.

---

## 8. Harsh's Refactor, Done Properly

On Tuesday morning Harsh tried again, this time with a process. The whole thing took about 25 minutes and nothing was destroyed.

![Safe state change workflow from top to bottom: back up first with terraform state pull. Preview the change with mv or rm and the -dry-run flag. Run the real command or add a moved block. Run terraform plan, which must show no changes. Finally commit the code, so state and code agree.](../images/terraform-terraform-state/1796029769549-981152027.png)

*The safe path for any state change. The plan at the end is your proof.*

1. **Back up:** `terraform state pull > before-refactor.tfstate` and note the serial, 212.
2. **Write moved blocks:** one each for the database, the subnet group and the security group.
3. **Plan:** `terraform plan` now shows three moves and *0 to add, 0 to change, 0 to destroy*.
4. **Review:** a teammate approves the pull request, so the moves live in Git history.
5. **Apply:** the pipeline runs apply, which only rewrites addresses in state. Serial becomes 213.
6. **Verify:** `terraform state list module.database` shows all three resources under the module.

The 80 GB database never noticed. Not one parcel lookup failed.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: state is required; it is how Terraform knows what it owns.
- Reality: moved blocks rename resources without any downtime.
- Reality: state rm only edits state; the real resource keeps running.
- Reality: remote state with locking is safe for a whole team.

**❌ Cons**

- Myth: Terraform reads the cloud directly, so state is just a cache.
- Myth: renaming a resource in code always means recreating it.
- Myth: terraform state rm deletes the resource from AWS.
- Myth: state is a personal file each engineer keeps on a laptop.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate to Git | Secrets leak and two copies drift apart | Use a remote backend and add *.tfstate to .gitignore |
| Editing the JSON by hand | A typo corrupts the state and blocks every run | Use state commands or moved and removed blocks |
| state rm without updating code | Next plan creates a duplicate resource | Delete the block too, or use a removed block |
| No locking on shared state | Two applies overwrite each other | Enable use_lockfile or use HCP Terraform |
| force-unlock in a panic | A running apply loses its lock mid write | Confirm the lock holder has really stopped first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does Terraform need state? | Mapping addresses to real IDs, dependency metadata, performance |
| state mv versus a moved block? | Command changes one state now; moved block is reviewed code that works everywhere |
| How do you stop managing a resource without deleting it? | state rm or a removed block with destroy = false |
| How do you prevent two people applying together? | Remote backend with locking, such as S3 with use_lockfile |
| The state got corrupted. What now? | Restore a versioned copy from the bucket or a pulled backup, then plan |

#### A weak answer and a strong one

> State is a file where Terraform saves the resources. You keep it in S3.

> State maps each resource address in code to a real object ID and stores dependencies, so plan knows what to create or destroy. I keep it in S3 with encryption, versioning and use_lockfile for locking. When I moved our RDS database into a module, I used moved blocks so the plan showed three moves and zero destroys, and I pulled a backup of the state first.

The strong answer explains why state exists, how it is protected, and closes with a real change done safely.

---

## 11. Try This Today

You can practise every state command for free without a cloud account, using the built in `terraform_data` resource.

- **Create:** a folder with `resource "terraform_data" "web" { input = "v1" }`, then run `terraform init` and `terraform apply`.
- **Read:** run `terraform state list`, `terraform state show terraform_data.web` and open `terraform.tfstate` to find the serial.
- **Move:** rename the block to `app`, run plan and see a destroy and create. Add a `moved` block and plan again to see a clean move.
- **Remove:** run `terraform state rm -dry-run terraform_data.app` and read what it would do.

---

## 12. Key Takeaways

- State maps every resource address in your code to a real object, and plan depends on it.
- list, show and pull only read; mv, rm, push and replace-provider change state and need a backup first.
- Prefer moved, removed and import blocks, because they are reviewed in Git and visible in the plan.
- Keep shared state in a remote backend with encryption, versioning and locking.
- State can contain secrets, so never commit it to Git.
- Next up is **terraform workspace**, which shows how one configuration can keep several separate states for dev, staging and production.
