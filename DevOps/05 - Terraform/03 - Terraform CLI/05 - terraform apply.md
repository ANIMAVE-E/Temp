# terraform apply

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-apply

Aarav was the only platform engineer at an edtech company in Pune that ran live evening classes for about 40,000 students. On a Tuesday morning Aarav opened a pull request to allow HTTPS on a new load balancer, ran `terraform plan`, and pasted the result into Slack. It said *1 to add, 0 to change, 0 to destroy*. The tech lead replied with a thumbs up.

At 7 PM, with classes about to start, Aarav ran `terraform apply -auto-approve` from a laptop and went to make tea. Apply made a brand new plan. That afternoon Canonical had published a fresh Ubuntu image, and the code looked up the AMI with `most_recent = true`. The new plan quietly said *7 to add, 0 to change, 6 to destroy*. All six app servers were terminated together and rebuilt. For 22 minutes students saw a 502 page. The plan Aarav reviewed was not the plan that ran, and that gap is what this topic is about.

![Map of this topic. In the centre is terraform apply. Around it are six parts: what apply does, plan, confirm and change. Flags you will use, replace, target and more. Step by step, lock, refresh and API calls. Apply in a pipeline, Aarav's 7 PM release. Saved plan files, run what was reviewed. And when apply fails, no rollback and stale plans.](../images/terraform-terraform-apply/1796029860302-9362891.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform apply Actually Does

> 💡 **In one line**
> 
> `terraform apply` is the command that makes real infrastructure match your code: it builds a plan (or takes a saved one), asks for approval, calls the provider APIs to create, update or delete resources, and records the result in the state file.

`terraform plan` only shows a proposal. Nothing in your cloud account changes until apply runs. That makes apply the one command in the everyday workflow that can cost money, cause downtime or delete data, so it deserves more care than any other.

Apply works in one of two modes. With no plan file, it runs a fresh plan, prints it and waits for you to type `yes`. With a saved plan file, it skips planning and the prompt, and carries out exactly the actions in that file. Aarav's outage came from mixing the two: reviewing one plan and then running apply in the first mode, which made a different one.

> Plan is the proposal. Apply is the signature. Read what you sign.

---

## 2. What Happens, Step by Step

![Steps inside terraform apply, in three rows. First row: lock the state so nobody else can apply, refresh by reading real infrastructure through the APIs, and diff the code against state and reality. Second row: show the plan and wait for yes, walk the dependency graph ten resources at a time, and make provider API calls to create, update or delete. Third row: write state after each resource, then unlock and report Apply complete, shown in black as the final outcome.](../images/terraform-terraform-apply/1796029862001-170895016.png)

*Every apply follows this order. The plan and approval steps are skipped when you pass a saved plan file.*

- **Lock:** with a remote backend such as S3 with `use_lockfile = true`, Terraform takes a lock so two people cannot change the same state at once.
- **Refresh:** the provider reads each resource in state from the cloud, so Terraform knows about manual changes made in the console.
- **Diff:** Terraform compares your code, the refreshed state and reality, and decides which resources to create, update in place, replace or delete.
- **Approve:** the plan is printed and only the exact word `yes` continues.
- **Walk the graph:** resources run in dependency order. Independent ones run in parallel, 10 at a time by default.
- **Write state:** state is updated as each resource finishes, so a crash halfway still leaves an accurate record of what was done.

---

## 3. Interactive Apply vs a Saved Plan

#### Interactive apply

This is what most people run first. The output below is from a project using the AWS provider in the Mumbai region (ap-south-1); your IDs will differ.

```bash
terraform apply
```

*Plans, shows the plan, then waits for confirmation.*

```plaintext
aws_security_group.alb: Refreshing state... [id=sg-0a4c9e2f61b7d3e58]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create

Terraform will perform the following actions:

  # aws_vpc_security_group_ingress_rule.https will be created
  + resource "aws_vpc_security_group_ingress_rule" "https" {
      + arn                    = (known after apply)
      + cidr_ipv4              = "0.0.0.0/0"
      + from_port              = 443
      + id                     = (known after apply)
      + ip_protocol            = "tcp"
      + region                 = "ap-south-1"
      + security_group_id      = "sg-0a4c9e2f61b7d3e58"
      + security_group_rule_id = (known after apply)
      + tags_all               = (known after apply)
      + to_port                = 443
    }

Plan: 1 to add, 0 to change, 0 to destroy.

Do you want to perform these actions?
  Terraform will perform the actions described above.
  Only 'yes' will be accepted to approve.

  Enter a value: yes

aws_vpc_security_group_ingress_rule.https: Creating...
aws_vpc_security_group_ingress_rule.https: Creation complete after 1s [id=sgr-0b7e4d1c9a2f63e05]

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

Typing `y` or `Yes` does not count. Anything other than lowercase `yes` prints *Apply cancelled.* and nothing changes.

#### Saved plan

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

*The first command writes the plan to a binary file. The second applies that file without planning again and without a prompt.*

![Saved plan workflow. Top row from left to right: plan with out equals tfplan, reviewed at 11 AM. A reviewer approves after reading every plus, tilde and minus line. Then apply tfplan runs, highlighted in yellow, and no new plan is made. Below it, Terraform checks whether state has changed since the plan. If no, only the reviewed changes are applied, nothing more and nothing less, shown in black. If yes, the saved plan is stale, Terraform refuses and you plan again, shown in grey.](../images/terraform-terraform-apply/1796029863352-578904597.png)

*A saved plan turns review into a guarantee instead of a hope.*

If anything wrote to the state after the plan was made, Terraform refuses. This is the real message from Terraform 1.17:

```plaintext
Error: Saved plan is stale

The given plan file can no longer be applied because the state was changed by
another operation after the plan was created.
```

|  | terraform apply | terraform apply tfplan |
|---|---|---|
| Makes a new plan | Yes, every time | No, uses the saved one |
| Asks for yes | Yes, unless -auto-approve | No, the plan was already reviewed |
| Can pick up surprise changes | Yes, like a new AMI or console edits | No, stale plans are rejected |
| Accepts -var and -target | Yes | No, they are baked into the plan file |
| Best for | Labs and dev accounts | Shared and production environments |

---

## 4. Reading the Apply Output

Before you type yes, read the summary line first and then every resource block. The symbol in front of each resource tells you what will happen.

| Symbol | Meaning | How careful to be |
|---|---|---|
| `+` | Create a new resource | Usually safe, check names and sizes |
| `~` | Update in place | Check which attribute changes |
| `-/+` | Destroy then create a replacement | Stop and read. Look for *# forces replacement* |
| `+/-` | Create replacement first, then destroy | Safer, comes from create_before_destroy |
| `-` | Destroy | Confirm it is really meant to go |
| `<=` | Read a data source during apply | Values are unknown until apply |

During apply, long operations print progress such as `aws_db_instance.main: Still creating... [05m10s elapsed]`. An RDS instance can take 10 minutes or more, so a slow apply is not always a stuck one.

---

## 5. Flags You Will Actually Use

```bash
terraform apply -var-file=prod.tfvars
terraform apply -replace=aws_instance.app[2]
terraform apply -refresh-only
terraform apply -parallelism=3 -lock-timeout=5m
```

*Common real world forms. Quote the address in zsh, for example `'aws_instance.app[2]'`, because square brackets are special there.*

| Flag | What it does | When to use it |
|---|---|---|
| `-auto-approve` | Skips the yes prompt | Only in pipelines, ideally with a saved plan |
| `-var-file=prod.tfvars` | Loads variable values from a file | One file per environment |
| `-replace=ADDRESS` | Forces one resource to be rebuilt | A broken VM; replaces the old taint command |
| `-target=ADDRESS` | Limits apply to one resource and its dependencies | Rare recovery work only |
| `-refresh-only` | Updates state to match reality, changes no infra | After someone edited things in the console |
| `-parallelism=N` | Changes the default of 10 concurrent operations | API rate limits or fragile services |
| `-lock-timeout=5m` | Waits for a lock instead of failing at once | Busy shared state in CI |
| `-input=false` | Never prompts for missing variables | Every non interactive run |

> **Note**
> 
> Terraform itself warns that -target is not for routine use. If you need it every week, your project is probably too big and should be split into smaller root modules.

---

## 6. Apply in a Pipeline

In a team, apply should not run from laptops. Here is a GitHub Actions workflow that plans on every push to main, saves the plan as an artifact, and applies that exact file only after a person approves the `production` environment. The approval rule lives in the repository settings under Environments.

```yaml
name: terraform

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  plan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-ci
          aws-region: ap-south-1
      - run: terraform init -input=false
      - run: terraform plan -input=false -out=tfplan
      - uses: actions/upload-artifact@v4
        with:
          name: tfplan
          path: tfplan
          retention-days: 1

  apply:
    needs: plan
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-ci
          aws-region: ap-south-1
      - run: terraform init -input=false
      - uses: actions/download-artifact@v4
        with:
          name: tfplan
      - run: terraform apply -input=false tfplan
```

*.github/workflows/terraform.yml*

- **OIDC role:** `id-token: write` lets the job assume an IAM role without storing access keys in GitHub.
- **Same version twice:** a plan file must be applied with the same Terraform version and the same provider versions, so both jobs pin 1.17.2 and run init against the committed `.terraform.lock.hcl`.
- **Short retention:** plan files can contain secret values, so the artifact lives for one day only.
- **No -auto-approve needed:** applying a saved plan never prompts. The human gate is the environment approval.

---

## 7. When Apply Fails Halfway

Apply is not a transaction. There is no automatic rollback. If one resource fails, everything already created stays created and is recorded in state. Here is an apply where the security group succeeded but the EC2 instance hit a capacity problem in one zone:

```plaintext
aws_security_group.reports: Creating...
aws_security_group.reports: Creation complete after 2s [id=sg-03e9b1d4c7a2f5e86]
aws_instance.reports: Creating...

Error: creating EC2 Instance: operation error EC2: RunInstances, https response error StatusCode: 500, RequestID: 6f1c2a9e-3b7d-4c8e-a5f0-91d2e4b7c6a3, api error InsufficientInstanceCapacity: We currently do not have sufficient c7i.4xlarge capacity in the Availability Zone you requested (ap-south-1c).

  with aws_instance.reports,
  on main.tf line 41, in resource "aws_instance" "reports":
  41: resource "aws_instance" "reports" {
```

Notice there is no *Apply complete!* line. The fix is to change the code, here the subnet or instance type, and run plan and apply again. Terraform sees the security group already exists and only creates what is missing.

| Symptom | Likely cause | What to do |
|---|---|---|
| Error acquiring the state lock | Another apply or plan holds the lock | Wait or use -lock-timeout; force-unlock only if that run is truly dead |
| Saved plan is stale | State changed after the plan | Run plan again and get it reviewed again |
| Apply stops with a provider error | API limits, quotas, capacity, permissions | Fix the cause, then plan and apply again |
| Resource marked tainted | Creation started but failed midway | Next apply replaces it automatically |
| Apply waits forever at a prompt | Missing variable in CI | Pass -input=false so it fails fast with a clear error |

---

## 8. Aarav's Release, Done Properly

After the outage, Aarav changed three things. First, the AMI is now pinned in a variable and bumped on purpose in its own pull request. Second, replacements happen one new server before one old server is removed.

```hcl
variable "app_ami_id" {
  type    = string
  default = "ami-0f58b397bc5c1f2e8"
}

resource "aws_instance" "app" {
  count         = 6
  ami           = var.app_ami_id
  instance_type = "t3.medium"
  subnet_id     = var.private_subnet_ids[count.index % length(var.private_subnet_ids)]

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "app-${count.index}"
  }
}
```

*The AMI only changes when someone edits the variable, and create_before_destroy builds each new server before removing the old one.*

Third, every production change now follows the same steps:

1. **Open a pull request** with the code change only.
2. **Let CI plan** with `terraform plan -out=tfplan` and post the summary on the pull request.
3. **Review the plan**, especially every `-/+` and `-` line and the summary counts.
4. **Merge** and let the pipeline make the final plan file on main.
5. **Approve the production environment** after reading that plan.
6. **Apply the saved file** with `terraform apply tfplan` and watch the output until *Apply complete!*

> 💡 **What changed**
> 
> Aarav used the same Terraform and the same AWS account. What changed is that the plan a human approves is now the only plan that can run. Two weeks later a teammate edited state mid release, apply stopped with *Saved plan is stale*, and the only cost was five minutes to plan again. No student noticed.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: apply without a plan file makes a new plan, which can differ from the one you reviewed.
- Reality: a failed apply keeps what it already created; you fix and apply again.
- Reality: -auto-approve is fine in a pipeline that applies a reviewed saved plan.
- Reality: running apply twice with no code changes should report no changes.

**❌ Cons**

- Myth: if I ran plan earlier, apply will do the same thing.
- Myth: a failed apply rolls everything back.
- Myth: -auto-approve is always dangerous.
- Myth: running apply again will create duplicate resources.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| -auto-approve from a laptop | Unreviewed changes hit production | Apply saved plans from CI with an approval gate |
| Skimming only the summary line | A hidden replacement deletes a database | Read every -/+ and - block |
| Using most_recent AMIs in production | Servers get replaced on a random day | Pin AMI IDs and bump them on purpose |
| Running -target as a habit | State and code drift apart | Apply whole root modules; split big ones |
| Force unlocking a live run | Two applies corrupt the state | Confirm the other run has really died first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform apply do? | Plans or loads a saved plan, asks for approval, calls provider APIs in graph order, writes state |
| Why apply a saved plan file? | What runs is exactly what was reviewed; stale plans are rejected |
| What happens if apply fails halfway? | No rollback, completed resources stay in state, fix and apply again |
| How do you force one resource to be recreated? | -replace=ADDRESS, which replaced terraform taint |
| How do you run apply safely in CI? | OIDC credentials, plan artifact, environment approval, pinned versions, state locking |

#### A weak answer and a strong one

> terraform apply creates the resources. In pipelines we add -auto-approve so it does not ask for yes.

> Apply turns a plan into real changes. In production I never let it make a fresh plan. CI runs plan -out=tfplan, a reviewer reads the plan and approves the environment, and the apply job runs terraform apply tfplan with the same Terraform and provider versions. If state changed in between, Terraform rejects the stale plan. I learned why after a most_recent AMI lookup replaced six servers during a release.

The strong answer explains the gap between plan and apply, shows a safe pipeline and ends with a real lesson learned.

---

## 11. Try This Today

You can practise every idea here on your laptop with no cloud account, using the built in `terraform_data` resource. It needs no provider download.

```hcl
resource "terraform_data" "web" {
  input = "v1"
}

output "web_id" {
  value = terraform_data.web.id
}
```

*main.tf in an empty folder*

- **Step 1:** run `terraform init`, then `terraform plan -out=tfplan` and `terraform apply tfplan`.
- **Step 2:** change `v1` to `v2`, run plain `terraform apply`, and type `no`. Read the `~` update lines.
- **Step 3:** make a new plan file, then run `terraform apply -auto-approve` without it, and finally try `terraform apply tfplan`. You will see *Saved plan is stale*.
- **Step 4:** run `terraform apply -replace=terraform_data.web` and note the `-/+` symbol.

---

## 12. Key Takeaways

- terraform apply is the only everyday command that changes real infrastructure.
- Without a plan file it plans again, so what runs can differ from what you reviewed.
- terraform apply tfplan runs exactly the reviewed plan and refuses if state has changed.
- Apply has no rollback; completed resources stay and you fix forward.
- Use -replace for a single rebuild and keep -target for rare recovery work.
- Next up is **terraform destroy**, which removes everything a configuration manages and shows how to do that without losing data you meant to keep.
