# Terraform Automation

*Scripting › DevOps Scripting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-terraform-automation

Vihaan was one of three platform engineers at a logistics startup in Hyderabad. The rider app assigned about 40,000 deliveries a day to 1,200 riders, and everything behind it ran on AWS, described in Terraform. The Terraform part was fine. The way it was run was not: five people ran `terraform apply` from their own laptops, each with their own AWS keys and whatever branch they had checked out.

On a Thursday evening a teammate applied from a branch that was two weeks old. The plan was about 900 lines long, and the summary line said `4 to destroy`. It scrolled past, and the teammate typed `yes`. One of those four was the Redis cluster that held live rider locations. It was replaced, the new one came up empty, and for 25 minutes the app could not assign orders. Around 6,000 deliveries ran late. In the review afterwards, Vihaan also found two security group rules that someone had changed in the console months ago and nobody had written into code. The tool was not the problem. Running it by hand was.

![Map of this topic. A black header node, Terraform Automation, points to six parts. No human prompts, using flags and environment variables. Plan exit codes 0, 1 and 2. A destroy guard to stop surprise deletes. The CI pipeline, plan on pull request and apply on merge. A nightly drift check with a refresh-only plan. And interview questions, what they really ask.](../images/scripting-terraform-automation/1796026171538-851146028.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Automation Means

> 💡 **In one line**
> 
> Terraform automation is running fmt, validate, plan and apply from scripts and pipelines instead of laptops, so every change is planned, checked, reviewed and applied the same way, with one set of credentials and one copy of the state.

By hand, Terraform expects a person: it asks for missing variables, prints hints about what to type next, and waits for `yes` before apply. A script has to switch all of that off and make the decisions a careful person would make. That means reading exit codes, saving the plan to a file, checking the plan for deletes, and applying exactly that file.

Everything here works the same with **OpenTofu**, the open source fork of Terraform. Replace `terraform` with `tofu` and the flags stay the same.

---

## 2. Running Terraform Without a Human

These are the flags and environment variables you will see in almost every Terraform pipeline.

| Flag or variable | What it does | Why automation needs it |
|---|---|---|
| -input=false or TF_INPUT=0 | Never prompt for missing values | A pipeline that waits for input hangs until it times out |
| TF_IN_AUTOMATION=1 | Drops hints like "now run terraform apply" | Cleaner logs that do not suggest manual steps |
| -out=tfplan | Saves the plan to a binary file | Apply runs exactly what was reviewed |
| -detailed-exitcode | Plan exits 0, 1 or 2 | The script can tell no change from change from error |
| -lock-timeout=5m | Waits for a state lock instead of failing at once | Two pipelines in a row do not crash each other |
| -lockfile=readonly on init | Refuses to change .terraform.lock.hcl | CI uses the provider versions you committed |
| TF_VAR_name | Sets variable name from the environment | Secrets come from the CI secret store, not files |
| -chdir=envs/prod | Runs as if inside that folder | One script works for many environments |

The plan exit codes are the heart of it. Without `-detailed-exitcode`, plan exits `0` whether or not there are changes. With it:

| Exit code | Meaning | What the script should do |
|---|---|---|
| 0 | Success, no changes | Stop early, nothing to apply |
| 1 | Error | Fail the job |
| 2 | Success, there are changes | Check the plan, then go on to review |

---

## 3. A Plan Script With a Destroy Guard

This is the script Vihaan wrote. It formats, validates and plans, then reads the saved plan as JSON and refuses to continue when anything would be deleted or replaced, unless someone sets `ALLOW_DESTROY=yes` on purpose.

```bash
#!/usr/bin/env bash
set -euo pipefail

ENV_DIR="${1:?usage: tf-plan.sh <env dir>}"
export TF_IN_AUTOMATION=1
export TF_INPUT=0

cd "$ENV_DIR"
terraform fmt -check -recursive
terraform init -input=false -lockfile=readonly
terraform validate

set +e
terraform plan -lock-timeout=5m -detailed-exitcode -out=tfplan
plan_status=$?
set -e

case "$plan_status" in
  0) echo "No changes. Infrastructure matches the code."; exit 0 ;;
  2) echo "Changes found, checking for deletes" ;;
  *) echo "terraform plan failed" >&2; exit 1 ;;
esac

deletes=$(terraform show -json tfplan \
  | jq -r '(.resource_changes // [])[]
      | select(.change.actions | index("delete"))
      | "\(.change.actions | join("/")) \(.address)"')

if [[ -n "$deletes" && "${ALLOW_DESTROY:-no}" != "yes" ]]; then
  echo "This plan deletes or replaces resources:" >&2
  echo "$deletes" >&2
  echo "Re-run with ALLOW_DESTROY=yes only after a second review." >&2
  exit 3
fi

echo "Plan saved to $ENV_DIR/tfplan"
```

*scripts/tf-plan.sh: checked with shellcheck.*

- **set +e around plan:** exit code 2 is good news here, so the script captures it instead of letting `set -e` stop on it.
- **terraform show -json tfplan:** turns the binary plan into JSON. Each entry in `resource_changes` has an `actions` list such as `["update"]` or `["delete","create"]`.
- **index("delete"):** matches plain deletes and both kinds of replacement, because a replace always contains a delete.
- **exit 3:** a separate code, so the pipeline log clearly shows the guard stopped it, not an error.

Run against the old branch from the Thursday incident, the end of the output would have looked like this:

```plaintext
Plan: 4 to add, 2 to change, 4 to destroy.
Changes found, checking for deletes
This plan deletes or replaces resources:
delete/create aws_elasticache_replication_group.rider_cache
delete aws_security_group_rule.redis_from_app
delete aws_security_group_rule.redis_from_worker
delete/create aws_cloudwatch_metric_alarm.redis_cpu
```

Four lines instead of 900, right where nobody can miss them. Terraform also has a `prevent_destroy` lifecycle setting for the few resources that must never be deleted, such as a production database. Use both: the lifecycle rule protects named resources, and the guard catches the ones you did not think of.

---

## 4. State and Locking When Robots Run Terraform

Laptops with local state files are the first thing to go. A pipeline needs a remote backend that everyone shares and that locks during a run. On AWS that is an S3 bucket. Since Terraform 1.10 the S3 backend can lock with a lock file in the same bucket, so a separate DynamoDB table is no longer needed.

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "dlv-terraform-state"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

*envs/prod/backend.tf: checked with terraform fmt. Turn on versioning for the state bucket so you can recover an older state.*

When two runs overlap, the second one waits up to the `-lock-timeout` and then fails with a clear message instead of corrupting state. Inside GitHub Actions a `concurrency` group stops the overlap even earlier. Never run `terraform force-unlock` from a script; that is a human decision made after checking that the other run is really dead.

---

## 5. The Pipeline: Plan on Pull Request, Apply on Merge

Now the script needs a home. Vihaan put it in GitHub Actions with one rule: humans review, the pipeline applies.

![Pipeline in two rows. First row: a pull request with a code change, then checks with fmt, init and validate, then terraform plan saved to tfplan, highlighted in yellow. Second row: the destroy guard where jq reads the plan, also yellow, then review and merge where a human approves, then apply saved plan, exactly what was seen, shown in black as the final step.](../images/scripting-terraform-automation/1796026172568-927001857.png)

*Every change goes through the same six steps, whoever wrote it.*

```yaml
name: terraform-prod

on:
  pull_request:
    paths: ["envs/prod/**", "modules/**"]
  push:
    branches: [main]
    paths: ["envs/prod/**", "modules/**"]

permissions:
  id-token: write
  contents: read

concurrency:
  group: terraform-prod
  cancel-in-progress: false

jobs:
  terraform:
    runs-on: ubuntu-latest
    environment: ${{ github.event_name == 'push' && 'production' || 'plan-only' }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
          terraform_wrapper: false
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-ci
          aws-region: ap-south-1
      - name: Plan with destroy guard
        run: ./scripts/tf-plan.sh envs/prod
      - name: Apply the saved plan
        if: github.event_name == 'push'
        run: terraform -chdir=envs/prod apply -input=false -lock-timeout=5m tfplan
```

*.github/workflows/terraform.yml: checked with actionlint and yamllint.*

- **id-token: write:** lets the job get a short lived AWS session through OIDC. There are no access keys stored in GitHub at all.
- **concurrency:** only one prod run at a time, and a running apply is never cancelled halfway.
- **environment: production:** on merge the job waits for an approver set in the repository's environment settings.
- **terraform_wrapper: false:** the setup action's wrapper changes how output and exit codes reach the script, so turn it off when you read exit codes yourself.
- **apply tfplan:** applying a saved plan never asks for `yes`, and it fails with a stale plan error if the state changed since the plan was made.

A good next step is two IAM roles: a read only role for pull request plans and a write role used only on `main`. Add an IaC scanner such as Trivy or Checkov before the plan step to catch open security groups and unencrypted buckets.

---

## 6. Catching Drift Every Night

The two security group rules changed in the console were **drift**: real AWS no longer matched the code. A refresh-only plan compares real resources with the state and does not propose to change anything, which makes it a safe nightly check.

![Drift check flow from top to bottom. A nightly schedule at 2 AM IST every day runs a refresh-only plan with -detailed-exitcode, highlighted in yellow. If it exits 0, no drift, the job ends quietly. If it exits 2, a Slack alert says someone changed AWS, also yellow, which leads to the final black step: fix it by updating the code or reverting the change.](../images/scripting-terraform-automation/1796026173224-387654464.png)

*The nightly job only reports drift. A person decides which side is right.*

```bash
#!/usr/bin/env bash
set -euo pipefail

cd "${1:?usage: drift.sh <env dir>}"
terraform init -input=false -lockfile=readonly > /dev/null

set +e
terraform plan -refresh-only -input=false -detailed-exitcode -no-color > drift.txt
status=$?
set -e

if [[ $status -eq 2 ]]; then
  curl -fsS -X POST -H 'Content-Type: application/json' \
    --data "{\"text\":\"Drift found in $1. See the nightly job log.\"}" \
    "$SLACK_WEBHOOK_URL"
  exit 2
elif [[ $status -ne 0 ]]; then
  echo "Drift check failed" >&2
  exit 1
fi
echo "No drift"
```

*scripts/drift.sh: checked with shellcheck. Run it from a scheduled workflow with the read only role.*

When something has drifted, Terraform prints a section like this. This is real output from a lab run where a managed file was edited by hand, shortened to the key lines. On AWS the resource names will be yours:

```plaintext
Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # local_file.note has been deleted
  - resource "local_file" "note" {
      - content              = "hello from terraform" -> null
      - filename             = "./note.txt" -> null
    }

This is a refresh-only plan, so Terraform will not take any actions to undo
these.
```

---

## 7. Vihaan's Change Process, Replayed Properly

Six weeks later nobody had AWS write keys on a laptop. A change to the Redis cluster now went like this:

1. **Branch and push:** the change is made in code on a fresh branch from `main`.
2. **Plan on the pull request:** the pipeline runs `tf-plan.sh` with the read only role.
3. **Guard:** any delete or replace stops the run with exit 3 and lists the addresses.
4. **Review:** a second engineer reads the short list, not 900 lines.
5. **Apply:** on merge, an approver clicks once and the pipeline applies the saved plan.
6. **Watch:** the 2 AM drift job reports any console change by morning.

The next time an old branch tried to replace the Redis cluster, the guard stopped it on the pull request. The fix took ten minutes and riders never noticed. The two forgotten security group rules were written into code the day after the first drift alert.

> 💡 **What changed**
> 
> Terraform itself did not change. The decisions moved from a tired person at a terminal into a script that reads exit codes and plan JSON, and the credentials moved from five laptops into one pipeline.

---

## 8. Common Myths

**✅ Pros**

- Reality: -auto-approve on a fresh plan skips review; applying a saved, reviewed plan is the safe pattern.
- Reality: plan exit code 2 means success with changes, so scripts must handle it on purpose.
- Reality: OIDC gives pipelines short lived cloud sessions with no stored access keys.
- Reality: a refresh-only plan reports drift without changing any real resource.

**❌ Cons**

- Myth: terraform apply -auto-approve is fine in CI because the code was reviewed.
- Myth: any non zero exit code from plan means something broke.
- Myth: the pipeline needs an IAM user's access key saved as a secret.
- Myth: checking for drift risks changing production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Planning and applying in separate steps without a saved plan | Apply may do something different from what was reviewed | plan -out=tfplan, then apply tfplan |
| Local state files on laptops | Two people overwrite each other's changes | Remote backend with locking, such as S3 with use_lockfile |
| Forgetting -input=false | The job hangs waiting for a variable | Set TF_INPUT=0 or pass -input=false |
| Letting set -e kill on plan exit code 2 | Every real change looks like a failure | Capture the code with set +e and a case statement |
| Putting secrets in terraform.tfvars in Git | Passwords leak through the repository | TF_VAR_ variables from the CI secret store |
| Scripting terraform force-unlock | Two applies write the same state at once | Let a person check the other run first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you run Terraform in CI safely? | fmt and validate, plan -out on pull request, review, apply the saved plan on merge, remote locked state, OIDC credentials |
| What does -detailed-exitcode do? | 0 no changes, 1 error, 2 changes, used to branch in scripts |
| How do you stop accidental deletes? | Parse terraform show -json for delete actions, prevent_destroy on critical resources, review |
| What is drift and how do you detect it? | Real infrastructure differs from state; scheduled refresh-only plan with -detailed-exitcode and an alert |
| How do two pipelines avoid breaking state? | Backend locking, -lock-timeout, and a CI concurrency group |

#### A weak answer and a strong one

> In CI I run terraform init and then terraform apply -auto-approve after the pull request is merged.

> On every pull request the pipeline runs fmt, validate and plan with -detailed-exitcode and -out=tfplan. A guard reads terraform show -json and stops if anything is deleted or replaced. After review and merge, the pipeline applies that saved plan, so what runs is exactly what was approved. State is in S3 with locking, credentials come from OIDC, and a nightly refresh-only plan alerts us to drift.

The weak answer skips review entirely. The strong one covers review, safety, state and credentials, and each part invites a follow up the candidate can answer.

---

## 11. Try This Today

You need nothing but Terraform on your laptop. The `hashicorp/local` provider creates plain files, so nothing costs money.

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "message" {
  type    = string
  default = "hello from terraform"
}

resource "local_file" "note" {
  filename = "${path.module}/note.txt"
  content  = var.message
}
```

*main.tf: checked with terraform fmt and terraform validate.*

- **Exit codes:** run `terraform init`, then `terraform plan -detailed-exitcode -out=tfplan; echo $?`. You will see 2. Apply with `terraform apply tfplan`, plan again and you will see 0.
- **Destroy guard:** run `terraform plan -var message=v2 -out=tfplan`, then the jq filter from section 3. A content change replaces this resource, so the guard lists it.
- **Drift:** edit `note.txt` by hand, then run `terraform plan -refresh-only -detailed-exitcode` and read the drift report.
- **Script it:** save `tf-plan.sh`, point it at the folder and run shellcheck on it.

---

## 12. Key Takeaways

- Terraform automation runs fmt, validate, plan and apply from pipelines, never from laptops.
- Use -input=false, TF_IN_AUTOMATION and -detailed-exitcode, and treat exit 2 as changes, not failure.
- Save the plan, check its JSON for deletes, review it, then apply exactly that file.
- Keep state in a locked remote backend and give pipelines OIDC roles instead of stored keys.
- A nightly refresh-only plan catches console changes before they cause an incident.
- Next up is **AWS CLI Automation**, which shows how to script the aws command safely for the jobs Terraform does not cover.
