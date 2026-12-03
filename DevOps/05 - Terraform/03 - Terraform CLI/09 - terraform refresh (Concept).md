# terraform refresh (Concept)

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-refresh-concept

Yuvan was an SRE at a logistics company in Chennai whose order platform handled about 40,000 deliveries a day. During the Diwali sale, orders tripled. At 11 PM on the busiest night, the on call engineer resized the orders database in the AWS console from `db.r6g.large` to `db.r6g.2xlarge` and pushed the app's Auto Scaling group from 4 to 10 instances. It worked, and everyone forgot about it.

Two weeks later Yuvan ran `terraform plan` for a small tag change and saw something scary: Terraform wanted to shrink the database back. Thinking the state was just out of date, Yuvan ran `terraform refresh` to "sync it". There was no prompt. What Yuvan did not notice was a leftover `TF_VAR_region=ap-southeast-1` in the shell from a Singapore project. Terraform looked for the resources in the wrong region, found 38 of 52 missing, and quietly removed them from state. The next plan wanted to create 38 resources, including a second orders database. Restoring the previous state version from the versioned S3 bucket took 90 tense minutes.

![Map of this topic. At the top is terraform refresh (Concept). Below it are six parts: what refresh means, state meets reality. The safe commands, the refresh-only flag. Drift, changes made by hand. Accept or revert, what to keep. The old command and why refresh is deprecated. And interview questions, what they really ask.](../images/terraform-terraform-refresh-concept/1796030499116-930776394.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Refresh Actually Means

> 💡 **In one line**
> 
> Refreshing is Terraform asking each provider for the current real attributes of every resource it tracks and updating the state to match, without changing any real infrastructure or any of your configuration.

State is Terraform's memory of what it built the last time it ran. Memory goes stale. People change things in the console, autoscaling adds instances, AWS upgrades a minor engine version, someone deletes a test bucket. Refresh is the step where Terraform looks at the real world again and corrects its memory.

Three things refresh never does: it never creates, changes or destroys a real resource; it never edits your `.tf` files; and it never discovers resources that Terraform does not already track. That last one matters. A bucket someone created by hand is invisible to refresh. Bringing it under Terraform is the job of `terraform import`.

---

## 2. Refresh Already Happens in Every Plan and Apply

Many beginners think they need to refresh before planning. You do not. `terraform plan` and `terraform apply` refresh automatically before working out any changes.

![How a plan works from top to bottom. The prior state holds attributes from the last apply. The refresh step, highlighted in yellow, has the provider read each real object. That gives an updated state held in memory during the plan. Terraform then compares it with the config, desired versus actual, also yellow. The result is the plan, the changes Terraform proposes, shown in black.](../images/terraform-terraform-refresh-concept/1796030500574-147628557.png)

*Refresh is the first step of every plan, so the plan compares your code with reality, not with old memory.*

You can see it in the first lines of any plan. On an AWS stack in `ap-south-1` it looks like this; your IDs will differ.

```bash
terraform plan
```

```plaintext
aws_launch_template.app: Refreshing state... [id=lt-0b7c2e94d1f3a6c58]
aws_db_instance.orders: Refreshing state... [id=db-4KQ7ZJ2XN3M5TYH6VBP2LRSWDE]
aws_autoscaling_group.app: Refreshing state... [id=orders-app-asg]
```

Each line is one read call to the AWS API. A stack with 600 resources makes 600 reads before it can show you anything, which is why plans on huge stacks are slow.

---

## 3. Drift: When Reality and Code Disagree

**Drift** is any difference between what the state says and what really exists. Refresh is how Terraform detects it. Here are the kinds you will meet.

| Kind of drift | Example | What refresh does |
|---|---|---|
| Attribute changed | Instance class resized in the console | Records the new value in state |
| Resource deleted | Someone deletes a test S3 bucket | Removes it from state, so the next plan recreates it |
| Expected change | Autoscaling moves desired capacity from 4 to 10 | Records it; plan tries to set it back unless ignored |
| Created outside Terraform | A security group made by hand | Nothing, Terraform cannot see untracked resources |
| Wrong account or region | Provider points at the wrong place | Real resources look deleted and drop out of state |

The last row is what bit Yuvan. To refresh, deleted and "I cannot see it from here" look exactly the same.

---

## 4. Why the terraform refresh Command Is Deprecated

The standalone `terraform refresh` command still exists, but HashiCorp has marked it deprecated since 0.15.4. It is now an alias for `terraform apply -refresh-only -auto-approve`. Read that again: *auto approve*. It updates and saves state straight away, with no chance to review.

That is fine when everything is configured correctly. It is dangerous when credentials, the AWS profile or the region are wrong, because Terraform cannot tell "deleted" from "not visible with these settings" and will drop those resources from state. That is exactly the case the official deprecation warning calls out.

```plaintext
aws_vpc.main: Refreshing state... [id=vpc-0e41c7a9b2d58f316]
aws_db_instance.orders: Refreshing state... [id=db-4KQ7ZJ2XN3M5TYH6VBP2LRSWDE]
aws_autoscaling_group.app: Refreshing state... [id=orders-app-asg]
```

*What terraform refresh printed for Yuvan: the usual refresh lines and no warning that 38 resources had just left the state.*

> **Note**
> 
> State saved by a mistaken refresh can be rolled back only if you keep history: S3 bucket versioning on the state bucket, or the state versions that HCP Terraform keeps. Turn versioning on before you need it.

---

## 5. The Safe Way: plan -refresh-only and apply -refresh-only

The replacement is a two step flow where you see the drift before anything is saved.

```bash
terraform plan -refresh-only
```

*Shows what changed outside Terraform. Writes nothing.*

```plaintext
aws_db_instance.orders: Refreshing state... [id=db-4KQ7ZJ2XN3M5TYH6VBP2LRSWDE]
aws_autoscaling_group.app: Refreshing state... [id=orders-app-asg]

Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # aws_autoscaling_group.app has changed
  ~ resource "aws_autoscaling_group" "app" {
      ~ desired_capacity          = 4 -> 10
        id                        = "orders-app-asg"
        name                      = "orders-app-asg"
        # (26 unchanged attributes hidden)
    }

  # aws_db_instance.orders has changed
  ~ resource "aws_db_instance" "orders" {
        id                         = "db-4KQ7ZJ2XN3M5TYH6VBP2LRSWDE"
      ~ instance_class             = "db.r6g.large" -> "db.r6g.2xlarge"
        # (61 unchanged attributes hidden)
    }

This is a refresh-only plan, so Terraform will not take any actions to undo
these. If you were expecting these changes then you can apply this plan to
record the updated values in the Terraform state without changing any remote
objects.
```

Read it like a normal plan, but the arrows mean "what state said" to "what is real now". If a resource you know exists shows up as *has been deleted*, stop and check your profile, account and region. When you are happy, record it.

```bash
terraform apply -refresh-only
```

*Shows the same drift, then asks before saving it to state.*

```plaintext
Would you like to update the Terraform state to reflect these detected changes?
  Terraform will write these changes to the state without modifying any real infrastructure.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value: yes

Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```

Zero added, changed or destroyed is the point: only state moved. Output values are also recalculated from the refreshed data. When nothing has drifted, the plan says *No changes. Your infrastructure still matches the configuration.*

---

## 6. Accept or Revert: Deciding What to Keep

Refresh tells you what changed. It does not tell you whether the change was good. That decision is yours, and it always ends with code and reality agreeing.

![Decision flow. Drift detected, shown in black, where plan with refresh-only shows it. Next, in yellow: was the change wanted? Ask the team that made it. Three outcomes: keep it, update the code and record it in state. Undo it with a normal plan and apply. Or, for something that always changes, use lifecycle ignore_changes.](../images/terraform-terraform-refresh-concept/1796030501788-496141040.png)

*Every drift finding ends in one of three places, and none of them is ignoring it.*

Yuvan's team decided to keep the bigger database through the sale season and let autoscaling own the instance count. Both decisions went into code.

```hcl
resource "aws_db_instance" "orders" {
  identifier          = "orders-prod"
  engine              = "postgres"
  instance_class      = "db.r6g.2xlarge"
  allocated_storage   = 200
  username            = "orders_admin"
  password            = var.db_password
  skip_final_snapshot = false
}

resource "aws_autoscaling_group" "app" {
  name                = "orders-app-asg"
  min_size            = 4
  max_size            = 20
  desired_capacity    = 4
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}
```

*The DB size now matches reality, and ignore_changes stops Terraform fighting the autoscaler.*

> 💡 **The rule that keeps teams sane**
> 
> Drift is a conversation, not a command. If you accept a change only in state, the next plan will try to undo it, because your code still says the old value. Accepting drift means updating the code too.

---

## 7. Skipping Refresh, and Catching Drift Every Night

| Command | Refreshes? | Changes real infra? | Saves state? |
|---|---|---|---|
| terraform plan | Yes | No | No |
| terraform apply | Yes | Yes, after approval | Yes |
| terraform plan -refresh-only | Yes | No | No |
| terraform apply -refresh-only | Yes | No | Yes, after approval |
| terraform refresh (deprecated) | Yes | No | Yes, with no approval |
| terraform plan -refresh=false | No | No | No |

`-refresh=false` skips the read calls. On a stack with hundreds of resources it can turn a four minute plan into seconds, which helps while you iterate on code. The risk is a plan built on stale memory, so never apply a production change that was planned this way.

Better than finding drift during an unrelated change is finding it every night. `-detailed-exitcode` makes plan exit with 0 for no changes, 1 for an error and 2 when there is drift.

```bash
#!/usr/bin/env bash
set -uo pipefail

cd infra/envs/prod || exit 1
terraform init -input=false > /dev/null
terraform plan -refresh-only -detailed-exitcode -input=false -no-color > drift.txt
status=$?

if [ "$status" -eq 2 ]; then
  cat drift.txt
  curl -fsS -X POST -H 'Content-Type: application/json' \
    --data '{"text":"Drift found in prod Terraform. Check the nightly drift job."}' \
    "$SLACK_WEBHOOK_URL"
  exit 1
elif [ "$status" -ne 0 ]; then
  echo "terraform plan failed with exit code $status"
  exit "$status"
fi

echo "No drift in prod"
```

*scripts/drift-check.sh: set -e is left off on purpose so the script can read exit code 2.*

```yaml
name: nightly-drift-check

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
    steps:
      - uses: actions/checkout@v4

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-drift-readonly
          aws-region: ap-south-1

      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.14.0
          terraform_wrapper: false

      - name: Check for drift
        env:
          SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
        run: ./scripts/drift-check.sh
```

*.github/workflows/drift.yml: runs at 2 AM IST (20:30 UTC) with a read only role through OIDC, so no AWS keys are stored in GitHub.*

The role only needs read permissions, because a refresh only plan never changes anything. If you use HCP Terraform, its health assessments can run drift detection for a workspace on a schedule as well.

---

## 8. Yuvan's Fix, Done Properly

After the restore, Yuvan wrote down a short runbook and the team has used it for every drift alert since.

1. **Check where you are:** `aws sts get-caller-identity`, `terraform workspace show` and `env | grep TF_VAR` before touching state.
2. **Look first:** run `terraform plan -refresh-only`. Any surprising *has been deleted* line means stop and check settings.
3. **Ask:** find out who changed what and why, usually from CloudTrail or the incident channel.
4. **Decide:** keep it (update code), undo it (normal apply), or ignore it (`lifecycle ignore_changes`).
5. **Record:** run `terraform apply -refresh-only`, then a normal `terraform plan` that should show no changes.
6. **Prevent:** the nightly drift job and S3 versioning on the state bucket stay switched on.

Two months later a console change to a security group was caught by the nightly job within eight hours, reviewed the next morning, and moved into code in ten minutes. Nobody typed `terraform refresh` again.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: plan and apply refresh automatically, so a separate refresh is rarely needed.
- Reality: refresh only updates state; it never changes real resources or code.
- Reality: refresh cannot see resources Terraform does not track; that needs import.
- Reality: accepting drift in state alone is not enough; the code must change too.

**❌ Cons**

- Myth: you must run terraform refresh before every plan.
- Myth: refresh fixes drift by changing the cloud back to match the code.
- Myth: refresh finds resources that were created by hand in the console.
- Myth: once state is refreshed, the drift is handled.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running terraform refresh out of habit | State saved with no review, even on wrong settings | Use plan -refresh-only, then apply -refresh-only |
| Refreshing with the wrong profile or region | Real resources drop out of state | Check sts get-caller-identity and TF_VAR values first |
| Accepting drift without updating code | Next apply quietly reverts the change | Change the .tf file in the same pull request |
| Applying prod plans made with -refresh=false | Changes based on stale state | Use it only for quick local iteration |
| No versioning on the state bucket | A bad refresh cannot be undone | Enable S3 versioning on day one |

---

## 10. Interview Questions on This Topic

Refresh questions are really drift questions. Interviewers want to know you understand state and can handle console changes safely.

| Question | What a strong answer includes |
|---|---|
| What does refresh do? | Reads real attributes through providers and updates state, nothing else |
| Why is terraform refresh deprecated? | It auto approves state changes; wrong credentials can drop resources |
| How do you detect drift? | plan -refresh-only, -detailed-exitcode in a scheduled job |
| Someone changed prod in the console. What now? | Review drift, decide keep, undo or ignore, update code, record |
| What is -refresh=false for? | Faster local plans; never for applying production changes |

#### A weak answer and a strong one

> terraform refresh syncs the state with the real infrastructure, so I run it when things get out of sync.

> Refresh reads each tracked resource through its provider and updates state without touching infrastructure or code. Plan and apply already do it, and the standalone command is deprecated because it saves state with no review, so a wrong region can drop real resources from state. I use plan -refresh-only to see drift, decide with the team whether to keep or undo it, update the code, and record it with apply -refresh-only. We also run a nightly drift check with -detailed-exitcode.

The strong answer explains what refresh touches and what it does not, knows why the command is deprecated, and describes a process instead of a single command.

---

## 11. Try This Today

You can see drift in 15 minutes on your laptop with the free local provider. No cloud account needed.

- **Build:** write a `local_file` resource that creates `app.conf`, then run `terraform init` and `terraform apply`.
- **Drift it:** delete `app.conf` by hand, then run `terraform plan -refresh-only` and find the *has been deleted* note.
- **Exit codes:** run `terraform plan -refresh-only -detailed-exitcode; echo $?` and confirm you get 2.
- **Record and compare:** run `terraform apply -refresh-only`, answer yes, then run a normal `terraform plan` and see it plan to create the file again.
- **Read the warning:** run `terraform refresh -help` and compare it with what you now know about apply -refresh-only.

---

## 12. Key Takeaways

- Refresh reads real resources and updates state; it never changes infrastructure or code.
- Plan and apply refresh automatically, so a separate refresh step is rarely needed.
- terraform refresh is deprecated because it saves state with no review; use plan and apply -refresh-only.
- Every drift finding ends in keep (update code), undo (apply) or ignore (ignore_changes).
- Catch drift early with a scheduled plan -refresh-only -detailed-exitcode, and keep state versioned.
- Next up is **terraform import**, which brings resources created outside Terraform under its control, the one kind of drift refresh cannot see.
