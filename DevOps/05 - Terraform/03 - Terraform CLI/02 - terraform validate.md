# terraform validate

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-validate

Vanya was the only platform engineer at a parcel delivery company in Hyderabad. Fourteen developers changed the Terraform repo, which described about 600 AWS resources across dev, staging and prod in the Mumbai region. Every pull request ran one GitHub Actions job: assume an AWS role, run `terraform plan` for all three environments, and post the result. That job took about nine minutes, because Terraform had to read the live state of every resource from AWS.

One Friday evening a partner needed a new port opened before a 7 PM launch call. A developer pushed the change at 6:05. Nine minutes later the job failed: `var.instnace_type`, a simple typo. The fix went in, and nine minutes later it failed again because a security group ID was written as a plain string instead of a list. Twenty seven minutes had gone into learning about two typos, the launch call started late, and that month 41 of 180 pipeline runs had failed for mistakes that never needed AWS to find.

Vanya's tech lead asked a fair question: "Why are we asking AWS whether we spelled a variable correctly?" The answer was a command the team already had installed and never used, `terraform validate`.

![Map of this topic. A black header node, terraform validate, points to six parts. What validate is, an offline structure check. Running it, init first and then validate. What it catches, typos, types and references. Validate in CI, Vanya's 25 second gate. What it cannot see, AMIs, credentials and quotas. And interview questions, what they really ask.](../images/terraform-terraform-validate/1796029825553-413831896.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform validate Actually Is

> 💡 **In one line**
> 
> terraform validate checks that the Terraform configuration in a directory is syntactically valid and internally consistent, using only your .tf files and the installed provider schemas, without reading state or calling any cloud API.

Think of it as a compiler check for infrastructure code. It answers one question: *could Terraform even understand this configuration?* It does not ask whether the plan is a good idea, whether your AWS account has room for another server, or whether the AMI ID you typed exists. Those questions need real infrastructure, and validate never touches real infrastructure.

Because it is offline, validate needs no credentials, no network access to AWS, Azure or GCP, and no access to your remote state in S3 or HCP Terraform. That makes it safe to run anywhere: on a laptop, in an editor on every save, or in the first step of a CI pipeline before any secret is loaded.

> If plan is a dress rehearsal on the real stage, validate is reading the script for spelling and grammar.

---

## 2. What validate Checks, and What It Cannot See

Validate works in layers. First it parses the HCL, then it checks every reference, then it compares each block against the schema of the provider that owns it.

![How terraform validate works, from top to bottom. Your .tf files, every file in one directory, go to the HCL parser, which checks braces, quotes and expressions. Then the reference check, highlighted in yellow, confirms that every variable, resource and module you refer to exists. Provider schemas, installed by terraform init, feed into the schema and type check, also yellow, which checks argument names and value types. The result, in black, is either Success or an error with a file and line number.](../images/terraform-terraform-validate/1796029826974-643989516.png)

*Validate needs the provider schemas from init, but nothing from the cloud.*

| Validate catches | Validate cannot see |
|---|---|
| Missing braces, quotes and broken expressions | Whether an AMI ID or snapshot ID really exists |
| References to undeclared variables, resources, locals and modules | Whether your credentials or IAM permissions work |
| Arguments the provider does not support, such as a misspelled argument name | Service quotas, such as the EC2 vCPU limit in your account |
| Wrong value types, such as a string where a set of strings is needed | Whether an S3 bucket name is already taken globally |
| The same argument set twice in one block | Drift between your state and the real resources |
| Invalid module calls and wrong input names to a module | The values your input variables will get in a real run |

That last row surprises people. Validate checks the code that defines a variable, but it treats input values as unknown. A `validation` block that only allows `t3` instance types does not fire during validate, even if the default is `m5.large`. Variable validation rules are checked during `terraform plan`, when real values exist.

---

## 3. Running It and Reading the Errors

Validate needs an initialised directory, because provider schemas live in the `.terraform` folder that `terraform init` creates. Here is Vanya's EC2 configuration with the Friday typo still in it.

```hcl
terraform {
  required_version = ">= 1.9"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

resource "aws_instance" "api" {
  ami           = "ami-0f58b397bc5c1f2e8"
  instance_type = var.instnace_type

  tags = {
    Name = "tracking-api"
  }
}
```

*main.tf with one misspelled variable name in the aws_instance block.*

#### Before init

```bash
terraform validate
```

*Running validate in a fresh clone, before init.*

```plaintext
Error: Missing required provider

This configuration requires provider registry.terraform.io/hashicorp/aws,
but that provider isn't available. You may be able to install it
automatically by running:
  terraform init
```

The outputs in this section come from Terraform 1.17 with the AWS provider 6.x on a laptop with no AWS credentials at all; line numbers will match your own file.

#### After init, with the typo

```bash
terraform init -backend=false
terraform validate
```

*`-backend=false` installs providers and modules but skips the S3 or HCP Terraform backend, so no state access and no credentials are needed.*

```plaintext
Error: Reference to undeclared input variable

  on main.tf line 27, in resource "aws_instance" "api":
  27:   instance_type = var.instnace_type

An input variable with the name "instnace_type" has not been declared. Did
you mean "instance_type"?
```

Read every error the same way: the **summary** on the first line, then the **file and line**, then the **block** it sits in, then the **detail**. Terraform even suggests the name you probably meant.

#### The second Friday mistake

```hcl
  vpc_security_group_ids = "sg-0a1b2c3d4e5f67890"
```

*A single ID written as a string. The AWS provider expects a set of strings.*

```plaintext
Error: Incorrect attribute value type

  on main.tf line 28, in resource "aws_instance" "api":
  28:   vpc_security_group_ids = "sg-0a1b2c3d4e5f67890"

Inappropriate value for attribute "vpc_security_group_ids": set of string
required, but have string.
```

The fix is `vpc_security_group_ids = ["sg-0a1b2c3d4e5f67890"]`. With both fixes in, a clean run prints one line and exits with code 0.

```plaintext
Success! The configuration is valid.
```

Other errors you will meet often are `Unsupported argument` (an argument name the provider does not know, such as `monitoring_enabled` instead of `monitoring`), `Attribute redefined` (the same argument twice in one block) and `Invalid expression` (a half written expression such as `2 +`).

---

## 4. Flags and Machine Readable Output

| Flag | What it does | When to use it |
|---|---|---|
| -no-color | Removes colour codes from the output | CI logs and pull request comments |
| -json | Prints a JSON report with valid, error_count and diagnostics | Editors, bots and custom checks |
| -no-tests | Skips validating .tftest.hcl test files | When tests are validated in a separate job |
| -test-directory=path | Looks for test files somewhere other than tests/ | Repos with a custom test folder |

```bash
terraform validate -json | jq '{valid, error_count, first: .diagnostics[0].summary}'
```

*Pick out the key fields with jq.*

```plaintext
{
  "valid": false,
  "error_count": 1,
  "first": "Reference to undeclared input variable"
}
```

The full JSON also carries a `range` with file name, line and column for each diagnostic. Editor integrations such as the HashiCorp Terraform extension for VS Code use this kind of data to underline the exact word in red. The exit code is 0 when the configuration is valid and 1 when it is not, which is all a CI step needs.

---

## 5. Validate in a CI Pipeline

The right place for validate is early, before any step that needs secrets. Vanya rebuilt the pipeline so cheap checks run first and the expensive plan only runs on code that already makes sense.

![The pull request pipeline in two rows. First row: a pull request changes files under infra, then fmt -check runs as a style gate in about 2 seconds, then init -backend=false installs providers without touching state. Second row: validate, highlighted in yellow, is the structure gate with no AWS access. Then plan runs with an AWS role against real state. Finally, in black, human review, then merge and apply.](../images/terraform-terraform-validate/1796029828403-787044407.png)

*Cheap offline gates first, the credentialed plan last.*

```yaml
name: terraform-checks

on:
  pull_request:
    paths:
      - "infra/**"

permissions:
  contents: read

jobs:
  validate:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v5
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
      - name: Format check
        run: terraform fmt -check -recursive
      - name: Init without backend
        run: terraform init -backend=false -input=false
      - name: Validate
        run: terraform validate -no-color
```

*.github/workflows/terraform-checks.yml. No AWS secrets or role in this job at all.*

Validate only checks the directory you run it in, plus the modules that directory calls. A module that no environment uses yet is never checked. Vanya added a small script that walks every folder with .tf files.

```bash
#!/usr/bin/env bash
set -euo pipefail

status=0
while IFS= read -r dir; do
  echo "Validating ${dir}"
  if ! terraform -chdir="${dir}" init -backend=false -input=false >/dev/null; then
    echo "init failed in ${dir}"
    status=1
    continue
  fi
  if ! terraform -chdir="${dir}" validate -no-color; then
    status=1
  fi
done < <(find modules envs -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; | sort -u)

exit "${status}"
```

*validate-all.sh: init and validate every directory, keep going after a failure, and fail at the end if any directory failed.*

```plaintext
Validating envs/prod
Success! The configuration is valid.

Validating modules/network

Error: Reference to undeclared resource

  on main.tf line 15, in resource "aws_subnet" "private_a":
  15:   vpc_id            = aws_vpc.mian.id

A managed resource "aws_vpc" "mian" has not been declared in the root module.
```

> **Note**
> 
> When validate runs inside a module folder, Terraform treats that module as the root, so the message says "root module". That is normal and the line number still points to the right place.

---

## 6. validate Compared With Its Neighbours

| Command or tool | What it checks | Needs credentials? | Typical time |
|---|---|---|---|
| terraform fmt -check | Style only: indentation and alignment | No | 1 to 2 seconds |
| terraform validate | Syntax, references, argument names, types | No | A few seconds after init |
| tflint | Provider specific rules, such as an instance type that does not exist | No, for most rules | Seconds |
| terraform plan | Everything above plus real state, variable values and validation rules | Yes | Minutes on large states |

You do not need validate before every plan, because `terraform plan` runs the same checks internally. Validate earns its place when you want those checks *without* credentials and without waiting for state: in editors, in pre-commit hooks and at the top of a pipeline.

---

## 7. Vanya's Pipeline, Replayed Properly

Here is how the same Friday evening goes after the change.

1. **Push:** the developer pushes the port change at 6:05 with the same typo.
2. **Fast fail:** fmt passes in 2 seconds, init with `-backend=false` takes 15 seconds, and validate fails at 6:05:25 with *Did you mean "instance_type"?*
3. **Fix both typos:** the developer also runs validate locally, sees the set of string error and fixes it before pushing.
4. **Second push:** all offline gates pass in about 25 seconds.
5. **Plan:** only now does the job assume the AWS role and run plan, which shows one security group rule to add.
6. **Review and apply:** merged and applied by 6:22, well before the 7 PM call.

> 💡 **What changed**
> 
> Nothing about Terraform itself. Vanya simply moved the questions that only need the code to the front, and saved the slow, credentialed questions for code that had already passed. Failed runs caused by typos dropped from 41 a month to almost zero reaching the plan stage.

---

## 8. Common Myths

**✅ Pros**

- Reality: validate proves the code is well formed; only plan and apply prove it works against real AWS.
- Reality: validate needs init first, but init -backend=false needs no state and no credentials.
- Reality: plan already includes validation, so validate is for fast, credential free feedback.
- Reality: variable validation rules run at plan time, when real values exist.

**❌ Cons**

- Myth: if validate passes, apply will succeed.
- Myth: validate needs AWS access to work.
- Myth: you must always run validate right before plan.
- Myth: validate checks your variable values against their validation blocks.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running validate in a fresh clone without init | Missing required provider error, every time | Run terraform init -backend=false first |
| Running full init with the backend in CI | The job needs state access and secrets just to validate | Use -backend=false for the validate job |
| Validating only the root folder | Unused or new modules are never checked | Loop over every directory with .tf files |
| Treating Success as proof the change is safe | A wrong AMI or missing IAM permission fails at apply | Always read a real plan before apply |
| Ignoring warnings in the output | Deprecated arguments break on the next provider upgrade | Fix warnings while the change is small |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform validate do? | Offline check of syntax, references, argument names and types against provider schemas |
| Does validate need credentials? | No, but it needs init for providers and modules; init -backend=false avoids state |
| Validate passed but apply failed. How? | Validate never calls APIs, so bad AMIs, quotas, permissions and name clashes appear later |
| validate vs plan vs fmt? | fmt is style, validate is structure, plan adds state, values and real API reads |
| Where do you put validate in CI? | Early, before credentials, after fmt -check, on every module directory |

#### A weak answer and a strong one

> terraform validate checks that my Terraform code is correct before I apply it.

> terraform validate parses the configuration and checks references, argument names and types against the provider schemas, fully offline. It needs init for providers, so in CI I run init -backend=false and then validate before any AWS role is assumed. It cannot catch a missing AMI or an IAM problem, so plan is still required. In my last team this gate cut typo failures from a nine minute plan job to a 25 second check.

The strong answer says what validate checks, what it cannot check and where it sits in a pipeline, then ends with a measured result. That shows the candidate has used it, not just read about it.

---

## 11. Try This Today

This takes about 15 minutes and needs no cloud account at all.

- **Install:** Terraform from the official HashiCorp packages or with Homebrew on a Mac.
- **Write:** the main.tf from section 3 in an empty folder, typo included.
- **Run:** `terraform validate` before init and read the Missing required provider error.
- **Then:** `terraform init -backend=false` and `terraform validate` again. Fix the typo, then break the file on purpose three ways: a missing closing brace, an argument the provider does not know, and a string where a list is needed.
- **Finally:** run `terraform validate -json` and find the line number of each error inside the JSON.

---

## 12. Key Takeaways

- terraform validate checks syntax, references, argument names and value types using only your files and provider schemas.
- It never reads state or calls a cloud API, so it needs no credentials.
- Run terraform init first; init -backend=false is enough for validation.
- It cannot see AMIs, quotas, permissions or variable values, so plan is still the real check.
- Put it early in CI, after fmt -check and before any credentialed step, and run it on every module folder.
- Next up is **terraform fmt**, which rewrites your files into the standard Terraform style so reviews focus on what changed, not on spacing.
