# Import Errors

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-import-errors

Saanvi was the cloud engineer at a hospital chain in Chennai with 14 branches. For four years the team had built everything in the AWS console: an RDS PostgreSQL database with 120 GB of patient appointments, report buckets for the OPD, lab and scan departments, IAM roles, and a disaster recovery setup in the Hyderabad region. An audit asked for every change to go through code, so Saanvi set out to import all 46 resources into Terraform in one sprint.

Day one went badly. Nine imports failed with four different errors, one of them claiming a security group did not exist even though Saanvi could see it in the console. Worse, one plan that did succeed ended with `1 to import, 1 to add, 0 to change, 1 to destroy`. Saanvi was a single `yes` away from deleting the appointments database. This lesson walks through each of those errors and the habit that would have caught the dangerous one in seconds.

![Map of this topic. At the top is Import Errors. Below it are six parts: how import works, address, ID and provider. Missing address, write or generate config. Object not found, check the ID, region and account. The silent error, the plan wants to replace. Wrong ID format, each resource differs. And interview questions, what they really ask.](../images/terraform-import-errors/1796031558503-617453696.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Import Error Really Is

> 💡 **In one line**
> 
> An import error is any failure while bringing an existing cloud object under Terraform, either loudly, when Terraform cannot match the address, ID or provider to a real object, or silently, when the import works but the plan then wants to change or replace that object because the code does not match reality.

Importing needs three things to line up: a **resource address** in your configuration, the correct **import ID** for that resource type, and a **provider** pointed at the right region and account. Most loud errors are one of those three being wrong. The silent error comes after, in the plan.

Terraform supports two ways to import. The older `terraform import ADDRESS ID` command writes straight into state. The `import` block, added in Terraform 1.5, puts the import in code so it shows up in a plan and goes through review. Both hit the same errors, and the import block is the safer choice for real work.

---

## 2. How Import Works, Step by Step

Knowing the order of the steps tells you where an error comes from.

![How import works, in two rows. Top row: an import block with to and id, then the address check, asking whether there is a resource block, in yellow, then the provider reads the object by ID in its own region and account, also in yellow. Bottom row: the object goes into state with all attributes recorded, then the plan compares config against state in yellow, ending in No changes, shown in black, which means the import is finished.](../images/terraform-import-errors/1796031559751-298296735.png)

*Three yellow checkpoints, three families of errors.*

- **Address check fails:** you get *does not exist in the configuration* errors.
- **Provider read fails:** you get *Cannot import non-existent remote object* or a provider error about the ID.
- **Plan comparison shows a diff:** no error at all, which is exactly why it is dangerous.

---

## 3. The Address Does Not Exist

The CLI command refuses to import into an address that has no resource block. This output is from Terraform 1.17.

```bash
terraform import aws_s3_bucket.opd_reports medicare-opd-reports
```

```plaintext
Error: resource address "aws_s3_bucket.opd_reports" does not exist in the configuration.

Before importing this resource, please create its configuration in the root module. For example:

resource "aws_s3_bucket" "opd_reports" {
  # (resource arguments)
}
```

An import block with no matching resource fails at plan time instead, and offers a way out.

```plaintext
Error: Configuration for import target does not exist

  on imports.tf line 2, in import:
   2:   to = aws_s3_bucket.opd_reports

The configuration for the given import target aws_s3_bucket.opd_reports does not
exist. If you wish to automatically generate config for this resource, use
the -generate-config-out option within terraform plan. Otherwise, make sure
the target resource exists within your configuration. For example:

  terraform plan -generate-config-out=generated.tf
```

- **Typo or wrong key:** check the address character by character, including `["opd"]` keys for `for_each`.
- **Wrong folder:** the block must be in the root module you are running; you can target a module with `to = module.storage.aws_s3_bucket.this`.
- **Let Terraform draft it:** `terraform plan -generate-config-out=generated.tf` writes a resource block from the real object. The file must not already exist.

> **Note**
> 
> Generated config is a draft, not finished code. It hardcodes IDs that should be references, and for some resources it includes arguments that conflict with each other, which makes the next plan fail until you delete one of them.

---

## 4. Cannot Import Non Existent Remote Object

This was the error that confused Saanvi most, because the security group was clearly visible in the console.

```plaintext
Error: Cannot import non-existent remote object

While attempting to import an existing object to "aws_security_group.dr_db",
the provider detected that no object exists with the given id. Only
pre-existing objects can be imported; check that the id is correct and that
it is associated with the provider's configured region or endpoint, or use
"terraform apply" to create a new remote object for this resource.
```

The message names the three suspects. The ID may be wrong, the provider may be in a different region, or the credentials may point at a different AWS account. Two read only commands check all of them.

```bash
aws sts get-caller-identity --query Account --output text
aws ec2 describe-security-groups \
  --group-ids sg-0b7e4c2a9f1d36e58 \
  --region ap-south-2 \
  --query 'SecurityGroups[0].[GroupId,GroupName,VpcId]' \
  --output text
```

```plaintext
123456789012
sg-0b7e4c2a9f1d36e58	dr-db	vpc-0c41a8e2f7b93d615
```

*The group exists in ap-south-2, Hyderabad. The default provider was set to ap-south-1, Mumbai, so the provider looked in the wrong region.*

The fix is to tell the import block which provider to use. A resource that lives in another region needs a provider alias on both the import and the resource.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"
}

import {
  provider = aws.hyderabad
  to       = aws_security_group.dr_db
  id       = "sg-0b7e4c2a9f1d36e58"
}

resource "aws_security_group" "dr_db" {
  provider    = aws.hyderabad
  name        = "dr-db"
  description = "DR database access"
  vpc_id      = "vpc-0c41a8e2f7b93d615"
}
```

*Checked with terraform validate on AWS provider 6.x.*

---

## 5. Wrong Import ID Format

Every resource type decides its own import ID. Some use a name, some an AWS ID, some an ARN, and some join two values with a slash or underscore. The provider docs list the format under *Import* at the bottom of each resource page. Getting it wrong gives either the non existent object error or a provider error about an unexpected ID format.

| Resource type | Import ID | Example |
|---|---|---|
| aws_s3_bucket | Bucket name | medicare-opd-reports |
| aws_db_instance | DB identifier, not the db- resource ID | appointments-prod |
| aws_iam_role | Role name, not the ARN | appointments-app |
| aws_iam_role_policy_attachment | Role name and policy ARN joined by a slash | appointments-app/arn:aws:iam::123456789012:policy/reports-read |
| aws_route_table_association | Subnet ID and route table ID joined by a slash | subnet-0a1b2c3d/rtb-0e4f5a6b |
| aws_route53_record | Zone ID, name and type joined by underscores | Z0123456789ABC_app.example.in_A |
| aws_vpc_security_group_ingress_rule | Rule ID | sgr-0f1e2d3c4b5a69788 |

For many objects of one type, an import block can use `for_each`, available since Terraform 1.7. Each key in the map must match a key in the resource's own `for_each`.

```hcl
locals {
  report_buckets = {
    opd  = "medicare-opd-reports"
    lab  = "medicare-lab-reports"
    scan = "medicare-scan-reports"
  }
}

import {
  for_each = local.report_buckets
  to       = aws_s3_bucket.reports[each.key]
  id       = each.value
}

resource "aws_s3_bucket" "reports" {
  for_each = local.report_buckets
  bucket   = each.value
}
```

*Three buckets imported by one block. The id must be known at plan time, so it cannot come from a resource that does not exist yet.*

---

## 6. Already Managed and Duplicate Imports

Two errors protect you from importing the same thing twice.

```plaintext
Error: Resource already managed by Terraform

Terraform is already managing a remote object for aws_s3_bucket.reports["lab"].
To import to this address you must first remove the existing object from the
state.
```

*The address already has an object in state. Usually the import ran earlier and someone is running it again.*

```plaintext
Error: Duplicate import configuration for "aws_iam_role.app"

  on imports.tf line 7, in import:
   7:   to = aws_iam_role.app

An import block for the resource "aws_iam_role.app" was already declared
at imports.tf:1,1-7. A resource can have only one import block.
```

*Two import blocks point at the same address.*

Terraform does not stop you from importing one real object into two different addresses, or into two different state files. Both then believe they own it, and a change in one fights the other. Keep a simple sheet of what has been imported where, and run `terraform state list` before importing into a busy state.

---

## 7. The Silent Error: The Plan Wants to Replace

This is the import error that does real damage, because it looks like success. Saanvi's database plan, from Terraform 1.17 with AWS provider 6.x, looked like this:

```plaintext
  # aws_db_instance.appointments must be replaced
  # (imported from "appointments-prod")
  # Warning: this will destroy the imported resource
-/+ resource "aws_db_instance" "appointments" {
      ~ id                = "db-4XKQ7P2M9ZT3HBNA" -> (known after apply)
      ~ storage_encrypted = true -> false # forces replacement
        # (52 unchanged attributes hidden)
    }

Plan: 1 to import, 1 to add, 0 to change, 1 to destroy.
```

The real database was encrypted, but the resource block left out `storage_encrypted`, which defaults to `false`. Encryption cannot be changed in place, so Terraform planned to destroy the imported database and create an empty one. The fix is never to apply. It is to make the code describe what already exists.

![Checking a plan after import, top to bottom. Plan after import, in black: read every line. Then the question in yellow: what does it show, import only or more? If it says forces replacement, stop and do not apply, and fix the argument in code, in yellow. If it shows an update in place, match config to reality or accept the change. Both lead to plan again, until only imports remain. If the plan already shows only imports, it goes straight there. From there, apply, shown in black, and Terraform now owns it.](../images/terraform-import-errors/1796031560484-528648535.png)

*Loop until the plan shows only imports. Then apply.*

1. **Plan with the import blocks** and search the output for `forces replacement` and `to destroy`.
2. **For each diff line**, copy the real value into your resource block, here `storage_encrypted = true`.
3. **Plan again** until the summary reads `1 to import, 0 to add, 0 to change, 0 to destroy`.
4. **Apply**, then remove the import blocks in a later commit, or keep them as a record.

After that one line change, Saanvi's plan showed only the import. Over the next four days all 46 resources went in the same way, each plan checked for destroys, and the audit got its change history without a single minute of downtime for the hospitals.

> 💡 **Why import blocks beat the CLI command**
> 
> terraform import writes to state immediately, so you only see a destructive diff on the next plan, after the state has already changed. An import block shows the import and any replacement together in one plan, in a pull request, before anything is written.

---

## 8. Common Myths

**✅ Pros**

- Reality: import only reads the object; the danger is in the apply that follows a bad plan.
- Reality: a successful import can still plan a replacement if the code does not match.
- Reality: generated config is a draft that needs cleaning before it is merged.
- Reality: not found usually means wrong region, account or ID format.

**❌ Cons**

- Myth: import can never touch the real resource, so any plan after it is safe.
- Myth: Import successful means the job is done.
- Myth: -generate-config-out produces production ready code.
- Myth: Cannot import non-existent remote object means the resource was deleted.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying without reading the import plan | An imported database is destroyed and recreated empty | Search every plan for forces replacement and destroy |
| Using the console ARN for every ID | Provider cannot find the object or rejects the ID | Use the format from the resource's Import docs |
| Forgetting the provider alias | Resources in other regions are not found | Set provider on both the import and the resource |
| Merging generated.tf as it is | Hardcoded IDs and conflicting arguments | Clean it and replace literals with references |
| Importing one object into two states | Two stacks fight over the same resource | Track what is imported where; check state list |
| Using terraform import on a shared state | State changes before anyone reviews | Use import blocks in a pull request |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| terraform import versus import blocks? | CLI writes state now; blocks show up in plan, reviewed in a PR, support for_each |
| Why might import say the object does not exist? | Wrong ID format, wrong region or provider alias, wrong account |
| Import worked but plan shows replace. Why? | Config differs on a force new argument; fix code until only import remains |
| How do you import 50 buckets? | Import block with for_each over a map, keys matching the resource |
| Is generated config safe to merge? | No; it is a draft with literals and possible conflicting arguments |

#### A weak answer and a strong one

> I run terraform import with the resource ID and then it is managed by Terraform.

> I write import blocks so the import shows up in a reviewed plan. I check the ID format in the provider docs and set a provider alias for other regions. Then I plan until the summary shows only imports, because a missing argument like storage_encrypted can turn an import into a replacement. I once caught a plan that would have recreated a 120 GB database that way.

---

## 11. Try This Today

You can reproduce the silent replace error locally in ten minutes using the random provider, which supports import and needs no cloud account.

```hcl
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

import {
  to = random_string.suffix
  id = "abc123"
}
```

*main.tf in an empty folder.*

- **Plan:** run `terraform init` and `terraform plan`. You will see *Warning: this will destroy the imported resource* with `special` and `upper` marked *forces replacement*, because an imported random_string records both as true.
- **Fix:** change both to `true` and plan again until you see `1 to import, 0 to add, 0 to change, 0 to destroy`.
- **Break it on purpose:** change the import `to` into `random_string.ghost` and read the missing target error, then try `terraform plan -generate-config-out=generated.tf`.

---

## 12. Key Takeaways

- Import needs a matching address, the right ID format and a provider in the right region and account.
- Not found errors are usually the wrong region, account or ID format, not a deleted resource.
- Every resource type has its own import ID; read the Import section of its docs.
- The dangerous import error is silent: a plan that replaces or destroys what you just imported.
- Use import blocks, plan until only imports remain, and treat generated config as a draft.
- This completes the **Terraform** course. You can now write, structure, run and troubleshoot Terraform the way a working DevOps engineer does, from the first resource block to recovering a broken apply.
