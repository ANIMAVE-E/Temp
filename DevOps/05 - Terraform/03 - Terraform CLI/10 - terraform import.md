# terraform import

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-import

Esha joined a direct to consumer fashion brand in Jaipur as its first DevOps engineer. The shop sold block printed kurtas online and had about 2.1 lakh past orders in a MySQL database on RDS. Everything had been built by hand in the AWS console in 2023 by a freelancer who had since moved on: one VPC, three EC2 web servers, the RDS instance, two S3 buckets and a handful of security groups. Fourteen resources in all, and nobody knew exactly how any of them were configured.

The founders wanted infrastructure as code before the wedding season sale. Esha wrote Terraform for everything, ran `terraform plan`, and froze: *Plan: 14 to add, 0 to change, 0 to destroy.* Terraform did not know the existing resources were the same ones. Applying would have created a second, empty database and failed on bucket names that were already taken. Rebuilding from scratch meant at least six hours of downtime and a risky data migration in the busiest month. What Esha needed was a way to tell Terraform "these already exist, adopt them".

![Map of this topic. At the top is terraform import. Below it are six parts: what import does, adopt and never recreate. The CLI command, one resource at a time. Import blocks, reviewed in plan. Generating config, letting Terraform draft the code. Finding import IDs, since each resource type differs. And interview questions, what they really ask.](../images/terraform-terraform-import/1796030664436-124929130.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform import Actually Is

> 💡 **In one line**
> 
> Importing tells Terraform that a resource which already exists in the cloud belongs to a resource address in your code, so Terraform records it in state and manages it from then on instead of trying to create a new one.

Remember how Terraform decides what to do: it compares your code with state. A resource that is in your code but not in state looks brand new, so Terraform plans to create it. Import fills that gap. It reads the real object through the provider and writes it into state at the address you choose, such as `aws_db_instance.orders`.

Import changes nothing in the cloud. The database keeps running, no data moves, no IP changes. Only Terraform's state learns about something that was always there. This is also the one kind of drift a refresh cannot fix, because refresh only looks at resources state already knows about.

---

## 2. Two Ways to Import

Terraform gives you two tools for the same job. The older one is a CLI command. The newer one, added in Terraform 1.5, is the `import` block.

|  | terraform import command | import block |
|---|---|---|
| Where it lives | Typed in a terminal | In a .tf file, committed to Git |
| Preview before changing state | No, state changes immediately | Yes, shown in terraform plan |
| Many resources at once | One command per resource | Many blocks, and for_each since 1.7 |
| Works in CI/CD and pull requests | Awkward, needs someone at a shell | Naturally, like any other change |
| Can draft the resource code | No | Yes, with -generate-config-out |
| Inside child modules | Yes, with a module address | Block lives in root, to can point into a module |

For anything beyond a single quick fix, import blocks are the better choice. You will still meet the CLI command in older runbooks and interviews, so learn both.

---

## 3. The CLI Command: terraform import ADDRESS ID

The command needs a resource block to already exist in your code at that address. Without it, Terraform refuses and asks you to write the block first. Esha started with the media bucket.

```hcl
resource "aws_s3_bucket" "media" {
  bucket = "jt-media-2023"
}
```

*main.tf: the address aws_s3_bucket.media must exist before importing.*

```bash
terraform import aws_s3_bucket.media jt-media-2023
```

```plaintext
aws_s3_bucket.media: Importing from ID "jt-media-2023"...
aws_s3_bucket.media: Import prepared!
  Prepared aws_s3_bucket for import
aws_s3_bucket.media: Refreshing state... [id=jt-media-2023]

Import successful!

The resources that were imported are shown above. These resources are now in
your Terraform state and will henceforth be managed by Terraform.
```

For resources with `count` or `for_each`, or inside a module, the address changes. Quote addresses with brackets so the shell does not mangle them.

```bash
terraform import 'aws_instance.web["web1"]' i-0a4f2c9e81b7d3c56
terraform import module.network.aws_vpc.this vpc-07c3e91d5a2b4f8e1
```

*for_each keys go in quotes inside square brackets; module resources start with module.NAME.*

Import successful only means state now has the resource. It does not mean your code matches it. Run a plan straight after, every single time.

---

## 4. Import Blocks: Imports You Can Review

An import block says the same thing as the command, but as code. It goes in any `.tf` file in the root module.

```hcl
import {
  to = aws_s3_bucket.media
  id = "jt-media-2023"
}

import {
  to = aws_db_instance.orders
  id = "jt-orders-db"
}

import {
  to = aws_instance.web["web1"]
  id = "i-0a4f2c9e81b7d3c56"
}
```

*imports.tf: to is the address in your code, id is how the provider finds the real object.*

Nothing happens until you plan. The plan shows each import next to any changes, so a reviewer sees everything before state moves. The output below is from an AWS account in `ap-south-1`, trimmed for space.

```bash
terraform plan
```

```plaintext
aws_s3_bucket.media: Preparing import... [id=jt-media-2023]
aws_db_instance.orders: Preparing import... [id=jt-orders-db]
aws_s3_bucket.media: Refreshing state... [id=jt-media-2023]
aws_db_instance.orders: Refreshing state... [id=db-7RXQ2M4KZB6N3PJTWCV5YHLE8A]

Terraform will perform the following actions:

  # aws_db_instance.orders will be imported
    resource "aws_db_instance" "orders" {
        identifier     = "jt-orders-db"
        engine         = "mysql"
        instance_class = "db.t4g.medium"
    }

  # aws_s3_bucket.media will be imported
    resource "aws_s3_bucket" "media" {
        bucket = "jt-media-2023"
    }

Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.
```

*2 to import, 0 to add, 0 to change, 0 to destroy* is the line you are aiming for. Run `terraform apply` and the summary reads *Resources: 2 imported, 0 added, 0 changed, 0 destroyed.* Afterwards the import blocks can stay as a record or be deleted; keeping them does nothing harmful once the resources are in state.

![How an import works from top to bottom. An import block gives an address plus the real ID. The provider reads the object, looking it up by that ID, highlighted in yellow. A new state entry records the real attributes. Then the plan compares your code with that entry, also yellow. Two outcomes: no changes, shown in black, meaning safe to apply and merge, or a diff is shown and you fix the code until it is clean.](../images/terraform-terraform-import/1796030666193-183718773.png)

*Import writes reality into state; the plan then shows whether your code agrees with it.*

---

## 5. Generating Config Instead of Guessing It

Writing a resource block that matches a two year old database exactly is slow. Since Terraform 1.5, plan can draft it for you. Write import blocks for resources that have no resource block yet, then run:

```bash
terraform plan -generate-config-out=generated.tf
```

*The file must not already exist. Terraform writes a resource block for every import block that has no matching code.*

```plaintext
# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform from "jt-invoices-2023"
resource "aws_s3_bucket" "invoices" {
  bucket              = "jt-invoices-2023"
  object_lock_enabled = false
  tags                = {}
}
```

*Part of generated.tf. Real files are longer because every readable attribute is written out.*

Treat the generated file as a first draft written by a very literal intern. It lists every attribute, including defaults you do not care about. For some resource types it includes arguments that conflict with each other, and plan errors until you remove one of them. Secrets such as database passwords cannot be read back, so you must wire those to a variable yourself.

![Two rows. Top row: import blocks, one per resource, then generate config, highlighted in yellow, where plan writes generated.tf, then review and clean, trimming and adding variables. Bottom row: terraform plan, also yellow, shows 14 to import and 0 to change, then terraform apply, shown in black, and the resources are now managed.](../images/terraform-terraform-import/1796030668048-877852894.png)

*The flow Esha used for all fourteen resources.*

---

## 6. Finding the Right Import ID

The `id` is whatever the provider uses to look the resource up, and it differs by resource type. Every resource page in the Terraform Registry has an Import section at the bottom that shows the exact format. A few common ones:

| Resource type | Import ID format | Example |
|---|---|---|
| aws_instance | Instance ID | i-0a4f2c9e81b7d3c56 |
| aws_s3_bucket | Bucket name | jt-media-2023 |
| aws_db_instance | DB instance identifier | jt-orders-db |
| aws_security_group | Security group ID | sg-0c81f4a2b7e93d615 |
| aws_iam_role | Role name | jt-web-ec2-role |
| aws_route53_record | ZONEID_name_TYPE | Z08123ABCDEF_shop.example.in_A |
| azurerm_resource_group | Full Azure resource ID | /subscriptions/SUB_ID/resourceGroups/jt-prod-rg |

With many similar resources, Terraform 1.7 and later let one import block use `for_each`, so a map in code drives both the imports and the resources.

```hcl
locals {
  buckets = {
    invoices = "jt-invoices-2023"
    backups  = "jt-backups-2023"
  }
}

import {
  for_each = local.buckets
  to       = aws_s3_bucket.this[each.key]
  id       = each.value
}

resource "aws_s3_bucket" "this" {
  for_each = local.buckets
  bucket   = each.value
}
```

*One import block adopts both buckets.*

---

## 7. The Golden Rule: Plan Must Show No Changes

An import is finished only when a plan shows zero changes for the imported resources. Anything else means your code and reality disagree, and the next apply will act on that disagreement. For Esha the first plan showed the RDS instance would be updated, because the code had `allocated_storage = 50` while the real database had grown to 100 GB. Applying that would have failed or, for other attributes, quietly changed production.

Here is the cleaned up database block that finally gave a clean plan.

```hcl
resource "aws_db_instance" "orders" {
  identifier            = "jt-orders-db"
  engine                = "mysql"
  engine_version        = "8.0.39"
  instance_class        = "db.t4g.medium"
  allocated_storage     = 100
  max_allocated_storage = 200
  username              = "admin"
  password              = var.db_password
  skip_final_snapshot   = false

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [password]
  }
}
```

*prevent_destroy blocks any plan that would delete the database; ignore_changes stops Terraform pushing a password it never managed.*

> 💡 **Why plan matters more than import**
> 
> Import only teaches Terraform that a resource exists. The plan is where you find out whether Terraform agrees with how it exists. A careful engineer reads every attribute marked with a tilde before calling an import done.

---

## 8. Esha's Migration, Done Properly

Esha redid the whole migration on a Tuesday afternoon with zero downtime. The steps:

1. **Inventory:** list every resource and its ID from the console and `aws ec2 describe-instances`, `aws rds describe-db-instances` and `aws s3api list-buckets`.
2. **Prepare state:** set up an S3 backend with versioning and locking before importing anything.
3. **Write import blocks:** fourteen blocks in `imports.tf`, reviewed in a pull request.
4. **Generate and clean:** run `terraform plan -generate-config-out=generated.tf`, move blocks into proper files, replace hard coded values with variables.
5. **Plan until clean:** repeat `terraform plan` until it shows *14 to import, 0 to add, 0 to change, 0 to destroy*.
6. **Apply and protect:** run `terraform apply`, add `prevent_destroy` to the database and buckets, and merge.

The sale ran on infrastructure that was now in Git. A week later, adding a fourth web server was a two line pull request instead of an evening in the console.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: import only writes to state; the real resource is untouched.
- Reality: a successful import can still leave code that differs from reality.
- Reality: since 1.5, plan can generate resource code from import blocks.
- Reality: import blocks can be reviewed in a pull request before state changes.

**❌ Cons**

- Myth: importing restarts or recreates the resource.
- Myth: Import successful means the job is done.
- Myth: Terraform can never write the resource block for you.
- Myth: imports always have to be typed by hand in a terminal.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying without a plan after import | Production gets changed to match half written code | Plan until it shows 0 to change |
| Importing one object into two addresses | Two blocks fight over the same resource | One real object, one address |
| Using the wrong ID format | Cannot import non existent remote object, or wrong object | Check the Import section in the Registry docs |
| Committing generated.tf unchanged | Noisy code full of defaults and hard coded values | Clean it and move blocks into proper files |
| Forgetting dependent S3 resources | Versioning and encryption settings drift later | Import aws_s3_bucket_versioning and similar too |

---

## 10. Interview Questions on This Topic

Import questions show up whenever a company is moving from console built infrastructure to Terraform, which is a lot of companies.

| Question | What a strong answer includes |
|---|---|
| What does terraform import do? | Adopts an existing resource into state at an address, no cloud changes |
| CLI import or import block? | Blocks are previewed in plan, work in CI, support for_each and config generation |
| Does import write code? | CLI no; plan -generate-config-out drafts it from import blocks |
| How do you know an import is correct? | Plan shows 0 to change for the imported resources |
| How do you find the ID? | Registry Import section; it varies per resource type |

#### A weak answer and a strong one

> terraform import brings existing resources into Terraform. You run the command with the resource name.

> Import records an existing cloud object in state at a resource address so Terraform manages it instead of creating a duplicate. I prefer import blocks because they show up in plan and go through pull request review, and with -generate-config-out Terraform drafts the code. The import is only done when plan shows zero changes. I moved fourteen console built resources, including a production RDS database, into Terraform this way with no downtime and added prevent_destroy on the stateful ones.

The strong answer explains what import changes and what it does not, picks the safer tool with a reason, and defines done as a clean plan.

---

## 11. Try This Today

This takes about 20 minutes in an AWS free tier account. An empty S3 bucket costs nothing.

- **Create by hand:** make an S3 bucket in the console with a unique name, such as `yourname-import-lab-2026`.
- **Write an import block:** in an empty folder, add the AWS provider and an `import` block with `to = aws_s3_bucket.lab` and the bucket name as `id`.
- **Generate:** run `terraform init`, then `terraform plan -generate-config-out=generated.tf` and read the file.
- **Clean and apply:** trim the generated block, plan until it shows *1 to import, 0 to change*, then apply.
- **Prove it:** run `terraform state list`, add a tag in code, and watch plan propose an in place update. Delete the bucket with `terraform destroy` when done.

---

## 12. Key Takeaways

- Import adopts an existing resource into state; it never creates, changes or restarts it.
- The CLI command changes state at once; import blocks are reviewed in plan first.
- terraform plan -generate-config-out drafts resource code, which you must clean.
- Import IDs differ per resource type, so check the Registry Import section.
- An import is done only when plan shows 0 to change; protect stateful resources with prevent_destroy.
- Next up is **terraform state**, which shows how to list, move and remove resources in state when addresses change or an import goes to the wrong place.
