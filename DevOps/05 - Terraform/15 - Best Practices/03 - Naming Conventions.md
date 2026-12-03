# Naming Conventions

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-naming-conventions

Aadhya was the DevOps lead at an edtech company in Hyderabad with about 2 lakh students on its live classes app. The AWS bill had reached ₹18 lakh a month, and the finance team asked a fair question: how much of that belongs to each product team? Aadhya opened the console and found 212 EC2 instances with names like `new-server`, `abhi-test-2` and `api-final-v3`. About 41% of resources had no tags at all. Building the cost split by hand took three full days of guessing.

Two weeks later, guessing went wrong. An engineer cleaning up "old test stuff" stopped an instance called `test-api-old`. It was actually handling payment webhooks for production. For 25 minutes, around 1,300 course payments stayed stuck as pending, and the support inbox filled up.

The Terraform code was no better. One file had `resource "aws_instance" "server1"`, another had `"webServer"`, and a third had `"aws_instance_api"`. Aadhya realised the problem was not a missing tool. The team had never agreed on names. This lesson is the convention Aadhya wrote, and how Terraform made it stick.

![Map of this topic. A black header node, Naming Conventions, points to a dashed box with six parts in two rows of three. The first row has two layers of names, code and cloud, in yellow. Terraform identifiers, snake_case nouns. Cloud names and tags, with a prefix, limits and tags. The second row has renaming safely, moved or replaced, in yellow. Enforcing the rules with validation and tflint. Interview questions, what they really ask, in grey.](../images/terraform-naming-conventions/1796030973280-241980462.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Naming Conventions Mean in Terraform

> 💡 **In one line**
> 
> Naming conventions are the written rules a team follows for Terraform identifiers, cloud resource names and tags, so that anyone can tell from a name what a thing is, which environment it belongs to and who owns it.

There are two separate layers of names, and beginners often mix them up.

- **Terraform identifiers:** the labels inside your code, like `web` in `resource "aws_lb" "web"`, and the names of variables, outputs, locals and modules. Only Terraform and your team see these. They form the address `aws_lb.web` in state.
- **Cloud names and tags:** the values you pass to arguments like `name` or `bucket`, plus the tags. These are what the AWS console, the bill and every other engineer see.

Terraform enforces almost nothing here beyond basic syntax. Consistency is a team decision, which is exactly why it has to be written down and checked automatically.

---

## 2. Layer One: Terraform Identifiers

The HashiCorp style guide gives clear rules, and most teams adopt them as they are.

| What | Convention | Good | Avoid |
|---|---|---|---|
| Resource and data names | snake_case nouns, do not repeat the type | aws_lb.public | aws_lb.aws_lb_web, aws_lb.webLB |
| Single main resource in a module | this or main | aws_vpc.this | aws_vpc.my_vpc |
| Variables | snake_case, describe purpose, add units | disk_size_gb, enable_https | size, flag1, DiskSize |
| Booleans | positive names starting with enable_ or is_ | enable_deletion_protection | disable_no_backup |
| Outputs | thing plus attribute | alb_dns_name, vpc_id | output1, lb |
| Files | split by purpose | main.tf, variables.tf, outputs.tf, locals.tf, providers.tf | stuff.tf, new.tf |

The type is already in the address, so `aws_security_group.alb` reads naturally as "the security group for the ALB". Writing `aws_security_group.alb_sg` just says "security group" twice. The style guide calls the file for the `terraform` block `terraform.tf`, while many teams call it `versions.tf`. Either is fine as long as everyone uses the same one.

---

## 3. Layer Two: Cloud Resource Names

For names the cloud sees, Aadhya picked one pattern for everything: `org-environment-app-component`. The company code is `lk`, so the production API load balancer becomes `lk-prod-api-alb`. The pattern is built once in `locals.tf` and reused everywhere.

```hcl
variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage or prod."
  }
}

variable "app" {
  description = "Application name, lowercase, up to 12 characters"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,11}$", var.app))
    error_message = "app must be 2 to 12 lowercase letters or digits."
  }
}
```

*variables.tf (part): validation keeps the pieces of every name short and predictable.*

```hcl
locals {
  name_prefix = "${var.org}-${var.environment}-${var.app}"

  common_tags = {
    Environment = var.environment
    Team        = var.team
    CostCenter  = var.cost_center
    ManagedBy   = "terraform"
    Repository  = "learnkart/infra-live"
  }
}
```

*locals.tf: one place builds the prefix and the tags.*

```hcl
data "aws_caller_identity" "current" {}

resource "aws_security_group" "alb" {
  name   = "${local.name_prefix}-alb"
  vpc_id = var.vpc_id
}

resource "aws_lb" "public" {
  name               = "${local.name_prefix}-alb"
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.alb.id]
}

resource "aws_s3_bucket" "reports" {
  bucket = "${local.name_prefix}-reports-${data.aws_caller_identity.current.account_id}"
}
```

*main.tf: identifiers are short snake_case nouns, cloud names come from the prefix. The account ID keeps the bucket name globally unique.*

You can check what a name will look like before creating anything. `terraform console` evaluates expressions locally, with no cloud calls. Each line below was run on its own with `-var environment=prod -var app=api -var team=payments -var cost_center=CC-104`:

```bash
echo 'local.name_prefix' | terraform console -var environment=prod -var app=api -var team=payments -var cost_center=CC-104
echo '"${local.name_prefix}-alb"' | terraform console -var environment=prod -var app=api -var team=payments -var cost_center=CC-104
echo 'length("${local.name_prefix}-alb")' | terraform console -var environment=prod -var app=api -var team=payments -var cost_center=CC-104
```

```plaintext
"lk-prod-api"
"lk-prod-api-alb"
15
```

*Output on Terraform 1.17. 15 characters is safely under the 32 character ALB limit.*

#### Every cloud has its own limits

A pattern that works for EC2 can break on another service. These limits catch people most often.

| Resource | Naming rule | What it means for your pattern |
|---|---|---|
| AWS S3 bucket | 3 to 63 characters, lowercase, digits, dots, hyphens, globally unique | Add the account ID or a short suffix |
| AWS ALB and target group | Up to 32 characters, letters, digits, hyphens | Keep app and component short |
| AWS RDS DB identifier | Up to 63, starts with a letter, letters, digits, hyphens | Fine for most prefixes |
| AWS IAM role | Up to 64 characters | Long prefixes plus purpose can hit this |
| Azure storage account | 3 to 24 characters, lowercase letters and digits only, globally unique | No hyphens, so use a compact form like lkprodapireports |
| Google Cloud Storage bucket | 3 to 63 characters, lowercase, globally unique | Same idea as S3 |

![How names and tags are built, from top to bottom. Variables org, environment, app and team feed locals.tf, highlighted in yellow, which builds name_prefix and common_tags. locals.tf feeds two places: the name arguments, such as lk-prod-api-alb, and the provider default_tags, with Team, Environment and CostCenter. Both lead to the black final node, console and bill, where every resource has an owner.](../images/terraform-naming-conventions/1796030974744-808887076.png)

*Names and tags are computed in one place, so nobody types them by hand.*

---

## 4. Tags: The Names Finance Reads

Names tell people what something is. Tags tell people who owns it and who pays for it. The AWS provider can add tags to every resource it creates through `default_tags`, so nobody can forget them.

```hcl
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = local.common_tags
  }
}
```

*providers.tf: every taggable resource from this provider gets the five common tags.*

- **Fixed keys:** decide the exact keys once. AWS tag keys are case sensitive, so `Team` and `team` show up as two different tags in Cost Explorer.
- **Cost allocation:** tags only appear in billing reports after you activate them as cost allocation tags in the Billing and Cost Management console. It can take up to 24 hours for them to show.
- **Resource tags still work:** a `tags` argument on a resource is merged with `default_tags`, and the resource value wins for the same key.

With tags in place, finding everything a team owns is one call. On Aadhya's account the output looked like this; your ARNs will differ:

```bash
aws resourcegroupstaggingapi get-resources \
  --region ap-south-1 \
  --tag-filters Key=Team,Values=payments \
  --query 'ResourceTagMappingList[].ResourceARN' \
  --output json
```

```plaintext
[
    "arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/lk-prod-api-alb/5f3c2a9d81b4e7c0",
    "arn:aws:s3:::lk-prod-api-reports-123456789012",
    "arn:aws:ec2:ap-south-1:123456789012:security-group/sg-0a1b2c3d4e5f67890"
]
```

---

## 5. Renaming Safely

Once resources exist, renaming is not cosmetic. What happens depends on which layer you rename.

![Decision diagram for renaming. A black node, you want to rename, splits two ways. Renaming a Terraform identifier, such as aws_lb.web to aws_lb.public, leads to a yellow node: add a moved block, and the plan shows 0 to destroy. Renaming a cloud name argument, such as the name or bucket value, leads to a yellow node: it often forces replacement, and the plan shows must be replaced.](../images/terraform-naming-conventions/1796030975937-304120391.png)

*Code names move for free. Cloud names usually mean a new resource.*

```hcl
moved {
  from = aws_lb.web
  to   = aws_lb.public
}
```

*Renaming the identifier: Terraform updates the state address and touches nothing in AWS.*

Changing a cloud name is different. For many resources, including S3 buckets, RDS identifiers and security group names, the name cannot be changed in place, so Terraform plans a replacement. This is a shortened plan from renaming an old bucket:

```plaintext
  # aws_s3_bucket.reports must be replaced
-/+ resource "aws_s3_bucket" "reports" {
      ~ bucket = "lk-reports" -> "lk-prod-api-reports-123456789012" # forces replacement
      ~ id     = "lk-reports" -> (known after apply)
        # (9 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

> **Note**
> 
> Look for the words forces replacement in every plan during a naming cleanup. For stateful resources, migrate the data or leave the old name alone and fix only the tags, which can be changed in place.

---

## 6. Enforcing the Convention

A convention that lives only in a wiki fades within a month. Aadhya put checks at three levels.

| Level | Tool | What it catches |
|---|---|---|
| Inside Terraform | variable validation blocks | A bad environment or an app name that is too long, at plan time |
| In the pull request | tflint with the terraform_naming_convention rule | Identifiers that are not snake_case, like webServer |
| In the cloud account | AWS Organizations tag policies, AWS Config required-tags rule, Azure Policy | Resources created outside Terraform without the right tags |

```hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

rule "terraform_naming_convention" {
  enabled = true
  format  = "snake_case"
}
```

*.tflint.hcl at the repository root. The naming rule is off in the recommended preset, so turn it on explicitly.*

```bash
tflint --init
tflint --recursive
```

*Run both in CI. --init downloads plugins, --recursive checks every folder.*

```plaintext
1 issue(s) found:

Notice: resource name `webServer` must match the following format: snake_case (terraform_naming_convention)

  on main.tf line 12:
  12: resource "aws_instance" "webServer" {
```

*Shortened tflint output for one bad identifier.*

> 💡 **Automate the name, not the reminder**
> 
> The best convention is one people do not have to remember. When names come from locals and tags come from default_tags, the only way to get it wrong is to bypass the code, and that is what the account level policies catch.

---

## 7. Aadhya's Rollout, Step by Step

1. **Write the convention** on one page: the pattern, allowed environments, the five tag keys and the identifier rules.
2. **Add locals and default_tags** to every root module, so new resources follow it from day one.
3. **Fix tags first**, because tags change in place. The plan showed 380 resources to update in place and 0 to destroy.
4. **Rename identifiers** with moved blocks, one folder per pull request.
5. **Leave stateful cloud names** such as old buckets and databases as they are, and record them in the README.
6. **Turn on tflint in CI** and the AWS Config required-tags rule.
7. **Activate cost allocation tags** for Team and CostCenter in the billing console.

Six weeks later untagged resources were down from 41% to 2%, and those were mostly old snapshots. The monthly cost split by team now takes ten minutes in Cost Explorer instead of three days. The payment webhook instance is called `lk-prod-payments-webhook` and carries `Team = payments`, so nobody mistakes it for a test box again.

---

## 8. Common Myths

**✅ Pros**

- Reality: renaming a Terraform identifier is safe only with a moved block.
- Reality: a few clear rules checked in CI beat a long document nobody reads.
- Reality: tags drive cost reports, access policies and cleanup scripts.
- Reality: changing many cloud names forces a replacement, so plan carefully.

**❌ Cons**

- Myth: names inside Terraform code are just labels, so change them freely.
- Myth: a naming convention needs a 20 page standard to work.
- Myth: tags are optional decoration on resources.
- Myth: changing the name argument just relabels the resource in place.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Repeating the type in identifiers | aws_security_group.web_sg reads as security group twice | Use aws_security_group.web |
| Mixing camelCase and snake_case | Searches miss things and reviews get noisy | snake_case everywhere, checked by tflint |
| Typing names by hand in each resource | Every engineer invents a slightly different pattern | Build a name_prefix in locals |
| Ignoring service limits | An ALB name over 32 characters fails at apply | Validate input lengths and test in terraform console |
| Inconsistent tag key case | Team and team split the cost report in two | Fix keys in common_tags and default_tags |
| Renaming a bucket for neatness | Plan destroys and recreates it | Keep the old name and fix tags instead |

---

## 10. Interview Questions on This Topic

Interviewers use naming questions to see whether you have worked in a shared codebase and a shared cloud account.

| Question | What a strong answer includes |
|---|---|
| What naming convention do you follow in Terraform? | snake_case identifiers without the type, a prefix pattern in locals for cloud names, fixed tag keys |
| What is the difference between a resource identifier and its name argument? | Identifier is the state address; name is what the cloud sees, and changing it often forces replacement |
| How do you make sure every resource is tagged? | Provider default_tags, plus AWS Config or tag policies for anything created outside Terraform |
| How do you rename a resource in code without downtime? | A moved block from the old address to the new one, then check the plan for 0 to destroy |
| How do you enforce conventions in a team? | Variable validation, tflint in CI, account level policies |

#### A weak answer and a strong one

> We try to give resources meaningful names and add tags when we remember.

> We use snake_case identifiers that never repeat the resource type, and every cloud name comes from a name_prefix local in the form org-env-app-component. Tags come from provider default_tags with fixed keys like Team and CostCenter, which are activated for cost allocation. tflint checks identifiers in CI, AWS Config flags untagged resources, and when we rename code identifiers we use moved blocks so nothing is replaced.

The strong answer separates the two layers, shows how names are generated and proves the rules are enforced, not just hoped for.

---

## 11. Try This Today

This exercise needs no cloud account and takes about 15 minutes.

- **Create a folder:** with `variables.tf` holding `org`, `environment` with a validation rule, and `app`, plus a `locals.tf` that builds `name_prefix` and `common_tags`.
- **Run terraform init:** then use `terraform console` with `-var` flags to print the prefix and `length("${local.name_prefix}-alb")`.
- **Break it:** pass `-var environment=production` and read the validation error.
- **Audit old code:** open any Terraform repository you have and list five identifiers that repeat the type or use camelCase, and write the snake_case names you would move them to.

---

## 12. Key Takeaways

- There are two layers of names: Terraform identifiers in code and cloud names plus tags that the console and bill see.
- Use snake_case nouns for identifiers, never repeat the resource type, and add units to numeric variables.
- Build cloud names from one name_prefix local and respect each service's length and character limits.
- Put fixed tag keys in provider default_tags and activate them as cost allocation tags.
- Rename identifiers with moved blocks; renaming cloud names often forces replacement.
- Next up is **Folder Organization**, which shows how to lay out modules, environments and root folders so a growing Terraform repository stays easy to navigate.
