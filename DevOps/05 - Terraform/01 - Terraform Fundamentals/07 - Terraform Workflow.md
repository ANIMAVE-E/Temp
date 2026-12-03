# Terraform Workflow

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-workflow

Yuvan was the only platform engineer at a logistics startup in Chennai. The company's tracking app showed live locations for about 40,000 delivery riders, and it ran on four EC2 servers in the Mumbai region behind a load balancer. All of it was in Terraform, which everyone was proud of. The problem was how the team used it. Five developers had AWS access, and each of them ran Terraform straight from their own laptop whenever they felt like it.

One Friday at 6:40 PM, right at the evening order peak, a developer updated the AMI variable to pick up a security patch and ran `terraform apply -auto-approve`. Nobody read a plan. Changing the AMI of an EC2 instance forces Terraform to destroy it and build a new one, and it did exactly that to all four servers at once. Tracking was down for 23 minutes, about 9,000 orders showed wrong delivery times, and the support team took 1,200 angry calls before dinner.

The code was correct. The tool did what it was told. What was missing was a **workflow**: a fixed way for a change to travel from a file to production with checks and a human in the middle. Yuvan spent the next week building one, and this lesson follows that work.

![Map of this topic. A black header node, Terraform Workflow, points to six parts. The core loop: write, plan, apply. Saved plans: plan with -out, then apply that file. Checks before planning: init, fmt and validate. Team workflow: pull request, CI and review. Reading a plan: the plus, tilde, minus and minus plus symbols. And interview questions, what they really ask.](../images/terraform-terraform-workflow/1796029729239-84494156.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Terraform Workflow Is

> 💡 **In one line**
> 
> The Terraform workflow is the repeatable loop of write, plan and apply, with init and checks before it and a human review in the middle, that turns a change in your .tf files into a known, approved change in real infrastructure.

HashiCorp describes the core workflow in three stages. You **write** infrastructure as code, you **plan** to preview what Terraform will change, and you **apply** to make those changes happen. Around that loop sit a few supporting steps: `terraform init` prepares the folder, `terraform fmt` and `terraform validate` catch silly mistakes early, and `terraform destroy` removes everything at the end of a project's life.

> Terraform does exactly what the plan says. The workflow exists to make sure a human has read that plan before it runs.

---

## 2. The Workflow at a Glance

These six commands cover almost every day of Terraform work. Learn what each one touches, because that tells you which ones are safe to run anytime.

| Command | When you run it | What it touches | Safe to run anytime? |
|---|---|---|---|
| terraform init | New folder, new provider, module or backend | Local .terraform folder and lock file | Yes |
| terraform fmt | Before every commit | Only formatting of your .tf files | Yes |
| terraform validate | Before every plan | Nothing, it only checks the code | Yes |
| terraform plan | Before every change | Reads the cloud, changes nothing | Yes, it is read only |
| terraform apply | After the plan is reviewed | Real infrastructure and the state file | No, it changes production |
| terraform destroy | When a project or environment ends | Deletes every resource in the state | No, think twice |

---

## 3. Stage One: Write and Init

Writing means editing `.tf` files in a Git repository, never clicking in the console. Here is a trimmed version of the configuration for Yuvan's four tracking servers.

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
  region = "ap-south-1"
}

variable "app_ami_id" {
  type        = string
  description = "AMI for the tracking app servers"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnets in two availability zones"
}

resource "aws_instance" "app" {
  count         = 4
  ami           = var.app_ami_id
  instance_type = "t3.medium"
  subnet_id     = var.private_subnet_ids[count.index % length(var.private_subnet_ids)]

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "tracking-app-${count.index}"
    Env  = "prod"
  }
}

output "app_private_ips" {
  value = aws_instance.app[*].private_ip
}
```

*main.tf: four app servers spread across two subnets. The lifecycle block was added after the incident; section 8 explains why.*

Before anything else, the folder needs `terraform init`. It downloads the providers named in `required_providers`, sets up the backend where state lives, and pulls any modules.

```bash
terraform init
```

*Run it once per folder, and again whenever you add a provider, a module or change the backend.*

On a Mac with Terraform 1.17 the start of the output looks like this; the provider version you get may be newer.

```plaintext
Initializing the backend...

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

Commit `.terraform.lock.hcl` so every laptop and CI runner uses the same provider version. Never commit the `.terraform` folder; it is a local download cache.

---

## 4. Stage Two: Format, Validate and Plan

#### Cheap checks first

```bash
terraform fmt -check -recursive
terraform validate
```

*`fmt -check` lists badly formatted files and fails instead of fixing them, which is what CI wants. Locally, plain `terraform fmt` fixes them.*

```plaintext
variables.tf
Success! The configuration is valid.
```

Here `fmt -check` printed one file name and exited with code 3, so a CI job would stop right there. `validate` checks syntax, references and types without calling AWS, so it catches a typo like `var.app_ami` in a second.

#### The plan

Now the important step. A plan compares your code, the state file and what really exists in the cloud right now.

![How terraform plan works, from top to bottom. Your .tf files describe the desired state. The state file holds the last known resources and feeds a refresh step, where the provider reads the real cloud. Both the .tf files and the refreshed result flow into the diff, highlighted in yellow, which compares desired with actual. The diff produces the saved plan file, shown in black, named tfplan, containing plus, tilde, minus and minus plus actions.](../images/terraform-terraform-workflow/1796029730466-356570778.png)

*Plan reads reality, compares it with your code, and writes down exactly what it would do.*

```bash
terraform plan -out=tfplan -var="app_ami_id=ami-0e35ddab05955cf57"
```

*`-out` saves the exact plan to a file so the apply later does exactly this and nothing else.*

The plan Yuvan's teammate never read, trimmed to one server. IDs are examples.

```plaintext
aws_instance.app[0]: Refreshing state... [id=i-0a51c2e9d7b34f810]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
-/+ destroy and then create replacement

Terraform will perform the following actions:

  # aws_instance.app[0] must be replaced
-/+ resource "aws_instance" "app" {
      ~ ami           = "ami-0a3c14e1ddbe7f23c" -> "ami-0e35ddab05955cf57" # forces replacement
      ~ id            = "i-0a51c2e9d7b34f810" -> (known after apply)
      ~ private_ip    = "10.20.1.14" -> (known after apply)
        # (24 unchanged attributes hidden)
    }

Plan: 4 to add, 0 to change, 4 to destroy.

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tfplan"
```

| Symbol | Meaning | How worried to be |
|---|---|---|
| + | Create a new resource | Usually fine, check cost |
| ~ | Update in place | Usually fine, read what changes |
| - | Destroy | Stop and confirm it is intended |
| -/+ | Destroy, then create a replacement | Very careful: downtime or data loss |
| +/- | Create the replacement first, then destroy | Safer, needs create_before_destroy |
| <= (data source) | Read data during apply | Normally harmless |

The words `# forces replacement` next to `ami` and the summary line `4 to destroy` would have stopped anyone who read them. That is the entire point of the plan.

---

## 5. Stage Three: Review and Apply the Saved Plan

If you run plain `terraform apply`, Terraform makes a fresh plan, shows it and waits for you to type `yes`. That is fine for learning. For real changes, apply the saved file instead.

```bash
terraform show tfplan
terraform apply tfplan
```

*`show` prints the saved plan again for a reviewer. Applying a plan file does not ask for yes, because the review already happened.*

A saved plan is tied to the state it was made from. If someone else applies a change in between, Terraform refuses to run your old plan. On Terraform 1.17 that looks like this:

```plaintext
Error: Saved plan is stale

The given plan file can no longer be applied because the state was changed by
another operation after the plan was created.
```

> **Note**
> 
> A plan file can contain secrets in plain text, such as database passwords passed as variables. Treat `tfplan` like a credential: never commit it, and delete it after apply.

---

## 6. The Team Workflow: Pull Requests and CI

Laptop applies were the real cause of Yuvan's outage. The fix was to move plan and apply into CI so the same steps run every time, with a review in between.

![The team workflow in two rows. First row, left to right: branch and pull request, changing infra .tf files. Then CI checks, highlighted in yellow, running fmt, validate and plan. Then human review, where a reviewer reads the plan output. This leads to the second row: merge to main, with only approved changes. Then CI applies, highlighted in yellow, running terraform apply tfplan. Finally in black, infra matches Git and the state is updated.](../images/terraform-terraform-workflow/1796029731774-99340002.png)

*Plan on every pull request, apply only from main, and never from a laptop.*

Here is the GitHub Actions workflow Yuvan wrote. It plans on every pull request and applies only after a merge to `main`.

```yaml
name: terraform

on:
  pull_request:
    paths:
      - "infra/**"
  push:
    branches:
      - main
    paths:
      - "infra/**"

permissions:
  contents: read
  id-token: write

concurrency:
  group: terraform-prod
  cancel-in-progress: false

jobs:
  terraform:
    runs-on: ubuntu-24.04
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v5
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-terraform
          aws-region: ap-south-1
      - run: terraform init -input=false
      - run: terraform fmt -check -recursive
      - run: terraform validate
      - run: terraform plan -input=false -out=tfplan
      - if: github.event_name == 'push'
        run: terraform apply -input=false tfplan
```

*.github/workflows/terraform.yml*

- **paths:** the job only runs when files under `infra/` change.
- **id-token: write:** lets the job assume an AWS IAM role through OIDC, so no long lived access keys sit in GitHub secrets.
- **concurrency:** only one Terraform run at a time for this group, and a running apply is never cancelled halfway.
- **-input=false:** makes Terraform fail instead of waiting for keyboard input that will never come in CI.
- **if: github.event_name == 'push':** apply runs only after merge, never on a pull request.

Branch protection on `main` requires one approving review and a green Terraform check. Many teams also post the plan as a pull request comment, or use tools built for this such as HCP Terraform or Atlantis. The idea is the same in all of them.

---

## 7. Everyday Commands Beyond the Main Loop

| Command | What it does | When to use it |
|---|---|---|
| terraform plan -detailed-exitcode | Exit 0 no changes, 1 error, 2 changes present | Nightly drift checks in CI |
| terraform plan -refresh-only | Shows what changed outside Terraform | Someone edited a resource in the console |
| terraform apply -replace=ADDRESS | Forces one resource to be rebuilt | A single broken server, instead of the old taint |
| terraform plan -target=ADDRESS | Plans only part of the config | Rare emergencies, never as a habit |
| terraform state list | Lists every resource Terraform manages | Checking what a folder owns |
| terraform destroy | Plans and applies removal of everything | Tearing down a test environment |

```bash
terraform plan -detailed-exitcode -input=false
echo "exit code: $?"
```

*Run in a scheduled job, an exit code of 2 means reality and code have drifted apart.*

```plaintext
Plan: 0 to add, 1 to change, 0 to destroy.
exit code: 2
```

---

## 8. Yuvan's AMI Update, Replayed Properly

Three weeks later the next security patch arrived. This time the same change went through the new workflow, at 3 AM on a Tuesday when order volume was lowest.

1. **Write:** Yuvan opened a branch, changed `app_ami_id` in `terraform.tfvars` and kept the `create_before_destroy` lifecycle rule in place.
2. **Check:** the pull request triggered CI, and fmt and validate passed in 40 seconds.
3. **Plan:** the plan showed `+/- create replacement and then destroy` for four servers, so new servers would be ready before old ones went.
4. **Review:** a senior developer read the plan, asked about the target group attachments, saw them in the plan too, and approved.
5. **Apply:** the merge to `main` ran `terraform apply tfplan` from CI, with no laptop involved.
6. **Verify:** the load balancer showed four healthy targets, and riders saw no gap in tracking.

> 💡 **What changed**
> 
> The tool, the code and the AMI were the same as on that Friday. What changed was the path: every change now goes through a saved plan that a second person reads, and only CI can apply it. The plan finally had a reader.

---

## 9. Myths and Mistakes

#### Common myths

**✅ Pros**

- Reality: plan is read only and safe, but you still have to read it, especially every -/+ line.
- Reality: a saved plan file guarantees apply does exactly what was reviewed, or refuses if state moved.
- Reality: CI applies leave a log, use short lived credentials and stop two people applying at once.
- Reality: validate checks code only; a valid config can still fail on AWS limits or permissions.

**❌ Cons**

- Myth: if plan succeeded, apply is guaranteed to be safe.
- Myth: running apply and typing yes is the same as applying a reviewed plan.
- Myth: CI for Terraform is only for big companies.
- Myth: if validate passes, apply will work.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using -auto-approve on production | Nobody sees a destroy before it happens | Apply a reviewed saved plan from CI |
| Skipping the plan summary line | 4 to destroy hides in a long output | Read the Plan: line first, then each -/+ |
| Applying from laptops | No record, mixed versions, clashing runs | Apply only from CI on main |
| Committing tfplan or .terraform | Secrets leak, repo fills with binaries | Add both to .gitignore |
| Using -target as a habit | State and code slowly drift apart | Keep it for rare emergencies |
| Not committing the lock file | CI gets a newer provider than you tested | Commit .terraform.lock.hcl |

---

## 10. Interview Questions on This Topic

Workflow questions are a favourite because they show whether you have used Terraform in a team or only in a tutorial.

| Question | What a strong answer includes |
|---|---|
| Walk me through the Terraform workflow. | Write, init, fmt and validate, plan, review, apply, and destroy at end of life |
| Why save a plan with -out? | Apply does exactly what was reviewed and refuses if the state changed |
| What does -/+ mean in a plan? | Destroy then recreate, caused by a forces replacement attribute |
| How do you run Terraform in a team? | PR with CI plan, human review, apply from main only, remote state with locking |
| How do you detect drift? | Scheduled plan with -detailed-exitcode, or plan -refresh-only |

#### A weak answer and a strong one

> I write the code, run terraform apply and type yes.

> We write changes on a branch. CI runs init, fmt -check, validate and plan -out on the pull request, and a reviewer reads the plan, especially any -/+ replacement. After merge, CI applies that saved plan with short lived OIDC credentials. In my last team this stopped an AMI change from replacing four production servers at peak time.

---

## 11. Try This Today

Practise the full loop for free on your own laptop with the local provider. No cloud account needed, and it takes about 15 minutes.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "release" {
  type    = string
  default = "v1"
}

resource "local_file" "release_note" {
  filename = "${path.module}/release.txt"
  content  = "tracking-app ${var.release}\n"
}

output "note_path" {
  value = local_file.release_note.filename
}
```

*main.tf in an empty folder.*

1. Run `terraform init`, `terraform fmt -check` and `terraform validate`.
2. Run `terraform plan -out=tfplan`, then `terraform show tfplan`, then `terraform apply tfplan`.
3. Change the default to `v2` and run `terraform plan -detailed-exitcode`. Find the `-/+` and the `# forces replacement` comment, and check that the exit code is 2.
4. Save a plan, apply a different change, then try the old plan and read the stale plan error.
5. Finish with `terraform destroy`.

On Terraform 1.17 the plan in step 3 looks like this, trimmed:

```plaintext
  # local_file.release_note must be replaced
-/+ resource "local_file" "release_note" {
      ~ content              = <<-EOT # forces replacement
          - tracking-app v1
          + tracking-app v2
        EOT
      ~ id                   = "4ba113b30b9a8a4edad104f1326ba133881be519" -> (known after apply)
        # (3 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

---

## 12. Key Takeaways

- The core Terraform workflow is write, plan and apply, with init, fmt and validate before it.
- Plan is read only and compares your code, the state file and the real cloud.
- Always read the summary line and every `-/+`; `# forces replacement` tells you why.
- Save plans with `-out` and apply that file, so apply does exactly what was reviewed.
- In a team, plan on pull requests and apply only from CI on main, never from laptops.
- Next up is **Terraform Architecture**, which opens up Terraform Core, providers, state and backends to show what happens inside each of these commands.
