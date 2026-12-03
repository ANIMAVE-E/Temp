# Code Validation

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-code-validation

Kartik was a DevOps engineer at a payroll software company in Chennai. The company had just signed its biggest client, a private bank, and Kartik's job was to build a dedicated environment for them: a VPC, a Postgres RDS instance, a reports API on EC2 and about 60 other resources, all in Terraform. The pipeline ran `terraform validate` and `terraform plan` on every pull request, and both were green.

On apply day the run created the VPC, waited eleven minutes for RDS, and then failed on the very next resource: `InvalidParameterValue` for instance type `t3.mediun`. A one letter typo. Validate could not see it because any string is a valid instance type as far as the schema knows, and plan never asks EC2 whether a type exists. The environment sat half built until a second run that evening.

Two weeks later the bank's security review found something worse: the reports API security group allowed SSH from `0.0.0.0/0`, left over from a debugging session. Go live slipped by nine days. Kartik's manager asked one question: "What else is our pipeline not looking at?"

![Map of this topic. A black header node, Code Validation, points to six parts. Layers of checks, each catching different bugs. TFLint, provider facts that validate misses. Security scanning with Checkov or Trivy. Rules inside Terraform: validation, preconditions and tests. Kartik's failed apply, t3.mediun at minute 11. And interview questions, what they really ask.](../images/terraform-code-validation/1796031164663-708488409.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Code Validation Means for a Team

> 💡 **In one line**
> 
> Code validation is a layered set of automatic checks, from fmt and validate through linting, security scanning and Terraform's own rules and tests, that every change must pass before a human reviews the plan, so that typos, impossible values and risky settings never reach apply.

You already know `terraform validate`. It checks syntax, references and types, offline. This topic is about everything around it. No single tool sees every class of mistake, so a good pipeline stacks several cheap tools, each with a different view of the code, and runs them in order from fastest to slowest.

The goal is simple: by the time a reviewer opens the plan, the only questions left should be judgement calls, such as "is this the right size for this client?", not "does this instance type exist?"

---

## 2. Why One Tool Is Never Enough

Here is what each layer can and cannot see. Kartik's two incidents sit in the gaps between the first two rows and the next two.

| Layer | What it catches | Needs cloud credentials? | Typical time |
|---|---|---|---|
| terraform fmt -check | Style only | No | 1 to 2 seconds |
| terraform validate | Syntax, references, argument names, value types | No | A few seconds after init |
| TFLint with the AWS ruleset | Values that cannot exist, such as t3.mediun, plus unused or deprecated code | No, for most rules | Seconds |
| Checkov or Trivy | Risky settings such as SSH open to the world or unencrypted storage | No | 10 to 30 seconds |
| Variable validation and preconditions | Inputs and assumptions your team defines | At plan time, yes | Part of plan |
| terraform test with mocks | Module behaviour for given inputs | No, with mock providers | Seconds |
| terraform plan | Real state, real data sources, every rule above | Yes | Minutes on large states |

Notice that most layers need no credentials. They can run on every push, on a laptop or in a CI job that holds no AWS secrets at all.

---

## 3. TFLint: The Facts validate Does Not Know

TFLint is an open source linter for Terraform. Its built in Terraform ruleset flags things like unused variables and deprecated syntax. Plugins add provider knowledge; the AWS ruleset knows, for example, every real EC2 instance type.

```hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.40.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}
```

*.tflint.hcl at the root of the Terraform folder. Pin the plugin to its latest release when you set this up.*

```bash
tflint --init
tflint --recursive --format compact
echo $?
```

*`--init` downloads the plugins. `--recursive` lints every folder that has .tf files.*

On Kartik's branch, run on a laptop with no AWS credentials, the output looked like this:

```plaintext
2 issue(s) found:

modules/reports_api/main.tf:14:19: Error - "t3.mediun" is an invalid value as instance_type (aws_instance_invalid_type)
modules/reports_api/variables.tf:9:1: Warning - variable "legacy_ami" is declared but not used (terraform_unused_declarations)
2
```

TFLint exits with 0 when there are no issues, 2 when it found issues and 1 when it could not run at all. Any non zero code fails a CI step. The typo that cost eleven minutes of apply now costs four seconds of linting.

> **Note**
> 
> TFLint reads variable defaults and terraform.tfvars, so it also catches a bad value passed in through a variable, not only a hardcoded one. For other tfvars files, pass `--var-file=prod.tfvars`.

---

## 4. Security Scanning: Checkov or Trivy

A security scanner reads your .tf files and compares every resource against hundreds of policies: open ports, unencrypted disks, public buckets, missing logging. The two common free choices are **Checkov** and **Trivy**. Trivy now includes the checks that used to live in tfsec, which Aqua Security folded into it.

```hcl
resource "aws_security_group" "api" {
  name        = "reports-api"
  description = "Reports API"
  vpc_id      = "vpc-0a1b2c3d4e5f67890"

  ingress {
    description = "SSH for debugging"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from the load balancer"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.40.0.0/16"]
  }
}
```

*network.tf with the debugging rule that nobody removed.*

```bash
pip install checkov
checkov -d . --framework terraform --compact --quiet
```

*`--quiet` prints only failed checks. `--compact` hides the code snippets.*

The output below is trimmed to the check that matters here; a real run on this folder also reports a few lower priority findings.

```plaintext
terraform scan results:

Passed checks: 14, Failed checks: 6, Skipped checks: 0

Check: CKV_AWS_24: "Ensure no security groups allow ingress from 0.0.0.0:0 to port 22"
	FAILED for resource: aws_security_group.api
	File: /network.tf:1-21
```

Checkov exits with 1 when any check fails. On day one most teams see dozens of findings, so a common rollout is to run it with `--soft-fail` for two weeks, fix or formally skip each finding with a written reason, and then make it a hard gate. The Trivy equivalent is `trivy config .`.

---

## 5. Rules and Tests Inside Terraform

Some rules only your team knows: which environments exist, which instance families are approved, which AMI architecture your app needs. Terraform lets you write those rules into the code itself, and they run every time plan runs.

```hcl
variable "environment" {
  type        = string
  description = "Deployment environment"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type for the reports API"
  default     = "t3.medium"

  validation {
    condition     = can(regex("^(t3|m7i)\\.", var.instance_type))
    error_message = "Use a t3 or m7i instance type."
  }
}
```

*variables.tf. The second rule checks the family only, so TFLint is still needed to catch a typo like t3.mediun.*

```hcl
resource "aws_instance" "api" {
  ami           = data.aws_ami.al2023.id
  instance_type = var.instance_type

  tags = {
    Name        = "reports-api-${var.environment}"
    Environment = var.environment
  }

  lifecycle {
    precondition {
      condition     = data.aws_ami.al2023.architecture == "x86_64"
      error_message = "The AMI must be x86_64 to run on t3 or m7i instances."
    }
  }
}
```

*A precondition checks an assumption before Terraform plans to create or change the resource.*

![When Terraform's own rules run, from top to bottom. Input values arrive from tfvars, -var flags and defaults. Variable validation, in yellow, checks one rule per input. Then data sources are read, so the AMI architecture is now known. Then the precondition, in yellow, is checked before create. Finally, in black, plan either continues or stops with your error message.](../images/terraform-code-validation/1796031166430-121935585.png)

*Variable rules need values, and preconditions need data sources, so both run during plan.*

With Terraform 1.17, passing `-var environment=production` to plan stops it straight away with your own message:

```plaintext
Error: Invalid value for variable

  on variables.tf line 1:
   1: variable "environment" {
    ├────────────────
    │ var.environment is "production"

environment must be dev, staging or prod.

This was checked by the validation rule at variables.tf:5,3-13.
```

#### Testing the rules without AWS

`terraform test` runs plan or apply against `.tftest.hcl` files. With a `mock_provider`, it needs no credentials at all, so the rules themselves can be tested in CI.

```hcl
mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id           = "ami-0123456789abcdef0"
      architecture = "x86_64"
    }
  }
}

variables {
  environment = "dev"
}

run "uses_default_size" {
  command = plan

  assert {
    condition     = aws_instance.api.instance_type == "t3.medium"
    error_message = "The default instance type should be t3.medium."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "production"
  }

  expect_failures = [var.environment]
}

run "rejects_arm_ami" {
  command = plan

  override_data {
    target = data.aws_ami.al2023
    values = {
      architecture = "arm64"
    }
  }

  expect_failures = [aws_instance.api]
}
```

*tests/api.tftest.hcl. expect_failures turns "this rule must reject bad input" into a passing test.*

```plaintext
tests/api.tftest.hcl... in progress
  run "uses_default_size"... pass
  run "rejects_unknown_environment"... pass
  run "rejects_arm_ami"... pass
tests/api.tftest.hcl... tearing down
tests/api.tftest.hcl... pass

Success! 3 passed, 0 failed.
```

That output is from `terraform test` on a Mac with no AWS credentials configured. Terraform also has `check` blocks, which run assertions after plan and apply and only warn instead of failing, useful for things like a health endpoint.

---

## 6. Putting It Together in One Pipeline

![The validation pipeline in two rows. First row: fmt and validate run in seconds with no credentials, then tflint checks real instance types, then terraform test runs with mocked providers. Second row: Checkov, in yellow, applies security rules, then plan runs with an OIDC role against real state, and finally, in black, review and apply, where only clean code arrives.](../images/terraform-code-validation/1796031167774-454959257.png)

*Every credential free check runs before the job that can see AWS.*

```yaml
name: terraform-validation

on:
  pull_request:
    paths:
      - "infra/**"

permissions:
  contents: read

jobs:
  offline-checks:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v5
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
          terraform_wrapper: false
      - uses: terraform-linters/setup-tflint@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - name: Format
        run: terraform fmt -check -recursive
      - name: Init without backend
        run: terraform init -backend=false -input=false
      - name: Validate
        run: terraform validate -no-color
      - name: Lint
        run: |
          tflint --init
          tflint --recursive --format compact
        env:
          GITHUB_TOKEN: ${{ github.token }}
      - name: Unit tests
        run: terraform test -no-color
      - name: Security scan
        run: |
          pip install checkov
          checkov -d . --framework terraform --compact --quiet

  plan:
    needs: offline-checks
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v5
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/terraform-plan
          aws-region: ap-south-1
      - name: Plan
        run: |
          terraform init -input=false
          terraform plan -input=false -no-color -var-file=prod.tfvars
```

*.github/workflows/terraform-validation.yml. The plan job only starts if every offline check passed.*

Two details matter. `GITHUB_TOKEN` lets `tflint --init` download plugins without hitting GitHub's anonymous rate limit. And the plan job uses OIDC through `id-token: write`, so no long lived AWS keys are stored in the repo.

---

## 7. Kartik's Rollout, Replayed Properly

1. **Add TFLint:** the first run across the repo found the old typo pattern in two more modules and nine unused variables.
2. **Add Checkov in soft fail mode:** 31 findings on day one. The team fixed 24, skipped 7 with a written reason, then made it a hard gate.
3. **Write team rules into Terraform:** variable validation for environment and instance family, and a precondition on AMI architecture.
4. **Test the rules:** three mocked `terraform test` runs, so nobody can quietly delete a validation block.
5. **Order the pipeline:** offline checks first in about 70 seconds, then the credentialed plan job.
6. **Replay the bad change:** the same branch with `t3.mediun` and open SSH now fails twice in CI, before any reviewer or AWS sees it.

> 💡 **What changed**
> 
> The second bank environment went through apply in one run. Nothing about AWS or Terraform changed. Kartik simply asked each tool the question it is good at, in the right order, so apply stopped being the first place real mistakes showed up.

---

## 8. Common Myths

**✅ Pros**

- Reality: validate checks structure only; it cannot know whether a value exists in AWS.
- Reality: plan reads state and data sources but does not ask EC2 whether an instance type is real.
- Reality: linting and scanning are free, offline and take seconds, so they belong on every PR.
- Reality: tools catch known patterns; a human still judges whether the change makes sense.

**❌ Cons**

- Myth: if terraform validate passes, the values are correct.
- Myth: a green plan means apply will succeed.
- Myth: security scanning is something you run once a quarter.
- Myth: with enough automated checks you no longer need code review.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Relying on validate alone | Typos in values and risky settings reach apply | Add TFLint and a security scanner |
| Installing TFLint without the AWS ruleset | Invalid instance types are never flagged | Enable the aws plugin in .tflint.hcl |
| Turning on a hard Checkov gate on day one | Dozens of old findings block every PR | Start with --soft-fail, fix or skip with reasons, then enforce |
| Running plan before the offline checks | Slow, credentialed jobs fail on simple typos | Run all credential free checks first |
| Writing validation rules but never testing them | A refactor removes a rule and nobody notices | Cover each rule with a terraform test expect_failures run |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you validate Terraform before apply? | Layers: fmt, validate, TFLint, Checkov or Trivy, tests, then plan and review |
| validate and plan passed but apply failed. Why? | Neither checks real values like instance types or quotas; TFLint closes part of the gap |
| Variable validation vs precondition? | Validation checks one input; a precondition checks an assumption on a resource using any data |
| How do you roll out a security scanner? | Soft fail first, fix or skip with reasons, then make it a required check |
| How do you test Terraform without AWS? | terraform test with mock_provider, override_data and expect_failures |

#### A weak answer and a strong one

> We run terraform validate and plan in the pipeline, so errors are caught before apply.

> validate only proves structure, so we layer checks. fmt and validate first, then TFLint with the AWS ruleset for impossible values like a mistyped instance type, then Checkov for risky settings such as SSH open to 0.0.0.0/0. Team rules live in variable validation and preconditions, and terraform test with a mock provider proves those rules reject bad input. All of that runs without credentials in about a minute, and only then does an OIDC plan job run. After we set this up, our new client environments stopped failing halfway through apply.

The strong answer names what each layer catches, shows the order and the reason for it, and ends with an outcome. It also shows the candidate knows the limits of each tool.

---

## 11. Try This Today

About 30 minutes, all free and offline. You need Terraform 1.7 or newer for mock providers.

- **Set up:** create a folder with the variables.tf, the aws_instance block and an aws_ami data source from section 5, plus the test file in tests/.
- **Test:** run `terraform init` and `terraform test`. All three runs should pass without any AWS account.
- **Break a rule:** delete the environment validation block and run the tests again. Watch rejects_unknown_environment fail.
- **Lint:** install TFLint, add the .tflint.hcl from section 3, set `instance_type` to t3.mediun and run `tflint --init` then `tflint`.
- **Scan:** add the network.tf from section 4, install Checkov with pip and run it. Fix the SSH rule and run it again.

---

## 12. Key Takeaways

- No single tool sees every mistake, so validation is a stack of layers run from cheapest to most expensive.
- TFLint with the AWS ruleset catches impossible values such as t3.mediun that validate and plan let through.
- Checkov or Trivy catch risky settings such as SSH open to 0.0.0.0/0; roll them out in soft fail mode first.
- Variable validation and preconditions put team rules inside Terraform, and terraform test with mocks proves they work.
- Run every credential free check before the plan job, which should use OIDC instead of stored keys.
- Next up is **EC2**, which starts the Terraform with AWS module by building a real, secure EC2 server with an AMI lookup, security group, IAM role and user data.
