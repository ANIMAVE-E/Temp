# terraform plan

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-plan

Charvi was an SRE at a food delivery startup in Bengaluru. The order API ran on six EC2 servers behind a load balancer in the Mumbai region, all managed with Terraform. One Friday, a teammate opened a small pull request: instead of a hard coded AMI ID, the servers would now use a data source that always picks the latest Ubuntu 24.04 image. Two reviewers looked at the eleven changed lines, agreed it was cleaner, and approved.

The pipeline was set to run `terraform apply -auto-approve` on merge. The merge happened at 8:10 PM, right in the dinner rush. Terraform destroyed all six servers and then created six new ones. The new servers took several minutes to boot and pass health checks, and for 23 minutes the app showed "Something went wrong". About 9,000 orders failed, and support spent the weekend handling refunds.

In the review the next Monday, Charvi ran `terraform plan` on the old commit. The very last line said `Plan: 6 to add, 0 to change, 6 to destroy.` The warning had been there all along. Nobody had looked at it, because nobody had been asked to.

![Map of this topic. A black header node, terraform plan, points to six parts. What plan is, a preview where nothing changes. Replacements, reading forces replacement. How it works, configuration, state, refresh and diff. Saved plans in CI, -out, show -json and gates. Reading the output, the plus, tilde, minus and minus slash plus symbols. And interview questions, what they really ask.](../images/terraform-terraform-plan/1796030192050-324592932.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform plan Actually Is

> 💡 **In one line**
> 
> terraform plan compares your configuration with the real infrastructure recorded in state, and shows exactly which resources Terraform would create, update, replace or destroy, without changing anything.

Plan is a dry run. It reads, it compares and it reports. It never creates a server, edits a security group or deletes a bucket. That makes it the safest Terraform command that talks to your cloud, and the most important one to read carefully.

Unlike `terraform validate`, plan needs credentials. It reads your state from the backend, asks the cloud APIs about every resource, evaluates your variables and their validation rules, and then builds a list of proposed actions. On a big state this can take minutes, because every resource is looked up.

> Apply does what the plan says. The plan is your last chance to disagree.

---

## 2. How plan Works Under the Hood

![How terraform plan works, from top to bottom. The last known state, terraform.tfstate in S3, feeds a refresh step that reads the real objects through the cloud APIs. The configuration, .tf files and variables, and the refreshed state both go into the diff step, highlighted in yellow, which compares desired with real. The diff produces proposed actions, also yellow: create, update, replace or destroy. The result, in black, is the plan output, and nothing has changed yet.](../images/terraform-terraform-plan/1796030194997-325246987.png)

*Plan refreshes what exists, compares it with what you wrote, and proposes the smallest set of actions to close the gap.*

1. **Lock and read state:** plan takes the state lock if the backend supports locking, then loads the last known state.
2. **Refresh:** for each resource in state, the provider calls the cloud API to read its current settings. Changes made by hand in the console show up here.
3. **Evaluate configuration:** variables, locals and data sources are resolved. Data sources such as `aws_ami` are read now.
4. **Diff:** each resource's desired settings are compared with its real settings.
5. **Propose:** each difference becomes an action, and the provider decides whether a change can be made in place or needs a replacement.

If someone edited a resource in the console, plan prints a *Note: Objects have changed outside of Terraform* section first, then proposes actions to bring it back in line with the code. If you only want to see that drift without proposing changes, use `terraform plan -refresh-only`.

---

## 3. Reading the Plan Output

Every resource in a plan has a symbol. Learn these once and you can read any plan.

| Symbol | Meaning | How worried to be |
|---|---|---|
| + | Create a new resource | Usually fine; check counts and sizes |
| ~ | Update in place, the resource keeps its ID | Read which attributes change |
| - | Destroy the resource | Stop and confirm it is intended |
| -/+ | Destroy, then create a replacement | Expect downtime for that resource |
| +/- | Create the replacement first, then destroy the old one | Safer, but needs room for both |
| <= | Read a data source during apply | Harmless, just a read |

Here is a small in place change: bumping one server's instance type. The outputs in this lesson are from Terraform 1.17 with the AWS provider 6.x in ap-south-1; IDs and attribute counts will differ in your account.

```bash
terraform plan
```

```plaintext
aws_instance.worker: Refreshing state... [id=i-0b7c2d4e6f8091a2b]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  ~ update in-place

Terraform will perform the following actions:

  # aws_instance.worker will be updated in-place
  ~ resource "aws_instance" "worker" {
        id                                   = "i-0b7c2d4e6f8091a2b"
      ~ instance_type                        = "t3.medium" -> "t3.large"
        tags                                 = {
            "Name" = "worker"
        }
        # (30 unchanged attributes hidden)

        # (8 unchanged blocks hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

- **The header:** lists only the symbols this plan uses.
- **Each block:** starts with a comment line saying what will happen and why, such as *will be updated in-place* or *must be replaced*.
- **Arrows:** show old value on the left and new value on the right.
- **(known after apply):** means the value, such as a new instance ID, only exists once the cloud creates it.
- **The summary line:** totals every action. Read it first, every time.

> **Note**
> 
> For EC2, changing the instance type is done in place by stopping and starting the instance. In place does not always mean zero downtime, so read what the attribute does, not just the symbol.

---

## 4. Replacements and "forces replacement"

Some attributes cannot be changed on a live resource. An EC2 instance cannot swap its AMI or move to another subnet; it has to be rebuilt. The provider marks these attributes, and plan tells you which one triggered the rebuild. This was the configuration from Charvi's Friday pull request.

```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "api" {
  count         = 6
  ami           = data.aws_ami.ubuntu.id
  instance_type = "c6i.large"
  subnet_id     = var.private_subnet_ids[count.index % 2]

  tags = {
    Name = "api-${count.index}"
  }
}
```

*The AMI now comes from a data source owned by Canonical, so any new image release changes it.*

```plaintext
data.aws_ami.ubuntu: Reading...
data.aws_ami.ubuntu: Read complete after 1s [id=ami-0c1a7f89451184c8b]
aws_instance.api[0]: Refreshing state... [id=i-0a1b2c3d4e5f60001]

Terraform will perform the following actions:

  # aws_instance.api[0] must be replaced
-/+ resource "aws_instance" "api" {
      ~ ami                                  = "ami-0f58b397bc5c1f2e8" -> "ami-0c1a7f89451184c8b" # forces replacement
      ~ arn                                  = "arn:aws:ec2:ap-south-1:123456789012:instance/i-0a1b2c3d4e5f60001" -> (known after apply)
      ~ id                                   = "i-0a1b2c3d4e5f60001" -> (known after apply)
      ~ private_ip                           = "10.0.11.24" -> (known after apply)
        tags                                 = {
            "Name" = "api-0"
        }
        # (19 unchanged attributes hidden)

        # (8 unchanged blocks hidden)
    }
```

*The first of six identical blocks, trimmed. The words forces replacement point at the exact cause.*

```plaintext
Plan: 6 to add, 0 to change, 6 to destroy.
```

*The line nobody read on Friday.*

The default order for a replacement is destroy first, then create. For servers behind a load balancer, that means all six disappear before any new one is ready. Adding a lifecycle rule flips the order:

```hcl
  lifecycle {
    create_before_destroy = true
  }
```

*Added inside the aws_instance block. The plan symbol changes from -/+ to +/-.*

With `create_before_destroy`, Terraform creates the new server first and destroys the old one only after the new one exists. It does not wait for your app's health checks, so for zero downtime rollouts, teams usually move servers into an Auto Scaling group with an instance refresh. But the plan is what tells you that you need any of this.

---

## 5. Flags You Will Actually Use

| Flag | What it does | When to use it |
|---|---|---|
| -out=tfplan | Saves the plan to a binary file for apply | Always in CI and for any reviewed change |
| -var-file=prod.tfvars | Loads variable values from a file | One file per environment |
| -var 'name=value' | Sets a single variable | Quick one off values |
| -refresh-only | Shows only drift between state and real objects | After someone edited resources by hand |
| -replace=ADDRESS | Forces one resource to be replaced | A broken server that must be rebuilt |
| -destroy | Plans the destruction of everything in state | Before tearing down a test environment |
| -target=ADDRESS | Limits the plan to one resource and its dependencies | Rare recovery work only; Terraform prints a warning |
| -detailed-exitcode | Exit 0 no changes, 1 error, 2 changes present | Drift checks and scripts |
| -input=false | Never prompts for missing variables | Every non interactive run |
| -lock-timeout=5m | Waits for a state lock instead of failing at once | Busy repos with many pipelines |

```bash
terraform plan -var-file=prod.tfvars -input=false -detailed-exitcode
echo $?
```

*A nightly drift check: exit code 2 means the real infrastructure no longer matches the code.*

```plaintext
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
0
```

---

## 6. Saved Plans, JSON and CI

Without `-out`, Terraform ends every plan with a note: it cannot guarantee the same actions if you run apply now, because apply would plan again and the world may have changed in between. A saved plan fixes that.

```bash
terraform plan -input=false -out=tfplan
```

*The plan file contains the exact actions and can contain sensitive values, so never commit it to Git.*

```plaintext
Plan: 6 to add, 0 to change, 6 to destroy.

Saved the plan to: tfplan

To perform exactly these actions, run the following command to apply:
    terraform apply "tfplan"
```

`terraform apply tfplan` applies exactly those actions with no new prompt. If the state changed after the plan was saved, apply refuses the stale plan, so you never apply something nobody reviewed. `terraform show tfplan` prints the plan again, and `terraform show -json tfplan` turns it into JSON that scripts can check.

```bash
#!/usr/bin/env bash
set -euo pipefail

terraform plan -input=false -no-color -out=tfplan
terraform show -json tfplan > plan.json

deletes=$(jq '[.resource_changes[] | select(.change.actions | index("delete"))] | length' plan.json)

if [ "${deletes}" -gt 0 ]; then
  echo "This plan deletes or replaces ${deletes} resource(s):"
  jq -r '.resource_changes[] | select(.change.actions | index("delete")) | "  \(.address) \(.change.actions | join(","))"' plan.json
  echo "A second reviewer must approve before apply."
  exit 1
fi

echo "No deletes or replacements in this plan."
```

*plan-guard.sh: a replacement shows up in JSON as the actions delete and create, so one check catches both destroys and replacements.*

```plaintext
This plan deletes or replaces 6 resource(s):
  aws_instance.api[0] delete,create
  aws_instance.api[1] delete,create
  aws_instance.api[2] delete,create
  aws_instance.api[3] delete,create
  aws_instance.api[4] delete,create
  aws_instance.api[5] delete,create
A second reviewer must approve before apply.
```

*What the guard prints for the Friday change. With create_before_destroy the actions read create,delete instead.*

![The reviewed plan pipeline in two rows. First row: a pull request with the AMI change, then plan -out runs with a read only AWS role, then the plan is posted on the pull request, highlighted in yellow, with the summary and every replacement. Second row: a guard script flags deletes, then approval from a second reviewer, and finally, in black, apply tfplan runs the plan as reviewed.](../images/terraform-terraform-plan/1796030196463-179882309.png)

*Plan on every pull request, gate the risky ones, and apply only the saved plan.*

---

## 7. Charvi's Change, Replayed Properly

1. **Pin the AMI:** the AMI ID goes back into a variable that the team changes on purpose, so a new Ubuntu release can never trigger a rebuild by itself.
2. **Add create_before_destroy:** the plan now shows `+/-` and *create replacement and then destroy*.
3. **Plan on the pull request:** CI runs `plan -out=tfplan` and posts the output. The summary reads 6 to add, 6 to destroy.
4. **Guard fires:** plan-guard.sh lists six replacements and asks for a second reviewer, who schedules the change for 4 AM, the lowest traffic hour.
5. **Apply the saved plan:** at 4 AM, `terraform apply tfplan` runs exactly the reviewed actions, and each new server exists before its old one is removed.
6. **Verify:** a final plan shows *No changes*, no orders fail, and the team opens a ticket to move the API into an Auto Scaling group with instance refresh.

> 💡 **What changed**
> 
> The plan output on Friday and on Monday was almost the same. What changed was the process around it: a saved plan, a person who had to read the summary line, and a script that refused to let six replacements go through quietly at dinner time.

---

## 8. Common Myths

**✅ Pros**

- Reality: plan only reads and reports; nothing in the cloud changes.
- Reality: ~ update in place can still restart a resource, as with an EC2 instance type change.
- Reality: a plan without -out can differ from what apply later does.
- Reality: plan reads real infrastructure, so it does need credentials.

**❌ Cons**

- Myth: running plan in production is risky.
- Myth: in place updates never cause downtime.
- Myth: apply always does exactly what the last plan showed.
- Myth: plan works offline like validate.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the summary line | 6 to destroy slips through in a long plan | Read the Plan: line first, every time |
| Using apply -auto-approve without a saved plan | Apply re-plans and runs whatever it finds | plan -out, review, then apply tfplan |
| Committing tfplan files | Plans can hold secrets in plain form | Add *.tfplan and tfplan to .gitignore |
| Using -target for normal work | State drifts from the full configuration | Keep -target for rare recovery |
| Ignoring forces replacement | Databases and servers get rebuilt | Search the plan for -/+ and forces replacement |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform plan do? | Refreshes state, compares with config, proposes actions, changes nothing |
| What do -/+ and +/- mean? | Replacement; destroy first by default, create first with create_before_destroy |
| Why use plan -out? | Apply runs exactly the reviewed actions; stale plans are refused |
| How do you detect drift? | plan -refresh-only, or plan -detailed-exitcode on a schedule, exit 2 means changes |
| How would you stop risky changes in CI? | Saved plan, show -json, block deletes and replacements without extra approval |

#### A weak answer and a strong one

> terraform plan shows what will happen before apply, so I run it first.

> terraform plan refreshes the resources in state, compares them with the configuration and proposes creates, updates, replacements and destroys without changing anything. I always read the summary line and search for forces replacement. In CI we save the plan with -out, post it on the pull request, and a jq check on show -json makes any delete or replacement need a second approver. That check would have stopped an AMI change that once replaced all six of our API servers during peak hours.

The strong answer explains the mechanism, names the risky symbols, describes a real review process and ties it to an incident. That is what interviewers listen for.

---

## 11. Try This Today

About 20 minutes, entirely free, with no cloud account, using Terraform's built in `terraform_data` resource.

- **Write:** a main.tf with two `terraform_data` resources: one with `input = "one"`, one with `triggers_replace = ["v1"]`. Run `terraform init` and `terraform apply`.
- **Change:** the input to "two" and the trigger to "v2". Run `terraform plan` and find the `~` and `-/+` blocks.
- **Save:** with `terraform plan -out=tfplan`, then run `terraform show -json tfplan | jq '.resource_changes[].change.actions'`.
- **Guard:** run the plan-guard.sh script from section 6 and watch it flag the replacement.
- **Check drift:** apply, then run `terraform plan -detailed-exitcode` and confirm the exit code is 0.

---

## 12. Key Takeaways

- terraform plan refreshes state, compares it with your configuration and proposes actions without changing anything.
- Know the symbols: + create, ~ update in place, - destroy, -/+ and +/- replace.
- Read the summary line first and search for forces replacement before every apply.
- Save plans with -out and apply the file, so what runs is exactly what was reviewed.
- Use show -json, -detailed-exitcode and -refresh-only to automate reviews and drift checks.
- Next up is **terraform apply**, which takes a plan and actually makes the changes in your cloud, safely.
