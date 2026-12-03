# State Commands

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-commands

Samar was a cloud engineer at an insurance tech company in Chennai. The payments stack had grown over three years into one flat folder with 46 resources: a Postgres database on RDS holding 240 GB of premium payment records, two API servers, security groups, alarms and an S3 bucket the analytics team used for exports. The company was opening a second region in Hyderabad, so Samar was asked to wrap the payments resources in a reusable module.

The refactor took two days. Samar moved the resource blocks into `modules/payments`, opened a pull request and the CI pipeline posted the plan: **Plan: 11 to add, 0 to change, 11 to destroy**. One of the eleven was the payments database. A teammate had already typed "LGTM" before Samar saw it. Had it gone through, the database would have been deleted and recreated empty, and a restore from the nightly snapshot would have taken about two hours while customers could not pay premiums.

Nothing was wrong with the cloud. Terraform simply did not know that `aws_db_instance.payments` and `module.payments.aws_db_instance.this` were the same database. Telling it that is the job of the state commands, and this lesson walks through Samar's fix.

![Map of this topic. At the top is State Commands. Below it are six parts: the core idea, edit state, not cloud. Looking safely with list, show and pull. Rare tools, push and replace-provider. mv and moved, rename without rebuild. rm and removed, stop managing a resource. And interview questions, what they really ask.](../images/terraform-state-commands/1796030971855-235767630.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What State Commands Actually Are

> 💡 **In one line**
> 
> State commands are the `terraform state` subcommands that read or edit Terraform's record of your infrastructure directly, without creating, changing or deleting anything in the cloud.

Every resource in state has an **address**, such as `aws_instance.api[0]` or `module.payments.aws_db_instance.this`, linked to a real object ID. Plan compares your code's addresses with the state's addresses. If an address disappears from code and a new one appears, Terraform assumes one object should be destroyed and another created, even when you only renamed something.

State commands let you fix that record. Some only read it, which is always safe. Others rewrite it, which is powerful and needs care, because a wrong edit can make Terraform forget or duplicate real infrastructure.

> Plan and apply change the cloud. State commands change Terraform's memory of the cloud.

---

## 2. The Command Family at a Glance

| Command | What it does | Changes state? | Typical use |
|---|---|---|---|
| terraform state list | Lists every resource address | No | Find the exact address to work with |
| terraform state show ADDRESS | Shows one resource's attributes | No | Check an ID, size or setting |
| terraform state pull | Prints the full state as JSON | No | Take a backup before surgery |
| terraform state mv SRC DEST | Changes a resource's address | Yes | Renames and moving into modules |
| terraform state rm ADDRESS | Forgets a resource, keeps it in the cloud | Yes | Hand a resource to another stack |
| terraform state push FILE | Overwrites remote state with a file | Yes | Emergency restore only |
| terraform state replace-provider | Rewrites the provider source address | Yes | Provider namespace or mirror changes |

Newer Terraform releases also include `terraform state identities`, which lists resource identities for providers that support them. You will rarely need it day to day.

---

## 3. Looking Without Touching: list, show and pull

Samar started by finding the exact addresses. The outputs below are from Terraform 1.17 against the payments state in S3; your IDs will differ.

```bash
terraform state list
```

*Prints every address in state, one per line.*

```plaintext
data.aws_ami.ubuntu
aws_cloudwatch_metric_alarm.db_cpu
aws_db_instance.payments
aws_instance.api[0]
aws_instance.api[1]
aws_s3_bucket.analytics_exports
aws_security_group.api
aws_security_group.db
```

*Trimmed to the first eight lines.*

You can filter by a prefix, for example `terraform state list module.payments`, or find which address owns a cloud ID with `terraform state list -id=i-0b5e3c7a91d24f680`. Both are handy when a console alarm only gives you an instance ID.

```bash
terraform state show aws_db_instance.payments
```

*Shows one resource. Quote addresses with brackets, like 'aws_instance.api[0]', so the shell does not expand them.*

```plaintext
# aws_db_instance.payments:
resource "aws_db_instance" "payments" {
    allocated_storage   = 240
    engine              = "postgres"
    engine_version      = "16.4"
    id                  = "db-7QJ2XK4M5NPLR3TVWYZ6ABCDEF"
    identifier          = "payments-prod"
    instance_class      = "db.r6g.large"
    password            = (sensitive value)
    skip_final_snapshot = false
}
```

*Trimmed to a few attributes. Note that show hides sensitive values.*

```bash
terraform state pull > before-module-refactor.tfstate
```

*Saves the current remote state to a local file. Keep it out of Git.*

> **Note**
> 
> `state show` masks sensitive values, but `state pull` prints the raw JSON, including the database password in plain text. Treat every pulled file like a secret and delete it once you are done.

---

## 4. Renaming and Moving: state mv and moved Blocks

This is the fix Samar needed. `terraform state mv` changes an address in state while keeping the same real object. Always try it with `-dry-run` first.

```bash
terraform state mv -dry-run aws_db_instance.payments module.payments.aws_db_instance.this
terraform state mv aws_db_instance.payments module.payments.aws_db_instance.this
terraform state mv aws_instance.api module.payments.aws_instance.api
```

*The last line moves both instances of the counted resource in one go.*

```plaintext
Would move "aws_db_instance.payments" to "module.payments.aws_db_instance.this"
Move "aws_db_instance.payments" to "module.payments.aws_db_instance.this"
Successfully moved 1 object(s).
Move "aws_instance.api" to "module.payments.aws_instance.api"
Successfully moved 1 object(s).
```

*The first line comes from the dry run. A whole counted resource counts as one object.*

Since Terraform 1.1 there is a better way for teams: the `moved` block. You write the move in code, it goes through code review, and every environment applies it the same way through the normal plan and apply.

```hcl
module "payments" {
  source = "./modules/payments"
}

moved {
  from = aws_db_instance.payments
  to   = module.payments.aws_db_instance.this
}
```

*main.tf after the refactor. Add one moved block per renamed resource.*

```plaintext
  # aws_db_instance.payments has moved to module.payments.aws_db_instance.this
    resource "aws_db_instance" "this" {
        id                  = "db-7QJ2XK4M5NPLR3TVWYZ6ABCDEF"
        # (52 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

*One of the eleven moves in the plan. No destroy, no create.*

Use `moved` blocks when the change ships through a pipeline to several environments. Keep `state mv` for one off fixes, such as cleaning up a single stack by hand.

---

## 5. Forgetting a Resource: state rm and removed Blocks

The analytics exports bucket did not belong in payments. The analytics team wanted to own it in their own stack, but nobody wanted it deleted. `terraform state rm` makes Terraform forget a resource while leaving it running in the cloud.

```bash
terraform state rm -dry-run aws_s3_bucket.analytics_exports
terraform state rm aws_s3_bucket.analytics_exports
```

```plaintext
Would remove aws_s3_bucket.analytics_exports
Removed aws_s3_bucket.analytics_exports
Successfully removed 1 resource instance(s).
```

If you remove the state entry but leave the resource block in code, the next plan will try to create a new bucket with the same name, which fails. So delete the block in the same change. Since Terraform 1.7 the cleaner option is a `removed` block, again reviewed like any code change.

```hcl
removed {
  from = aws_s3_bucket.analytics_exports

  lifecycle {
    destroy = false
  }
}
```

*Replaces the old resource block. destroy = false keeps the bucket alive.*

```plaintext
 # aws_s3_bucket.analytics_exports will no longer be managed by Terraform, but will not be destroyed
 # (destroy = false is set in the configuration)
 . resource "aws_s3_bucket" "analytics_exports" {
        id     = "acme-analytics-exports-prod"
        # (12 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

*Shortened plan output. The analytics team then imports the bucket into their own stack.*

---

## 6. Rare Tools: push and replace-provider

`terraform state push` uploads a local file as the new remote state. It is an emergency tool. Terraform protects you by refusing a file with an older serial number or a different lineage.

```bash
terraform state push before-module-refactor.tfstate
```

```plaintext
Failed to write state: cannot import state with serial 6 over newer state with serial 10
```

`-force` skips that check, and that is how good state gets overwritten. On S3, restoring an earlier object version of the state file is usually safer than pushing.

`terraform state replace-provider` rewrites the provider address recorded for resources. Teams meet it when moving to an internal provider mirror or when fixing very old state that still names a legacy provider address.

```bash
terraform state replace-provider registry.terraform.io/-/aws registry.terraform.io/hashicorp/aws
```

*Asks for confirmation, then rewrites every matching resource. Add -auto-approve only in scripts you trust.*

---

## 7. Samar's Refactor, Done Properly

![Safe flow for state surgery in two rows. First row: freeze applies and tell the team, then pull a backup and save it to a file, highlighted in yellow, then do a dry run to preview the change. Second row: run mv or rm, which takes the lock, then run terraform plan, highlighted in yellow, which must show no surprises, and finally done, commit the code, shown in black.](../images/terraform-state-commands/1796030974253-609903058.png)

*Backup, dry run, change, plan. Skip a step and you find out in production.*

1. **Freeze applies:** Samar posted in the team channel that nobody should apply payments for an hour.
2. **Back up:** `terraform state pull > before-module-refactor.tfstate`, stored outside Git.
3. **Write moved blocks:** eleven of them, one for each resource that went into the module.
4. **Replace the bucket block:** with a `removed` block and `destroy = false`.
5. **Plan in CI:** the new plan said *0 to add, 0 to change, 0 to destroy*, listing eleven moves and one resource no longer managed.
6. **Apply and clean up:** apply, delete the local backup file, and leave the moved blocks for one release so every environment catches up.

> 💡 **What changed for Samar**
> 
> The database, the servers and the bucket never noticed anything. Only Terraform's record changed. The plan that had shown 11 destroys now showed zero, and the same moved blocks later made the Hyderabad rollout a plain module call.

![Decision flow for choosing a state command. At the top, shown in black: what do you need? Then a yellow question: only looking? If yes, use state list, show and pull, which are read only and always safe. If no, a second yellow question: is it the same object at a new address? If yes, use a moved block or terraform state mv. If no, to keep the object but stop managing it, use a removed block or terraform state rm.](../images/terraform-state-commands/1796030975442-480047923.png)

*Read freely. Write only when the question is clear.*

---

## 8. Common Myths

**✅ Pros**

- Reality: state rm only edits state; the real resource keeps running.
- Reality: moved and removed blocks do the same job through reviewed code.
- Reality: state show masks secrets, but state pull prints them in plain text.
- Reality: on remote backends, mv and rm take the lock like an apply does.

**❌ Cons**

- Myth: terraform state rm deletes the resource in the cloud.
- Myth: refactoring into modules always means recreating resources.
- Myth: reading state with any command is safe to share in a chat.
- Myth: state commands are offline and cannot clash with a running apply.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Approving a plan with unexpected destroys | Databases get deleted during a rename | Read every destroy line, then add moved blocks |
| Running state mv without a backup | A typo leaves resources at wrong addresses | Pull a backup and use -dry-run first |
| state rm but leaving the resource block | Next plan tries to create a duplicate | Delete the block or use a removed block |
| state push -force out of habit | Newer state is overwritten and lost | Restore an S3 object version instead |
| Unquoted brackets in addresses | zsh errors with no matches found | Quote addresses like 'aws_instance.api[0]' |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform state rm do? | Removes the record only; the real resource stays; delete or replace the code block |
| How do you rename a resource without recreating it? | A moved block, or terraform state mv for one off fixes |
| Difference between state show and state pull? | show is one resource with secrets masked; pull is raw JSON with secrets |
| When would you use state push? | Rarely, for emergency restores; serial and lineage checks; avoid -force |
| How do you make state surgery safe? | Freeze applies, back up, dry run, then a clean plan |

#### A weak answer and a strong one

> I use terraform state mv when I need to move resources and state rm to delete them.

> State commands edit Terraform's record, not the cloud. When I wrapped our payments stack in a module, plan wanted to destroy and recreate the RDS database. I added moved blocks so the change went through review and the plan showed zero destroys. For a bucket another team took over, I used a removed block with destroy set to false. Before any manual mv or rm I pull a backup and use -dry-run.

The weak answer says state rm deletes resources, which is the exact misunderstanding interviewers probe for. The strong answer separates state from the cloud and shows a real refactor.

---

## 11. Try This Today

Practise every command for free on your laptop with the built in `terraform_data` resource. No cloud account or provider download is needed.

```hcl
resource "terraform_data" "db" {
  input = "orders-db"
}

resource "terraform_data" "web" {
  count = 2
  input = "web-${count.index}"
}
```

*main.tf in an empty folder.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`, then `terraform state list` and `terraform state show 'terraform_data.web[0]'`.
- **Step 2:** rename `db` to `orders` in code and run `terraform plan`. Notice the destroy and create.
- **Step 3:** add a `moved` block from `terraform_data.db` to `terraform_data.orders` and plan again. It should show the move and no changes.
- **Step 4:** replace the `web` block with a `removed` block using `destroy = false`, apply, then run `terraform state list` to confirm both web entries are gone.

---

## 12. Key Takeaways

- State commands change Terraform's record of the cloud, never the cloud itself.
- list, show and pull are read only; pull prints secrets, so handle the file with care.
- Use moved blocks to rename or move resources into modules without recreating them.
- Use removed blocks with destroy = false, or state rm, to stop managing a resource while keeping it.
- Before manual surgery: freeze applies, pull a backup, dry run, then confirm with a clean plan.
- Next up is **State Drift**, which explains what happens when the real cloud changes behind Terraform's back and how to detect and fix it.
