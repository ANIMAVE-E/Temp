# Terraform vs CloudFormation

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-vs-cloudformation

Harsh led a four person DevOps team at a payroll software company in Gurugram. About 2,000 businesses ran salaries through the product, so the last week of every month was sacred. The whole AWS setup lived in 38 CloudFormation stacks, written over five years. It mostly worked. Then the company signed a deal that needed Cloudflare in front of the app, Datadog monitors for every service and a small Azure workload that came with an acquired startup.

None of those were AWS, so they were all being done by hand. In October a typo in a Cloudflare CNAME, typed into the dashboard at 9 PM, took the login page down for 40 minutes. The same month a CloudFormation update to the API stack failed and the rollback also failed, leaving the stack in `UPDATE_ROLLBACK_FAILED`. Nobody could deploy for three hours while Harsh worked out which resource to skip.

The CTO asked a simple question at the next review: "Should we move everything to Terraform?" Harsh did not want to answer from opinion. This lesson is the comparison Harsh worked through, and what the team finally decided.

![Map of this topic. A black header node, Terraform vs CloudFormation, points to six parts. Two models: you run it, or AWS does. Same bucket twice: YAML versus HCL. State and rollback: who keeps state and who undoes failures. Preview and drift: plan versus change sets. Choosing: Harsh's decision. And interview questions, what they really ask.](../images/terraform-terraform-vs-cloudformation/1796030638564-920672670.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Tools, Two Models

> 💡 **In one line**
> 
> Terraform is a tool you run that manages many platforms through providers and keeps state in a backend you own, while CloudFormation is an AWS service that runs your template inside AWS, keeps the state in a stack for you and rolls back automatically on failure.

Both are declarative Infrastructure as Code. You describe the end result and the tool works out the steps. The difference is *where the engine runs*. Terraform is a binary on your laptop or CI runner that calls APIs. CloudFormation is a managed service; you hand it a template and AWS does the work on its side.

Everything else in this comparison follows from that one difference: who stores state, who handles failures, which platforms are reachable and how you preview changes.

![Two models side by side in dashed boxes, each a short chain from top to bottom. Terraform: .tf files in Git, written in HCL, go to the Terraform CLI on CI, highlighted in yellow, which keeps state in your own S3 bucket. The CLI calls any API, shown in black, such as AWS, Cloudflare and GitHub. CloudFormation: a YAML or JSON template goes to the CloudFormation service, highlighted in yellow, where state is kept in the stack. The service creates AWS resources plus registry extensions, shown in black.](../images/terraform-terraform-vs-cloudformation/1796030641067-698976579.png)

*Terraform is a program you run. CloudFormation is a service AWS runs for you.*

---

## 2. The Comparison Table

|  | Terraform | CloudFormation |
|---|---|---|
| Made by | HashiCorp, an IBM company | AWS |
| Platforms | AWS, Azure, GCP, Cloudflare, GitHub, Datadog and thousands more | AWS, plus third party types from the CloudFormation registry |
| Language | HCL | YAML or JSON; CDK generates it from TypeScript, Python and more |
| State | State file in a backend you set up and secure | Kept by AWS inside each stack |
| Preview | terraform plan | Change sets |
| On failure | Stops; what succeeded stays and is recorded in state | Rolls back the stack automatically by default |
| Drift detection | plan or plan -refresh-only | detect-stack-drift |
| Many accounts or regions | Workspaces, separate folders, wrappers like Terragrunt | StackSets |
| Cost of the tool | CLI free to use; HCP Terraform has paid tiers | No charge for AWS resource types |
| Licence | Business Source License since 2023; OpenTofu is the open source fork | Proprietary managed service |

> **Note**
> 
> New AWS services usually reach both tools within days or weeks, and neither is always first. The `hashicorp/awscc` provider, generated from the AWS Cloud Control API, gives Terraform access to many resource types soon after CloudFormation supports them.

---

## 3. The Same Bucket, Written Both Ways

Harsh started with something small and real: the S3 bucket where salary export files land, versioned and fully private. First as a CloudFormation template.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Payroll exports bucket

Parameters:
  Env:
    Type: String
    AllowedValues:
      - staging
      - prod

Resources:
  ExportsBucket:
    Type: AWS::S3::Bucket
    DeletionPolicy: Retain
    UpdateReplacePolicy: Retain
    Properties:
      BucketName: !Sub "payroll-exports-${Env}-${AWS::AccountId}"
      VersioningConfiguration:
        Status: Enabled
      PublicAccessBlockConfiguration:
        BlockPublicAcls: true
        BlockPublicPolicy: true
        IgnorePublicAcls: true
        RestrictPublicBuckets: true

Outputs:
  BucketName:
    Value: !Ref ExportsBucket
```

*exports.yaml: one bucket, one parameter, one output.*

- **!Sub and !Ref:** intrinsic functions. `!Sub` builds the name from the parameter and the account ID, `!Ref` returns the bucket name.
- **DeletionPolicy: Retain:** keeps the bucket if the stack is deleted, so salary files are never lost by accident.
- **UpdateReplacePolicy: Retain:** keeps the old bucket if an update forces a replacement.

Now the same bucket in Terraform, plus the Cloudflare record that caused October's outage. One file, two providers, and the DNS record reads the load balancer's name straight from AWS.

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

provider "cloudflare" {}

variable "env" {
  type = string

  validation {
    condition     = contains(["staging", "prod"], var.env)
    error_message = "env must be staging or prod."
  }
}

variable "cloudflare_zone_id" {
  type = string
}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "exports" {
  bucket = "payroll-exports-${var.env}-${data.aws_caller_identity.current.account_id}"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "exports" {
  bucket = aws_s3_bucket.exports.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "exports" {
  bucket                  = aws_s3_bucket.exports.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

data "aws_lb" "app" {
  name = "payroll-${var.env}-alb"
}

resource "cloudflare_dns_record" "app" {
  zone_id = var.cloudflare_zone_id
  name    = "app"
  type    = "CNAME"
  content = data.aws_lb.app.dns_name
  ttl     = 1
  proxied = true
}

output "bucket_name" {
  value = aws_s3_bucket.exports.bucket
}
```

*main.tf: AWS and Cloudflare managed together.*

- **Split S3 resources:** since AWS provider v4, versioning and public access block are their own resources instead of blocks inside the bucket.
- **prevent_destroy:** Terraform's guard against deleting the bucket. It stops any plan that would destroy it.
- **Cross provider reference:** `data.aws_lb.app.dns_name` flows into the Cloudflare record, so nobody types a CNAME by hand again.

---

## 4. Previewing Changes: Plan vs Change Sets

Both tools let you see what will happen before it happens. In CloudFormation, that preview is a **change set**.

```bash
aws cloudformation deploy \
  --template-file exports.yaml \
  --stack-name prod-payroll-exports \
  --parameter-overrides Env=prod \
  --no-execute-changeset
```

*`deploy` normally creates and runs a change set. `--no-execute-changeset` stops after creating it so a human can review.*

With AWS CLI v2 the output looks like this; the ARN is shortened.

```plaintext
Waiting for changeset to be created..
Changeset created successfully. Run the following command to review changes:
aws cloudformation describe-change-set --change-set-name arn:aws:cloudformation:ap-south-1:123456789012:changeSet/awscli-cloudformation-package-deploy-1763712345/8c1f2e3a
```

`describe-change-set` returns JSON with an `Action` (Add, Modify, Remove) and a `Replacement` field (True, False, Conditional) for each resource. Terraform shows the same ideas as `+`, `~`, `-` and `-/+` in `terraform plan`, with the exact attribute that forces a replacement. Most engineers find the Terraform plan easier to read in a pull request.

---

## 5. State, Failure and Rollback

This is the difference that matters most at 11 PM.

#### CloudFormation

AWS stores the stack's state for you. There is no file to lose and no lock to manage. If an update fails halfway, CloudFormation rolls back to the last working version automatically. Usually that is great. Sometimes the rollback itself fails, for example when a resource was changed by hand, and the stack sits in `UPDATE_ROLLBACK_FAILED`. That was Harsh's three hour night. The way out is to fix the cause, or skip the stuck resource:

```bash
aws cloudformation continue-update-rollback \
  --stack-name prod-payroll-api \
  --resources-to-skip ApiLogGroup
```

*Skipped resources are marked as rolled back even though they were not, so check them by hand afterwards.*

#### Terraform

Terraform has no automatic rollback. If apply fails at resource 7 of 10, the first six exist and are recorded in state, and Terraform stops. You fix the code and apply again, or revert the commit and apply. You also own the state: a backend, encryption, locking and access control are your job.

| Situation | Terraform | CloudFormation |
|---|---|---|
| Apply fails halfway | Partial changes stay; fix and apply again | Automatic rollback to the last good state |
| Someone edits a resource by hand | Next plan shows the drift and offers to fix it | Drift detection reports it; updates may fail |
| State storage | Your S3 bucket with locking | Inside the stack, nothing to manage |
| Stuck operation | Rare; usually a stale lock | UPDATE_ROLLBACK_FAILED needs manual steps |

---

## 6. Detecting Drift

Drift means reality no longer matches the code. In Terraform, any `terraform plan` reads the real resources, so drift shows up as a diff. In CloudFormation you ask for a drift check, which runs in the background, then read the result.

```bash
aws cloudformation detect-stack-drift --stack-name prod-payroll-exports
aws cloudformation describe-stack-resource-drifts \
  --stack-name prod-payroll-exports \
  --stack-resource-drift-status-filters MODIFIED \
  --query "StackResourceDrifts[].[LogicalResourceId,StackResourceDriftStatus]" \
  --output table
```

*Start the drift check, wait for it to finish, then list resources that were modified outside CloudFormation.*

```plaintext
-------------------------------------
|   DescribeStackResourceDrifts     |
+----------------+------------------+
|  ExportsBucket |  MODIFIED        |
+----------------+------------------+
```

Here someone had turned versioning off in the console. CloudFormation tells you; it does not fix it until the next stack update. Terraform's next plan would show `~ status = "Suspended" -> "Enabled"` and put it back on apply.

---

## 7. Choosing Between Them

![A decision flow from top to bottom. The first question, in yellow: only AWS resources, now and for the next two years? If no, choose Terraform or OpenTofu, shown in black, for one workflow across many providers. If yes, a second question in yellow: do you want AWS to hold state and roll back for you? If yes, choose CloudFormation or CDK, shown in black, with stacks and change sets. If no, choose Terraform, shown in white, if the team knows HCL.](../images/terraform-terraform-vs-cloudformation/1796030642239-111843499.png)

*Start from your platforms, then from who you want holding state.*

**✅ Pros**

- Choose Terraform when you manage more than AWS: DNS, monitoring, GitHub, another cloud.
- Choose Terraform when one readable plan per pull request matters to reviewers.
- Choose CloudFormation or CDK when you are AWS only and want zero state management.
- Choose CloudFormation when automatic rollback and StackSets across many AWS accounts fit your setup.

**❌ Cons**

- Avoid Terraform if nobody will own the backend, locking and state security.
- Avoid Terraform if licence terms matter to you and OpenTofu is not an option.
- Avoid CloudFormation when half your infrastructure lives outside AWS.
- Avoid CloudFormation when long YAML templates already slow your team down and CDK is not an option.

#### Common myths

**✅ Pros**

- Reality: CloudFormation supports most AWS services well, often at or near launch.
- Reality: Terraform does not roll back; it records partial progress in state.
- Reality: teams often run both, with clear ownership per stack or folder.
- Reality: CDK still deploys through CloudFormation, with the same stacks and limits.

**❌ Cons**

- Myth: CloudFormation is always behind on new AWS features.
- Myth: Terraform undoes a failed apply just like CloudFormation.
- Myth: you must pick one tool for the whole company forever.
- Myth: CDK replaces CloudFormation.

---

## 8. Harsh's Decision, Played Out

Harsh did not rewrite 38 stacks. The team agreed on a split and a slow, safe migration.

1. **New work in Terraform:** Cloudflare DNS, Datadog monitors, GitHub repos and the Azure workload went into Terraform from day one, with an S3 backend and CI plans on every pull request.
2. **Shared AWS platform next:** the VPC and DNS stacks moved first, because Cloudflare records needed their outputs.
3. **Safe hand over:** for each stack, set `DeletionPolicy: Retain` on every resource, update the stack, then delete it, so the resources stay alive with no owner.
4. **Adopt in Terraform:** write `import` blocks and the matching resources, and plan until it says only imports and no changes.
5. **Leave the rest:** app stacks that rarely change stayed in CloudFormation until someone needed to touch them.

```hcl
import {
  to = aws_s3_bucket.exports
  id = "payroll-exports-prod-123456789012"
}

import {
  to = aws_s3_bucket_versioning.exports
  id = "payroll-exports-prod-123456789012"
}
```

*imports.tf: adopt resources that CloudFormation used to own, without recreating them.*

> 💡 **What changed**
> 
> The question was never which tool is better. It was which tool fits each piece. AWS only stacks that rarely change were fine where they were. Everything that crossed providers moved to Terraform, so the next Cloudflare change went through a reviewed plan instead of a dashboard at 9 PM. Month end that December passed without a single infra incident.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Managing one resource with both tools | Each tool keeps undoing the other's changes | One owner per resource, always |
| Deleting a stack before Retain is set | CloudFormation deletes the real resources | Set DeletionPolicy: Retain and update first |
| Big bang migration of every stack | Weeks of risk for little gain | Migrate what you touch, platform first |
| Assuming Terraform rolls back | Half built infra after a failed apply | Fix forward or revert and apply again |
| Using continue-update-rollback blindly | Skipped resources stay out of sync | Check every skipped resource afterwards |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Terraform or CloudFormation, which and why? | Depends on platforms, state ownership, rollback needs and team skills |
| How does each handle state? | Terraform state file in a backend; CloudFormation keeps it in the stack |
| What happens when an apply or update fails? | Terraform stops with partial state; CloudFormation rolls back |
| How do you preview changes? | terraform plan versus change sets |
| How would you migrate stacks to Terraform? | DeletionPolicy Retain, delete stack, import blocks, plan shows no changes |

#### A weak answer and a strong one

> Terraform is better because it is multi cloud. CloudFormation is only for AWS.

> CloudFormation is an AWS service: AWS keeps state in the stack and rolls back on failure, which is great for AWS only teams. Terraform is a CLI with providers, so one workflow covers AWS, Cloudflare and Datadog, but we own the state backend and there is no automatic rollback. In my last role we kept stable AWS stacks in CloudFormation and moved shared platform pieces to Terraform with Retain and import blocks.

---

## 11. Try This Today

Compare both tools on the same tiny resource, for free. Both CloudFormation and the S3 free tier cost nothing for one empty bucket, and you delete everything at the end.

- **CloudFormation:** save `exports.yaml`, run the `deploy` command with `--no-execute-changeset`, read the change set in the console, then execute it.
- **Drift:** turn versioning off in the S3 console, then run `detect-stack-drift` and the drift query above.
- **Terraform:** write the bucket resources from section 3 without the Cloudflare parts, run `terraform plan` and compare the output with the change set.
- **Clean up:** remove the Retain policies or empty the buckets, then delete the stack and run `terraform destroy`.

---

## 12. Key Takeaways

- Terraform is a CLI you run with providers for many platforms; CloudFormation is an AWS service that runs templates for you.
- Terraform state lives in your backend; CloudFormation keeps state in the stack.
- CloudFormation rolls back failed updates automatically; Terraform stops and records partial progress.
- Plan and change sets both preview changes; drift shows in every Terraform plan and in CloudFormation drift checks.
- Many teams use both, with one owner per resource and migration through Retain plus import blocks.
- Next up is **Terraform vs Ansible**, which compares provisioning infrastructure with configuring what runs on it.
