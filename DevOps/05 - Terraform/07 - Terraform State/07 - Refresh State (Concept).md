# Refresh State (Concept)

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-refresh-state-concept

Charvi was the SRE at an edtech company in Hyderabad that ran live online classes for about 15,000 students every evening. All of the AWS setup lived in Terraform, and Charvi was proud of that. Then came board exam results day. Traffic tripled, the API server started choking, and the engineer on call opened the AWS console and changed the instance type of the main API server from `t3.large` to `t3.xlarge`. It worked. Everyone went to sleep happy, and nobody touched the Terraform code.

Two weeks later Charvi merged a small change that only added a cost centre tag to a few resources. The plan was 46 lines long. Buried in the middle was one line: `instance_type = "t3.xlarge" -> "t3.large"`. Nobody spotted it in review. At 7:40 PM the apply stopped the API server, resized it back down and started it again. Six minutes of downtime in the middle of a live class, 12,000 students staring at a spinner, and a very long evening on Slack.

Terraform had done exactly what it was told. The problem was that the state, the code and the real server disagreed, and nobody was watching the gap. This lesson is about that gap and the mechanism that measures it: **refresh**.

![Map of this topic. At the top is Refresh State (Concept). Below it are six parts: the core idea, state is a snapshot. What refresh does, read the real resource and update state. Drift in a plan, changed outside Terraform. Refresh only mode, see drift and change nothing. Daily drift checks, a scheduled CI job. And interview questions, what they really ask.](../images/terraform-refresh-state-concept/1796030232213-885817983.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Refreshing State Means

> 💡 **In one line**
> 
> Refreshing state means Terraform asks the provider for the current real settings of every resource it tracks and updates the state to match, without changing your configuration or the real infrastructure.

The state file is a **snapshot**. It records what every resource looked like the last time Terraform touched it. The moment someone clicks in the console, an autoscaling policy adds servers, or AWS retires an instance, that snapshot is out of date.

Refresh is how Terraform catches up. For each resource in state it calls the cloud API, for example DescribeInstances for an EC2 instance, and writes the answers back into its view of state. Only after that does it compare anything with your code.

> State is a photograph, not a live camera. Refresh takes a new photograph before Terraform decides anything.

---

## 2. Drift: Why Refresh Exists

When real infrastructure no longer matches what Terraform last recorded, that difference is called **drift**. Drift is normal in real teams. These are the usual sources:

| Source of drift | Example | Usually wanted? |
|---|---|---|
| Console change during an incident | Instance type bumped on results day | Yes at the time, but must be coded |
| Autoscaling | Desired capacity goes from 2 to 9 | Yes, by design |
| Another tool or script | A Lambda adds tags for cost reports | Often yes |
| Deleted by hand | Someone removes an old S3 bucket | Sometimes, sometimes a mistake |
| Cloud provider action | A retired instance is replaced | Not a human choice |

Without refresh, Terraform would plan against old information. It might try to create something that already exists, or miss that a resource was deleted. Refresh makes every plan start from what is really running.

---

## 3. What Happens During a Refresh

You rarely run refresh on its own. It is built into every normal `terraform plan` and `terraform apply`, and it is the first thing they do.

![What happens inside a plan, in two rows. Top row, left to right: read saved state with the last known values, then refresh, where the provider reads each one, highlighted in yellow, then update state in memory, where real values win. Bottom row, left to right: compare with config, your .tf files, then show the plan with a drift note and actions, highlighted in yellow, then apply saves state, while a plan alone saves nothing, shown as the final outcome.](../images/terraform-refresh-state-concept/1796030233593-19328148.png)

*Refresh runs first, then Terraform compares the fresh picture with your code.*

- **Config is never touched:** refresh does not edit a single .tf file.
- **Real infrastructure is never touched:** refresh only calls read APIs.
- **State is updated:** but a plain `terraform plan` keeps the refreshed state in memory only. It is saved to the backend when an apply runs.
- **Deleted resources drop out:** if the API says a resource no longer exists, refresh removes it from state, and the plan then proposes to create it again.

This explains Charvi's incident exactly. Refresh learned the server was now `t3.xlarge`. The config still said `t3.large`. So the plan proposed to change reality back to match the code, which is Terraform's whole job.

---

## 4. Seeing Drift in a Normal Plan

When refresh finds drift, a normal plan prints a note before the list of actions. On Charvi's project the output looked like this; resource IDs and counts will differ on yours:

```bash
terraform plan
```

```plaintext
aws_instance.api: Refreshing state... [id=i-0c4f2a9e71b3d5a68]

Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # aws_instance.api has changed
  ~ resource "aws_instance" "api" {
        id            = "i-0c4f2a9e71b3d5a68"
      ~ instance_type = "t3.large" -> "t3.xlarge"
        # (30 unchanged attributes hidden)
    }

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  ~ update in-place

Terraform will perform the following actions:

  # aws_instance.api will be updated in-place
  ~ resource "aws_instance" "api" {
        id            = "i-0c4f2a9e71b3d5a68"
      ~ instance_type = "t3.xlarge" -> "t3.large"
        # (30 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

Read it in two halves. The first half, *has changed*, is what refresh discovered. The second half, *will be updated in-place*, is what Terraform will do about it. Charvi's team had read only the tag changes and skipped the note at the top.

---

## 5. Refresh Only Mode

Sometimes you only want to see drift, with no risk of any real change. That is what `-refresh-only` is for.

```bash
terraform plan -refresh-only
```

*Shows only what changed outside Terraform. It never proposes create, update or destroy actions.*

```plaintext
aws_instance.api: Refreshing state... [id=i-0c4f2a9e71b3d5a68]

Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # aws_instance.api has changed
  ~ resource "aws_instance" "api" {
        id            = "i-0c4f2a9e71b3d5a68"
      ~ instance_type = "t3.large" -> "t3.xlarge"
        # (30 unchanged attributes hidden)
    }

This is a refresh-only plan, so Terraform will not take any actions to undo
these. If you were expecting these changes then you can apply this plan to
record the updated values in the Terraform state without changing any remote
objects.
```

```bash
terraform apply -refresh-only
```

*Saves the refreshed values into state after you confirm. Still changes nothing in AWS.*

> **Note**
> 
> terraform apply -refresh-only updates state, not code. If the config still says t3.large, the very next normal plan will propose shrinking the server again. To keep a manual change, you must also write it into the .tf file.

You will still see the old `terraform refresh` command in blog posts. It has been deprecated since Terraform 0.15.4 because it behaves like `terraform apply -refresh-only -auto-approve`: it overwrites state with no chance to review. Use the refresh only plan and apply instead.

---

## 6. The Refresh Flags at a Glance

| Command | Reads real infra | Saves state | Changes real infra |
|---|---|---|---|
| terraform plan | Yes | No | No |
| terraform apply | Yes | Yes | Yes, after you confirm |
| terraform plan -refresh-only | Yes | No | No |
| terraform apply -refresh-only | Yes | Yes, after you confirm | No |
| terraform plan -refresh=false | No, trusts old state | No | No |
| terraform refresh (deprecated) | Yes | Yes, with no review | No |

`-refresh=false` exists for speed. A state with 1,500 resources means 1,500 or more API calls before every plan, which can take several minutes and hit API rate limits. Skipping refresh is fine for a quick syntax check, but never plan a production apply on top of stale state.

---

## 7. Drift That Is Supposed to Happen

Some attributes change outside Terraform by design. An autoscaling group's desired capacity is the classic case. Scaling policies move it all day, and you do not want every plan to drag it back to 2.

```hcl
resource "aws_autoscaling_group" "workers" {
  name                = "learnhub-workers"
  min_size            = 2
  max_size            = 20
  desired_capacity    = 2
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.workers.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}
```

*ignore_changes tells Terraform to stop proposing changes for that attribute. Refresh still records the real value in state.*

Use `ignore_changes` only for attributes that are meant to move on their own. Using it to hide uncomfortable drift just moves the surprise to later.

---

## 8. Charvi's Fix: Catch Drift Every Morning

After the incident Charvi did two things. First, the team decided what should happen with the instance type.

![Decision flow for drift, from top to bottom. Drift found, shown by a refresh only plan, highlighted in yellow. Next, was the change wanted, ask whoever made it. If yes, keep it: write it into config, then do a normal apply. If no, undo it: run a normal apply and Terraform puts it back. Both paths end at plan shows no changes, code matches reality.](../images/terraform-refresh-state-concept/1796030234778-158890462.png)

*Every piece of drift ends in one of two places: written into code, or reverted by Terraform.*

Results day traffic was real, so the team kept `t3.xlarge`, changed the config, and the next plan showed *No changes. Your infrastructure matches the configuration.* Second, Charvi added a scheduled GitHub Actions job that runs a refresh only plan every morning at 9:00 AM IST.

```yaml
name: drift-check

on:
  schedule:
    - cron: "30 3 * * *"
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  drift:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra/prod
    steps:
      - uses: actions/checkout@v4

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/terraform-drift-readonly
          aws-region: ap-south-1

      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_wrapper: false

      - run: terraform init -input=false

      - name: Refresh only plan
        run: |
          set +e
          terraform plan -refresh-only -detailed-exitcode -input=false -lock=false -no-color > drift.txt
          code=$?
          cat drift.txt
          if [ "$code" -eq 2 ]; then
            echo "::error::Drift detected in prod"
            exit 1
          fi
          exit "$code"
```

*.github/workflows/drift.yml: cron runs in UTC, so 03:30 UTC is 9:00 AM IST.*

- **-detailed-exitcode:** exit code 0 means no drift, 1 means an error, 2 means drift was found.
- **-lock=false:** the job only reads, so it does not need the state lock, and the read only role cannot write one.
- **Read only role:** assumed through OIDC, so no long lived AWS keys sit in GitHub secrets.
- **terraform_wrapper: false:** keeps the real exit code and output of the terraform binary.

> 💡 **What changed**
> 
> The tooling was the same Terraform the team already used. What changed was that drift now showed up as a red job at 9 AM with the exact attribute that moved, instead of as a surprise line inside an unrelated pull request at 7:40 PM.

---

## 9. Myths and Common Mistakes

**✅ Pros**

- Reality: refresh only reads the cloud; it never changes real resources.
- Reality: plan and apply refresh automatically unless you pass -refresh=false.
- Reality: apply -refresh-only updates state, but the code still decides the next plan.
- Reality: some drift is expected, and ignore_changes handles it cleanly.

**❌ Cons**

- Myth: refresh can undo console changes.
- Myth: you must run terraform refresh before every plan.
- Myth: accepting drift into state means Terraform will keep it.
- Myth: any drift at all means someone broke the rules.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skimming past the drift note in a plan | An unrelated apply reverts an emergency fix | Read the changed outside Terraform section first |
| Using terraform refresh | State is overwritten with no review | Use plan and apply with -refresh-only |
| Accepting drift into state only | Next plan reverts it anyway | Also update the .tf file |
| Planning prod with -refresh=false | Plan is built on stale data | Keep refresh on for real applies |
| ignore_changes on everything | Real drift is hidden for months | Ignore only attributes meant to move |

---

## 10. Interview Questions on This Topic

Refresh and drift questions are a favourite way to check whether a candidate has run Terraform in a shared, messy production account.

| Question | What a strong answer includes |
|---|---|
| What does refresh do? | Reads real resources through the provider and updates state; config and infra untouched |
| What is drift? | Real infrastructure differing from the last recorded state, often from console changes |
| Why is terraform refresh deprecated? | It saved state with no review; plan and apply with -refresh-only replace it |
| Does plan save refreshed state? | No, only apply persists it |
| How do you detect drift continuously? | Scheduled refresh only plan with -detailed-exitcode and an alert on exit code 2 |

#### A weak answer and a strong one

> terraform refresh updates the state file so it matches the cloud.

> Refresh reads every tracked resource through the provider and updates state to match reality, without touching config or infrastructure. It runs automatically at the start of every plan and apply. The standalone command is deprecated, so I use plan -refresh-only to see drift and apply -refresh-only only when I want state updated, and then I fix the code so the next plan is clean. In my last team we ran a refresh only plan every morning in CI and alerted on exit code 2.

The strong answer covers the mechanism, the modern commands, the code versus state trap and a real practice the interviewer can probe.

---

## 11. Try This Today

About 20 minutes on the AWS free tier. Delete everything at the end so it costs nothing.

1. Create an S3 bucket with Terraform and a tag `Env = lab`, then run `terraform apply`.
2. In the S3 console, change the tag value to `Env = test`.
3. Run `terraform plan -refresh-only` and find the *has changed* block.
4. Run `terraform plan` and see Terraform propose changing the tag back.
5. Run `terraform apply -refresh-only`, then `terraform plan` again, and notice it still wants to revert because the code says lab.
6. Change the code to `test`, plan once more and reach *No changes*. Then run `terraform destroy`.

---

## 12. Key Takeaways

- State is a snapshot; refresh updates it from the real infrastructure through provider read calls.
- Every normal plan and apply refreshes first; refresh never changes config or real resources.
- Drift shows up as a changed outside of Terraform note, and the actions below it can quietly revert manual fixes.
- Use `plan -refresh-only` to look and `apply -refresh-only` to save, then make the code match.
- A scheduled refresh only plan with `-detailed-exitcode` catches drift before it surprises you.
- Next up is **Sensitive Data in State**, which shows why the state file holds real secrets in plain text and how to protect it.
