# Terraform

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-terraform

Vanya was one of three SREs at an online exam platform in Pune. Every Sunday morning, about 40,000 students sat mock JEE tests on it. The AWS setup had grown over two years of console clicks: one VPC, a load balancer, an Auto Scaling group of API servers and a Postgres database on RDS. Nobody had written any of it down. Before a big national mock test, the team built a staging copy by hand for a load test. It took two days and about 60 console screens, and the load test passed at 45,000 users.

At 10:04 AM on the test Sunday, answer submissions began failing with 504 errors. For 25 minutes, 6,200 students could not save answers, and support received over 900 angry emails. The cause took an hour to find. Staging's Auto Scaling group allowed 12 servers. Production's allowed only 6, because someone had lowered it during a cost review eight months earlier and never told anyone. The load test had tested a system that did not exist in production. That afternoon Vanya opened a ticket titled "Every AWS resource goes into Terraform".

![Map of this topic. A black header node says Terraform and points to six parts. Plan and apply, see changes before they happen. State and locking, the file Terraform trusts. How it works, core, providers and cloud APIs. Modules and environments, one module for staging and prod. Drift every night, Vanya's exam day fix. And interview questions, what they really ask.](../images/sre-terraform/1796026840584-79077669.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Actually Is

> 💡 **In one line**
> 
> Terraform is a tool that reads files describing the infrastructure you want, compares them with what already exists, and makes the API calls needed to close the gap, so cloud resources are created and changed from reviewed code instead of console clicks.

Terraform was created by HashiCorp, which is now part of IBM. You write configuration in **HCL**, the HashiCorp Configuration Language, and Terraform talks to clouds and services through plugins called **providers**. The Terraform Registry lists thousands of them, from AWS and Azure to Cloudflare and GitHub.

It is *declarative*. You do not write "create a server, then add a rule". You write "there should be an Auto Scaling group with a maximum of 12 servers" and Terraform works out the steps. In 2023 HashiCorp moved Terraform to the Business Source License, and the community forked the last open source version into **OpenTofu**, now a Linux Foundation project. The commands and HCL are nearly the same, so what you learn here works in both.

For an SRE, Terraform matters for four reasons. Every change is reviewed in a pull request before it happens. Staging and production come from the same code, so they cannot quietly differ. Rebuilding a region after a disaster becomes a command, not a week of clicking. And the manual toil of creating servers by hand disappears.

---

## 2. How Terraform Works Under the Hood

Three pieces work together every time you run Terraform.

![How Terraform works, top to bottom. Two inputs at the top: your .tf files, which describe what you want, and the state file in S3, which records what Terraform built last time. Both feed into Terraform core, highlighted in yellow, which builds a dependency graph and computes the difference. Core passes that difference to the AWS provider plugin, which turns it into API calls. At the bottom, in black, are the AWS APIs such as EC2, Auto Scaling, IAM and S3.](../images/sre-terraform/1796026841443-829547152.png)

*Terraform core never talks to AWS directly. The provider plugin does.*

- **Configuration:** your `.tf` files. They describe resources, variables, outputs and which providers you need.
- **State:** a JSON file mapping each resource in your code to a real object, such as `aws_autoscaling_group.api` to the group named `prod-exam-api`. Terraform uses it to know what it owns.
- **Core:** the `terraform` binary. It builds a graph of dependencies, so the security group is created before the launch template that uses it, and runs independent steps in parallel.
- **Providers:** separate plugins downloaded by `terraform init`. The AWS provider knows every AWS API call and its quirks.

On each plan, Terraform reads the real resources, compares them with your code and prints the difference. That is what makes drift visible.

---

## 3. Writing a Real Configuration

Here is a trimmed version of what Vanya wrote for the exam API. It lives in a reusable module under `modules/exam-api`. First the variables, with a validation rule so nobody can set a maximum below the minimum.

```hcl
variable "env" {
  type        = string
  description = "Environment name, for example staging or prod"
}

variable "instance_type" {
  type    = string
  default = "t3.medium"
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size must be at least min_size."
  }
}
```

*modules/exam-api/variables.tf (other variables such as ami_id, vpc_id and subnet_ids follow the same pattern).*

Then the resources. The security group only accepts traffic from the load balancer, and the Auto Scaling group uses ELB health checks so unhealthy servers are replaced.

```hcl
resource "aws_security_group" "api" {
  name   = "${var.env}-exam-api"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_launch_template" "api" {
  name_prefix            = "${var.env}-exam-api-"
  image_id               = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.api.id]
}

resource "aws_autoscaling_group" "api" {
  name                = "${var.env}-exam-api"
  min_size            = var.min_size
  max_size            = var.max_size
  vpc_zone_identifier = var.subnet_ids
  target_group_arns   = [var.target_group_arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.api.id
    version = "$Latest"
  }

  lifecycle {
    prevent_destroy = true
  }
}
```

*modules/exam-api/main.tf. `prevent_destroy` makes any plan that would delete the production group fail instead.*

Each environment has a small root folder that pins versions, sets the backend and calls the module.

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "examly-terraform-state"
    key          = "prod/exam-api/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      team       = "sre"
      managed_by = "terraform"
    }
  }
}
```

*envs/prod/versions.tf. `~> 6.0` allows any 6.x provider but never a surprise jump to 7.0.*

```hcl
env           = "prod"
ami_id        = "ami-0f58b397bc5c1f2e8"
instance_type = "m7i.large"
min_size      = 4
max_size      = 12
```

*envs/prod/prod.tfvars. Staging has its own file with smaller numbers.*

---

## 4. The Plan and Apply Loop

Every change follows the same loop. Save the plan to a file and apply that exact file.

![The Terraform change loop in two rows. First row, left to right: write HCL, for example max_size = 12. Then init, which fetches providers. Then validate, which catches typos. Second row: plan, highlighted in yellow, which saves the diff to a file named tfplan. Then review, where a second SRE reads it. Finally, in black, apply tfplan, which applies only what was read.](../images/sre-terraform/1796026842134-4322976.png)

*Plan, review, then apply the saved plan. Never apply something nobody has read.*

```bash
cd envs/prod
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -var-file=prod.tfvars -out=tfplan
```

*`init` once per folder, `fmt` and `validate` on every change, then `plan` with `-out`.*

When Vanya raised production's maximum back to 12, the plan looked like this. The output is from Terraform 1.x with the AWS provider 6.x; resource counts will differ for you.

```plaintext
module.exam_api.aws_security_group.api: Refreshing state... [id=sg-04c9e1f2a7b3d5e60]
module.exam_api.aws_launch_template.api: Refreshing state... [id=lt-0d2f6a9b8c1e34f57]
module.exam_api.aws_autoscaling_group.api: Refreshing state... [id=prod-exam-api]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  ~ update in-place

Terraform will perform the following actions:

  # module.exam_api.aws_autoscaling_group.api will be updated in-place
  ~ resource "aws_autoscaling_group" "api" {
        id                        = "prod-exam-api"
      ~ max_size                  = 6 -> 12
        name                      = "prod-exam-api"
        # (24 unchanged attributes hidden)

        # (1 unchanged block hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.

Saved the plan to: tfplan
```

Read the symbols carefully. `+` means create, `~` means update in place, `-` means destroy, and `-/+` means destroy and recreate. A `-/+` on a database is the line that should make you stop and ask questions. Once the plan is approved, `terraform apply tfplan` runs it without asking again.

---

## 5. State and Locking

State is the most important file in any Terraform setup. Lose it and Terraform forgets it owns anything, so the next apply tries to create everything again. Keep it on a laptop and two people will overwrite each other's changes.

- **Store it remotely:** in an S3 bucket with versioning and encryption turned on, so an old version can be restored after a bad write.
- **Lock it:** with `use_lockfile = true`. Since Terraform 1.10, the S3 backend can lock by writing a small `.tflock` object next to the state, so a DynamoDB table is no longer needed. The older DynamoDB locking is deprecated.
- **Protect it:** because state can contain secrets in plain text, such as a database password Terraform generated. Limit who can read the bucket.
- **Never edit it by hand:** use `terraform state list`, `terraform state show` and `moved` or `import` blocks instead.

If a teammate is applying while you run a plan, you will see a lock error like this instead of a corrupted state. Your lock ID and times will differ.

```plaintext
Error: Error acquiring the state lock

Error message: operation error S3: PutObject, https response error
StatusCode: 412, api error PreconditionFailed: At least one of the
pre-conditions you specified did not hold
Lock Info:
  ID:        3f6c2a1e-9b7d-4c58-a0e2-71d4b8f9c6a3
  Path:      examly-terraform-state/prod/exam-api/terraform.tfstate
  Operation: OperationTypeApply
  Who:       ritesh@ci-runner-7
  Created:   2026-11-22 04:31:07 UTC

Terraform acquires a state lock to protect the state from being written
by multiple users at the same time.
```

> **Note**
> 
> `terraform force-unlock LOCK_ID` exists for locks left behind by a crashed run. Use it only after confirming nobody is still applying, because breaking a live lock is exactly how state gets corrupted.

---

## 6. One Module, Many Environments

Vanya's real bug was that staging and production were two separate hand built things. With Terraform, both call the same module and differ only in a small tfvars file. A difference between them now has to be written down and reviewed.

| Approach | How it works | Good for | Watch out for |
|---|---|---|---|
| Folder per environment | envs/staging and envs/prod each call the module | Most teams, clear separate state and access | Some repeated wiring code |
| Workspaces | terraform workspace new staging, same folder | Short lived copies such as feature test stacks | Easy to apply to the wrong workspace |
| Terragrunt | A wrapper that generates backends and inputs | Many accounts and regions | One more tool to learn and upgrade |
| HCP Terraform or Spacelift | Hosted runs, state, policy and approvals | Bigger teams wanting audit and RBAC | Cost and vendor lock in |

For existing resources created by hand, an `import` block brings them under Terraform without recreating them. Run `terraform plan -generate-config-out=generated.tf` and Terraform even writes a first draft of the HCL for you.

```hcl
import {
  to = aws_security_group.bastion
  id = "sg-0a1b2c3d4e5f67890"
}
```

*Import blocks are reviewed in a PR like any other change, unlike the older one off `terraform import` command.*

---

## 7. Catching Drift Every Night

Terraform cannot stop someone from changing a resource in the console. It can catch it. `terraform plan -detailed-exitcode` exits with 0 when nothing changed, 1 on an error and 2 when the real world differs from the code. A nightly job turns that exit code into an alert.

```yaml
name: terraform-drift

on:
  schedule:
    - cron: "30 20 * * *"
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  drift:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        env: [staging, prod]
    defaults:
      run:
        working-directory: envs/${{ matrix.env }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-plan-readonly
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - name: Plan and report drift
        run: |
          set +e
          terraform plan -input=false -lock=false -detailed-exitcode -var-file="${{ matrix.env }}.tfvars"
          code=$?
          if [ "$code" -eq 2 ]; then
            echo "::error::Drift found in ${{ matrix.env }}"
          fi
          exit "$code"
```

*.github/workflows/drift.yml. The cron runs at 20:30 UTC, which is 2:00 AM IST. GitHub OIDC gives the job a short lived read only role, so no AWS keys are stored.*

The job uses `-lock=false` because a read only role cannot write the lock file, and a plan never changes anything. When drift is found, the fix is a decision, not a reflex: either put the console change into code through a PR, or apply the code to undo it.

> 💡 **Why this would have saved Sunday**
> 
> Production's maximum dropped from 12 to 6 eight months before the outage. A nightly drift check would have raised a red build the very next morning, and someone would have asked why. The outage was really eight months of silent difference between what people believed and what was running.

---

## 8. Vanya's Sunday, Replayed Properly

Six weeks later, the whole exam stack was in Terraform. Here is how the next national mock test went.

1. **Import, do not rebuild:** the existing VPC, load balancer and Auto Scaling group were imported with `import` blocks, so nothing went down.
2. **One module, two tfvars files:** staging and production now differed only in instance counts, written side by side in the repo.
3. **Plan in every PR:** CI posted the plan on each pull request, and a second SRE approved it before `apply tfplan` ran.
4. **Nightly drift check:** on the Wednesday before the test, it flagged a security group rule someone had added by hand. It was reviewed and moved into code.
5. **Load test on a real copy:** staging was created from the same module with production sizes for one day, then destroyed. The bill for that day was about ₹2,300.
6. **Test day:** 47,000 students, peak at 11 servers, zero 504 errors, and no SRE awake before 7 AM.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Terraform manages Azure, GCP, Kubernetes, DNS, monitoring and SaaS tools through providers.
- Reality: plan shows every change before it happens, which makes Terraform safer than clicking.
- Reality: state is essential, because it is how Terraform knows which real objects it owns.
- Reality: drift still happens; Terraform only catches it if you run plan regularly.

**❌ Cons**

- Myth: Terraform is only for AWS.
- Myth: one apply can wipe production, so Terraform is dangerous.
- Myth: state is a cache you can delete when it gets confusing.
- Myth: once everything is in Terraform, drift is impossible.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| State on a laptop | Two people apply and overwrite each other | Remote S3 backend with versioning and use_lockfile |
| Running apply without a saved plan | Something changed between review and apply | plan -out=tfplan, then apply tfplan |
| No version pins | A new provider major version breaks a Monday apply | Pin required_version and provider ~> versions, commit .terraform.lock.hcl |
| Renaming a resource in code | Terraform destroys the old one and creates a new one | Add a moved block so state is updated instead |
| Secrets in tfvars committed to Git | Passwords leak into the repo forever | Read them from AWS Secrets Manager or SSM Parameter Store |

---

## 10. Interview Questions on This Topic

SRE interviews usually test whether you have operated Terraform, not just written it.

| Question | What a strong answer includes |
|---|---|
| What is Terraform state and why does it matter? | Maps code to real resources, remote backend, locking, secrets inside, never edit by hand |
| How do you detect drift? | plan -detailed-exitcode in a scheduled job, exit code 2, then decide to codify or revert |
| How do you bring existing resources under Terraform? | import blocks with plan -generate-config-out, then clean up the generated HCL |
| How do you stop accidental deletion? | Review plans for destroy actions, prevent_destroy, moved blocks for renames, least privilege roles |
| Terraform or OpenTofu? | Licence change in 2023, OpenTofu fork under Linux Foundation, near identical HCL |

#### A weak answer and a strong one

> Terraform is an infrastructure as code tool. You write code and run terraform apply to create resources in the cloud.

> Terraform compares HCL code with a state file and the real cloud, then plans the API calls to close the gap. I keep state in S3 with versioning and native lock files, apply only saved plans that were reviewed in a PR, and run plan with detailed exit codes every night. That nightly check once caught a hand edited Auto Scaling limit before it caused an outage.

The strong answer explains the mechanism, shows safe habits and ends with a real story the candidate can defend in follow ups.

---

## 11. Try This Today

You can see plan, state and drift on your own laptop in about 20 minutes with no cloud account, using the free `local` provider.

- **Install:** Terraform or OpenTofu from the official site or with Homebrew, then run `terraform version`.
- **Write:** a `main.tf` with one `local_file` resource that writes "hello" to `hello.txt`.
- **Run:** `terraform init`, `terraform plan -out=tfplan` and `terraform apply tfplan`, then open `terraform.tfstate` and find your file in it.
- **Cause drift:** edit `hello.txt` by hand and run `terraform plan -detailed-exitcode`. Terraform notices the change and plans to put the file back. Check `echo $?`.
- **Clean up:** run `terraform destroy` and confirm the file is gone.

---

## 12. Key Takeaways

- Terraform turns infrastructure into reviewed code: write HCL, plan, review, apply.
- Core computes the diff between code, state and reality; providers make the API calls.
- Keep state remote, versioned, encrypted and locked; S3 native locking replaces DynamoDB.
- One module with per environment tfvars keeps staging and production honest.
- A nightly `plan -detailed-exitcode` catches drift long before it becomes an outage.
- Next up is **Ansible**, which configures what runs inside the servers that Terraform creates.
