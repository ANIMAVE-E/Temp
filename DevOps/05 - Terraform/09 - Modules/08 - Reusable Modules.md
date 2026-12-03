# Reusable Modules

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-reusable-modules

Aadhya was a DevOps engineer at a payroll software company in Pune that processed salaries for about 1,200 businesses. Nine product teams used Terraform, and every one of them needed S3 buckets for payslips, exports and audit logs. Nobody had written a module. Each team copied the bucket code from whichever repository they had seen last, so there were eleven slightly different copies spread across nine repositories.

Then a large bank wanted to sign up, and its security team ran an audit. Four buckets had no public access block, six used S3 managed keys instead of the KMS key the bank required, and three had no lifecycle rule, so 1.2 TB of old payroll exports was costing about ₹2,600 a month for no reason. Fixing it meant eleven pull requests in nine repositories, reviewed by nine different teams. It took three weeks, and the bank deal waited.

Aadhya's manager asked a simple question in the retro: "Next time, can this be one change instead of eleven?" The answer was a reusable module. This lesson follows how Aadhya designed one that nine teams could use without copying, forking or arguing.

![Map of this topic. A black header node, Reusable Modules, points to six parts. The core idea, one module and many callers. Inputs first, with types, defaults and validation. Standards built in, secure by default. Providers stay outside, the caller configures them. Tests and rollout, with terraform test and moved blocks. And interview questions, what they really ask.](../images/terraform-reusable-modules/1796031407248-438645700.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Makes a Module Reusable

> 💡 **In one line**
> 
> A reusable module is a module designed so that many different callers can use it unchanged, by exposing only the choices that really vary through typed inputs and outputs, and fixing everything else, like security settings and tags, inside the module.

Any folder of `.tf` files is a module. That does not make it reusable. A module is reusable when a second and a third team can call it for their own needs **without editing its code**. If a new caller has to fork it or ask you to hard code their value, the design has failed.

Three questions guide the design. What must stay the same for everyone? What really differs between callers? What do callers need back? The answers become built in settings, input variables and outputs.

> Copy paste spreads code. A reusable module spreads decisions, and you only have to make each decision once.

---

## 2. Copy Paste Versus a Reusable Module

|  | Copied code in every repo | One reusable module |
|---|---|---|
| Fixing a security setting | One pull request per copy | One release, callers bump a version |
| Consistency | Copies drift within months | Every caller gets the same settings |
| Onboarding a new team | Find a copy, guess which one is right | Read the README, set five inputs |
| Review effort | Each team reviews full resource code | Reviews focus on input values |
| Testing | Rarely tested at all | Tested once with terraform test |
| Flexibility | Total, which is the problem | Only what the inputs allow |

The last row matters. A reusable module is deliberately less flexible. If any caller can switch off the public access block, the module no longer guarantees anything.

---

## 3. Design the Inputs First

Aadhya started with `variables.tf` before writing a single resource. Every input has a type, a description, and either a safe default or a validation rule.

```hcl
variable "name" {
  description = "Bucket name. Must be globally unique."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.name))
    error_message = "Bucket name must be 3 to 63 lowercase letters, numbers, dots or hyphens."
  }
}

variable "environment" {
  description = "Environment name, used in tags."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "versioning" {
  description = "Keep old versions of every object."
  type        = bool
  default     = true
}

variable "lifecycle_rules" {
  description = "Expiry rules, keyed by rule id."
  type = map(object({
    prefix          = optional(string, "")
    expiration_days = number
  }))
  default = {}
}

variable "tags" {
  description = "Extra tags, merged with the standard tags."
  type        = map(string)
  default     = {}
}
```

*modules/s3-bucket/variables.tf*

- **No default on name and environment:** these really differ per caller, so Terraform forces callers to set them.
- **validation blocks:** catch a bad bucket name or an environment like `production` at plan time, before AWS returns a confusing error.
- **versioning defaults to true:** the safe choice is the default; callers must opt out on purpose.
- **optional() inside an object:** lets callers skip `prefix` in a lifecycle rule and get an empty string. This needs Terraform 1.3 or later.
- **A map for lifecycle rules:** keyed by rule id, so adding one rule never reorders or recreates the others.

When a caller passes a bad value, the error points at their own code and explains the rule. This is how it looks in a plan, trimmed:

```plaintext
Error: Invalid value for variable

  on main.tf line 10, in module "buckets":
  10:   environment = "production"
    ├────────────────
    │ var.environment is "production"

environment must be dev, staging or prod.

This was checked by the validation rule at ../../modules/s3-bucket/variables.tf:15,3-13.
```

---

## 4. Bake Standards Into the Module

Everything the bank's audit cared about lives inside the module, where callers cannot turn it off.

![How the reusable module works, in two rows. First row: caller inputs such as name, env and tags go into validation, which stops bad values, highlighted in yellow, then the standards, KMS encryption and no public access, also yellow. Second row: the resources are created, the bucket and four settings, and the outputs bucket_id and bucket_arn come back, shown in black.](../images/terraform-reusable-modules/1796031408231-722841713.png)

*Callers choose a few values. The module decides everything that must be the same for everyone.*

```hcl
locals {
  tags = merge(var.tags, {
    environment = var.environment
    managed_by  = "terraform"
  })
}

resource "aws_s3_bucket" "this" {
  bucket = var.name
  tags   = local.tags
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = var.versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  count  = length(var.lifecycle_rules) > 0 ? 1 : 0
  bucket = aws_s3_bucket.this.id

  dynamic "rule" {
    for_each = var.lifecycle_rules

    content {
      id     = rule.key
      status = "Enabled"

      filter {
        prefix = rule.value.prefix
      }

      expiration {
        days = rule.value.expiration_days
      }
    }
  }
}
```

*modules/s3-bucket/main.tf*

- **merge(var.tags, {...}):** later maps win in `merge`, so the standard `environment` and `managed_by` tags always override anything a caller passes.
- **Public access block and KMS:** fixed to safe values with no input to change them. `aws:kms` with no key id uses the AWS managed key for S3; a real setup would add a `kms_key_id` input.
- **count on the lifecycle resource:** creates it only when the caller passes rules, so callers who do not need it get no empty resource.
- **dynamic "rule":** builds one rule block per map entry, using the map key as the rule id.
- **Resource names are this:** a common convention when a module manages one main object, so addresses read like `module.buckets["exports"].aws_s3_bucket.this`.

```hcl
output "bucket_id" {
  description = "Name of the bucket."
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN, for IAM policies."
  value       = aws_s3_bucket.this.arn
}

terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}
```

*modules/s3-bucket/outputs.tf and versions.tf*

Outputs return what callers usually need next: the name for app config and the ARN for IAM policies. `versions.tf` states a minimum Terraform and provider version and leaves the exact provider version to the root module.

---

## 5. Leave Providers and Backends to the Caller

Notice what is missing from the module: no `provider "aws"` block with a region, no `backend`, no account id. Those belong to the root module, which knows where it is deploying.

- **Region and account:** a module with `region = "ap-south-1"` inside cannot be used for a disaster recovery copy in Hyderabad's `ap-south-2`.
- **count and for_each:** Terraform does not allow `count` or `for_each` on a module call if that module contains its own provider configuration.
- **Backends:** a backend block inside a child module has no effect, and Terraform prints a Backend configuration ignored warning; state always belongs to the root.
- **Several providers:** if a module truly needs two regions, it declares `configuration_aliases` in `required_providers` and the caller passes them in with the `providers` argument.

> **Note**
> 
> A good test: could a team in another AWS account and region call this module tomorrow by changing only input values and its own provider block? If not, something is hard coded that should be an input.

---

## 6. Calling It Many Times

With the module in place, the payroll team's production root shrank from about 140 lines of copied resources to this:

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "buckets" {
  source   = "../../modules/s3-bucket"
  for_each = toset(["payslips", "exports", "audit-logs"])

  name        = "paysetu-${each.key}-prod"
  environment = "prod"
  tags        = { team = "payroll" }

  lifecycle_rules = each.key == "exports" ? {
    expire-old-exports = { expiration_days = 30 }
  } : {}
}

output "bucket_arns" {
  value = { for k, m in module.buckets : k => m.bucket_arn }
}
```

*envs/prod/main.tf: three buckets from one module call.*

- **for_each on the module:** creates one module instance per bucket name, addressed as `module.buckets["payslips"]` and so on.
- **Only exports gets a rule:** the conditional passes a lifecycle map for one bucket and an empty map for the rest.
- **The for expression in the output:** collects one ARN per bucket from the module instances.

---

## 7. Test It Before Anyone Uses It

Nine teams will trust this module, so Aadhya tested it. Since Terraform 1.7, `terraform test` can use a **mock provider**, which means no AWS credentials and no real buckets.

```hcl
mock_provider "aws" {}

variables {
  name        = "paysetu-test-bucket"
  environment = "dev"
}

run "secure_by_default" {
  command = plan

  assert {
    condition     = aws_s3_bucket_public_access_block.this.block_public_acls == true
    error_message = "Public ACLs must be blocked."
  }

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "Versioning must be on by default."
  }

  assert {
    condition     = aws_s3_bucket.this.tags["managed_by"] == "terraform"
    error_message = "Standard tags are missing."
  }
}

run "rejects_bad_name" {
  command = plan

  variables {
    name = "Payslips_Bucket"
  }

  expect_failures = [var.name]
}
```

*modules/s3-bucket/tests/defaults.tftest.hcl*

```bash
terraform init -backend=false
terraform validate
terraform test
```

*Run inside the module folder. The AWS provider is still downloaded for its schema, but nothing is created.*

On a laptop with Terraform 1.7 or later, the output looks like this:

```plaintext
Success! The configuration is valid.

tests/defaults.tftest.hcl... in progress
  run "secure_by_default"... pass
  run "rejects_bad_name"... pass
tests/defaults.tftest.hcl... tearing down
tests/defaults.tftest.hcl... pass

Success! 2 passed, 0 failed.
```

The first run proves the standards hold with default inputs. The second proves validation rejects a bad name, using `expect_failures`. Add a run for every promise the module makes.

---

## 8. Aadhya's Rollout

Writing the module took two days. Moving eleven existing buckets onto it without recreating them was the real work.

![Rollout of the reusable module in two rows. First row: the module is written with tests passing, then tagged v1.0.0 as one shared source, then teams call it with for_each per bucket, highlighted in yellow. Second row: moved blocks adopt the old buckets, highlighted in yellow, then the plan adds missing settings with 0 to destroy, and finally the audit passes, one fix for all teams, shown in black.](../images/terraform-reusable-modules/1796031409284-402448020.png)

*Existing buckets move into the module with moved blocks, so nothing is destroyed.*

1. **Publish:** push the module to its own repository and tag `v1.0.0`, with a README showing one complete example.
2. **Switch one team:** replace the copied resources with the module call shown above.
3. **Adopt existing objects:** add `moved` blocks so state entries move to their new module addresses.
4. **Plan and read it:** the plan should only add the settings that were missing, never destroy a bucket.
5. **Repeat per team:** one pull request per repository, each one mostly deletions.

```hcl
moved {
  from = aws_s3_bucket.payslips
  to   = module.buckets["payslips"].aws_s3_bucket.this
}

moved {
  from = aws_s3_bucket_versioning.payslips
  to   = module.buckets["payslips"].aws_s3_bucket_versioning.this
}
```

*envs/prod/moved.tf: the old root resources now live inside the module instance. Similar blocks cover the other two buckets.*

```plaintext
  # aws_s3_bucket.payslips has moved to module.buckets["payslips"].aws_s3_bucket.this
    resource "aws_s3_bucket" "this" {
        id   = "paysetu-payslips-prod"
        tags = {
            "environment" = "prod"
            "managed_by"  = "terraform"
            "team"        = "payroll"
        }
        # (12 unchanged attributes hidden)
    }

Plan: 6 to add, 3 to change, 0 to destroy.
```

The adds were the missing public access blocks, encryption settings and the exports lifecycle rule. The changes were tag and encryption updates on buckets that had drifted from the standard. Most importantly, the plan said 0 to destroy.

> 💡 **What changed**
> 
> The buckets were the same and the data never moved. What changed was where the decisions lived. Two months later the bank asked for a customer managed KMS key. Aadhya added a kms_key_id input, released 1.1.0, and nine teams picked it up through version bumps in one afternoon.

The bank signed the following quarter. The lifecycle rule on exports also cleared the 1.2 TB of old files, and that ₹2,600 line on the AWS bill went to almost nothing.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a few well chosen inputs beat dozens of switches nobody understands.
- Reality: the root module owns providers, regions and backends.
- Reality: mock providers let you test a module with no cloud account.
- Reality: a thin wrapper that adds nothing is just one more layer to debug.

**❌ Cons**

- Myth: the more variables a module has, the more reusable it is.
- Myth: a module should configure its own provider to be self contained.
- Myth: testing modules needs a real AWS account and real costs.
- Myth: every resource deserves its own module.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding region, account or names | The second team has to fork the module | Take them as inputs or from the caller's provider |
| An input for every resource argument | Callers can switch off the standards | Expose only what really varies |
| Variables with no type or description | Callers guess, and errors show up in AWS | Type, describe and validate every input |
| Using count with a list of names | Removing one name shifts and recreates others | Use for_each with a map or set |
| No outputs for ids and ARNs | Callers dig into state or hard code ARNs | Output what the next resource needs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a module reusable? | Typed inputs for what varies, fixed standards, useful outputs, no hard coded environment |
| Should a module contain a provider block? | No; the root configures providers, and modules with their own provider block cannot use count or for_each |
| How do you stop callers misusing a module? | Validation blocks, safe defaults, and not exposing settings that must stay fixed |
| How do you test a module? | terraform test with run blocks, assertions and mock providers |
| How do you move existing resources into a new module? | moved blocks so state addresses change without destroy |

#### A weak answer and a strong one

> A reusable module is one where you make everything a variable so anyone can use it.

> A reusable module exposes only what really differs between callers, as typed and validated inputs, and fixes the rest, like security settings and tags, inside. Providers and backends stay in the root. I test it with terraform test and mock providers. We replaced eleven copies of S3 code with one module and used moved blocks so no bucket was recreated.

The strong answer explains what to leave out, not just what to add, and backs it up with a real migration.

---

## 11. Try This Today

Everything here is free, because the tests use a mock provider and nothing is created in AWS.

- **Step 1:** create `modules/s3-bucket` with the variables, main, outputs and versions files from this lesson.
- **Step 2:** add `tests/defaults.tftest.hcl`, then run `terraform init -backend=false` and `terraform test`.
- **Step 3:** add a test run that sets `versioning = false` and asserts the status is `Suspended`.
- **Step 4:** write a caller in `envs/dev` with `for_each` over three names and run `terraform validate`.

---

## 12. Key Takeaways

- A module is reusable when new callers can use it without editing or forking it.
- Design inputs first: types, descriptions, safe defaults and validation.
- Fix standards like encryption, public access blocks and tags inside the module.
- Keep providers, regions and backends in the root module.
- Test modules with terraform test and mock providers, and adopt existing resources with moved blocks.
- Next up is **Public Registry Modules**, which shows how to pick, pin and safely use modules that other people already built.
