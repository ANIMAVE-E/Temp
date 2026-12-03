# File Structure

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-file-structure

Vanya joined a healthtech startup in Chennai as its second DevOps engineer. The company ran a patient portal used by about 300 clinics, and all of its AWS infrastructure lived in one Terraform folder. On day one Vanya opened it and found a single `main.tf` that was 1,900 lines long. Variables sat in the middle of resources, outputs were scattered at the bottom, and there was a second file called `main-new.tf` that nobody would explain.

In the first week three things went wrong. A small change failed with a *Duplicate variable declaration* error because `region` was declared in two files. A security group rule that a developer had added in a subfolder called `extra/` was never created, because Terraform never read it, and an audit flagged the missing rule. And every code review took around 25 minutes because reviewers had to scroll and search to find anything. The code was not wrong. The structure was. So Vanya set out to learn how Terraform actually reads files and how good teams lay them out.

![Map of this topic. At the top is File Structure. Below it are six parts: how Terraform reads files, one folder is one module. The standard files, main, variables and outputs. Variable files, tfvars and load order. Files Terraform creates, .terraform, the lock file and state. Real project layout, modules and envs folders. And interview questions, what they really ask.](../images/terraform-file-structure/1796030665003-624790806.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. How Terraform Reads Your Files

> 💡 **In one line**
> 
> Terraform treats every .tf and .tf.json file in one folder as a single module, merges them in no particular order, and ignores subfolders unless a module block calls them, so file names are for humans and the folder is what Terraform cares about.

This is the most important rule in this topic. When you run `terraform plan`, Terraform loads all files ending in `.tf` or `.tf.json` in the current directory. It does not care whether a resource is in `main.tf` or `banana.tf`. It does not read them top to bottom either. References like `aws_vpc.main.id` work across files, and Terraform builds the order from the dependencies between blocks.

![How Terraform loads a folder. First row: one folder, the working directory. Terraform reads every file ending in .tf and .tf.json. Subfolders are skipped unless they are called as modules. Second row: everything is merged into one module and file order never matters. Override files ending in _override.tf are applied last. Then validate and plan run on the merged configuration.](../images/terraform-file-structure/1796030666845-473943667.png)

*File names are a convention for people. Terraform only sees one merged module per folder.*

Two things follow from this. First, every name must be unique across the whole folder, which is why Vanya hit the duplicate variable error. Second, a file in a subfolder is invisible until some `module` block points at that subfolder, which is why the `extra/` security group rule never existed.

```plaintext
Error: Duplicate variable declaration

  on variables.tf line 5:
   5: variable "region" {

A variable named "region" was already declared at main.tf:1,1-18. Variable
names must be unique within a module.
```

*The exact message from terraform validate when two files in one folder declare the same variable.*

> Terraform reads folders, not files. Name your files for the next engineer, not for Terraform.

---

## 2. The Standard Files and What Goes Where

Because Terraform does not care about names, teams agreed on a convention. HashiCorp's style guide suggests a similar set, and most open source modules follow it. Here is what Vanya split the 1,900 lines into.

| File | What goes inside | Example |
|---|---|---|
| terraform.tf | The terraform block: required_version and required_providers | aws ~> 6.0 |
| providers.tf | provider blocks and their settings | region, default_tags |
| variables.tf | Every input variable with type and description | env, vpc_cidr |
| locals.tf | Computed names and shared values | name = "patient-portal-dev" |
| main.tf | Resources and module calls; split by area when it grows | aws_vpc, aws_s3_bucket |
| outputs.tf | Values other people or modules need | vpc_id |
| backend.tf | Where state lives (often kept in terraform.tf) | S3 bucket and key |
| terraform.tfvars | Values for the variables in this folder | env = "dev" |

#### terraform.tf and providers.tf

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

*terraform.tf pins the Terraform and provider versions, so everyone gets the same behaviour.*

```hcl
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project = "patient-portal"
      env     = var.env
    }
  }
}
```

*providers.tf configures the AWS provider. default_tags adds these tags to every taggable AWS resource.*

#### variables.tf, locals.tf and main.tf

```hcl
variable "region" {
  description = "AWS region for every resource in this stack"
  type        = string
  default     = "ap-south-1"
}

variable "env" {
  description = "Environment name, used in names and tags"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be dev, staging or prod."
  }
}
```

*variables.tf: every input in one place, with a type, a description and a validation where it helps.*

```hcl
locals {
  name = "patient-portal-${var.env}"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    Name = local.name
  }
}

resource "aws_s3_bucket" "reports" {
  bucket = "${local.name}-reports"
}
```

*locals.tf holds the local, main.tf holds the resources. They are shown together here, but they live in separate files.*

#### outputs.tf

```hcl
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "reports_bucket" {
  description = "Name of the reports bucket"
  value       = aws_s3_bucket.reports.bucket
}
```

*outputs.tf: what this folder exposes to people and to other configurations.*

When `main.tf` grows past a few hundred lines, split it by area rather than by resource type: `network.tf`, `database.tf`, `iam.tf`. A reviewer looking for the database finds it in one place.

---

## 3. Variable Files and Their Load Order

Variable values can come from several places. Terraform loads them in a fixed order, and a later source wins over an earlier one.

| Order | Source | Typical use |
|---|---|---|
| 1 (lowest) | TF_VAR_name environment variables | Secrets injected by CI |
| 2 | terraform.tfvars | Default values for this folder |
| 3 | terraform.tfvars.json | Values generated by scripts |
| 4 | *.auto.tfvars and *.auto.tfvars.json, in lexical order | Extra files loaded without flags |
| 5 (highest) | -var and -var-file on the command line, in the order given | One off overrides in a pipeline |

```hcl
env      = "dev"
vpc_cidr = "10.20.0.0/16"
```

*terraform.tfvars is loaded automatically. A file named dev.tfvars is not; you pass it with -var-file=dev.tfvars.*

> **Note**
> 
> Never put passwords or API keys in a tfvars file that goes into Git. Pass them through TF_VAR_ environment variables from your CI secret store, or read them from AWS Secrets Manager with a data source.

---

## 4. Files Terraform Creates for You

Run `terraform init` in Vanya's folder and a few new things appear. On a Mac with Terraform 1.17 the folder looks like this; your provider version will differ.

```bash
terraform init
ls -a
```

*init downloads providers and modules, then creates the lock file.*

```plaintext
.
..
.terraform
.terraform.lock.hcl
locals.tf
main.tf
outputs.tf
providers.tf
terraform.tf
terraform.tfvars
variables.tf
```

| Created file | What it is | Commit to Git? |
|---|---|---|
| .terraform/ | Downloaded providers and modules, plus backend settings | No, it is rebuilt by init |
| .terraform.lock.hcl | Exact provider versions and checksums | Yes, so everyone gets the same provider |
| terraform.tfstate | Local state, if no remote backend is set | No, it can hold secrets |
| terraform.tfstate.backup | Previous local state | No |
| crash.log | Written only if Terraform crashes | No |

```plaintext
# This file is maintained automatically by "terraform init".
# Manual edits may be lost in future updates.

provider "registry.terraform.io/hashicorp/aws" {
  version     = "6.74.0"
  constraints = "~> 6.0"
  hashes = [
```

*The first lines of .terraform.lock.hcl. Update it on purpose with terraform init -upgrade.*

A good `.gitignore` for a Terraform repository covers the rest:

```plaintext
.terraform/
*.tfstate
*.tfstate.*
crash.log
crash.*.log
*.tfplan
override.tf
*_override.tf
.terraformrc
terraform.rc
```

*.gitignore: keep providers, state, saved plans and personal override files out of Git.*

---

## 5. Override Files, JSON Files and Tests

- **Override files:** a file named `override.tf` or ending in `_override.tf` is loaded last and its blocks replace matching settings in other files. Handy for a temporary local change, confusing in shared code, which is why many teams ignore them in Git.
- **.tf.json files:** the same language written as JSON. Useful when a program generates configuration; people should write normal `.tf`.
- **Test files:** files ending in `.tftest.hcl`, usually in a `tests/` folder, are run by `terraform test` and are not part of plan or apply.
- **README.md:** not read by Terraform at all, but every module should have one that explains its inputs and outputs.

---

## 6. A Real Project Layout

One folder works for a small project. Once you have several environments, the common pattern is reusable modules plus one small root folder per environment.

```plaintext
infra/
├── modules/
│   ├── network/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── README.md
│   └── app/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── envs/
│   ├── dev/
│   │   ├── terraform.tf
│   │   ├── backend.tf
│   │   ├── main.tf
│   │   └── terraform.tfvars
│   └── prod/
│       ├── terraform.tf
│       ├── backend.tf
│       ├── main.tf
│       └── terraform.tfvars
└── .gitignore
```

*The layout Vanya moved to. You run terraform from envs/dev or envs/prod, never from infra/.*

![Project layout. At the top, a dashed group with two root folders side by side: envs/dev and envs/prod, each with its own backend and tfvars. With module blocks they call a second dashed group: modules/network, for the VPC and subnets, and modules/app, for the ECS service and load balancer. The result is one state per environment, a small and safe blast radius.](../images/terraform-file-structure/1796030667714-451475808.png)

*Environment folders call shared modules. Each environment gets its own state.*

> 💡 **Why this layout pays off**
> 
> A change to dev can never touch prod, because they are different folders with different state. A fix to the network module reaches every environment the next time each one is applied. And a reviewer always knows where to look.

---

## 7. Vanya's Repository, Restructured

Vanya did the cleanup over two days without recreating a single resource.

1. **Split the big file:** moved blocks into terraform.tf, providers.tf, variables.tf, locals.tf, network.tf, database.tf and outputs.tf. Only file locations changed, so `terraform plan` showed *No changes*.
2. **Fix the duplicate:** kept one `region` variable in variables.tf and deleted `main-new.tf` after checking it had nothing unique.
3. **Rescue the lost rule:** moved the security group rule from `extra/` into network.tf, ran plan, and saw *1 to add*.
4. **Add hygiene:** committed .terraform.lock.hcl, added the .gitignore, and ran `terraform fmt -recursive`.
5. **Guard it in CI:** the pipeline now runs `terraform fmt -check -recursive` and `terraform validate` on every pull request.

```bash
terraform fmt -check -recursive
terraform validate
```

*Both commands are fast and need no cloud credentials once init has run.*

```plaintext
Success! The configuration is valid.
```

*fmt prints nothing when every file is already formatted.*

The missing rule passed the next audit. Reviews dropped from about 25 minutes to under 10, and the next new joiner found the database code in the first minute.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: Terraform reads every .tf file in the folder, whatever its name.
- Reality: file order never matters; dependencies decide the order.
- Reality: subfolders are only read when a module block calls them.
- Reality: the lock file belongs in Git so every machine uses the same provider.

**❌ Cons**

- Myth: Terraform only reads main.tf, so other files need to be imported.
- Myth: variables must be in a file that loads before main.tf.
- Myth: Terraform scans all subfolders of the project automatically.
- Myth: .terraform.lock.hcl is a temporary file to ignore like .terraform.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One giant main.tf | Reviews are slow and duplicates hide easily | Split into standard files and by area |
| Putting .tf files in a random subfolder | Terraform silently ignores them | Keep them in the root or call them as a module |
| Committing .terraform/ or state | Huge repos and leaked secrets | Use a proper .gitignore |
| Ignoring the lock file | Different machines get different provider versions | Commit .terraform.lock.hcl |
| Secrets in terraform.tfvars | Passwords end up in Git history | Use TF_VAR_ variables or a secrets manager |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Terraform decide which files to read? | All .tf and .tf.json in the working folder, merged as one module, subfolders only via module blocks |
| Does file order matter? | No; the dependency graph decides order |
| Which files do you commit? | All .tf files and the lock file; never .terraform/ or state |
| How are tfvars loaded? | TF_VAR_, terraform.tfvars, .json, *.auto.tfvars, then -var and -var-file, later wins |
| How do you lay out multiple environments? | Shared modules plus one root folder per environment with its own state |

#### A weak answer and a strong one

> We keep main.tf, variables.tf and outputs.tf because that is the standard.

> Terraform merges every .tf file in a folder into one module, so file names are for people. I use terraform.tf, providers.tf, variables.tf, locals.tf, outputs.tf and split resources by area. Shared code goes into modules, each environment gets its own root folder and state, and we commit the lock file but ignore .terraform and state. CI runs fmt -check and validate on every pull request.

The strong answer shows that the candidate knows why the convention exists, not just what it is.

---

## 10. Try This Today

This needs no cloud account and takes about 15 minutes.

- **Create:** a folder with main.tf holding `resource "terraform_data" "a" { input = var.env }` and variables.tf holding `variable "env" { default = "dev" }`. Run `terraform init` and `terraform plan`.
- **Break it:** declare `variable "env"` again in main.tf and run `terraform validate` to see the duplicate error.
- **Hide a file:** move a second resource into a subfolder and confirm plan never mentions it.
- **Load order:** add `env = "qa"` to terraform.tfvars, then run `terraform plan -var env=prod` and see which value wins.

---

## 11. Key Takeaways

- Terraform merges every .tf and .tf.json file in one folder into a single module; names and order do not matter to it.
- Subfolders are ignored unless a module block calls them.
- Use terraform.tf, providers.tf, variables.tf, locals.tf, main.tf and outputs.tf, and split big files by area.
- Commit .terraform.lock.hcl; ignore .terraform, state files and saved plans.
- For many environments, use shared modules and one root folder with its own state per environment.
- Next up is **Blocks**, which looks closely at the building blocks of HCL: terraform, provider, resource, data, variable, output, locals and module.
