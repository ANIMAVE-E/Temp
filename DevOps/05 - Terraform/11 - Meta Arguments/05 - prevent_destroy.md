# prevent_destroy

*Terraform › Meta Arguments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-prevent-destroy

Harsh was the only DevOps engineer at an insurance tech startup in Pune with about 40,000 policy holders. Everything lived in Terraform: the VPC, the ECS services and a PostgreSQL database on Amazon RDS holding 220 GB of policies, claims and payment records. One Tuesday a developer tidied up names and changed the database `identifier` from `policy-db` to `policy-db-prod`. It looked like a harmless rename in a 12 line pull request.

The plan output was 180 lines long. Somewhere in the middle it said the database *must be replaced*, and the last line said `Plan: 1 to add, 0 to change, 1 to destroy`. Two people approved it. RDS deleted the old instance, and the config had `skip_final_snapshot = true`, copied long ago from a dev setup. Harsh restored the 2 AM snapshot from a backup script, the app was down for 3 hours 50 minutes, and the team spent two days re entering about 1,300 policy changes from emails and payment gateway records. In the post mortem, the first question was simple: why did Terraform even allow this?

![Map of this topic. A black header node reads prevent_destroy and points to a dashed box with six parts. The lifecycle guard, stops plans that destroy. Reading the error, what the plan prints. Writing the block, one line in lifecycle. Where it stops, renames and deleted blocks. What counts as destroy, destroy, replace and count. Interview questions, what they really ask.](../images/terraform-prevent-destroy/1796030979962-98770667.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What prevent_destroy Actually Does

> 💡 **In one line**
> 
> prevent_destroy is a lifecycle meta argument that makes Terraform reject, with an error, any plan that would destroy the real object behind a resource, for as long as the setting stays in the configuration.

It is a safety catch, not a lock in the cloud. Terraform checks the plan it has just built. If any action in that plan would delete the protected object, Terraform stops and prints an error. Nothing is applied, not even the safe changes to other resources in the same plan.

You use it on things that are painful or impossible to recreate: production databases, S3 buckets with customer files, KMS keys, DNS zones, and stateful volumes. You do not put it on everything, because it also blocks legitimate teardown.

---

## 2. Writing the Block

`prevent_destroy` lives inside the `lifecycle` block of a resource. Here is the database Harsh should have protected, written for the AWS provider version 6.

```hcl
resource "aws_db_instance" "policy" {
  identifier                  = "policy-db"
  engine                      = "postgres"
  engine_version              = "16.4"
  instance_class              = "db.t4g.large"
  allocated_storage           = 250
  username                    = "app_admin"
  manage_master_user_password = true
  backup_retention_period     = 7
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "policy-db-final"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket" "policy_docs" {
  bucket = "policydocs-prod-ap-south-1"

  lifecycle {
    prevent_destroy = true
  }
}
```

*Two protected resources. The lifecycle block works the same way in every resource type, from any provider.*

- **lifecycle:** a meta argument block that every resource accepts. It changes how Terraform plans the resource, not what the provider sends to AWS.
- **prevent_destroy = true:** the guard itself. Leave it out or set it to `false` and the guard is off.
- **deletion_protection:** a real RDS setting. AWS itself refuses to delete the instance while it is `true`, even from the console.
- **skip_final_snapshot = false:** if a delete ever does go through, RDS takes a final snapshot first.

> **Note**
> 
> The value must be a literal `true` or `false`. Terraform reads lifecycle settings before it evaluates variables, so `prevent_destroy = var.protect` fails with *Variables not allowed*.

---

## 3. What Counts as a Destroy

Beginners think the guard only matters for `terraform destroy`. In real teams the dangerous destroys hide inside normal plans.

![Flow of the check from top to bottom. terraform plan or apply builds the full plan. A yellow decision asks: is a delete planned for a protected resource? If yes, a black box shows Error: Instance cannot be destroyed, the whole plan stops, and then Nothing changes, not even other resources. If no, the plan continues and apply can go ahead.](../images/terraform-prevent-destroy/1796030981266-585680376.png)

*Terraform checks the finished plan. One protected delete stops the whole run.*

| What you did | What Terraform plans | Does prevent_destroy stop it? |
|---|---|---|
| Ran `terraform destroy` | Delete every resource | Yes, the whole command fails |
| Changed a force new argument like RDS `identifier` | Replace: destroy then create | Yes |
| Changed the S3 `bucket` name | Replace | Yes |
| Lowered `count` from 3 to 2 | Delete index 2 | Yes, for that instance |
| Renamed the resource label without a `moved` block | Delete old address, create new one | No, the old address has no config left |
| Deleted the whole resource block | Delete the object | No, the setting was deleted too |
| Someone deleted it in the AWS console | Nothing, Terraform is not involved | No |

---

## 4. Reading the Error

When the guard trips, the plan still prints the actions, then the error. This is what `terraform plan` shows on Terraform 1.17 when someone changes the identifier of the protected database. The plan is trimmed; your IDs will differ.

```bash
terraform plan -out=tfplan
```

```plaintext
aws_db_instance.policy: Refreshing state... [id=db-7KQ2XJ4PLM3ZC5VRT6NWY]

Terraform planned the following actions, but then encountered a problem:

  # aws_db_instance.policy must be replaced
-/+ resource "aws_db_instance" "policy" {
      ~ identifier = "policy-db" -> "policy-db-prod" # forces replacement
        # (38 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.

Error: Instance cannot be destroyed

  on main.tf line 1:
   1: resource "aws_db_instance" "policy" {

Resource aws_db_instance.policy has lifecycle.prevent_destroy set, but the
plan calls for this resource to be destroyed. To avoid this error and
continue with the plan, either disable lifecycle.prevent_destroy or reduce
the scope of the plan using the -target option.
```

Read it from the bottom. The error names the resource and the file line. Then look up for `# forces replacement`, which tells you the exact argument that caused the destroy. In most cases the right fix is to undo that change, not to remove the guard.

---

## 5. Where the Guard Stops

prevent_destroy only knows what is in the current configuration. Three gaps catch people out.

- **Deleted block:** remove the resource block and the lifecycle block goes with it. The next plan deletes the object with no error.
- **Renamed label:** changing `aws_db_instance.policy` to `aws_db_instance.main` leaves the old address with no config, so it is planned for delete. Add a `moved` block so Terraform treats it as the same object.
- **Outside Terraform:** the console, the AWS CLI and other tools never ask Terraform. Use cloud side protection for those.

When you really want to stop managing a protected resource without deleting it, Terraform 1.7 and later have the `removed` block.

```hcl
removed {
  from = aws_s3_bucket.policy_docs

  lifecycle {
    destroy = false
  }
}
```

*Replace the resource block with this. Terraform forgets the bucket from state and leaves it in AWS.*

```plaintext
 # aws_s3_bucket.policy_docs will no longer be managed by Terraform, but will not be destroyed
 # (destroy = false is set in the configuration)

Plan: 0 to add, 0 to change, 0 to destroy.
```

---

## 6. Layers of Protection

prevent_destroy is one layer. Production data deserves several, each catching what the others miss.

![Four layers of protection from top to bottom. CI plan check, fail if any delete appears. prevent_destroy, Terraform refuses the plan, highlighted in yellow. Cloud deletion protection, RDS rejects the delete API call. Backups and snapshots in black, the last line if all else fails.](../images/terraform-prevent-destroy/1796030982838-460841175.png)

*Each layer covers a gap in the one above it.*

A plan check in CI catches deletes on resources nobody thought to protect. This script reads the saved plan as JSON and fails the job if anything would be deleted.

```bash
#!/usr/bin/env bash
set -euo pipefail

terraform plan -input=false -out=tfplan
terraform show -json tfplan > plan.json

deletes=$(jq '[.resource_changes[] | select(.change.actions | index("delete"))] | length' plan.json)

if [ "$deletes" -gt 0 ]; then
  echo "Plan deletes $deletes resource(s). A human must approve this."
  jq -r '.resource_changes[] | select(.change.actions | index("delete")) | .address' plan.json
  exit 1
fi

echo "No deletes in this plan."
```

*A replacement shows up as the actions delete and create, so this catches replacements too.*

| Layer | Catches | Misses |
|---|---|---|
| CI plan check | Any delete or replace in any resource | Changes made outside the pipeline |
| prevent_destroy | Destroy and replace of protected resources | Deleted or renamed blocks, console deletes |
| RDS `deletion_protection`, S3 without `force_destroy` | Deletes from any tool, including the console | Someone who first turns the protection off |
| Backups and final snapshots | Everything, after the fact | Data written after the last backup |

> 💡 **Why layers**
> 
> Harsh's database had zero layers. Any one of the four would have stopped the outage or shrunk it from two days of re entry to a few minutes of embarrassment.

---

## 7. Harsh's Database, Done Properly

After the post mortem, Harsh changed the setup in one afternoon. Three weeks later the same kind of rename came through a pull request, and this time it failed in CI within a minute.

1. **Protect the stateful resources:** add `prevent_destroy = true` to the RDS instance, both S3 buckets and the KMS key.
2. **Turn on cloud protection:** set `deletion_protection = true` and `skip_final_snapshot = false` on the database.
3. **Add the CI check:** run the plan check script on every pull request so any delete needs a named approver.
4. **Use moved blocks:** any rename of a resource label ships with a `moved` block in the same pull request.
5. **Test the guard:** run `terraform plan -destroy` in a branch and confirm it fails with the expected error.
6. **Document the escape hatch:** a real delete needs a separate pull request that removes the guard, reviewed by two people.

---

## 8. Common Myths

**✅ Pros**

- Reality: it only blocks plans made by Terraform from the current configuration.
- Reality: deleting or renaming the block removes the protection silently.
- Reality: it blocks the whole plan, so safe changes in the same run also wait.
- Reality: it must be a literal value; variables are not allowed there.

**❌ Cons**

- Myth: prevent_destroy locks the resource in AWS so nobody can delete it.
- Myth: once set, the resource is protected forever.
- Myth: Terraform skips the protected resource and applies the rest.
- Myth: you can switch it per environment with a variable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Removing the guard to get a plan through | The destroy you were warned about now happens | Find the forces replacement line and undo that change |
| Relying on it alone | Console deletes and deleted blocks still remove data | Add deletion_protection, backups and a CI plan check |
| Putting it on every resource | Dev environments cannot be torn down | Protect only stateful, hard to rebuild resources |
| Renaming labels without moved | Old address is destroyed with no error | Add a moved block in the same change |
| Using a variable for the value | Validate fails with Variables not allowed | Use separate root configs or literal values |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does prevent_destroy do? | Rejects any plan that destroys the object, including replacements, with an error |
| Does it stop a console delete? | No; use cloud features like RDS deletion_protection |
| What happens if you delete the resource block? | The setting goes too, so Terraform destroys the object |
| How do you stop managing a protected resource safely? | A removed block with destroy = false, or terraform state rm on older versions |
| Can you set it from a variable? | No, lifecycle values must be literals |

#### A weak answer and a strong one

> prevent_destroy stops a resource from being deleted.

> prevent_destroy makes Terraform fail any plan that would destroy the object, including a replacement caused by a force new argument. It only works while the block is in the code, so a deleted block or a rename without moved is not covered, and it does nothing against console deletes. For a production database I combine it with deletion_protection, final snapshots and a CI check that fails on any delete in the plan JSON.

The strong answer explains replacement, names the gaps and shows a layered design. Interviewers often follow up with the rename case to see whether the candidate knows it.

---

## 11. Try This Today

You can see the guard work in ten minutes on your laptop. The built in `terraform_data` resource needs no cloud account and costs nothing.

- **Create:** a folder with a `terraform_data` resource that has `input = "v1"` and `prevent_destroy = true`, then run `terraform init` and `terraform apply`.
- **Trip it:** run `terraform destroy` and read the error. Then add `triggers_replace = ["v2"]` and run `terraform plan` to see a replacement get blocked.
- **Find the gap:** rename the resource label and plan again. Notice the delete goes through with no error.
- **Fix the gap:** add a `moved` block from the old address to the new one and plan once more.

---

## 12. Key Takeaways

- prevent_destroy makes Terraform reject any plan that destroys the protected object, including replacements.
- One protected delete stops the whole plan, so nothing else applies in that run.
- It does not cover deleted blocks, renames without moved, or deletes outside Terraform.
- The value must be a literal; use a removed block with destroy = false to let go of a resource safely.
- Production data needs layers: CI plan checks, prevent_destroy, cloud deletion protection and backups.
- Next up is **ignore_changes**, which tells Terraform to leave chosen attributes alone when something outside Terraform changes them.
