# Apply Stage

*Terraform › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-apply-stage

Saanvi was the platform engineer at a bus ticketing startup in Pune. The production stack for the booking API, about 90 resources on AWS in ap-south-1, was managed with Terraform and GitHub Actions. Pull requests showed a plan as a comment, and on merge a job ran `terraform apply -auto-approve` on `main`. It felt simple.

On a Wednesday a pull request that changed one listener rule weight was merged. Its plan, reviewed two days earlier, said *1 to change*. But in between, a teammate had bumped a module version, and someone had edited a target group by hand in the console during an incident. The merge job planned again from scratch and applied whatever it found: *2 to add, 1 to change, 2 to destroy*. It replaced the target group at 7:30 PM, the busiest hour. For 11 minutes the load balancer had no healthy targets, about 3,800 booking attempts failed, and nobody had looked at the plan that actually ran.

Saanvi's lesson from that evening: the apply stage must apply exactly what someone has seen, and nothing else.

![Map of this topic. At the top is Apply Stage in a black box. Below it, inside a dashed box, are six parts in two rows. Top row: saved plan not fresh, apply what was shown, in yellow. The core commands, plan -out, show and apply. A real apply job, GitHub Actions YAML. Bottom row: half done applies, locks, state and reruns, in yellow. Saanvi's fix, the pipeline rebuilt. And interview questions, what they really ask, in grey.](../images/terraform-apply-stage/1796031409971-422147114.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Apply Stage Is

> 💡 **In one line**
> 
> The apply stage is the pipeline job that takes a saved, already reviewed Terraform plan file and runs `terraform apply` on it, so real infrastructure changes in exactly the way the plan described and in no other way.

Every Terraform pipeline has the same shape: format and validate, plan, then apply. The first stages are read only. The apply stage is the only one that creates, updates and deletes real things, so it needs the most care.

A good apply stage has four properties:

- **Exact:** it applies a saved plan file, never a new plan made on the fly.
- **Single:** only one apply runs per state at a time.
- **Gated:** it runs only from the right branch, with the right credentials, and later in this module behind an approval.
- **Loud:** every result is logged and kept, and a failure pages someone.

---

## 2. Fresh Apply vs Saved Plan

There are two ways to write an apply job. They look almost the same in YAML but behave very differently.

|  | Fresh apply | Saved plan apply |
|---|---|---|
| Command | `terraform apply -auto-approve` | `terraform apply tfplan` |
| What runs | A brand new plan made at apply time | The exact plan stored in the file |
| If state or code changed | Silently applies the new diff | Fails with *Saved plan is stale* |
| Can anyone review it first | No, the plan exists only inside the run | Yes, show it, store it, gate it |
| Prompts for yes | No, because of -auto-approve | No, a saved plan never prompts |
| Good for | Throwaway sandboxes | Anything shared, staging and production |

The plan comment on a pull request is a preview made from the branch. The plan that matters is made from `main` after the merge, because that code will run. So plan on `main`, save the file as an artifact, and have the apply job apply that same file.

![Flow of a safe apply pipeline in two rows. First row: merge to main, the push triggers the run. Then the plan job runs plan -out=tfplan. Then the artifact, tfplan and plan.txt, in yellow. Second row: the apply job downloads the same file, in yellow. Then infra changed exactly as planned, in black.](../images/terraform-apply-stage/1796031410843-414433984.png)

*The plan job and the apply job share one file. Nothing gets planned twice.*

---

## 3. The Core Commands

Three commands do all the work. Run them in a folder with any Terraform code to see the behaviour for yourself.

```bash
terraform plan -input=false -lock-timeout=5m -out=tfplan
terraform show -no-color tfplan > plan.txt
terraform apply -input=false -lock-timeout=5m tfplan
```

*`-out` saves the plan as a binary file. `show` turns it into readable text for humans and logs. `apply tfplan` runs exactly that plan.*

- **-input=false:** never wait for typed input. A missing variable fails fast instead of hanging until the job times out.
- **-lock-timeout=5m:** if another run holds the state lock, wait up to five minutes instead of failing at once.
- **-out=tfplan:** stores the planned actions and variable values, so treat the file as sensitive.

Notice there is no `-auto-approve` on the last line. When you pass a saved plan file, Terraform does not ask for confirmation, because the plan itself is the approval. Here is the output from Terraform 1.17 on a Mac; your IDs will differ.

```plaintext
Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tfplan"

terraform_data.api: Creating...
terraform_data.web: Creating...
terraform_data.api: Creation complete after 0s [id=bd1f7272-beed-5cd9-2117-c767448fedb9]
terraform_data.web: Creation complete after 0s [id=47528b19-7e30-ce85-ed15-86264c224337]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

#### The safety net: stale plans

If anything writes to the state after the plan was made, the saved file is refused. This is exactly the check Saanvi's old pipeline did not have. Same machine, after another apply changed the state:

```plaintext
╷
│ Error: Saved plan is stale
│
│ The given plan file can no longer be applied because the state was changed
│ by another operation after the plan was created.
╵
```

The command exits with code 1 and changes nothing. The fix is never to force it. You plan again, look at the new plan, and apply that.

---

## 4. A Complete Apply Job in GitHub Actions

This is a production workflow for one stack in `infra/prod`. It passes `actionlint` cleanly. The plan job and apply job are separate, and the apply job uses the plan file from the same run.

```yaml
name: terraform-prod

on:
  push:
    branches: [main]
    paths: ["infra/prod/**"]

permissions:
  contents: read
  id-token: write

concurrency:
  group: terraform-prod
  cancel-in-progress: false

env:
  TF_IN_AUTOMATION: "true"
  TF_INPUT: "false"

jobs:
  plan:
    runs-on: ubuntu-24.04
    defaults:
      run:
        shell: bash
        working-directory: infra/prod
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
          terraform_wrapper: false
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111111111111:role/gha-terraform-prod
          aws-region: ap-south-1
      - run: terraform init
      - run: terraform plan -lock-timeout=5m -out=tfplan
      - run: terraform show -no-color tfplan > plan.txt
      - uses: actions/upload-artifact@v4
        with:
          name: tfplan-${{ github.run_id }}
          path: |
            infra/prod/tfplan
            infra/prod/plan.txt
          retention-days: 3

  apply:
    needs: plan
    runs-on: ubuntu-24.04
    environment: production
    defaults:
      run:
        shell: bash
        working-directory: infra/prod
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
          terraform_wrapper: false
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111111111111:role/gha-terraform-prod
          aws-region: ap-south-1
      - uses: actions/download-artifact@v4
        with:
          name: tfplan-${{ github.run_id }}
          path: infra/prod
      - run: terraform init
      - run: terraform apply -lock-timeout=5m tfplan 2>&1 | tee apply.log
      - if: always()
        uses: actions/upload-artifact@v4
        with:
          name: apply-log-${{ github.run_id }}
          path: infra/prod/apply.log
          retention-days: 30
```

*.github/workflows/terraform-prod.yml*

The lines that matter most:

- **concurrency:** queues runs for this stack instead of running two at once. `cancel-in-progress: false` matters, because cancelling an apply halfway is worse than waiting.
- **id-token: write:** lets the job get a short lived OIDC token, which `configure-aws-credentials` swaps for temporary AWS credentials. No access keys are stored in GitHub.
- **terraform_wrapper: false:** keeps plain Terraform output and exit codes instead of the action's wrapper.
- **environment: production:** ties the apply job to a GitHub environment. The next topic uses this to add required reviewers.
- **shell: bash:** this one is easy to miss. With an explicit `shell: bash`, GitHub runs steps with `-eo pipefail`, so a failed `terraform apply` piped into `tee` still fails the step. Without it, the pipe returns the exit code of `tee`, which is 0.
- **terraform init in both jobs:** each job gets a fresh runner. The committed `.terraform.lock.hcl` makes both download the same providers.
- **retention-days: 3:** the plan file can hold secrets, so keep it short lived. Keep the apply log longer for audits.

A failed apply should never be a quiet red cross. Add a last step that posts to the team channel on failure:

```yaml
      - if: failure()
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
        run: |
          curl -sS -X POST -H 'Content-Type: application/json' \
            -d "{\"text\":\"Terraform apply FAILED on prod: ${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}\"}" \
            "$SLACK_WEBHOOK_URL"
```

*Append this as the last step of the apply job.*

---

## 5. What Happens Inside One Apply

Every `terraform apply tfplan` follows a fixed sequence. Knowing it helps you read failures.

![Steps inside one terraform apply, in two rows. First row: terraform init, install providers. Take lock, wait if busy. Stale check, has the state changed, in yellow. Second row, reached when the plan is still valid: cloud API calls to create, update and delete. Then save state and release the lock, in black.](../images/terraform-apply-stage/1796031411515-717621051.png)

*The stale check and the lock are what make a saved plan safe in a shared pipeline.*

Terraform runs independent changes in parallel, 10 at a time by default, and respects dependencies between resources. It keeps track of every resource it finishes and saves them to state, so even a run that fails halfway records what it did. This is what a healthy apply looks like in the job log for Saanvi's listener change; your IDs will differ.

```plaintext
aws_lb_listener_rule.bookings: Modifying... [id=arn:aws:elasticloadbalancing:ap-south-1:111111111111:listener-rule/app/booking-alb/6d0ecf831eec9f09/2a1b3c4d5e6f7a8b/9c0d1e2f3a4b5c6d]
aws_lb_listener_rule.bookings: Modifications complete after 1s [id=arn:aws:elasticloadbalancing:ap-south-1:111111111111:listener-rule/app/booking-alb/6d0ecf831eec9f09/2a1b3c4d5e6f7a8b/9c0d1e2f3a4b5c6d]

Apply complete! Resources: 0 added, 1 changed, 0 destroyed.
```

---

## 6. When an Apply Fails Halfway

Applies call real cloud APIs, so they fail for real reasons: a quota limit, a name already taken, a missing IAM permission. Terraform does not roll back. Resources that depend on the failed one are skipped, everything that finished is saved to state, and the command exits with code 1.

1. **Read the error.** The apply log artifact shows which resource failed and why.
2. **Do not rerun the old plan file.** State has changed, so it is stale anyway.
3. **Fix the cause** in code or in the account, for example raise a quota or add a permission.
4. **Run the pipeline again.** The fresh plan shows only what is left, because finished resources are already in state.
5. **Leftover lock?** Only if the runner was killed. Run `terraform force-unlock LOCK_ID` once you confirm no other run is active.

Apply flags worth knowing for CI:

| Flag or variable | What it does | When to use it |
|---|---|---|
| `-input=false` or `TF_INPUT=false` | Never prompt for input | Always in CI |
| `-lock-timeout=5m` | Wait for a busy lock | Shared state with more than one pipeline |
| `-parallelism=5` | Limit concurrent operations (default 10) | APIs that throttle, like large IAM or DNS changes |
| `TF_IN_AUTOMATION=true` | Drops hints about running commands by hand | Always in CI |
| `-auto-approve` | Skips the yes prompt on a fresh plan | Sandboxes only; not needed with a saved plan |

> **Note**
> 
> Exit codes are simple for apply: 0 means success and 1 means an error. The `-detailed-exitcode` flag with exit code 2 for pending changes belongs to `terraform plan`, not apply.

---

## 7. Saanvi's Pipeline, Rebuilt

Over one sprint Saanvi rebuilt the booking stack pipeline using the workflow above:

1. Removed `terraform apply -auto-approve` from every non sandbox workflow.
2. Split the merge workflow into a plan job and an apply job joined by a three day artifact.
3. Added a `concurrency` group per state so two merges queue instead of racing.
4. Set `shell: bash` so piped commands fail properly, and kept the apply log for 30 days.
5. Moved from stored access keys to an OIDC role that only the `main` branch could assume.
6. Added a Slack alert on failure.

Five weeks later two pull requests merged three minutes apart. The second run queued behind the first and applied cleanly. Another day, a teammate ran a manual apply from a laptop during a run. The pipeline's apply failed with *Saved plan is stale*, the Slack alert fired, and a rerun four minutes later applied the correct change. No surprise destroys reached production again.

> 💡 **What changed**
> 
> The Terraform code did not change at all. The contract of the apply stage did: one saved plan, one run at a time, loud on failure. That turns a scary job into a boring one.

---

## 8. Common Myths

**✅ Pros**

- Reality: the PR plan is a preview; the plan made on main after merge is what should be applied.
- Reality: a saved plan file applies without a prompt, so -auto-approve is not needed with it.
- Reality: a failed apply keeps what it finished in state, and a fresh plan picks up the rest.
- Reality: cancelling an apply midway can leave a lock and half made resources, so queue instead.

**❌ Cons**

- Myth: if the PR plan looked fine, applying fresh after merge is just as safe.
- Myth: you always need -auto-approve for Terraform to run in CI.
- Myth: a failed apply rolls everything back automatically.
- Myth: the newest run should cancel the older one to save time.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying with -auto-approve on merge | A different, unreviewed diff runs | Save the plan and apply that file |
| Piping apply into tee without pipefail | A failed apply shows as a green step | Set `shell: bash` or `set -o pipefail` |
| No concurrency group | Two applies race on one state | One concurrency group per state |
| Different Terraform version in plan and apply jobs | The plan file is rejected or behaves oddly | Pin one version for both jobs |
| Rerunning a failed job with the old plan | It fails as stale and wastes time | Rerun the whole workflow so it plans again |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why apply a saved plan instead of a fresh apply? | What runs is exactly what was reviewed; stale check catches changed state |
| What does Saved plan is stale mean? | State changed after the plan; plan again, never force |
| How do you stop two applies at once? | State locking plus a CI concurrency group per state |
| What happens if apply fails halfway? | No rollback, finished resources saved in state, fix and plan again |
| How does the apply job get AWS access? | OIDC to a role limited to main, no long lived keys |

#### A weak answer and a strong one

> In the pipeline we run terraform apply with auto approve after the PR is merged, and the reviewers already saw the plan in the PR.

> Our plan job saves tfplan as a short lived artifact and the apply job applies that exact file, so nothing unreviewed runs. If state changes in between, Terraform refuses the file as stale and we plan again. Runs share a concurrency group per state, use an OIDC role, and a failed apply posts to Slack. We moved to this after a fresh apply replaced a target group nobody had reviewed.

The strong answer names the mechanism, the failure it prevents and a real reason the team changed.

---

## 11. Try This Today

See every behaviour here for free on your laptop in about 20 minutes. No cloud account needed.

- **Set up:** make a folder with a `main.tf` holding one `terraform_data` resource with `input = "v1"`, then run `terraform init`.
- **Saved plan:** run `terraform plan -out=tfplan` and then `terraform apply tfplan`. Notice there is no prompt.
- **Stale plan:** make a second plan with `-out=old.tfplan`, change the input to `v2`, run `terraform apply -auto-approve`, then try `terraform apply old.tfplan` and read the error.
- **Pipeline:** push the folder to a public GitHub repository and adapt the workflow above without the AWS step. Actions minutes are free for public repositories.

---

## 12. Key Takeaways

- The apply stage is the only stage that changes real infrastructure, so it gets the strictest rules.
- Plan once on main, save the file, and apply that exact file. Never re-plan inside the apply job.
- A saved plan does not prompt, and a stale one is refused, which is a feature, not a bug.
- Use a concurrency group per state, OIDC credentials, pinned versions and pipefail.
- A failed apply does not roll back. Read the log, fix the cause and let a fresh plan finish the job.
- Next up is **Approval Workflow**, which adds a required human check between the saved plan and the apply job.
