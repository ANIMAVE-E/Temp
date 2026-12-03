# Approval Workflow

*Terraform › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-approval-workflow

Advik ran infrastructure for a healthtech startup in Hyderabad that let 2 lakh patients book doctor appointments. The team had done the right thing on paper: the Terraform apply job on `main` waited for approval in a GitHub environment called `production`. But all 14 engineers were listed as reviewers, the person who merged could approve their own run, and the plan was buried in a job log about 3,000 lines long.

One Friday evening a small pull request renamed the Redis replication group to match a new naming rule. A teammate approved the apply 38 seconds after it paused. Nobody saw the line near the end of the log that said *1 to add, 0 to change, 1 to destroy*. Renaming a replication group forces a replacement, so the session cache was deleted and rebuilt. About 9,200 logged in users were thrown out mid booking, and support tickets kept coming for two hours.

The approval gate had existed the whole time. It just did not mean anything. This topic is about building one that does.

![Map of this topic. At the top is Approval Workflow in a black box. Below it, inside a dashed box, are six parts in two rows. Top row: where the gate sits, between plan and apply, in yellow. GitHub environments, reviewers and rules. A readable plan, summary and destroy flag. Bottom row: what approvers check, a short checklist, in yellow. Other CI tools, GitLab, Jenkins and Atlantis. And interview questions, what they really ask, in grey.](../images/terraform-approval-workflow/1796031595830-290592329.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Approval Workflow Is

> 💡 **In one line**
> 
> An approval workflow is a required human checkpoint in the pipeline, after Terraform has saved a plan and before the apply job may run it, where a named, limited set of people reads the plan and explicitly approves or rejects it.

Code review on a pull request answers one question: is this code good? The approval answers a different one: is this exact change, against the real production state, right now, safe? Those can have different answers. A clean refactor can still plan a destroy because a resource name changed, and only the plan made from `main` shows it.

A useful approval has three parts: the right people, a plan they can actually read, and a link between what they approved and what runs. Miss any one and the gate becomes a button people click to make the pipeline continue.

---

## 2. Where the Gate Sits

The gate belongs on the apply job, after the plan job has saved `tfplan` and published a readable summary. The apply job then uses the same file, so what was approved is exactly what runs. If the state changed while the job waited, Terraform rejects the file as stale, which protects slow approvals too.

![Approval flow from top to bottom. The plan job saves tfplan. Then a plan summary with counts and the full diff. Then the environment gate where the job pauses, in yellow. From the gate two paths split. If a reviewer approves, the approved box applies the same tfplan, in black. If a reviewer rejects, the rejected box shows nothing changes, in grey.](../images/terraform-approval-workflow/1796031597270-848822264.png)

*The approval sits between a saved plan and the apply of that same plan.*

---

## 3. Setting Up a GitHub Environment

In GitHub Actions, an approval is a protection rule on an environment. You create it under *Settings, Environments*, or with the REST API. Any job with `environment: production` pauses until the rules pass. These are the rules that matter:

| Protection rule | What it does | Recommended for production |
|---|---|---|
| Required reviewers | Up to 6 people or teams; one approval releases the job | A small team of 3 to 5 who know the stack |
| Prevent self review | The person who triggered the run cannot approve it | Always on |
| Wait timer | Delays the job by up to 43,200 minutes | Only for risky changes, such as destroys |
| Deployment branches | Only listed branches or tags may deploy | Protected branches only, so just `main` |
| Environment secrets and variables | Values only jobs in this environment can read | Production role ARN and webhook URLs |

Environments are free on public repositories. Private repositories need a paid plan, and required reviewers are not available on every tier, so check yours. Doing this through the API keeps it reviewable. First find the team ID, then apply the settings:

```bash
gh api orgs/your-org/teams/platform-leads --jq .id
gh api --method PUT repos/your-org/infra/environments/production --input env.json --jq '.protection_rules[].type'
```

*Needs a token with admin rights on the repository.*

```json
{
  "wait_timer": 0,
  "prevent_self_review": true,
  "reviewers": [
    { "type": "Team", "id": 9184403 }
  ],
  "deployment_branch_policy": {
    "protected_branches": true,
    "custom_branch_policies": false
  }
}
```

*env.json*

The first command prints the team ID, which goes into `env.json`. The second prints the rule types now active on the environment; your team ID will differ:

```plaintext
9184403
required_reviewers
branch_policy
```

> **Note**
> 
> A job waiting for review fails after 30 days. A run that sits that long has a plan that is almost certainly stale anyway, so let it expire and plan again.

---

## 4. A Plan Approvers Can Actually Read

Advik's approver had to scroll a raw log. The fix is to write the plan into the job summary, with the counts as the heading and a warning when anything is deleted or replaced. The workflow below also sends any plan with a destroy to a stricter environment. It passes `actionlint` cleanly.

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

jobs:
  plan:
    runs-on: ubuntu-24.04
    outputs:
      destroys: ${{ steps.summary.outputs.destroys }}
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
          role-to-assume: arn:aws:iam::111111111111:role/gha-terraform-plan
          aws-region: ap-south-1
      - run: terraform init -input=false
      - run: terraform plan -input=false -lock-timeout=5m -out=tfplan
      - id: summary
        run: |
          terraform show -json tfplan > plan.json
          count() { jq "[(.resource_changes // [])[] | select(.change.actions | index(\"$1\"))] | length" plan.json; }
          add=$(count create)
          change=$(count update)
          destroy=$(count delete)
          echo "destroys=$destroy" >> "$GITHUB_OUTPUT"
          {
            echo "## Production plan: $add to add, $change to change, $destroy to destroy"
            if [ "$destroy" -gt 0 ]; then
              echo "> [!WARNING]"
              echo "> This plan deletes or replaces $destroy resource(s)."
            fi
            echo '```'
            terraform show -no-color tfplan
            echo '```'
          } >> "$GITHUB_STEP_SUMMARY"
      - uses: actions/upload-artifact@v4
        with:
          name: tfplan-${{ github.run_id }}
          path: infra/prod/tfplan
          retention-days: 3

  apply:
    needs: plan
    runs-on: ubuntu-24.04
    environment: ${{ needs.plan.outputs.destroys == '0' && 'production' || 'production-destroy' }}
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
          role-to-assume: arn:aws:iam::111111111111:role/gha-terraform-apply
          aws-region: ap-south-1
      - uses: actions/download-artifact@v4
        with:
          name: tfplan-${{ github.run_id }}
          path: infra/prod
      - run: terraform init -input=false
      - run: terraform apply -input=false -lock-timeout=5m tfplan
```

*.github/workflows/terraform-prod.yml*

- **terraform show -json:** turns the binary plan into JSON. Each entry in `resource_changes` has an `actions` list such as `["update"]` or `["delete","create"]` for a replacement.
- **count():** a small shell function that uses `jq` to count changes containing a given action. A replacement counts once as add and once as destroy, which matches what Terraform prints.
- **GITHUB_STEP_SUMMARY:** markdown written here appears on the run page above the logs. The approver sees the counts and a warning box before clicking anything.
- **environment expression:** the apply job picks `production` when there are no destroys and `production-destroy` otherwise. Both pause, but with different reviewers.
- **two IAM roles:** the plan job uses a read only role; only the apply job, after approval, gets a role that can change things.

You can test the counting locally. Save a plan that replaces one `terraform_data` resource, then run the same filter for each action:

```bash
terraform show -json tfplan > plan.json
for a in create update delete; do
  jq "[(.resource_changes // [])[] | select(.change.actions | index(\"$a\"))] | length" plan.json
done
```

```plaintext
1
0
1
```

One add, no updates and one destroy, so the summary reads *1 to add, 0 to change, 1 to destroy* with a warning, and the apply job goes to `production-destroy`.

![Decision flow from top to bottom. The plan job counts delete actions. A yellow decision asks: any destroys? If zero, the job goes to the production environment, where the platform-leads team approves. If one or more, it goes to production-destroy, with senior reviewers and a wait timer. Both paths lead to the apply job, which runs the saved plan, in black.](../images/terraform-approval-workflow/1796031603050-221803864.png)

*Routine changes get a light gate. Anything that deletes gets a stricter one.*

---

## 5. What a Good Approver Checks

Approving is a real task, not a formality. Advik wrote this checklist into the pull request template so every approver followed it:

1. **Read the counts first.** Do add, change and destroy match what the pull request claims to do?
2. **Search for must be replaced.** Terraform marks the attribute that forces it with *# forces replacement*.
3. **Check stateful resources by name.** Databases, caches, buckets, DNS zones and KMS keys deserve a second look.
4. **Look for surprises.** Changes to resources the pull request never touched usually mean drift or a module upgrade.
5. **Confirm timing.** Is this the right hour for the change, and is someone around if it goes wrong?
6. **Reject freely.** A rejection costs a few minutes. A wrong approval can cost a weekend.

---

## 6. Approvals in Other Tools

Every serious CI or Terraform tool has the same idea under a different name.

| Tool | How the approval works | Who can approve |
|---|---|---|
| GitHub Actions | Environment with required reviewers pauses the job | Listed users or teams |
| GitLab CI | Manual job on a protected environment, with deployment approvals on paid tiers | Users allowed on the protected environment |
| Jenkins | `input` step in the pipeline pauses for a click | Names in the `submitter` parameter |
| Azure DevOps | Approvals and checks on an environment | Named approvers or groups |
| HCP Terraform | Run waits for Confirm and apply when auto apply is off | Users with apply permission on the workspace |
| Atlantis | `atlantis apply` comment, gated by `apply_requirements: [approved, mergeable]` | Whoever can approve the pull request |

---

## 7. Advik's Gate, Rebuilt

The following week Advik cut the `production` reviewers from 14 people to a `platform-leads` team of four, turned on prevent self review and limited deployments to protected branches. The workflow above added the plan summary and a second environment, `production-destroy`, with two senior reviewers and a 15 minute wait timer.

Two months later a refactor moved the production RDS parameter group into a module. Terraform saw the old address disappear and a new one appear, so the plan destroyed and recreated it. The run went straight to `production-destroy`, and the summary opened with a warning: 1 to destroy. The reviewer saw it within a minute, rejected the run and asked for a `moved` block so Terraform would treat it as the same object. The fixed change planned *0 to destroy* and applied cleanly the same afternoon.

> 💡 **What changed**
> 
> The button stayed the same. What changed was who could press it, what they saw before pressing it, and which changes needed a stricter button. An approval is only as good as the information and people behind it.

---

## 8. Common Myths

**✅ Pros**

- Reality: code review checks the code; the approval checks the real plan against real state.
- Reality: a small group that reads plans beats a big group that clicks approve.
- Reality: gates belong where mistakes are costly; dev and sandboxes usually apply on merge.
- Reality: approving the saved plan file ties the approval to exactly what runs.

**❌ Cons**

- Myth: if the pull request was reviewed, a production approval adds nothing.
- Myth: more approvers means more safety.
- Myth: every environment, even dev, needs a manual approval.
- Myth: approving the job is enough even if apply makes a fresh plan.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Whole team as reviewers | Approval becomes a rubber stamp | A small team that owns the stack |
| Self review allowed | The author approves their own change | Turn on prevent self review |
| Plan only in raw logs | Destroys hide on line 2,870 | Write counts and diff to the job summary |
| Gate on a job that re-plans | What runs is not what was approved | Gate an apply of the saved tfplan |
| Same rules for every change | Risky destroys get the same quick click | Route destroys to a stricter environment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you add an approval to a Terraform pipeline? | Environment protection rule on the apply job, saved plan, readable summary |
| Why is PR review not enough? | The real plan comes from main and live state; renames and drift show only there |
| How do you stop rubber stamping? | Few reviewers, prevent self review, plan summary, checklist |
| How would you treat destroys differently? | Count delete actions with terraform show -json and route to a stricter gate |
| What if approval takes hours? | Saved plan goes stale if state changed; plan again |

#### A weak answer and a strong one

> We use a manual approval step before apply in production so someone has to click approve.

> The apply job uses a GitHub environment with a four person team, prevent self review and main only deployments. The plan job writes the counts and diff to the job summary, and counts delete actions with terraform show -json. Any destroy routes the run to a stricter environment with senior reviewers and a wait timer. The apply runs the exact saved plan, so the approval covers exactly what changes. We built this after a rename replaced our session cache.

The strong answer shows the approval is wired to the saved plan and designed so people actually read it.

---

## 11. Try This Today

This costs nothing on a public GitHub repository and takes about 30 minutes.

- **Create:** a public repository and an environment called `production` with yourself as required reviewer.
- **Workflow:** add a job with `environment: production` that runs `terraform apply tfplan` on a `terraform_data` resource. Use the summary step above, without the AWS steps.
- **Watch:** push to `main`, see the job pause, read your summary and approve it.
- **Break it:** add `triggers_replace` to the resource, push again, and confirm the run routes to a `production-destroy` environment with the warning.

---

## 12. Key Takeaways

- An approval is a human checkpoint between a saved plan and the apply of that exact plan.
- In GitHub Actions it is an environment with required reviewers, prevent self review and branch limits.
- Make the plan readable: counts in the job summary and a loud warning for destroys.
- Route destroys to a stricter environment, and keep reviewer lists small and informed.
- A slow approval is safe because a stale plan is refused.
- Next up is **Environment Separation**, which gives dev, staging and production their own state, credentials and pipeline paths so a mistake in one cannot reach another.
