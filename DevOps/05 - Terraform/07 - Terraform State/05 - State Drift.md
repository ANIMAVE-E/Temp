# State Drift

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-drift

Vanya was a DevOps engineer at an online fashion store in Noida. The whole AWS setup, a Postgres database on RDS, an Auto Scaling group of web servers and their security groups, was managed with Terraform. During the Diwali sale traffic tripled, database CPU sat above 90%, and a senior developer resized the RDS instance from `db.r6g.large` to `db.r6g.xlarge` straight from the AWS console. The sale went well. Nobody touched the Terraform code.

Three weeks later, on a Friday evening during a smaller flash sale, Vanya applied a harmless change that added cost tags to every resource. The plan was 60 lines long, and in the middle was one line changing the database back to `db.r6g.large`. The code had `apply_immediately = true`, so the downsize started at once. CPU hit 95%, checkout pages slowed from 300 ms to 4 seconds for about 50 minutes, and the team counted roughly 1,800 abandoned carts.

Terraform did exactly what it was told. The code said large, so it made the database large. The real problem was that the cloud and the code had quietly drifted apart for three weeks and nobody knew. This lesson is about seeing that gap early and closing it on purpose.

![Map of this topic. At the top is State Drift. Below it are six parts: the core idea, the cloud no longer matches. Where it comes from, the console, scripts and AWS itself. Detecting it with plan and refresh-only. Three responses, revert, accept or ignore. Daily drift checks using exit codes in CI. And interview questions, what they really ask.](../images/terraform-state-drift/1796031150294-399621638.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What State Drift Actually Is

> 💡 **In one line**
> 
> State drift is when real infrastructure no longer matches what Terraform last recorded in state and what your code declares, because something changed it outside Terraform.

Terraform works with three pictures of your infrastructure. The **code** says what you want. The **state** says what Terraform saw after its last apply. The **real cloud** is what actually exists right now. When all three agree, plan says *No changes*. Drift is the moment the real cloud moves and the other two do not.

Drift itself is not an error. Terraform does not notice it until the next plan, and then it does the only thing it can: plan to make the cloud match the code again. That is helpful when the change was a mistake, and dangerous when the change was an intentional fix like Vanya's bigger database.

> Terraform does not remember why something changed. It only knows that it no longer matches the code.

---

## 2. Where Drift Comes From

| Source | Real example | How often you see it |
|---|---|---|
| Console changes during an incident | RDS resized, security group port opened | Very common |
| Scripts and CLI commands | An aws cli loop that adds tags or changes settings | Common |
| Other tools on the same resource | Ansible or a second Terraform stack editing it too | Common in older setups |
| AWS itself | Auto Scaling changes desired capacity, minor engine upgrades | Expected and constant |
| Deleted resources | Someone removes an old IAM role by hand | Occasional, very confusing |

Some drift is a mistake, like a test rule opening port 22 to the internet. Some is a deliberate fix nobody wrote back into code. And some is expected, like an autoscaler doing its job. Each kind needs a different response, which is why blindly applying is the wrong reflex.

---

## 3. How Terraform Sees Drift

Every normal `terraform plan` starts with a **refresh**. Terraform asks the cloud API for the current settings of every resource in state, then compares that fresh picture with your code.

![How Terraform detects drift, from top to bottom. First the real cloud, changed by hand, highlighted in yellow. Then refresh, where Terraform reads every resource from the cloud API. Then compare with code, the settings you declared. Finally the plan output, shown in black, which prints a drift note first and then the actions to make the cloud match the code.](../images/terraform-state-drift/1796031152387-200959966.png)

*Refresh reads the real cloud. Plan then compares it with your code.*

- **Refresh:** updates Terraform's in memory view of each resource from the API. For a normal plan, this updated view is not saved to state until you apply.
- **Changed attributes:** show as *has changed* in a note at the top of the plan.
- **Deleted resources:** show as *has been deleted*, and plan will offer to create them again.
- **Only managed attributes:** drift on settings you never declared is often invisible, because Terraform only compares what the resource schema tracks.

---

## 4. Detecting Drift: plan and refresh-only

#### A normal plan

This is what Vanya's Friday plan would have shown at the top, had anyone read it. The output is from Terraform 1.17 with the AWS provider; it is shortened and your IDs will differ.

```bash
terraform plan
```

```plaintext
aws_db_instance.orders: Refreshing state... [id=db-3KQ7ZP2M4XNVBR6TWLY5HCDGFE]

Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # aws_db_instance.orders has changed
  ~ resource "aws_db_instance" "orders" {
        id             = "db-3KQ7ZP2M4XNVBR6TWLY5HCDGFE"
      ~ instance_class = "db.r6g.large" -> "db.r6g.xlarge"
        # (58 unchanged attributes hidden)
    }

Unless you have made equivalent changes to your configuration, or ignored the
relevant attributes using ignore_changes, the following plan may include
actions to undo or respond to these changes.

Terraform will perform the following actions:

  # aws_db_instance.orders will be updated in-place
  ~ resource "aws_db_instance" "orders" {
        id             = "db-3KQ7ZP2M4XNVBR6TWLY5HCDGFE"
      ~ instance_class = "db.r6g.xlarge" -> "db.r6g.large"
        # (58 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

*The note says what changed outside. The action below it undoes that change.*

Read the two halves carefully. The note shows the console change from large to xlarge. The action shows Terraform's plan to go back from xlarge to large. That second line is what hurt Vanya.

#### A refresh-only plan

When you only want to see drift, without any proposed changes from your code, use refresh-only mode. It compares state with the real cloud and stops there.

```bash
terraform plan -refresh-only
terraform apply -refresh-only
```

*The first shows drift. The second writes the real values into state without changing any cloud resource.*

```plaintext
Note: Objects have changed outside of Terraform

  # aws_db_instance.orders has changed
  ~ resource "aws_db_instance" "orders" {
      ~ instance_class = "db.r6g.large" -> "db.r6g.xlarge"
        # (59 unchanged attributes hidden)
    }

This is a refresh-only plan, so Terraform will not take any actions to undo
these. If you were expecting these changes then you can apply this plan to
record the updated values in the Terraform state without changing any remote
objects.
```

*Shortened. With no drift you see: No changes. Your infrastructure still matches the configuration.*

> **Note**
> 
> The old `terraform refresh` command still exists but is deprecated. It behaves like `terraform apply -refresh-only -auto-approve`, which updates state with no review step. Use the refresh-only plan and apply instead.

---

## 5. Three Ways to Respond to Drift

![Decision flow for handling drift. At the top, shown in black: drift found in the morning check. Then a yellow question: was the change wanted? If no, revert by applying the code again. If yes, a second yellow question: will it keep changing? If no, accept it by updating the code to match. If yes, ignore it with lifecycle ignore_changes.](../images/terraform-state-drift/1796031153395-533357485.png)

*Every drift gets a decision. Applying blindly is not a decision.*

| Response | When to use it | What you do |
|---|---|---|
| Revert | The change was a mistake or a security risk | Run terraform apply so the cloud matches code |
| Accept | The change was a correct fix | Update the code, then plan shows No changes |
| Ignore | Something else manages that setting on purpose | Add the attribute to ignore_changes |

For Vanya's database the right answer was **accept**: change `instance_class` to `db.r6g.xlarge` in code, open a pull request, and confirm the plan shows no changes. For an Auto Scaling group whose size the scaling policy controls, the right answer is **ignore**.

```hcl
resource "aws_autoscaling_group" "web" {
  name                = "storefront-web"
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

*desired_capacity sets the starting size. After that, scaling policies own it and Terraform stops fighting them.*

Use `ignore_changes` narrowly. Ignoring a whole block, or using `ignore_changes = all`, hides real drift on settings that matter.

---

## 6. Catching Drift Every Morning

Drift is cheap to fix when it is one day old and expensive when it is three weeks old. So Vanya set up a scheduled check. The key is the `-detailed-exitcode` flag.

| Exit code | Meaning with -detailed-exitcode |
|---|---|
| 0 | Success, no changes: cloud, state and code agree |
| 1 | Error: bad credentials, syntax, provider failure |
| 2 | Success, but there are changes: drift or unapplied code |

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
  plan:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        stack: [network, orders, storefront]
    defaults:
      run:
        working-directory: stacks/${{ matrix.stack }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/terraform-drift-readonly
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
          terraform_wrapper: false
      - run: terraform init -input=false
      - name: Detect drift
        run: |
          set +e
          terraform plan -detailed-exitcode -lock=false -input=false -no-color > plan.txt
          code=$?
          set -e
          if [ "$code" -eq 2 ]; then
            echo "::error::Drift found in ${{ matrix.stack }}"
            cat plan.txt
          fi
          exit "$code"
```

*.github/workflows/drift-check.yml. The cron runs at 03:30 UTC, which is 9:00 AM IST.*

- **Matrix:** runs one job per stack, and `fail-fast: false` lets every stack report even if one fails.
- **OIDC role:** the job assumes a read only IAM role through GitHub's OIDC token, so no access keys are stored.
- **-lock=false:** a read only role cannot write the S3 lock file, and a plan that never applies does not need the lock.
- **terraform_wrapper: false:** gives you Terraform's real exit code without the wrapper script in between.
- **set +e:** GitHub runs bash with -e by default, which would stop the step on exit code 2 before you could read it.

A failed job turns the run red, and for scheduled workflows GitHub notifies the person who last edited the cron schedule. Many teams also post the failure to Slack. If you use HCP Terraform, its health assessments can run drift detection for you on a schedule.

> 💡 **Detection is half the job**
> 
> A daily check tells you drift happened. Fewer people with console write access in production, read only roles for everyday debugging and a rule that every hotfix gets a follow up pull request stop most of it from happening at all.

---

## 7. Vanya's Sale Weekend, Done Properly

After the incident Vanya wrote a short runbook. Here is how the same story plays out with it.

1. **The console change happens:** during the Diwali spike the database is resized to xlarge, because waiting for a pull request would have hurt the sale.
2. **The morning check fails:** at 9 AM the next day the orders stack job exits with code 2 and posts the drift note.
3. **Decide:** the team agrees the bigger size was right and will stay until January.
4. **Accept in code:** a pull request sets `instance_class = "db.r6g.xlarge"` and turns `apply_immediately` back to false.
5. **Prove it:** the plan on the pull request says *No changes*, and the next morning's check exits with 0.
6. **Ship the tags:** three weeks later the cost tag change goes out with a plan that only adds tags.

With `apply_immediately = false`, even a missed drift would wait for the weekly maintenance window instead of resizing the database during a sale. The Friday flash sale ran at 300 ms checkout the whole evening.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform only notices drift when you run plan or apply; nothing watches in the background.
- Reality: drift needs a decision; sometimes the right move is updating the code.
- Reality: refresh-only apply changes state only, never the cloud resources.
- Reality: Terraform compares only the attributes it manages, so some manual changes stay invisible.

**❌ Cons**

- Myth: Terraform automatically alerts you when someone changes a resource.
- Myth: the fix for drift is always to run terraform apply.
- Myth: apply -refresh-only rolls the cloud back to match state.
- Myth: a clean plan proves nobody touched anything in the account.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skimming long plans | A buried line reverts an important fix | Read the drift note first, then every change |
| Using -refresh=false to speed up plans | Drift becomes invisible until apply | Keep refresh on for anything you apply |
| ignore_changes = all on a resource | Real security drift is hidden too | Ignore only the attributes others own |
| Fixing prod in the console and moving on | The next apply silently undoes the fix | Follow every hotfix with a pull request |
| Drift checks with write credentials | A scheduled job could change production | Use a read only role and -lock=false |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is state drift? | Real infrastructure differs from state and code because of changes outside Terraform |
| How do you detect it? | terraform plan, or plan -refresh-only, plus a scheduled job using -detailed-exitcode |
| What does apply -refresh-only do? | Writes real values into state without changing any cloud resource |
| How do you handle drift? | Revert, accept by updating code, or ignore_changes for attributes others own |
| How do you prevent it? | Least privilege console access, hotfix follow up pull requests, daily checks |

#### A weak answer and a strong one

> Drift is when someone changes things manually. I just run terraform apply to fix it.

> Drift is when the real cloud no longer matches state and code. I catch it with a daily plan using -detailed-exitcode in CI under a read only role, where exit code 2 means changes. Then I decide: revert unwanted changes with apply, accept wanted ones by updating the code, or use ignore_changes for settings an autoscaler owns. We once reverted a console database resize during a sale because nobody had written it back into code, so now every hotfix needs a follow up pull request.

The weak answer treats apply as the cure, which is exactly how Vanya's incident happened. Interviewers often follow up with the exit codes or the difference between a normal and a refresh-only plan.

---

## 11. Try This Today

You can create and fix real drift on your laptop for free with the `hashicorp/local` provider, which manages files.

```hcl
resource "local_file" "conf" {
  filename = "${path.module}/app.conf"
  content  = "max_connections = 200\n"
}
```

*main.tf in an empty folder.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`, then `cat app.conf`.
- **Step 2:** create drift by hand: `echo "max_connections = 500" > app.conf`.
- **Step 3:** run `terraform plan -refresh-only -detailed-exitcode` and then `echo $?`. You should see the drift note and exit code 2.
- **Step 4:** run `terraform apply` to revert the file, then plan again with `-detailed-exitcode` and confirm exit code 0.

The local provider treats a changed file as gone, so the note says *has been deleted* and plan recreates the file. Cloud resources usually show *has changed* instead.

---

## 12. Key Takeaways

- State drift means the real cloud changed outside Terraform and no longer matches state and code.
- Every normal plan refreshes first; read the drift note before the list of actions.
- plan -refresh-only shows drift alone, and apply -refresh-only records it in state without touching the cloud.
- Respond on purpose: revert mistakes, accept good fixes in code, and ignore only attributes others own.
- A daily read only plan with -detailed-exitcode catches drift while it is still small.
- Next up is **Import Existing Resources**, which shows how to bring resources created outside Terraform under its management without recreating them.
