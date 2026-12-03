# Create Workspace

*Terraform › Workspaces*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-create-workspace

Aadhya ran the platform team of two at a payroll software company in Chennai. Six testers shared one staging environment. Every morning someone's test data was wiped by someone else's test, and the testers lost about two hours a day each just setting data up again. The March release slipped by four days, and the head of engineering asked a simple question: why can't every tester have a separate copy?

The stack was already in Terraform with an S3 backend, so Aadhya chose workspaces. The first week was messy. One tester ran `terraform workspace new qa-Meera` and another ran `qa-meera`, so two full copies of the stack were created for the same person. Nobody noticed the extra one for three weeks, and it cost ₹7,400. Then a pipeline failed because `TF_WORKSPACE` was set in CI and the create command refused to run.

None of this was Terraform being difficult. It was the team not knowing exactly how creating a workspace behaves. That is what this lesson covers.

![Map of this topic. A black header node, Create Workspace, points to six parts. terraform workspace new, what it really does. select -or-create, safe in scripts and CI. The three flags, -lock, -lock-timeout and -state. Aadhya's tester stacks, one copy per tester. Naming rules, what Terraform accepts. Interview questions, what they really ask.](../images/terraform-create-workspace/1796031002855-846246513.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Creating a Workspace Does

> 💡 **In one line**
> 
> terraform workspace new NAME creates a new, empty state for the current configuration and backend, then switches you into it, so the next plan builds a fresh copy of the infrastructure.

Creating a workspace does not create any cloud resources. It does not copy your code or change your backend settings. It only prepares a new state slot and makes it current. The real copy appears later, when you run `terraform apply` inside it.

![What terraform workspace new does, in two rows. First row: you run workspace new. Terraform checks the name, highlighted in yellow: it must be URL safe with no slashes. Then it locks the state, unless you pass -lock=false. Second row: it prepares an empty state slot, or a copy from -state, in yellow. Finally it switches to the new workspace and saves the name locally, shown in black.](../images/terraform-create-workspace/1796031006435-701419451.png)

*Five quick steps, and not one of them touches your cloud account.*

---

## 2. terraform workspace new, Line by Line

The syntax is short. Run it from the folder that holds your configuration, after `terraform init`. The outputs in this lesson come from Terraform 1.17 on a Mac; Linux prints the same text.

```bash
terraform workspace new qa-meera
terraform workspace list
```

*Create the workspace, then confirm it exists and is current.*

```plaintext
Created and switched to workspace "qa-meera"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "terraform plan" Terraform will not see any existing state
for this configuration.
  default
* qa-meera
```

Read that message carefully. *Terraform will not see any existing state* means the first plan will want to create everything. That is correct and expected in a new workspace. It would be alarming only if you thought you were in production.

#### What changed on disk

With the local backend, Terraform creates an empty folder `terraform.tfstate.d/qa-meera/` and writes the name into `.terraform/environment`. The state file itself appears after the first apply. With the S3 backend, that workspace's state lives under the `env:/qa-meera/` prefix in the same bucket.

```bash
terraform workspace new qa-meera
```

*Running it a second time for a name that already exists.*

```plaintext
Workspace "qa-meera" already exists
```

---

## 3. The Three Flags

`terraform workspace new -help` lists only three options. Each one has a clear use.

| Flag | Default | What it does | When to use it |
|---|---|---|---|
| -lock=false | Locking on | Skips the state lock while creating | Almost never; only if a stale lock blocks you and nobody else is running |
| -lock-timeout=60s | 0s | Retries the lock for that long before failing | CI jobs that may overlap with another run |
| -state=path | None | Copies an existing state file into the new workspace | Moving a hand managed state into a workspace |

#### Seeding a workspace from an existing state

```bash
terraform workspace new -state=old/terraform.tfstate payroll-legacy
terraform state list
```

*The new workspace starts with a copy of that state instead of an empty one.*

```plaintext
Created and switched to workspace "payroll-legacy"!
...
aws_db_instance.payroll
aws_instance.app
aws_security_group.app
```

This is useful when a team has an old local state file and wants it managed alongside the other workspaces. The original file is copied, not moved, so keep only one of them in use afterwards.

---

## 4. Naming Rules That Save You Later

Terraform itself is fairly relaxed. A name must be URL safe, have no path separators and not be empty. Spaces and slashes are rejected:

```bash
terraform workspace new "qa meera"
```

```plaintext
Error: 
The workspace name "qa meera" is not allowed. The name must contain only URL safe
characters, contain no path separators, and not be an empty string.
```

But `QA_Meera.1` is accepted, and so is `qa-Meera` next to `qa-meera`. Names are case sensitive, which is how Aadhya ended up with two copies for one tester. Terraform's rules are the minimum. Your team needs stricter ones.

- **Lowercase only:** the name ends up inside resource names, and many AWS names, such as S3 buckets and RDS identifiers, must be lowercase anyway.
- **A fixed prefix:** for example `qa-` for tester copies, so a quick list shows what each workspace is for.
- **Short:** names flow into resource identifiers that have length limits.
- **Enforced in code:** a precondition can reject a workspace that breaks the rule before anything is created.

```hcl
resource "aws_db_instance" "payroll" {
  identifier          = "payroll-${terraform.workspace}"
  engine              = "postgres"
  engine_version      = "16"
  instance_class      = "db.t4g.micro"
  allocated_storage   = 20
  username            = "payroll"
  password            = var.db_password
  skip_final_snapshot = true

  tags = {
    Workspace = terraform.workspace
    Owner     = var.tester_email
  }

  lifecycle {
    precondition {
      condition     = can(regex("^qa-[a-z0-9-]+$", terraform.workspace))
      error_message = "Tester stacks must run in a workspace named like qa-meera."
    }
  }
}
```

*The tester database. The precondition stops a plan in any workspace that does not follow the naming rule, including default.*

```plaintext
Error: Resource precondition failed

  on main.tf line 18, in resource "aws_db_instance" "payroll":
  18:       condition     = can(regex("^qa-[a-z0-9-]+$", terraform.workspace))
    ├────────────────
    │ terraform.workspace is "default"

Tester stacks must run in a workspace named like qa-meera.
```

*What a plan in the default workspace prints.*

---

## 5. select -or-create for Scripts and CI

`workspace new` fails if the workspace already exists. That is a good signal when you type it by hand, but it breaks a script on the second run. Since Terraform 1.4, `terraform workspace select -or-create NAME` switches to the workspace if it exists and creates it if it does not.

|  | workspace new NAME | workspace select -or-create NAME |
|---|---|---|
| Workspace missing | Creates and switches | Creates and switches |
| Workspace exists | Fails: already exists | Switches to it |
| Copy a state with -state | Supported | Not supported |
| Best for | Typing by hand, a deliberate first create | Scripts and pipelines that may rerun |

> **Note**
> 
> Neither command works while TF_WORKSPACE is set to a different name. Terraform prints that the workspace is overridden by the environment variable and exits with an error. Unset it, or set it to the name you want, before creating.

---

## 6. The First Plan in a New Workspace

The first plan in a fresh workspace has nothing in state to compare with, so every resource shows as new. On Aadhya's stack it looked like this; your counts will differ.

```bash
terraform plan -out=qa-meera.tfplan
```

```plaintext
  # aws_db_instance.payroll will be created
  + resource "aws_db_instance" "payroll" {
      + identifier     = "payroll-qa-meera"
      + instance_class = "db.t4g.micro"
      ...
    }

Plan: 6 to add, 0 to change, 0 to destroy.
```

Check two things before you apply. The workspace name appears inside the identifiers, and the plan has zero changes and zero destroys. If a supposedly new workspace shows changes or destroys, stop: you are not where you think you are.

![Life of a tester workspace in two rows. First row: create with select -or-create qa-meera, highlighted in yellow. Plan, where everything shows as add. Apply, and the copy is built. Second row: test, with sprint work on the copy. Destroy, run inside qa-meera. Finally delete the workspace from default, shown in black.](../images/terraform-create-workspace/1796031007860-933528962.png)

*A tester copy is born, used and removed. Creating it is only the first step.*

---

## 7. Aadhya's Tester Stacks, Done Properly

Aadhya replaced the ad hoc commands with one small script that every tester runs. It enforces the naming rule, works on the first run and every rerun, and always saves a plan for review.

```bash
#!/usr/bin/env bash
set -euo pipefail

name="${1:?usage: new-tester-env.sh qa-NAME}"

if [[ ! "$name" =~ ^qa-[a-z0-9-]{2,20}$ ]]; then
  echo "Use lowercase names like qa-meera (letters, digits, hyphens)" >&2
  exit 1
fi

unset TF_WORKSPACE
terraform init -input=false
terraform workspace select -or-create "$name"
terraform workspace show
terraform plan -input=false -out="$name.tfplan"
echo "Review the plan above, then run: terraform apply $name.tfplan"
```

*new-tester-env.sh. It passes shellcheck with no warnings.*

1. **Run the script:** `./new-tester-env.sh qa-meera`. A name like `qa-Meera` is rejected before Terraform runs.
2. **Read the plan:** only additions, and every identifier ends in the tester's name.
3. **Apply the saved plan:** `terraform apply qa-meera.tfplan` builds the copy in about 12 minutes, most of it the database.
4. **Review weekly:** `terraform workspace list` on Monday shows every copy that exists.
5. **Tear down at sprint end:** destroy inside the workspace, then delete it from default.

> 💡 **Why it worked**
> 
> The commands were the same ones the testers had used before. What changed was that the rules lived in a script and a precondition instead of in people's memory, so a typo or a leftover environment variable could no longer create a stray copy.

Each tester copy costs about ₹350 a day on small instance sizes. In the next sprint nobody's data was wiped, the two hours a day came back, and the release went out on the planned date.

---

## 8. Common Myths

**✅ Pros**

- Reality: creating a workspace creates no cloud resources; apply does.
- Reality: a new workspace is empty unless you seed it with -state.
- Reality: names are case sensitive, so qa-Meera and qa-meera are two workspaces.
- Reality: select -or-create is the safe, rerunnable choice for scripts.

**❌ Cons**

- Myth: terraform workspace new spins up a new environment immediately.
- Myth: a new workspace starts with a copy of the current one's state.
- Myth: Terraform treats workspace names without regard to case.
- Myth: workspace new is fine in CI because it just skips existing names.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mixed case or free form names | Duplicate copies for the same person or purpose | Lowercase with a fixed prefix, checked in a script |
| Using workspace new in a pipeline | The second run fails with already exists | Use select -or-create |
| Leaving TF_WORKSPACE set | Create commands refuse to run | Unset it or set it to the target name |
| Applying without reading the first plan | A wrong workspace changes real resources | Expect only additions in a new workspace |
| Using -lock=false casually | Two runs can corrupt the same state | Use -lock-timeout instead |

---

## 10. Interview Questions on This Topic

These come up as quick follow ups once you say you have used workspaces.

| Question | What a strong answer includes |
|---|---|
| What does terraform workspace new do? | Creates an empty state for the same config and backend and switches to it; no resources yet |
| Why does the first plan show everything as new? | The new state is empty, so nothing is known to exist |
| How do you create a workspace safely in CI? | select -or-create, unset or align TF_WORKSPACE, save the plan |
| What does the -state flag do? | Copies an existing state file into the new workspace |
| How do you enforce naming? | Script checks plus a precondition on terraform.workspace |

#### A weak answer and a strong one

> You run terraform workspace new and it creates a new environment.

> terraform workspace new creates an empty state for the same configuration and backend and switches into it. Nothing is built until apply, and the first plan shows only additions. In CI I use select -or-create so reruns work, make sure TF_WORKSPACE is not overriding it, and enforce lowercase prefixed names with a precondition, because names are case sensitive.

The strong answer separates creating state from creating resources and shows the rerun and naming problems that only appear in real use.

---

## 11. Try This Today

No cloud account needed. In an empty folder, create this `main.tf`, then work through the steps.

```hcl
resource "terraform_data" "stack" {
  input = "payroll-${terraform.workspace}"

  lifecycle {
    precondition {
      condition     = can(regex("^qa-[a-z0-9-]+$", terraform.workspace))
      error_message = "Tester stacks must run in a workspace named like qa-meera."
    }
  }
}
```

- **Fail first:** run `terraform init` and `terraform plan` in default and read the precondition error.
- **Create:** run `terraform workspace new qa-yourname`, plan again and see *1 to add*.
- **Rerun safely:** run `terraform workspace new qa-yourname` again, then `terraform workspace select -or-create qa-yourname`, and compare.
- **Break the name:** try `terraform workspace new "qa yourname"` and read the naming error, then look inside `terraform.tfstate.d`.

---

## 12. Key Takeaways

- terraform workspace new creates an empty state and switches to it; apply builds the actual resources.
- The only flags are -lock, -lock-timeout and -state, and -state seeds the workspace from an existing file.
- Names must be URL safe with no slashes, and they are case sensitive, so set stricter team rules.
- Use select -or-create in scripts and CI, and watch out for TF_WORKSPACE.
- A first plan in a new workspace should show only additions.
- Next up is **Switch Workspace**, which covers moving between workspaces safely and making sure you always know which one you are in.
