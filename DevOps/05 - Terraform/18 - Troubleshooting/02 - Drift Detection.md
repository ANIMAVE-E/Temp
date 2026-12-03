# Drift Detection

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-drift-detection

Esha ran the cloud platform for an online test prep company in Pune. On a results night at 2 AM, with 60,000 students refreshing the site, database CPU touched 98%. The engineer on call opened the AWS console and resized the RDS instance from db.t4g.large to db.r6g.xlarge. The same night a developer added an SSH rule open to 0.0.0.0/0 on the web security group "just for ten minutes" to debug a server. Both changes fixed the moment. Neither ever reached the Terraform code.

Nineteen days later Esha applied a small tag change. The plan was 40 lines long and the reviewer skimmed it. Because the code still said db.t4g.large and had `apply_immediately = true`, the apply shrank the database during a 7 PM mock test. Pages slowed to a crawl for 11 minutes and 2,300 answer submissions failed. The same apply quietly removed the SSH rule, which was good, except nobody had known port 22 was open to the internet for 19 days. Both problems had one cause: drift that nobody was looking for.

![Map of this topic. At the top is Drift Detection in a black box. Below it are six parts in two rows inside a dashed box. Top row: what drift is, reality differs from code, in yellow. Where it comes from, the console, scaling and scripts. Refresh only plans and detailed exit codes. Bottom row: scheduled checks, a nightly pipeline and alerts, in yellow. Fixing drift by reverting, accepting or ignoring. And interview questions, what they really ask, in grey.](../images/terraform-drift-detection/1796031342395-729141093.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Drift Is

> 💡 **In one line**
> 
> Drift is any difference between the real infrastructure and what Terraform last recorded in state, usually caused by changes made outside Terraform, and drift detection is the habit of finding it on a schedule instead of during your next apply.

Terraform keeps three pictures of your system: the **code** you wrote, the **state** it saved after the last apply, and the **real objects** in the cloud. When all three agree, a plan says *No changes*. Drift is when the real objects move away from the other two.

Drift itself is not always bad. The 2 AM resize was the right call. The problem is *unknown* drift, because the next apply will undo it without asking, exactly as it did to Esha.

---

## 2. Where Drift Comes From

| Source | Example | Usually means |
|---|---|---|
| Console hotfix during an incident | RDS resized at 2 AM | Accept it into code |
| Debug shortcut | SSH open to 0.0.0.0/0 | Revert it, then ask why it was needed |
| Autoscaling and controllers | ASG desired capacity changes all day | Ignore that attribute on purpose |
| Another tool or team | A script adds tags, a security tool edits policies | Agree who owns which attribute |
| Deleted outside Terraform | Someone removes an S3 lifecycle rule | Recreate it with a normal apply |
| Provider or API defaults | The cloud starts returning a new default value | Pin provider versions and read changelogs |

> **Note**
> 
> Drift detection only covers objects Terraform already manages. A whole EC2 instance created by hand in the console is invisible to it. Finding unmanaged resources needs other tools such as AWS Config or a tag audit.

---

## 3. How Terraform Sees Drift

Every plan begins with a **refresh**: Terraform asks the cloud API for the current value of every attribute of every managed object and compares it with state. What happens next depends on the mode.

![How Terraform sees drift. Real infrastructure, what the cloud API reports, and the state file, the last known values, both feed into refresh, which reads every managed object, shown in yellow. Refresh leads to the drift report, changed outside Terraform, in black. Refresh also feeds the normal plan, together with your code, the desired values. The normal plan leads to proposed actions that make reality match the code, in grey.](../images/terraform-drift-detection/1796031348015-220120050.png)

*A refresh only plan stops at the drift report. A normal plan goes on to propose undoing the drift.*

- **Refresh only plan:** shows what changed outside Terraform and proposes nothing. It is the safe way to look.
- **Normal plan:** compares the code with refreshed reality and proposes actions to make reality match the code, which silently includes reverting drift.
- **terraform refresh:** still exists but is deprecated. It updates state with no review, which is why `apply -refresh-only` replaced it.

---

## 4. Detecting Drift With plan -refresh-only

```bash
terraform plan -refresh-only
```

*Read only. It needs the state lock briefly but never changes cloud objects or state.*

This is what Esha's stack would have shown on the morning after the incident. It is from Terraform 1.17 with AWS provider 6.x; IDs will differ.

```plaintext
aws_security_group.web: Refreshing state... [id=sg-0a1b2c3d4e5f67890]
aws_db_instance.exam: Refreshing state... [id=db-7KQ2XJ4M5N6P7R8S9T0UVWXYZA]

Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # aws_db_instance.exam has changed
  ~ resource "aws_db_instance" "exam" {
        id                                    = "db-7KQ2XJ4M5N6P7R8S9T0UVWXYZA"
        identifier                            = "exam-prod"
      ~ instance_class                        = "db.t4g.large" -> "db.r6g.xlarge"
        # (61 unchanged attributes hidden)
    }

  # aws_security_group.web has changed
  ~ resource "aws_security_group" "web" {
        id                     = "sg-0a1b2c3d4e5f67890"
      ~ ingress                = [
          + {
              + cidr_blocks      = [
                  + "0.0.0.0/0",
                ]
              + description      = "temp debug"
              + from_port        = 22
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = []
              + self             = false
              + to_port          = 22
            },
            # (1 unchanged element hidden)
        ]
        name                   = "web-prod"
        # (7 unchanged attributes hidden)
    }

This is a refresh-only plan, so Terraform will not take any actions to undo
these. If you were expecting these changes then you can apply this plan to
record the updated values in the Terraform state without changing any remote
objects.
```

- **# ... has changed:** an attribute moved. A line saying *has been deleted* means the object is gone entirely.
- **old -> new:** the left side is what state remembers, the right side is reality now.
- **+ inside a list:** an element was added outside Terraform, here the SSH rule.

---

## 5. Exit Codes for Automation

A human reads the plan. A pipeline reads the exit code. With `-detailed-exitcode`, Terraform returns **0** for no changes, **1** for an error and **2** for changes found.

```bash
#!/usr/bin/env bash
set -uo pipefail

terraform init -input=false > /dev/null
terraform plan -refresh-only -detailed-exitcode -input=false -no-color -lock-timeout=5m > drift.txt
code=$?

case "$code" in
  0) echo "No drift" ;;
  2) echo "Drift found"
     grep -E '^  # .* has (changed|been deleted)' drift.txt ;;
  *) echo "Plan failed"
     cat drift.txt ;;
esac
exit "$code"
```

*drift.sh: there is no set -e, so the script can read exit code 2 instead of stopping on it.*

```plaintext
Drift found
  # aws_db_instance.exam has changed
  # aws_security_group.web has changed
```

Use the refresh only form when you want pure drift. A normal `terraform plan -detailed-exitcode` on the main branch also returns 2 for code that was merged but never applied, which is worth knowing too, so some teams run both.

---

## 6. Scheduled Drift Detection in CI

Esha's fix was a nightly job that runs before office hours, one job per stack, and opens a GitHub issue when anything drifts.

![Scheduled drift pipeline. A cron job at 7 AM IST runs one job per stack. It runs plan -refresh-only with -detailed-exitcode, shown in yellow. Exit 0 means no drift and the job passes quietly. Exit 2 means drift found and an issue is opened with details, in yellow, and then the owner decides to revert, accept or ignore, in black. Exit 1 means a plan error, the job fails and you check access, in grey.](../images/terraform-drift-detection/1796031350743-540539149.png)

*Three exit codes, three clear outcomes.*

```yaml
name: drift-check

on:
  schedule:
    - cron: "30 1 * * *"
  workflow_dispatch:

permissions:
  contents: read
  id-token: write
  issues: write

jobs:
  drift:
    runs-on: ubuntu-24.04
    strategy:
      fail-fast: false
      matrix:
        stack: [network, database, web]
    defaults:
      run:
        working-directory: infra/prod/${{ matrix.stack }}
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-plan
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
          terraform_wrapper: false
      - run: terraform init -input=false
      - id: plan
        run: |
          set +e
          terraform plan -refresh-only -detailed-exitcode -input=false \
            -no-color -lock-timeout=5m > drift.txt
          echo "exitcode=$?" >> "$GITHUB_OUTPUT"
      - if: steps.plan.outputs.exitcode == '1'
        run: cat drift.txt && exit 1
      - if: steps.plan.outputs.exitcode == '2'
        env:
          GH_TOKEN: ${{ github.token }}
        run: gh issue create --title "Drift in ${{ matrix.stack }}" --body-file drift.txt
```

*.github/workflows/drift-check.yml*

- **cron: "30 1 * * *":** GitHub schedules run in UTC, so 01:30 UTC is 7 AM IST.
- **gha-terraform-plan:** a role that can read every resource and the state, and write only the lock file. It cannot change infrastructure.
- **set +e:** GitHub runs bash with `-e`, which would stop the step on exit code 2 before it is recorded.
- **terraform_wrapper: false:** turns off the setup action's wrapper script so the plain Terraform binary runs.

If your team uses HCP Terraform, its paid plans include health assessments that run drift detection on a schedule for each workspace, so you may not need this workflow.

---

## 7. Deciding What to Do With Drift

Finding drift is half the job. Every finding needs an owner and one of three decisions. First, find out who made the change and why.

```bash
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=ResourceName,AttributeValue=exam-prod \
  --max-results 5 \
  --query 'Events[].[EventTime,EventName,Username]' --output table
```

```plaintext
-------------------------------------------------------------
|                       LookupEvents                        |
+----------------------------+-------------------+----------+
|  2026-10-21T20:34:11+00:00 |  ModifyDBInstance |  rohit.k |
+----------------------------+-------------------+----------+
```

| Decision | When | How |
|---|---|---|
| Revert | The change was a mistake or a risk | Run a normal plan and apply; Terraform puts the code values back |
| Accept | The change was right and should stay | Edit the code to match, then plan should say No changes |
| Ignore | Something else owns that attribute by design | Add it to lifecycle ignore_changes |
| Record only | Rare: state must catch up before a refactor | terraform apply -refresh-only after review |

For the database, Esha accepted the change by updating the code. For the autoscaling group, whose desired capacity changes all day, ignoring it was correct.

```hcl
resource "aws_db_instance" "exam" {
  identifier                  = "exam-prod"
  engine                      = "postgres"
  instance_class              = "db.r6g.xlarge"
  allocated_storage           = 200
  username                    = "examadmin"
  manage_master_user_password = true
}

resource "aws_autoscaling_group" "web" {
  name                = "web-prod"
  min_size            = 2
  max_size            = 12
  desired_capacity    = 2
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}
```

*Accept the resize in code, and let autoscaling own desired_capacity.*

#### The same story, done properly

1. **7 AM:** the nightly job exits with code 2 and opens an issue listing two drifted resources.
2. **Who and why:** CloudTrail shows the 2 AM ModifyDBInstance and AuthorizeSecurityGroupIngress calls.
3. **Revert the risk:** a normal apply removes the SSH rule the same morning, not 19 days later.
4. **Accept the fix:** a pull request changes instance_class to db.r6g.xlarge.
5. **Confirm:** the next night's run exits with code 0.
6. **Close the gap:** the incident runbook now says every console change gets a follow up pull request within a day.

> 💡 **What changed**
> 
> The console change still happened at 2 AM, because during an incident it should. What changed was that drift became visible within hours, with a name and a reason attached, instead of being discovered by an apply at 7 PM.

---

## 8. Common Myths

**✅ Pros**

- Reality: a normal apply silently reverts drift; only a refresh only plan shows it safely.
- Reality: drift checks cover only managed objects; hand made resources need other tools.
- Reality: some drift is correct and belongs in the code.
- Reality: ignore_changes is a deliberate ownership choice, not a way to hide noise everywhere.

**❌ Cons**

- Myth: if terraform apply runs regularly, drift fixes itself.
- Myth: drift detection finds everything created outside Terraform.
- Myth: every drift must be reverted immediately.
- Myth: put noisy attributes in ignore_changes and move on.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Finding drift only during a real apply | The apply reverts a needed hotfix | Run a scheduled refresh only plan |
| Using set -e with -detailed-exitcode | Exit code 2 kills the script before you read it | Capture the code with set +e or no -e |
| Running drift checks with an admin role | A bug in the job could change production | Use a plan role that cannot modify resources |
| Running terraform refresh casually | State changes with no review | Use plan -refresh-only, then apply -refresh-only if needed |
| Fixing the same drift every week | The cause stays, the noise stays | Find the person or tool behind it with CloudTrail |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is drift? | Reality differs from state; usually changes outside Terraform |
| How do you detect it? | plan -refresh-only on a schedule with -detailed-exitcode |
| What do the exit codes mean? | 0 no changes, 1 error, 2 changes present |
| You find drift. What next? | Find who and why, then revert, accept in code or ignore deliberately |
| What can drift detection not see? | Resources never managed by Terraform |

#### A weak answer and a strong one

> Drift is when infrastructure changes. We run terraform apply to fix it.

> Drift is when real resources no longer match state, usually from console changes. We run plan -refresh-only with -detailed-exitcode every morning per stack, and exit code 2 opens an issue. The owner checks CloudTrail, then either reverts with a normal apply, accepts it in code, or adds ignore_changes when another system owns the field. Once that caught an SSH rule open to the internet within hours.

---

## 11. Try This Today

Create drift on purpose and catch it, using a free tier AWS account.

- **Create:** write a Terraform config for one S3 bucket with a tag `env = "lab"` and apply it.
- **Drift it:** change the tag to `env = "test"` in the AWS console.
- **Detect:** run `terraform plan -refresh-only -detailed-exitcode; echo $?` and confirm the exit code is 2.
- **Decide:** run a normal plan to see Terraform propose reverting it, then apply, run the refresh only plan again and see exit code 0. Destroy the bucket when done.

---

## 12. Key Takeaways

- Drift is reality moving away from state, and unknown drift is the real danger.
- A normal apply silently reverts drift; plan -refresh-only shows it without touching anything.
- -detailed-exitcode gives 0, 1 or 2, which makes drift checks easy to automate.
- Every finding gets an owner and a decision: revert, accept in code or ignore on purpose.
- Drift checks only see managed resources, so pair them with an audit for hand made ones.
- Next up is **Dependency Issues**, which explains why Terraform sometimes creates or destroys things in the wrong order and how to fix it.
