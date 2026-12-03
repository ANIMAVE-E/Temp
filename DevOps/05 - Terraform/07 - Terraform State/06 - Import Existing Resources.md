# Import Existing Resources

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-import-existing-resources

Kartik joined a D2C fashion brand in Jaipur as its first DevOps engineer. The company had grown fast, and for three years developers had built everything straight from the AWS console: an RDS PostgreSQL database holding 180 GB of orders, six S3 buckets, four EC2 instances, a handful of security groups and a load balancer. 47 resources in all, and not one line of Terraform. An investor due diligence review was coming in 30 days, and the CTO wanted every piece of infrastructure in code before then.

Kartik started the obvious way. Kartik wrote a resource block for the orders database, copied the settings from the console, and ran `terraform apply`. Terraform did not know the database existed. It tried to create a brand new one and failed with `DBInstanceAlreadyExists`. A teammate suggested taking a snapshot, deleting the database and letting Terraform build it fresh. That would have meant at least 40 minutes of downtime during the evening sale, with roughly 2,000 orders an hour going through the site. Kartik said no and went looking for the proper way to adopt resources that already exist.

![Map of this topic. At the top is Import Existing Resources. Below it are six parts: the core idea, adopt, do not recreate. How it works, config, state and the real world. The old command, terraform import. Import blocks, plan, review and apply. Many at once, for_each and import IDs. And interview questions, what they really ask.](../images/terraform-import-existing-resources/1796030041549-407267982.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Importing Actually Means

> 💡 **In one line**
> 
> Importing tells Terraform that a resource it did not create already exists, records that resource in the state file under a resource address, and from then on Terraform manages it like anything it built itself.

Terraform only manages what is in its **state**. If a database was made by hand, the state has no entry for it, so Terraform treats your resource block as a request to create something new. Importing fills that gap. You point Terraform at the real resource using its ID, and Terraform reads all of its current settings into state.

Import never creates, changes or deletes the real resource. It only reads it. That is what makes it safe for a production database full of customer orders.

> Import is adoption, not construction. The resource stays exactly where it is; Terraform simply starts looking after it.

---

## 2. Why Not Just Recreate It

Recreating sounds simpler, and for an empty test bucket it sometimes is. For anything real, it is the wrong trade.

| Resource | What recreating costs you | What importing costs you |
|---|---|---|
| RDS database with live data | Downtime, a restore from snapshot, new endpoint risk | A few minutes of writing HCL |
| S3 bucket with objects | Copying every object, bucket name may not be free again for a while | Nothing changes in the bucket |
| Elastic IP used by partners | A new IP, so every allowlist breaks | The same IP keeps working |
| Security group in use | Instances must be moved to the new group first | Rules and attachments stay as they are |
| IAM role used by apps | Apps fail until they pick up the new role | Role ARN stays the same |

The pattern is clear. Anything that holds data, has an identity other systems depend on, or is attached to running workloads should be imported, not rebuilt.

---

## 3. How Import Works Under the Hood

Terraform always juggles three things: your **configuration** (the .tf files), the **state** (what Terraform believes exists) and the **real infrastructure**. A hand built resource exists only in the third place. Import copies it into the second place. Writing the matching resource block fills the first.

![How Terraform imports one resource, from top to bottom. An import block gives a resource address plus the real ID. The provider reads the resource by calling the AWS describe API, highlighted in yellow. State gets a new entry with every attribute recorded. Plan then compares your config against state, also in yellow. If there is no diff, the import is finished and nothing will change. If a diff is shown, you fix your config and plan again, looping back to the compare step.](../images/terraform-import-existing-resources/1796030051551-579871003.png)

*Import reads the real resource into state. Your job is to make the config match it.*

The last step is the one beginners skip. After import, Terraform compares your resource block with what it just recorded. If your block says `instance_class = "db.t4g.small"` but the real database is `db.t4g.medium`, the next apply will try to resize production. A finished import always ends with a plan that shows no changes.

---

## 4. The Classic terraform import Command

For years the only way to import was a CLI command. It still works and you will see it in older runbooks. First you write an empty or partial resource block, then you run the command with the resource address and the real ID.

```hcl
resource "aws_s3_bucket" "invoices" {
  bucket = "shipfast-invoices-prod"
}
```

*The resource block must exist before the command runs, otherwise Terraform has no address to import into.*

```bash
terraform import aws_s3_bucket.invoices shipfast-invoices-prod
```

*The first argument is the address in your code. The second is the ID AWS knows the resource by, which for a bucket is its name.*

On a project using the AWS provider, the output looks like this:

```plaintext
aws_s3_bucket.invoices: Importing from ID "shipfast-invoices-prod"...
aws_s3_bucket.invoices: Import prepared!
  Prepared aws_s3_bucket for import
aws_s3_bucket.invoices: Refreshing state... [id=shipfast-invoices-prod]

Import successful!

The resources that were imported are shown above. These resources are now in
your Terraform state and will henceforth be managed by Terraform.
```

The catch is that this command writes to state immediately. There is no plan to review, no pull request, and it runs one resource at a time from someone's laptop. On a shared remote state, a typo in the address lands straight in the team's state file.

---

## 5. Import Blocks and Generated Config

Since Terraform 1.5, the recommended way is an `import` block in your code. It goes through the normal plan and apply cycle, so it can be reviewed in a pull request and run from CI like any other change.

```hcl
import {
  to = aws_s3_bucket.invoices
  id = "shipfast-invoices-prod"
}

import {
  to = aws_db_instance.orders
  id = "shipfast-orders-prod"
}
```

*imports.tf: `to` is the resource address, `id` is the real world ID.*

You can write the matching resource blocks by hand, or let Terraform draft them for you. If the resource block does not exist yet, this flag writes one into a new file:

```bash
terraform plan -generate-config-out=generated.tf
```

*The file named here must not exist yet. Terraform refuses to overwrite it.*

```plaintext
aws_s3_bucket.invoices: Preparing import... [id=shipfast-invoices-prod]
aws_db_instance.orders: Preparing import... [id=shipfast-orders-prod]
aws_s3_bucket.invoices: Refreshing state... [id=shipfast-invoices-prod]
aws_db_instance.orders: Refreshing state... [id=shipfast-orders-prod]

Terraform will perform the following actions:

  # aws_db_instance.orders will be imported
  # (config will be generated)
    resource "aws_db_instance" "orders" {
        identifier     = "shipfast-orders-prod"
        instance_class = "db.t4g.medium"
        # (58 unchanged attributes hidden)
    }

  # aws_s3_bucket.invoices will be imported
  # (config will be generated)
    resource "aws_s3_bucket" "invoices" {
        bucket = "shipfast-invoices-prod"
        # (12 unchanged attributes hidden)
    }

Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.

Terraform has generated configuration and written it to generated.tf. Please
review the configuration and edit it as necessary before adding it to version
control.
```

*Plan output on a project with the AWS provider. Attribute counts depend on the provider version.*

The generated file is a draft, not finished code. A typical bucket comes out like this:

```hcl
resource "aws_s3_bucket" "invoices" {
  bucket              = "shipfast-invoices-prod"
  bucket_prefix       = null
  force_destroy       = false
  object_lock_enabled = false
  tags = {
    Team = "payments"
  }
  tags_all = {
    Team = "payments"
  }
}
```

*Delete the null lines and tags_all, keep what you actually want to manage, then move the block into your normal files.*

![The import workflow in two rows. Top row, left to right: a hand made resource in the AWS console, then an import block with to and id, highlighted in yellow, then generate config, where plan drafts the HCL. Bottom row, left to right: clean the draft and move it into main code, then terraform apply writes it into state, highlighted in yellow, then no changes, Terraform owns it, shown as the final outcome.](../images/terraform-import-existing-resources/1796030050412-464552644.png)

*The modern import workflow. Every step is a normal file in Git, so the whole thing can be reviewed.*

Then `terraform apply` performs the import and ends with `Apply complete! Resources: 2 imported, 0 added, 0 changed, 0 destroyed.` After that you can delete the import blocks or keep them as a record. Terraform ignores an import block whose resource is already in state.

---

## 6. Finding the Right Import ID

The ID is not always the obvious one. Each resource type documents its import format at the bottom of its page in the provider docs. These are the ones Kartik needed most:

| Resource type | Import ID format | Example |
|---|---|---|
| aws_instance | Instance ID | i-0a1b2c3d4e5f67890 |
| aws_s3_bucket | Bucket name | shipfast-invoices-prod |
| aws_db_instance | DB identifier | shipfast-orders-prod |
| aws_security_group | Security group ID | sg-0123456789abcdef0 |
| aws_iam_role | Role name | orders-api-role |
| aws_route53_record | Zone ID, name and type joined by underscores | Z0123456789ABC_api.example.in_A |

> **Note**
> 
> Some AWS things are split into several Terraform resources. An S3 bucket's versioning, encryption and lifecycle rules are separate resources like aws_s3_bucket_versioning, and each needs its own import. If you import only the bucket, those settings are unmanaged, not deleted.

---

## 7. Importing Many Resources at Once

Since Terraform 1.7, an import block can use `for_each`. One map drives both the imports and the resources, so ten buckets need one block, not ten.

```hcl
locals {
  log_buckets = {
    app     = "shipfast-app-logs"
    alb     = "shipfast-alb-logs"
    cloudtr = "shipfast-cloudtrail-logs"
  }
}

import {
  for_each = local.log_buckets
  to       = aws_s3_bucket.logs[each.key]
  id       = each.value
}

resource "aws_s3_bucket" "logs" {
  for_each = local.log_buckets
  bucket   = each.value
}
```

*logs.tf: three buckets, one import block, one resource block with matching keys.*

To build that list, use the AWS CLI to print the real IDs instead of copying them from the console by hand:

```bash
aws s3api list-buckets --query "Buckets[?contains(Name, 'logs')].Name" --output text
```

```plaintext
shipfast-alb-logs	shipfast-app-logs	shipfast-cloudtrail-logs
```

Then confirm what Terraform now tracks:

```bash
terraform state list
```

```plaintext
aws_db_instance.orders
aws_s3_bucket.invoices
aws_s3_bucket.logs["alb"]
aws_s3_bucket.logs["app"]
aws_s3_bucket.logs["cloudtr"]
```

Newer Terraform releases also include a `terraform query` command that can search for existing resources and draft import blocks, where the provider supports it. It is worth a look for very large accounts, but the import block workflow above is still the core skill.

---

## 8. Kartik's Migration, Done Properly

Here is how Kartik brought all 47 resources under Terraform in two working days, without touching production traffic.

1. **List everything:** AWS CLI queries per service, saved into a spreadsheet of type, name and import ID.
2. **Group by risk:** buckets and security groups first, the orders database last.
3. **Write import blocks:** one `imports.tf` per group, using `for_each` for the buckets.
4. **Generate drafts:** `terraform plan -generate-config-out=generated.tf`, then clean each block and move it into proper files.
5. **Protect stateful resources:** add `lifecycle { prevent_destroy = true }` to the database before applying.
6. **Open a pull request:** the plan output in CI showed 47 to import, 0 to add, 0 to change, 0 to destroy.
7. **Apply and verify:** after apply, a fresh `terraform plan` printed *No changes. Your infrastructure matches the configuration.*

```hcl
resource "aws_db_instance" "orders" {
  identifier          = "shipfast-orders-prod"
  engine              = "postgres"
  engine_version      = "16.4"
  instance_class      = "db.t4g.medium"
  allocated_storage   = 200
  username            = "orders_admin"
  skip_final_snapshot = false

  lifecycle {
    prevent_destroy = true
  }
}
```

*The cleaned database block. prevent_destroy makes any plan that would delete it fail with an error.*

> 💡 **What changed**
> 
> Nothing in AWS changed at all. The database kept serving orders through the evening sale. What changed was that every setting now lived in Git, every future change went through a reviewed plan, and the due diligence team got a repository instead of a pile of console screenshots.

---

## 9. Myths and Common Mistakes

**✅ Pros**

- Reality: import only reads the resource; nothing in the cloud changes.
- Reality: Terraform can draft the config, but you still review and clean it.
- Reality: the job is done only when a plan shows no changes.
- Reality: import blocks go through plan and apply, so they suit pull requests and CI.

**❌ Cons**

- Myth: importing a resource might restart or modify it.
- Myth: import writes perfect, finished Terraform code for you.
- Myth: Import successful means you are finished.
- Myth: import is a risky laptop only command.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the plan after import | Next apply quietly resizes or reconfigures production | Always plan until it shows no changes |
| Using the wrong ID format | Import fails or adopts the wrong resource | Check the Import section of the resource docs |
| Importing the same resource into two addresses | Two addresses fight over one real resource | Run terraform state list before importing |
| Committing generated.tf untouched | Noisy null values and computed fields in code | Clean the draft and move it into normal files |
| No prevent_destroy on databases | A later refactor can plan a delete | Protect stateful resources before the first apply |

---

## 10. Interview Questions on This Topic

Import questions come up whenever the interviewer has a brownfield AWS account in mind, which is most of the time.

| Question | What a strong answer includes |
|---|---|
| What does terraform import do? | Reads a real resource into state under an address; never changes the resource |
| Import block or import command? | Blocks are planned, reviewable and CI friendly; the command writes state immediately |
| Does import write config? | The command does not; plan -generate-config-out drafts it for import blocks |
| How do you know an import is complete? | terraform plan shows no changes for that resource |
| How would you import 200 resources? | List IDs with the CLI, for_each import blocks, generated drafts, batches by risk |

#### A weak answer and a strong one

> terraform import brings a resource into Terraform so you can manage it.

> Import records an existing resource in state under a resource address, without touching the resource. I prefer import blocks because they show up in the plan and get reviewed in a pull request. I use plan with generate-config-out to draft the HCL, clean it, add prevent_destroy on stateful things, and I only call it done when plan shows no changes. That is how I moved 47 hand built resources, including a live RDS database, into Terraform without downtime.

The strong answer explains the mechanism, names the modern workflow, gives a clear finish line and ends with real experience the interviewer can dig into.

---

## 11. Try This Today

This takes about 30 minutes on the AWS free tier and costs nothing if you delete the bucket afterwards.

- **Create by hand:** in the S3 console, create a bucket with a unique name and add a tag `Team = practice`.
- **Write an import block:** in an empty folder with the AWS provider configured, add an import block with `to = aws_s3_bucket.practice` and your bucket name as `id`.
- **Generate and clean:** run `terraform init`, then `terraform plan -generate-config-out=generated.tf`, and tidy the draft.
- **Apply and check:** run `terraform apply`, then `terraform plan` again and aim for *No changes*.
- **Break it on purpose:** change the tag in your code, plan, and read the update in place it proposes. Then put it back.

---

## 12. Key Takeaways

- Importing adopts a resource that already exists by recording it in state; the real resource is never changed by the import itself.
- Import blocks are the modern way because they go through plan, review and apply like any other change.
- `terraform plan -generate-config-out` drafts the HCL, but you must clean and own it.
- Every resource type has its own import ID format, documented in the provider docs.
- An import is finished only when `terraform plan` shows no changes.
- Next up is **Refresh State (Concept)**, which explains how Terraform keeps state in step with what is really running, and what happens when the two drift apart.
