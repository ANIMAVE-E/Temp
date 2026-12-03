# Resource Meta-Arguments

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resource-meta-arguments

Aadhya was the only platform engineer at an edtech company in Hyderabad that sold recorded courses to about 3 lakh students. The production S3 buckets were written in Terraform with one neat trick a senior engineer had added before leaving: a list of four names and a single `aws_s3_bucket` block with `count`. Invoices, reports, uploads and backups, all from six lines of code.

In March the finance team moved reports to a new BI tool, and Aadhya was asked to retire the reports bucket after its 40 GB was archived. Aadhya deleted one word from the list and ran `terraform plan`. The plan did not say 1 to destroy. It said **2 to add, 0 to change, 3 to destroy**, and one of the buckets marked for destruction was uploads, holding 1.4 TB of student assignment files. Aadhya closed the laptop, made a cup of chai and spent the next hour reading about meta-arguments.

The fix took twenty minutes and four small `moved` blocks. This lesson walks through why the plan looked so scary and how to write resource blocks that never surprise you like that.

![Map of this topic. At the top is Resource Meta-Arguments. Below it are six parts: what they are, five special arguments. count, copies tracked by position. lifecycle, rules for risky changes. for_each, copies tracked by key. provider and depends_on, where and in what order. And interview questions, what they really ask.](../images/terraform-resource-meta-arguments/1796029978854-430874778.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Meta-Arguments Actually Are

> 💡 **In one line**
> 
> Meta-arguments are special arguments that Terraform itself understands on every resource block, whatever the provider, and they control how many copies exist, which provider configuration creates them, what they wait for and how Terraform treats changes to them.

Normal arguments like `bucket` or `instance_type` belong to the provider. The AWS provider defines them and passes them to AWS. Meta-arguments belong to Terraform Core. They work the same on an AWS bucket, an Azure VNet or a Cloudflare DNS record. There are five you will use on resources.

- **count:** create N copies of the block, tracked by number.
- **for_each:** create one copy per item in a map or set, tracked by key.
- **provider:** pick a non default provider configuration, usually an alias for another region or account.
- **depends_on:** add a dependency Terraform cannot see in your references.
- **lifecycle:** a nested block that changes how creates, updates and destroys happen.

Here is one block that uses all five, so you can see where each one sits.

```hcl
resource "aws_s3_bucket" "media" {
  provider   = aws.hyderabad
  for_each   = toset(["uploads", "invoices"])
  bucket     = "lms-dr-${each.key}"
  depends_on = [aws_iam_role.replication]

  lifecycle {
    prevent_destroy = true
  }
}
```

*count is the fifth one. It cannot sit in the same block as for_each, so it gets its own section next.*

Module blocks accept most of these too: `count`, `for_each`, `depends_on` and `providers` (plural, a map). That is how you create one copy of a whole VPC module per environment.

---

## 2. count: Copies by Number

`count` takes a whole number. Terraform creates that many instances and gives each one an index starting at 0, available as `count.index`.

```hcl
variable "worker_count" {
  type    = number
  default = 3
}

variable "enable_bastion" {
  type    = bool
  default = false
}

resource "aws_instance" "worker" {
  count         = var.worker_count
  ami           = var.ami_id
  instance_type = "t3.medium"

  tags = {
    Name = "lms-worker-${count.index + 1}"
  }
}

resource "aws_instance" "bastion" {
  count         = var.enable_bastion ? 1 : 0
  ami           = var.ami_id
  instance_type = "t3.micro"
}

output "worker_ips" {
  value = aws_instance.worker[*].private_ip
}
```

*Three identical workers, plus a bastion host that exists only when the flag is true.*

- **count.index:** 0, 1 and 2 here. Adding 1 gives friendlier names like lms-worker-1.
- **The 0 or 1 trick:** `count = var.enable_bastion ? 1 : 0` is the standard way to switch a resource on or off.
- **Splat:** `aws_instance.worker[*].private_ip` returns a list with one IP per copy. A single copy is `aws_instance.worker[0]`.

```bash
terraform state list
```

*Run after apply to see how Terraform names each copy.*

```plaintext
aws_instance.worker[0]
aws_instance.worker[1]
aws_instance.worker[2]
```

Those numbers in square brackets are the real identity of each instance in state. That detail is the whole story behind Aadhya's scary plan.

---

## 3. The count Trap: Index Shift

This is the code Aadhya inherited.

```hcl
variable "bucket_names" {
  type    = list(string)
  default = ["invoices", "reports", "uploads", "backups"]
}

resource "aws_s3_bucket" "app" {
  count  = length(var.bucket_names)
  bucket = "lms-prod-${var.bucket_names[count.index]}"
}
```

State holds `app[0]` as invoices, `app[1]` as reports, `app[2]` as uploads and `app[3]` as backups. Remove reports and every later item slides up one position. Terraform compares by index, not by name, so it sees index 1 renamed to uploads, index 2 renamed to backups and index 3 gone. A bucket name cannot change in place, so that means replacement.

![What happens when reports is removed from the list, shown in black at the top. On the left, with count, items are tracked by position, so positions shift: index 1 is now uploads and index 2 is now backups. The plan becomes 2 add and 3 destroy, three buckets touched, shown in grey. On the right, with for_each, highlighted in yellow, items are tracked by key, so keys stay put and key uploads is still uploads. The plan becomes 1 destroy, only reports goes, highlighted in yellow.](../images/terraform-resource-meta-arguments/1796029980481-708891893.png)

*The same one line change gives two very different plans.*

The plan Aadhya saw looked like this. It comes from Terraform 1.x with the AWS provider, trimmed to the important lines.

```plaintext
  # aws_s3_bucket.app[1] must be replaced
-/+ resource "aws_s3_bucket" "app" {
      ~ bucket = "lms-prod-reports" -> "lms-prod-uploads" # forces replacement
      ~ id     = "lms-prod-reports" -> (known after apply)
    }

  # aws_s3_bucket.app[2] must be replaced
-/+ resource "aws_s3_bucket" "app" {
      ~ bucket = "lms-prod-uploads" -> "lms-prod-backups" # forces replacement
      ~ id     = "lms-prod-uploads" -> (known after apply)
    }

  # aws_s3_bucket.app[3] will be destroyed
  # (because index [3] is out of range for count)
  - resource "aws_s3_bucket" "app" {
      - bucket = "lms-prod-backups" -> null
    }

Plan: 2 to add, 0 to change, 3 to destroy.
```

> **Note**
> 
> S3 refuses to delete a bucket that still has objects unless `force_destroy = true` is set, so this apply would probably have failed with BucketNotEmpty. On EC2, RDS or DNS records there is no such safety net. Always read the plan line by line before typing yes.

---

## 4. for_each: Copies by Key

`for_each` takes a map or a set of strings. Each copy is identified by its key, so removing one item never renames another.

```hcl
variable "bucket_names" {
  type    = set(string)
  default = ["invoices", "uploads", "backups"]
}

resource "aws_s3_bucket" "app" {
  for_each = var.bucket_names
  bucket   = "lms-prod-${each.key}"
}

output "bucket_arns" {
  value = { for name, b in aws_s3_bucket.app : name => b.arn }
}
```

*With a set, each.key and each.value are the same string.*

When each copy needs different settings, use a map of objects. `each.key` is the map key and `each.value` is the object.

```hcl
variable "workers" {
  type = map(object({
    instance_type = string
    subnet_id     = string
  }))
  default = {
    video  = { instance_type = "c6i.large", subnet_id = "subnet-0a1b2c3d4e5f60718" }
    search = { instance_type = "r6i.large", subnet_id = "subnet-0f1e2d3c4b5a69788" }
  }
}

resource "aws_instance" "worker" {
  for_each      = var.workers
  ami           = var.ami_id
  instance_type = each.value.instance_type
  subnet_id     = each.value.subnet_id

  tags = {
    Name = "lms-${each.key}"
  }
}
```

In state the copies now look like `aws_instance.worker["video"]` and `aws_instance.worker["search"]`. If you remove search, only search is destroyed. If you change the video instance type, only video is updated.

|  | count | for_each |
|---|---|---|
| Accepts | A whole number | A map, or a set of strings |
| Instance address | app[0], app[1] | app["uploads"], app["backups"] |
| Inside the block | count.index | each.key and each.value |
| Removing a middle item | Later items shift and get replaced | Only that item is destroyed |
| Best for | Identical copies, or an on and off switch | Named things with their own settings |
| Values known at plan time | The number must be known | Every key must be known |

---

## 5. Moving From count to for_each Safely

Changing `count` to `for_each` changes every address, so Terraform would plan to destroy all the old copies and create new ones. Since Terraform 1.1 the `moved` block tells Terraform that an object only changed its name in state.

```hcl
moved {
  from = aws_s3_bucket.app[0]
  to   = aws_s3_bucket.app["invoices"]
}

moved {
  from = aws_s3_bucket.app[1]
  to   = aws_s3_bucket.app["reports"]
}

moved {
  from = aws_s3_bucket.app[2]
  to   = aws_s3_bucket.app["uploads"]
}

moved {
  from = aws_s3_bucket.app[3]
  to   = aws_s3_bucket.app["backups"]
}
```

*Put these in moves.tf next to the new for_each block, with reports still in the set for now.*

```plaintext
  # aws_s3_bucket.app[0] has moved to aws_s3_bucket.app["invoices"]
    resource "aws_s3_bucket" "app" {
        id     = "lms-prod-invoices"
        # (12 unchanged attributes hidden)
    }

  # aws_s3_bucket.app[1] has moved to aws_s3_bucket.app["reports"]
  ...

Plan: 0 to add, 0 to change, 0 to destroy.
```

*Trimmed plan output. Zero changes is exactly what you want from a pure rename.*

![The safe migration from count to for_each in two rows. First row: old addresses, app 0  to app 3 . Then add moved blocks, one per old index, highlighted in yellow. Then the plan shows renames only, 0 add, 0 change, 0 destroy. Second row: apply the rename, so state now uses keys. Then remove reports from the set, highlighted in yellow. Finally the plan shows 1 to destroy, only reports goes, shown in black.](../images/terraform-resource-meta-arguments/1796029981921-816599731.png)

*Rename first, then remove. Two small plans instead of one scary one.*

Only after this plan is applied do you remove reports from the set. The next plan then reads `aws_s3_bucket.app["reports"] will be destroyed` with the note *because key ["reports"] is not in for_each map*, and nothing else.

---

## 6. provider, depends_on and lifecycle

You met these three in earlier lessons. Here is how they look together on Aadhya's stack, which also keeps a disaster recovery copy of uploads in the Hyderabad region.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"
}

resource "aws_s3_bucket" "uploads_dr" {
  provider = aws.hyderabad
  bucket   = "lms-prod-uploads-dr"
}

resource "aws_instance" "video_worker" {
  ami                  = var.ami_id
  instance_type        = "c6i.large"
  iam_instance_profile = aws_iam_instance_profile.worker.name
  depends_on           = [aws_iam_role_policy.worker_s3]
}

resource "aws_s3_bucket" "uploads" {
  bucket = "lms-prod-uploads"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["LastAuditedBy"]]
  }
}
```

- **provider:** `aws.hyderabad` sends this bucket to ap-south-2. Without it, Terraform uses the default provider in ap-south-1.
- **depends_on:** the worker reads S3 on boot. Its instance profile is referenced, but the policy that grants S3 access is not, so depends_on makes Terraform wait for that policy first.
- **lifecycle:** `prevent_destroy` makes any plan that would destroy uploads fail with an error. `ignore_changes` stops a tag set by an audit script from showing up as drift.

| lifecycle argument | What it does | Typical use |
|---|---|---|
| create_before_destroy | Builds the replacement before deleting the old one | Launch templates, certificates, anything behind live traffic |
| prevent_destroy | Fails any plan that would destroy the resource | Databases, state buckets, user data |
| ignore_changes | Ignores outside edits to listed attributes | Tags set by other tools, autoscaled desired counts |
| replace_triggered_by | Replaces this resource when another one changes | Recreate instances when a config resource changes |
| precondition and postcondition | Checks assumptions with a custom error | Reject an AMI from the wrong architecture |

---

## 7. Aadhya's Fix, Step by Step

1. **Stop:** do not apply the scary plan. Revert the list change in Git.
2. **Switch to for_each:** change the variable type to `set(string)` and replace `count` with `for_each = var.bucket_names`, using `each.key` in the name.
3. **Add moved blocks:** one per old index, mapping `app[0]` to `app["invoices"]` and so on.
4. **Plan and apply the rename:** the plan must say 0 to add, 0 to change, 0 to destroy.
5. **Protect the important bucket:** move uploads into its own block with `prevent_destroy = true`.
6. **Retire reports:** remove it from the set after the archive is verified. The plan now shows exactly one destroy.

> 💡 **What changed**
> 
> The buckets, the AWS account and the business request were all the same. What changed was how Terraform identified each bucket. With keys instead of positions, a one line edit produced a one line plan, and the 1.4 TB of student uploads was never at risk again.

---

## 8. Common Myths

**✅ Pros**

- Reality: count is still the right tool for identical copies and for switching a resource on or off.
- Reality: moved blocks rename addresses in state, so switching to for_each needs no downtime.
- Reality: depends_on is a last resort; a direct reference already creates the dependency.
- Reality: prevent_destroy only guards against plans from this code; deleting the block removes the guard too.

**❌ Cons**

- Myth: for_each replaces count everywhere, so count should never be used.
- Myth: switching from count to for_each always means recreating everything.
- Myth: add depends_on everywhere to be safe.
- Myth: prevent_destroy makes a resource impossible to delete.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| count over a list of names | Removing one name shifts and replaces the rest | Use for_each with a set or map |
| for_each over values known only after apply | Plan fails with Invalid for_each argument | Key on names you write yourself, not on generated IDs |
| Using count and for_each in one block | Terraform rejects the configuration | Pick one per block |
| Passing a list straight to for_each | Error, for_each needs a map or a set | Wrap it with toset() |
| Changing count to for_each without moved blocks | Every copy is destroyed and created again | Add one moved block per old address |
| Spraying depends_on on every resource | Slower plans and hidden real dependencies | Use references, and depends_on only for hidden links |

---

## 10. Interview Questions on This Topic

Expect at least one count versus for_each question in any Terraform round.

| Question | What a strong answer includes |
|---|---|
| Name the resource meta-arguments | count, for_each, provider, depends_on, lifecycle, and that Terraform Core handles them |
| count or for_each? | Index versus key identity, the index shift problem, when count is still fine |
| How do you migrate count to for_each? | moved blocks per address, or terraform state mv, then a zero change plan |
| When is depends_on needed? | Hidden dependencies like IAM policies, and why references are preferred |
| How do you protect a production database? | prevent_destroy, deletion protection on the resource, review of plans in CI |

#### A weak answer and a strong one

> count is used for creating multiple resources and for_each is also used for creating multiple resources, but for_each is better.

> count tracks copies by index, so removing a middle item shifts the rest and Terraform replaces them. for_each tracks them by key, so only the removed item changes. I use count for an on and off switch or truly identical copies, and for_each for anything with a name. When I moved a bucket list from count to for_each I added moved blocks and confirmed a zero change plan before touching the list.

The strong answer explains why, not just which, and ends with a real migration that shows the candidate has handled state safely.

---

## 11. Try This Today

You can see the index shift for free on your laptop with the built in `terraform_data` resource. No cloud account is needed.

- **Step 1:** in an empty folder, create main.tf with a list variable of four names and `resource "terraform_data" "bucket"` using `count = length(var.names)` and `triggers_replace = var.names[count.index]`.
- **Step 2:** run `terraform init` and `terraform apply -auto-approve`, then `terraform state list`.
- **Step 3:** run `terraform plan -var='names=["invoices","uploads","backups"]'` and count the replacements. You should see 2 to add, 0 to change, 3 to destroy.
- **Step 4:** switch to `for_each = toset(var.names)` with `each.key`, add four moved blocks, apply, and repeat the same plan. Now it should say 1 to destroy.

---

## 12. Key Takeaways

- Meta-arguments are handled by Terraform Core and work on every resource type: count, for_each, provider, depends_on and lifecycle.
- count tracks copies by index, so removing a middle item can replace everything after it.
- for_each tracks copies by key, so changes stay limited to the item you touched.
- moved blocks rename addresses in state and make a count to for_each switch safe.
- Use depends_on only for hidden dependencies, and lifecycle rules to protect and control risky changes.
- Next up is **What is State?**, which explains the file where all these addresses and real IDs are recorded.
