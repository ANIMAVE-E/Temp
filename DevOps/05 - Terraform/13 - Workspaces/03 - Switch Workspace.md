# Switch Workspace

*Terraform › Workspaces*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-switch-workspace

Yuvan was a DevOps engineer at a logistics startup in Chennai that tracked about 18,000 delivery bikes across Tamil Nadu. The Terraform code for the tracking backend lived in one folder with three CLI workspaces: `dev`, `qa` and `staging`. Production had its own folder and its own AWS account, so everyone felt safe.

On a Thursday evening Yuvan finished testing a new queue setup and wanted to tear down the QA copy to save money. The terminal had been open since lunch. Yuvan typed `terraform destroy`, saw 41 resources in the plan, assumed that was QA, and typed yes. Eleven minutes later the QA lead messaged the team: staging was gone. Earlier that afternoon Yuvan had switched to `staging` to check an output and never switched back. Thirty five testers lost most of Friday while staging was rebuilt, and a partner demo slipped by a day.

Nothing was wrong with Terraform. The problem was that switching a workspace is invisible once it is done. This topic is about switching on purpose, checking where you are, and making it very hard to act on the wrong state.

![Map of this topic. At the top is Switch Workspace. Below it are six parts: what switching does, it points at another state. select and its flags, -or-create and exit codes. What stays the same, code, backend and credentials. Where the choice lives, the .terraform/environment file. Switching safely in CI, TF_WORKSPACE and plan files. And interview questions, what they really ask.](../images/terraform-switch-workspace/1796031048709-117669475.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Switching a Workspace Really Does

> 💡 **In one line**
> 
> terraform workspace select NAME changes which existing state every following plan, apply, destroy, output and state command reads and writes, without touching your code, your backend settings or any real resource.

In the last two topics you learned that each workspace has its own state, and you created a few. Switching is the everyday part. You do it far more often than you create a workspace, and it is the part that causes accidents.

When you switch, nothing in the cloud moves. No server is stopped, no bucket is copied. Terraform simply remembers a different name, and from then on it loads the state stored under that name. The value of `terraform.workspace` inside your code changes with it, so names, sizes and tags that depend on it change too.

> Switching changes what Terraform is looking at. It never changes what exists.

---

## 2. The select Command and Its Flags

The outputs below come from Terraform 1.17 on a Mac with a local backend. The messages are the same on Linux and with an S3 backend.

```bash
terraform workspace show
terraform workspace select staging
terraform workspace show
```

*show prints the active name. select switches to a workspace that already exists.*

```plaintext
dev
Switched to workspace "staging".
staging
```

#### When the workspace does not exist

```bash
terraform workspace select stagin
echo "exit code: $?"
```

```plaintext
Workspace "stagin" doesn't exist.

You can create this workspace with the "new" subcommand 
or include the "-or-create" flag with the "select" subcommand.
exit code: 1
```

*A typo fails loudly with exit code 1, and you stay in the workspace you were in.*

#### Creating it if missing

```bash
terraform workspace select -or-create qa-feature-eta
```

```plaintext
Created and switched to workspace "qa-feature-eta"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "terraform plan" Terraform will not see any existing state
for this configuration.
```

Two small details matter in scripts. Selecting the workspace you are already in prints nothing and returns exit code 0. And `-or-create` turns a typo into a brand new empty workspace, so a plan there would try to create everything from scratch.

| Command | When to use it | Watch out for |
|---|---|---|
| terraform workspace show | Before every apply or destroy | It is the only reliable answer to where am I |
| terraform workspace list | To see all names, star marks the active one | Remote backends need list permission on the bucket |
| terraform workspace select NAME | Long lived envs like dev, qa, staging | Fails if the name is wrong, which is good |
| terraform workspace select -or-create NAME | Short lived copies per branch or tester | A typo silently creates an empty workspace |
| TF_WORKSPACE=NAME | CI jobs, one workspace per job | Overrides select and hides from your prompt |

---

## 3. What Changes and What Stays the Same

Beginners often think a workspace is a whole separate environment. It is not. Here is exactly what moves when you switch.

![Flow of a switch, top to bottom. You run terraform workspace select staging. Terraform asks the backend whether staging exists, highlighted in yellow. If yes, it writes the choice to .terraform/environment, which now says staging, and the next plan or apply reads the staging state only. If no, Terraform shows an error with exit code 1 and nothing is changed.](../images/terraform-switch-workspace/1796031054719-794664722.png)

*A switch is one small file write. Everything after it follows that file.*

| Thing | Changes on switch? | Why it matters |
|---|---|---|
| State file Terraform reads and writes | Yes | Plan compares code with this state only |
| Value of terraform.workspace | Yes | Names, tags and lookups follow it |
| Your .tf files | No | Every workspace runs the same code |
| Backend bucket and region | No | Only the key path inside it changes |
| AWS credentials and profile | No | Your shell decides these, not the workspace |
| Which tfvars file is loaded | No | terraform.tfvars loads in every workspace unless you pass -var-file |

The last two rows surprise people. If your shell is logged in to the dev account and you switch to `staging`, Terraform still talks to the dev account. And `terraform.tfvars` is loaded no matter which workspace is active, so per environment values need their own files passed with `-var-file`.

---

## 4. Where the Choice Is Stored

The active workspace name lives in a small text file, `.terraform/environment`, inside your working directory. With the default workspace and no switch yet, the file may not exist at all.

```bash
cat .terraform/environment
ls terraform.tfstate.d
```

*On a local backend, each non default workspace has a folder under terraform.tfstate.d.*

```plaintext
staging
dev  qa  staging
```

- **Per folder:** two terminals open in the same folder share the choice, because they read the same file. Switching in one changes the other.
- **Per clone:** a second clone of the repo on the same laptop has its own .terraform folder and its own choice.
- **Per machine:** your teammate's workspace has nothing to do with yours. Their staging switch never reaches your laptop.
- **Fresh CI runners:** a new checkout has no .terraform folder, so it starts in default unless the job selects a workspace.

With `-chdir`, Terraform reads the file in that folder, so `terraform -chdir=infra/tracking workspace show` answers for that project even if your shell is elsewhere.

> **Note**
> 
> Deleting the .terraform folder to fix a provider problem also deletes your workspace choice. After the next terraform init you are back in default, which is another reason to always run workspace show before acting.

---

## 5. Switching in Scripts and CI

In a pipeline nobody is watching a prompt, so the job must choose the workspace explicitly and prove it. Yuvan's team settled on this script, called by every job with the environment name.

```bash
#!/usr/bin/env bash
set -euo pipefail

ws="${1:?usage: tf-apply.sh <dev|qa|staging>}"
vars="env/${ws}.tfvars"

if [ ! -f "$vars" ]; then
  echo "No $vars file, refusing to continue" >&2
  exit 1
fi

terraform init -input=false
terraform workspace select "$ws"
echo "Active workspace: $(terraform workspace show)"

terraform plan -input=false -var-file="$vars" -out=tfplan
terraform apply -input=false tfplan
```

*tf-apply.sh: plain select, so a wrong name stops the job instead of creating an empty workspace.*

![A safe apply in two rows. First row, left to right: the job names the environment, dev, staging or qa. Then terraform workspace select, highlighted in yellow, where a typo fails. Then a check that the tfvars file exists, such as env/staging.tfvars. Second row: plan with -out=tfplan, highlighted in yellow, because the plan records the workspace. Then apply tfplan, which refuses to run in any other workspace.](../images/terraform-switch-workspace/1796031060443-472441634.png)

*Each step either confirms the workspace or fails before anything changes.*

#### Saved plans remember the workspace

A plan saved with `-out` records the workspace it was made in. If someone switches between plan and apply, Terraform refuses.

```plaintext
Error: The plan file describes changes to the "staging" workspace, but the
"default" workspace is currently in use.
```

*Output from Terraform 1.17 when a staging plan is applied from default. The full message also tells you to select staging again.*

#### TF_WORKSPACE

Setting `TF_WORKSPACE=staging` makes every Terraform command in that shell use staging, and `terraform workspace select` then fails with a message that the workspace is overridden by the variable. That is good in a CI job where one job equals one environment. On a laptop it is risky, because nothing in the folder shows it.

---

## 6. Make the Active Workspace Impossible to Miss

Yuvan's real fix was not more care. It was making the answer visible all the time. This function adds the workspace to a bash prompt, and also respects `TF_WORKSPACE`.

```bash
tf_ws() {
  local ws
  if [ -n "${TF_WORKSPACE:-}" ]; then
    ws="$TF_WORKSPACE"
  elif [ -f .terraform/environment ]; then
    ws="$(cat .terraform/environment)"
  elif [ -d .terraform ]; then
    ws="default"
  else
    return 0
  fi
  printf ' [tf:%s]' "$ws"
}

PS1='\u@\h:\w$(tf_ws)\$ '
```

*Add to ~/.bashrc. It reads a file instead of running terraform, so the prompt stays fast.*

```plaintext
yuvan@lap:~/infra/tracking [tf:staging]$
```

A second guard lives in the code. If settings come from a map keyed by workspace, an unexpected workspace such as `default` fails at plan time instead of quietly building something.

```hcl
locals {
  settings = {
    dev     = { instance_type = "t3.micro", min_size = 1 }
    staging = { instance_type = "t3.small", min_size = 2 }
    qa      = { instance_type = "t3.micro", min_size = 1 }
  }

  env = local.settings[terraform.workspace]
}
```

```plaintext
Error: Invalid index

  on main.tf line 8, in locals:
   8:   env = local.settings[terraform.workspace]
    ├────────────────
    │ local.settings is object with 3 attributes
    │ terraform.workspace is "default"

The given key does not identify an element in this collection value.
```

*What terraform plan prints in the default workspace. Nobody can apply by accident from there.*

> 💡 **The habit that saves you**
> 
> Read the workspace name out loud before typing yes. If it is not in your prompt, run terraform workspace show. Two seconds of checking costs nothing compared with rebuilding an environment.

---

## 7. Yuvan's Setup, Done Properly

After the staging rebuild, Yuvan changed the team setup in one afternoon.

1. **Visible prompt:** everyone added the `tf_ws` function, so the active workspace sits next to the folder name.
2. **Map guard:** settings moved into a map keyed by `terraform.workspace`, so default fails at plan time.
3. **One script:** laptops and CI both use `tf-apply.sh` with plain `select` and a saved plan.
4. **Var files per env:** `env/dev.tfvars`, `env/qa.tfvars` and `env/staging.tfvars`, passed with `-var-file`.
5. **Destroy only from CI:** destroying staging needs a manual approval step in the pipeline, not a laptop.
6. **Tags:** every resource carries a `Workspace` tag, so the console shows which copy a resource belongs to.

Three months later a new teammate ran a destroy meant for QA while sitting in staging. The prompt said `[tf:staging]`, the plan showed staging names, and the teammate stopped before typing yes. Nothing broke.

---

## 8. Common Myths

**✅ Pros**

- Reality: switching only changes which state Terraform reads; no resource is touched.
- Reality: the choice is stored per working folder, so teammates are never switched by you.
- Reality: credentials come from your shell, so switching does not change the AWS account.
- Reality: a saved plan refuses to apply in a different workspace.

**❌ Cons**

- Myth: switching to staging moves you into the staging servers.
- Myth: when a teammate switches workspace, everyone on the team switches too.
- Myth: selecting the prod workspace logs you in to the prod account.
- Myth: you can plan in one workspace and safely apply in another.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying in a terminal opened hours ago | You act on whatever workspace you left it in | Run terraform workspace show first, or show it in the prompt |
| Using -or-create for long lived envs | A typo creates an empty workspace and a full create plan | Use plain select for dev, qa and staging |
| Relying on terraform.tfvars per env | Same values load in every workspace | Pass env/NAME.tfvars with -var-file |
| Leaving TF_WORKSPACE exported on a laptop | Commands use another workspace and select fails | Set it only inside CI jobs |
| Deleting .terraform and carrying on | You are silently back in default | Select the workspace again after init |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform workspace select do? | Changes the active state, not code, backend or resources |
| Where is the active workspace stored? | In .terraform/environment in the working folder, per clone |
| select versus select -or-create? | Plain select fails on typos; -or-create suits short lived copies |
| How do you pick a workspace in CI? | Explicit select or TF_WORKSPACE, plus a saved plan |
| How do you avoid applying to the wrong one? | Prompt, workspace show, map guard, saved plans, destroy only via CI |

#### A weak answer and a strong one

> You run terraform workspace select and then apply. Just be careful which one you are in.

> select changes which state Terraform reads and writes; code, backend and credentials stay the same. The choice lives in .terraform/environment, so it is per folder and invisible unless you surface it. On our team the prompt shows the workspace, settings come from a map keyed by terraform.workspace so default fails at plan time, and CI uses plain select with a saved plan, which Terraform refuses to apply in a different workspace.

The strong answer explains the mechanism, names where the state of the choice lives, and lists concrete guards that the candidate has actually used.

---

## 11. Try This Today

This works with no cloud account, using the built in `terraform_data` resource. It takes about 15 minutes.

- **Set up:** create a folder with `resource "terraform_data" "env" { input = terraform.workspace }`, run `terraform init`, then `terraform workspace new dev` and `terraform workspace new staging`.
- **Switch and watch:** run `terraform workspace select dev`, then `cat .terraform/environment`. Select staging and read the file again.
- **Break it:** run `terraform workspace select stagin` and check `echo $?`. Then plan with `-out=tfplan` in staging, select dev and try `terraform apply tfplan`.
- **Guard it:** add the settings map from section 6 and run `terraform plan` in default. Read the error, then add the `tf_ws` prompt function.

---

## 12. Key Takeaways

- terraform workspace select changes which state Terraform uses; code, backend, credentials and resources stay as they are.
- The active name lives in .terraform/environment, per working folder and per clone.
- Plain select fails on a typo; keep -or-create for short lived copies.
- Saved plans record the workspace and refuse to apply in another one.
- Make the workspace visible in your prompt and guard your code so default cannot build anything.
- Next up is **Environment Isolation**, which shows exactly how far workspaces separate dev, QA and staging, and what you need beyond them for real isolation.
