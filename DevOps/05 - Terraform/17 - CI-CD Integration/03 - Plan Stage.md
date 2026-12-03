# Plan Stage

*Terraform › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-plan-stage

Aarav worked on the platform team of a logistics company in Gurugram that moved about 60,000 parcels a day. Their CI pipeline had a plan stage, technically. It ran `terraform plan` and printed everything to the job log. On a normal merge request that meant 2,800 lines that nobody scrolled through. Reviewers looked for the last line, saw something like *3 to add, 2 to change, 1 to destroy*, and clicked approve.

One Thursday that single destroy was the orders database. A teammate had renamed the RDS identifier for tidiness, and Terraform could only do that by replacing the instance. Deletion protection stopped the delete, so the apply failed halfway with 11 of 19 changes done. Untangling it delayed evening dispatch for 3,200 parcels by 40 minutes. Two weeks earlier the same plan job had also hung for six hours waiting for a variable value nobody could type. Aarav was asked to fix the plan stage so it actually protected people.

![Map of this topic. A black header node, Plan Stage, points to six parts. The right flags, no prompts and no hangs. Machine checks with show -json and jq. Reading plan symbols, plus, tilde, minus plus and minus. Saving the plan, stale plans and secrets. Checks before plan, fmt and validate. Interview questions, what they really ask.](../images/terraform-plan-stage/1796031279912-620280114.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Plan Stage Is

> 💡 **In one line**
> 
> The plan stage is the pipeline step that runs `terraform plan` without any human input, saves the exact plan to a file, and turns it into something reviewers and scripts can check, so nobody approves a change they have not really seen.

`terraform plan` compares three things: your configuration, the state file and the real infrastructure. It then lists the actions needed to make reality match the code. Nothing is changed. That makes plan the safest and most useful moment in the whole pipeline, because every mistake caught here costs nothing.

A good plan stage does more than run one command. It fails fast on cheap problems, never waits for input, saves the plan for the apply stage, and points out dangerous actions instead of hiding them in line 2,412.

---

## 2. What a Good Plan Stage Checks

![Plan stage in two rows. Top row: terraform init sets up the backend and providers, then fmt and validate run the cheap checks first, then terraform plan saves the plan as tfplan, highlighted in yellow. An arrow goes down to the second row: terraform show -json turns the plan into data, then a risk check looks for deletes and replaces, highlighted in yellow, then a summary and artifact are ready for review, shown in black as the outcome.](../images/terraform-plan-stage/1796031285581-312005811.png)

*Cheap checks first, then the plan, then a machine reading of the plan.*

| Step | Command | What it catches |
|---|---|---|
| Init | terraform init -input=false | Backend access, missing providers, lock file mismatch |
| Format | terraform fmt -check -recursive | Unformatted files, in seconds |
| Validate | terraform validate | Wrong argument names, bad references, type errors |
| Plan | terraform plan -out=tfplan | What will really change in the cloud |
| Risk check | terraform show -json plus jq | Deletes and replacements of important resources |
| Publish | Artifact plus a summary comment | Reviewers see the real impact in one place |

---

## 3. The Plan Command, Flag by Flag

This is the script Aarav's team now runs as `ci/plan.sh`. It passes `shellcheck` cleanly and needs only Terraform, bash and jq.

```bash
#!/usr/bin/env bash
set -euo pipefail

cd infra
terraform init -input=false -no-color
terraform fmt -check -recursive
terraform validate -no-color

set +e
terraform plan -input=false -no-color -lock-timeout=5m -detailed-exitcode -out=tfplan > plan.txt
rc=$?
set -e
cat plan.txt

if [ "$rc" -eq 1 ]; then
  echo "plan failed" >&2
  exit 1
fi

terraform show -json tfplan > plan.json

deletes=$(jq '[(.resource_changes // [])[] | select(.change.actions | index("delete"))] | length' plan.json)
protected=$(jq -r '(.resource_changes // [])[] | select(.change.actions | index("delete")) | select(.type == "aws_db_instance" or .type == "aws_s3_bucket") | .address' plan.json)

echo "changes=$rc deletes=$deletes"

if [ -n "$protected" ] && [ "${ALLOW_DESTROY:-false}" != "true" ]; then
  echo "Plan deletes or replaces protected resources:" >&2
  echo "$protected" >&2
  exit 3
fi
```

*ci/plan.sh: init, checks, plan, then a risk check on the saved plan.*

- **-input=false:** Terraform never waits for typed input. A missing variable becomes an error in seconds instead of a job that hangs for six hours. Setting `TF_INPUT=0` does the same.
- **-no-color:** removes colour codes, so the text is readable in logs and comments.
- **-lock-timeout=5m:** plan also takes the state lock. If another run holds it, wait up to five minutes before failing instead of failing at once.
- **-detailed-exitcode:** 0 means no changes, 1 means an error, 2 means changes. The `set +e` around plan lets the script read code 2 without stopping.
- **-out=tfplan:** saves the exact plan. The apply stage runs `terraform apply tfplan`, so what was reviewed is what runs.
- **exit 3:** a protected resource is being deleted or replaced. The stage fails until a lead sets `ALLOW_DESTROY=true` for that one pipeline run.

Other flags you will meet: `-var-file=prod.tfvars` to pick an environment, `-refresh=false` to skip reading real infrastructure (faster, but it can hide drift, so avoid it in the normal plan stage), and `-target`, which plans only part of the configuration and is meant for exceptional cases, not every pipeline run.

---

## 4. Reading the Plan Symbols

| Symbol | Meaning | How worried to be |
|---|---|---|
| + | Create a new resource | Usually fine; check cost and names |
| ~ | Update in place | Usually fine; check which attribute |
| -/+ | Destroy, then create a replacement | Stop and read; data and IPs can be lost |
| +/- | Create the replacement first, then destroy | Safer replace, from create_before_destroy |
| - | Destroy | Always confirm it is intended |
| <= | Read a data source | Harmless; it only reads |

This is the part of the plan that should have stopped Aarav's team. It comes from a plan against the team's AWS account; your IDs will differ.

```plaintext
  # aws_db_instance.orders must be replaced
-/+ resource "aws_db_instance" "orders" {
      ~ address                  = "orders-prod.c8kq2x1m4n7p.ap-south-1.rds.amazonaws.com" -> (known after apply)
      ~ arn                      = "arn:aws:rds:ap-south-1:123456789012:db:orders-prod" -> (known after apply)
      ~ identifier               = "orders-prod" -> "orders-prod-v2" # forces replacement
        # (41 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.

Saved the plan to: tfplan
```

The words `# forces replacement` point at the exact attribute that cannot be changed in place. For an RDS instance, a new identifier means a brand new database. In a 2,800 line log, this block was easy to miss. A script never misses it.

---

## 5. Machine Checks With terraform show -json

`terraform show -json tfplan` prints the saved plan as JSON. The `resource_changes` list has one entry per resource, and `change.actions` holds values such as `["create"]`, `["update"]`, `["delete"]`, `["delete","create"]` for a replace, or `["no-op"]` when nothing changes. Any action list containing `delete` deserves attention.

When the plan above runs through `ci/plan.sh`, the end of the job log looks like this and the job fails with exit code 3:

```plaintext
changes=2 deletes=1
Plan deletes or replaces protected resources:
aws_db_instance.orders
```

A one line jq query also gives reviewers a short list of every real change, which Aarav's team puts at the top of the merge request comment:

```bash
jq -r '(.resource_changes // [])[] | select(.change.actions != ["no-op"]) | "\(.change.actions | join(",")) \(.address)"' plan.json
```

*Lists every resource that is not a no-op, with its actions.*

```plaintext
delete,create aws_db_instance.orders
update aws_security_group_rule.app_to_orders
create aws_cloudwatch_metric_alarm.orders_cpu
```

![Risk decision after jq reads the actions for every resource, highlighted in yellow. If there is no delete action, the change goes to normal review. If a normal resource type has a delete, it is flagged in the summary. If a protected type such as a database or bucket has a delete, shown in black, the stage fails and a lead decides.](../images/terraform-plan-stage/1796031286678-748298219.png)

*Not every delete is bad, but every delete should be seen.*

> **Note**
> 
> Teams that want richer rules use policy tools such as Open Policy Agent with conftest, or Checkov, on the same plan JSON. The jq check is the smallest useful version of the same idea.

---

## 6. Saving and Passing the Plan Safely

The saved plan travels from the plan stage to the apply stage as a pipeline artifact. Here is the plan job in GitLab CI. The official Terraform image has `terraform` as its entrypoint, so it is cleared, and bash and jq are added because the image is Alpine based.

```yaml
stages:
  - plan
  - apply

plan:
  stage: plan
  image:
    name: hashicorp/terraform:1.17.2
    entrypoint: [""]
  variables:
    TF_IN_AUTOMATION: "true"
  before_script:
    - apk add --no-cache bash jq
  script:
    - bash ci/plan.sh
  artifacts:
    paths:
      - infra/tfplan
      - infra/plan.txt
    expire_in: 3 days
    access: developer
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
```

*.gitlab-ci.yml: the plan job runs on merge requests and keeps the plan for three days.*

- **Plans go stale:** a saved plan records the state it was made from. If anything changes the state before apply, Terraform refuses to apply it.
- **Plans hold secrets:** the plan file can contain sensitive values in readable form, even ones marked `sensitive` in the output. That is why the artifact is limited with `access: developer` and expires in three days.
- **Same version and providers:** apply must use the same Terraform version and provider versions that created the plan. Pin Terraform in the image and commit `.terraform.lock.hcl`.

If someone applies a different change first, the apply stage shows this, and the answer is simply to run the plan stage again:

```plaintext
╷
│ Error: Saved plan is stale
│
│ The given plan file can no longer be applied because the state was changed
│ by another operation after the plan was created.
╵
```

---

## 7. Aarav's Plan Stage, Replayed Properly

A month after the new plan stage went live, another engineer opened a merge request that renamed the orders database again, this time by mistake during a module refactor.

1. **Seconds:** fmt and validate pass.
2. **About a minute:** plan finishes with exit code 2 and saves `tfplan`.
3. **Risk check:** jq finds `["delete","create"]` on `aws_db_instance.orders` and the job fails with exit code 3.
4. **Summary:** the comment lists three changes, with the replace on top.
5. **Fix:** the engineer adds a `moved` block for the refactor and restores the identifier.
6. **New plan:** `0 to add, 2 to change, 0 to destroy`, and the risk check passes.

> 💡 **What changed**
> 
> The plan was always telling the truth. The old stage just made the truth hard to find. The new stage reads the plan with a script, puts the dangerous line at the top, and refuses to continue until a person deals with it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a plan with exit code 2 is normal; it just means there are changes.
- Reality: plan reads real infrastructure and takes the state lock, so it needs proper credentials and can wait on locks.
- Reality: a clean plan shows what will change, not whether the change is a good idea.
- Reality: a saved plan file can contain secrets and must be treated like one.

**❌ Cons**

- Myth: a plan that exits with a non zero code always means failure.
- Myth: plan is offline and touches nothing, so it can run with any credentials.
- Myth: if plan succeeds, the change is safe to merge.
- Myth: the plan file is just a harmless text log.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out -input=false | A missing variable hangs the job for hours | Always run with -input=false or TF_INPUT=0 |
| Not saving the plan with -out | Apply runs a new, unreviewed plan | Save tfplan and apply that file |
| Only reading the summary line | A replace hides behind one destroy | List every non no-op change at the top |
| Using -refresh=false by default | Drift in real infrastructure is not shown | Keep refresh on in the normal plan |
| Public plan artifacts | Secrets in the plan become readable | Restrict access and expire artifacts in days |
| Different versions in plan and apply | Apply rejects the plan or behaves differently | Pin Terraform and commit the lock file |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What should a CI plan stage do? | init, fmt check, validate, plan with -input=false and -out, publish a summary |
| What does -detailed-exitcode return? | 0 no changes, 1 error, 2 changes present |
| What does -/+ mean in a plan? | Destroy and recreate; look for forces replacement on the attribute |
| How do you catch risky deletes automatically? | terraform show -json and check change.actions for delete, or a policy tool |
| What is a stale plan? | State changed after the plan was made, so apply refuses it; re-plan |

#### A weak answer and a strong one

> The plan stage runs terraform plan so we can see what will change before apply.

> The plan stage runs init, fmt check and validate first, then plan with -input=false, a lock timeout, -detailed-exitcode and -out so the exact plan is saved. It converts the plan with terraform show -json and fails if a database or bucket would be deleted or replaced, unless a lead overrides it. A short list of changes goes at the top of the merge request, and the plan artifact is private and short lived because it can hold secrets. That check once stopped an accidental replace of our orders database.

The strong answer names the flags, explains why each one matters and shows a real catch, which is what interviewers want from someone who will own a pipeline.

---

## 11. Try This Today

You can practise every part of this on your own machine for free in about 30 minutes.

- **Set up:** a folder with a `main.tf` that uses the `random` provider: a `random_pet` and a `random_id`. Run `terraform init` and `terraform apply`.
- **Change:** the `length` of the random_pet, which forces replacement, and run `terraform plan -out=tfplan -detailed-exitcode`. Check `echo $?` prints 2 and find the `-/+` line.
- **Inspect:** with `terraform show -json tfplan | jq '.resource_changes[].change.actions'` and spot `["delete","create"]`.
- **Adapt:** the plan script so `random_pet` is your protected type and confirm it exits with 3.
- **Go stale:** by running `terraform apply` without the plan file, then applying the old `tfplan`, and read the stale plan error.

---

## 12. Key Takeaways

- The plan stage runs cheap checks first, then a non interactive plan saved with -out.
- -input=false, -lock-timeout and -detailed-exitcode make plan behave well in automation.
- -/+ with forces replacement is the line that matters most; never rely on the summary alone.
- terraform show -json plus jq or a policy tool turns the plan into checks that never get tired.
- Saved plans go stale and can hold secrets, so keep them private, short lived and on pinned versions.
- Next up is **Apply Stage**, which covers how to apply the approved plan safely, with approvals, locking and what to do when an apply fails halfway.
