# Terraform Basics

*AWS › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-terraform-basics

Inaya was the only platform engineer at an edtech startup in Pune that sold live coding classes to about 80,000 students. Every time a feature team wanted its own staging environment, Inaya opened the AWS console and clicked through the same screens: an S3 bucket for reports, an EC2 instance for the API, security groups, tags. Each environment took close to three hours, and there were four or five requests a month.

The clicking was slow, but the real damage showed up in the bill. In March the finance team spotted two `t3.large` instances in Mumbai that nobody recognised. They had been created for a demo two months earlier and never deleted, costing about ₹22,000. Worse, the staging bucket had versioning switched off while production had it on, so a bug that only appeared with versioned objects reached production untested. Inaya wanted environments that were written down, repeatable and easy to delete. That is exactly what Terraform gives you.

![Map of this topic. A black header node, Terraform Basics, points to a dashed group of six parts. What Terraform is, code that builds AWS. State, Terraform's memory. Your first config, provider, resource and variable. Remote state, S3 with native locking. The core workflow, init, plan and apply. And interview questions, what they really ask.](../images/aws-terraform-basics/1796023167532-914508250.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Actually Is

> 💡 **In one line**
> 
> Terraform is an Infrastructure as Code tool from HashiCorp that reads your desired infrastructure from text files written in HCL, compares it with what already exists, and calls cloud APIs to create, change or delete resources until reality matches the code.

You describe the *end result*, not the steps. You do not write "click Create bucket, then click Versioning". You write "there should be a bucket called `learnkart-staging-reports` with versioning enabled", and Terraform works out which API calls are needed. This is called a **declarative** approach.

Terraform is not tied to AWS. The same tool and the same language manage Azure, Google Cloud, Cloudflare, GitHub, Datadog and hundreds of other services through plugins called **providers**. That is the biggest reason many AWS teams pick it over CloudFormation, which only manages AWS.

A note on licensing that comes up in interviews: in August 2023 HashiCorp moved Terraform from the open source MPL licence to the Business Source License. The community then created **OpenTofu**, an open source fork now under the Linux Foundation, which uses the same HCL language and the `tofu` command. IBM completed its acquisition of HashiCorp in 2025. For learning, everything in this lesson works the same way on both.

---

## 2. The Building Blocks of a Configuration

A Terraform project is just a folder of `.tf` files. Terraform reads every `.tf` file in the folder together, so how you split them is only for humans. Five block types do most of the work.

| Block | What it does | Example |
|---|---|---|
| terraform | Pins the Terraform version, providers and backend | required_providers with hashicorp/aws |
| provider | Configures how to talk to a platform | AWS region ap-south-1, default tags |
| resource | Something Terraform creates and owns | aws_s3_bucket, aws_instance |
| data | Something Terraform only reads | The latest Amazon Linux 2023 AMI |
| variable and output | Inputs you pass in, values you get back | environment name in, private IP out |

Every resource has a **type** and a **local name**. In `resource "aws_s3_bucket" "reports"`, the type is `aws_s3_bucket` and the local name is `reports`. Elsewhere you refer to it as `aws_s3_bucket.reports`, and its attributes as `aws_s3_bucket.reports.id`. That reference is also how Terraform learns the order: it builds the bucket first because the versioning resource points at it.

---

## 3. Your First AWS Configuration

Here is the configuration Inaya wrote for one staging environment. It is split across four files, which is the usual layout in real teams.

#### versions.tf: Terraform, provider and backend

```hcl
terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "learnkart-terraform-state"
    key          = "staging/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "learnkart"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
```

*`~> 6.0` allows any 6.x provider but never 7.0. `default_tags` stamps every resource, which is how finance would have traced those two forgotten instances.*

#### variables.tf: the inputs

```hcl
variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "environment" {
  type        = string
  description = "Name of the environment, for example staging or prod"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

#### main.tf: what should exist

```hcl
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_s3_bucket" "reports" {
  bucket = "learnkart-${var.environment}-reports"
}

resource "aws_s3_bucket_versioning" "reports" {
  bucket = aws_s3_bucket.reports.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_instance" "api" {
  ami           = data.aws_ami.al2023.id
  instance_type = var.instance_type

  tags = {
    Name = "learnkart-${var.environment}-api"
  }
}
```

*The data block looks up the newest Amazon Linux 2023 image, so the AMI ID is never hard coded. Versioning is now part of the code, so staging and production cannot quietly differ again.*

#### outputs.tf and staging.tfvars

```hcl
output "bucket_name" {
  value = aws_s3_bucket.reports.bucket
}

output "api_private_ip" {
  value = aws_instance.api.private_ip
}
```

```hcl
environment   = "staging"
instance_type = "t3.small"
```

*A `.tfvars` file holds the values for one environment. A second file, `prod.tfvars`, would reuse the same code with different values.*

---

## 4. The Core Workflow: init, plan, apply

Almost all daily Terraform work is four commands. The diagram shows how they connect.

![The Terraform workflow in two rows. Top row from left to right: write .tf files with resources and variables. Then terraform init, which gets the provider. Then terraform plan, which previews changes, highlighted in yellow. Bottom row: terraform apply, which calls AWS APIs, highlighted in yellow. Then the state is updated with real IDs saved. Finally the real resources exist, a bucket and an EC2 instance, shown in black.](../images/aws-terraform-basics/1796023168207-464260541.png)

*Plan is the safety check. Apply is the only step that touches AWS.*

#### terraform init

```bash
terraform init
```

*Run once per folder, and again whenever you add a provider, a module or change the backend.*

On a laptop with Terraform 1.17 the output looks like this; the provider version you get will differ.

```plaintext
Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 6.0"...
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!
```

Commit `.terraform.lock.hcl` to Git. Do not commit the `.terraform/` folder, which holds the downloaded provider binaries.

#### terraform fmt and validate

```bash
terraform fmt -recursive
terraform validate
```

*`fmt` fixes indentation and alignment. `validate` catches typos, wrong argument names and missing variables without calling AWS.*

#### terraform plan

```bash
terraform plan -var-file=staging.tfvars -out=staging.tfplan
```

*`-out` saves the exact plan so apply cannot do anything different from what you reviewed.*

A trimmed version of the plan for a fresh staging environment; the AMI ID will differ in your account.

```plaintext
data.aws_ami.al2023: Reading...
data.aws_ami.al2023: Read complete after 1s [id=ami-0f1b2c3d4e5a69788]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # aws_instance.api will be created
  + resource "aws_instance" "api" {
      + ami                    = "ami-0f1b2c3d4e5a69788"
      + arn                    = (known after apply)
      + id                     = (known after apply)
      + instance_type          = "t3.small"
      + private_ip             = (known after apply)
      + tags                   = {
          + "Name" = "learnkart-staging-api"
        }
    }

  # aws_s3_bucket.reports will be created
  + resource "aws_s3_bucket" "reports" {
      + arn                    = (known after apply)
      + bucket                 = "learnkart-staging-reports"
      + id                     = (known after apply)
    }

  # aws_s3_bucket_versioning.reports will be created
  + resource "aws_s3_bucket_versioning" "reports" {
      + bucket = (known after apply)
      + id     = (known after apply)
    }

Plan: 3 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + api_private_ip = (known after apply)
  + bucket_name    = "learnkart-staging-reports"
```

Read the symbols carefully. `+` means create, `~` means update in place, `-` means destroy, and `-/+` means destroy and recreate. A `-/+` on a database is the line that should make you stop and think.

#### terraform apply

```bash
terraform apply staging.tfplan
```

```plaintext
aws_s3_bucket.reports: Creating...
aws_instance.api: Creating...
aws_s3_bucket.reports: Creation complete after 2s [id=learnkart-staging-reports]
aws_s3_bucket_versioning.reports: Creating...
aws_s3_bucket_versioning.reports: Creation complete after 2s [id=learnkart-staging-reports]
aws_instance.api: Still creating... [00m10s elapsed]
aws_instance.api: Creation complete after 13s [id=i-0a4f2c9e81d3b7f56]

Apply complete! Resources: 3 added, 0 changed, 0 destroyed.

Outputs:

api_private_ip = "172.31.18.42"
bucket_name = "learnkart-staging-reports"
```

Notice that the bucket and the instance were created at the same time, because neither depends on the other, while versioning waited for the bucket. Terraform runs independent work in parallel, ten operations at a time by default.

#### terraform destroy

```bash
terraform plan -destroy -var-file=staging.tfvars
terraform destroy -var-file=staging.tfvars
```

*Preview first, then destroy. Terraform removes only what is in its state, nothing else in the account.*

---

## 5. State: Terraform's Memory

After apply, Terraform writes a **state file**, `terraform.tfstate`. It maps each resource in your code to a real object in AWS: `aws_instance.api` is `i-0a4f2c9e81d3b7f56`. Without state, Terraform could not tell whether a bucket in your account is one it created or one someone else made.

![How Terraform decides what to do. Three inputs sit side by side in one row: your code, what you want. The state file, what Terraform built. And real AWS, what exists right now. All three arrows point to a yellow node, Terraform compares, during refresh and plan. That leads to a black node, plan actions: create, update or destroy.](../images/aws-terraform-basics/1796023168892-936455422.png)

*Every plan is a three way comparison between code, state and the real account.*

By default the state sits on your laptop, which breaks as soon as a second person runs Terraform. Teams keep it in a **remote backend**. On AWS that is an S3 bucket, as in the `versions.tf` above. Since Terraform 1.11 the S3 backend can lock the state with a small lock file in the same bucket (`use_lockfile = true`), so two people cannot apply at once. The older DynamoDB table for locking still works but is deprecated.

```bash
terraform state list
terraform state show aws_s3_bucket.reports
```

*List everything Terraform manages, then inspect one resource as recorded in state.*

```plaintext
data.aws_ami.al2023
aws_instance.api
aws_s3_bucket.reports
aws_s3_bucket_versioning.reports
```

> 💡 **Why state needs protecting**
> 
> The state file can contain secrets in plain text, such as database passwords passed into resources. Keep the state bucket private, turn on versioning and encryption, and never commit terraform.tfstate to Git. If the state is lost, Terraform forgets what it owns, and recovering means importing every resource again.

---

## 6. Terraform Compared With the Alternatives

|  | Terraform | AWS CloudFormation | OpenTofu |
|---|---|---|---|
| Language | HCL | YAML or JSON templates | HCL, same as Terraform |
| Clouds | AWS, Azure, GCP and many SaaS tools | AWS only | Same providers as Terraform |
| Where state lives | A backend you choose, such as S3 | Managed by AWS inside the stack | A backend you choose, such as S3 |
| Preview of changes | terraform plan | Change sets | tofu plan |
| Licence | Business Source License | AWS service, no licence to manage | Open source, MPL 2.0 |
| Cost | CLI is free; HCP Terraform has paid tiers | Free for AWS resources | Free |

Neither tool is wrong. Teams that live entirely in AWS often stay with CloudFormation, which you met earlier in this module. Teams that also manage Cloudflare DNS, GitHub repositories or a second cloud usually prefer one tool for everything, and that tool is often Terraform.

---

## 7. Inaya's Staging Environments, Done Properly

Three weeks after starting, Inaya replaced the console checklist with a Git repository. A new environment now follows the same steps every time.

1. **Copy the values:** create `payments.tfvars` with `environment = "payments"`.
2. **Give it its own state:** run `terraform init -reconfigure -backend-config="key=payments/terraform.tfstate"` so each environment has its own state file.
3. **Review:** `terraform plan -var-file=payments.tfvars -out=payments.tfplan` and read every line.
4. **Apply:** `terraform apply payments.tfplan`. About four minutes later the environment is ready.
5. **Hand over:** share the outputs, the bucket name and private IP, with the feature team.
6. **Clean up:** when the feature ships, `terraform destroy -var-file=payments.tfvars` removes everything Terraform created.

Three hours of clicking became four minutes of waiting. Every resource carries `ManagedBy = terraform` and an `Environment` tag, so a mystery instance can be traced in seconds. In the first quarter there were no forgotten servers at all, and staging finally matched production because both came from the same code.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform only changes what is in its state and code; it ignores everything else in the account.
- Reality: plan is a preview, and a saved plan file makes apply do exactly what you reviewed.
- Reality: a handful of commands and five block types cover most daily work.
- Reality: Terraform works well for AWS alone, and many AWS only teams use it.

**❌ Cons**

- Myth: running terraform apply can delete random resources other teams made.
- Myth: plan and apply might do completely different things, so plan is pointless.
- Myth: you need to be a programmer to write Terraform.
- Myth: Terraform only makes sense if you use more than one cloud.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate to Git | Secrets leak and two people overwrite each other's state | Use an S3 backend with locking and add state files to .gitignore |
| Applying without reading the plan | A -/+ replacement deletes a database or instance | Save the plan with -out and read every line before apply |
| Fixing things in the console afterwards | Code and reality drift, and the next apply undoes the fix | Change the .tf file and apply again |
| No version pins | A new major provider release breaks the code overnight | Pin with ~> and commit .terraform.lock.hcl |
| One state file for every environment | A staging change can touch production | Separate state keys or folders per environment |

---

## 10. Interview Questions on This Topic

Terraform basics are asked in almost every DevOps and cloud interview in India, from freshers to senior roles.

| Question | What a strong answer includes |
|---|---|
| What is Terraform? | Declarative IaC, HCL, providers, plan before apply, many platforms |
| What is the state file for? | Maps code to real resource IDs, used to compute the diff, must be stored remotely and locked |
| init vs plan vs apply? | init downloads providers and sets the backend, plan previews, apply executes |
| How do you handle state for a team? | S3 backend, versioning, encryption, native lock file, separate keys per environment |
| Terraform or CloudFormation? | Multi platform and HCL versus AWS native with managed state; pick by team needs |

#### A weak answer and a strong one

> Terraform is a tool to create infrastructure using code. You write the code and run terraform apply.

> Terraform is a declarative Infrastructure as Code tool. I describe resources in HCL, init downloads providers, plan compares my code with the state file and the real account, and apply makes the calls. For a team I keep state in S3 with versioning and native locking, with one state key per environment. At my last job I moved our staging setup from console clicks to Terraform, which cut a three hour task to a few minutes and stopped forgotten servers.

The strong answer explains how Terraform decides what to change, shows how state is handled in a team, and ends with a real result the interviewer can ask about.

---

## 11. Try This Today

You can learn the whole workflow in 20 minutes without spending anything, using the `local` provider that only writes files on your machine.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "team" {
  type    = string
  default = "payments"
}

resource "local_file" "hello" {
  filename = "${path.module}/hello.txt"
  content  = "Hello from the ${var.team} team\n"
}

output "file_path" {
  value = local_file.hello.filename
}
```

*Save as main.tf in an empty folder.*

- **Install:** Terraform from the official HashiCorp downloads page or with your package manager, then run `terraform version`.
- **Run the loop:** `terraform init`, `terraform plan`, `terraform apply`, and open `hello.txt`.
- **Change something:** run `terraform apply -var="team=search"` and read the plan. Notice it replaces the file.
- **Look at state:** run `terraform state list`, then `terraform destroy` and confirm the file is gone.
- **Then try AWS:** in a free tier account, apply the S3 bucket part of Inaya's code and destroy it the same day.

---

## 12. Key Takeaways

- Terraform is declarative: you describe the end state in HCL and it works out the API calls.
- Providers connect Terraform to AWS and other platforms; resources are created, data sources are only read.
- The daily loop is init, fmt and validate, plan with -out, then apply the saved plan.
- The state file maps code to real resources; keep it in S3 with versioning, encryption and native locking.
- Pin provider versions, commit the lock file, and never fix Terraform managed resources by hand in the console.
- Next up is **StackSets**, which shows how CloudFormation rolls the same stack out to many AWS accounts and regions in one operation.
