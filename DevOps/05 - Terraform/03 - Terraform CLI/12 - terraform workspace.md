# terraform workspace

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-workspace

Samar was the platform engineer at an edtech company in Hyderabad with about two lakh students on its live quiz app. The QA team had four testers, and every one of them wanted a private copy of the backend to test a feature branch without stepping on anyone else. The Terraform code for one copy was simple: an EC2 instance for the API and an S3 bucket for uploads.

So Samar did what felt natural and copied the folder. Then copied it again. In three weeks there were six folders named `qa1` to `qa6`, each with slightly different code because fixes went into some copies and not others. Setting up a new one took about two hours of find and replace. Two of the copies had been forgotten after testing and were quietly costing around ₹9,000 a month. When the team lead asked for a seventh environment, Samar decided there had to be a better way. There was, and it was already built into the Terraform CLI.

![Map of this topic. At the top is terraform workspace. Below it are six parts: what a workspace is, one config with many states. The five commands, new, select, list and delete. Where state lives, local and S3 paths. terraform.workspace, names and sizes per environment. When not to use them, because production isolation needs more. And interview questions, what they really ask.](../images/terraform-terraform-workspace/1796030225677-727843839.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Terraform Workspace Is

> 💡 **In one line**
> 
> A Terraform CLI workspace is a named, separate state for the same configuration and backend, so one set of .tf files can manage several independent copies of the same infrastructure.

You learned in the previous topic that state is the map between your code and real resources. Every configuration starts with one state in a workspace called `default`. When you create another workspace, Terraform gives it a fresh, empty state. Plan and apply in that workspace only see and change the resources in its own state.

The code does not change. The backend does not change. Only the state that Terraform reads and writes changes. That is exactly what Samar needed: one folder of code, and one state per tester.

Think about what this means for a plan. If Samar runs `terraform plan` in `qa-ananya` after Ananya's environment is already up, Terraform compares the code with the state of that workspace only. Rohit's server, sitting in another workspace, is invisible to it. Nothing Ananya does can touch Rohit's resources through Terraform, as long as resource names stay unique, which you will handle in section 4.

> Same recipe, separate kitchens. Each workspace cooks its own copy.

---

## 2. The Workspace Commands

The `terraform workspace` command has five subcommands. The outputs below come from Terraform 1.17 on a Mac with a local backend; the messages are the same on Linux.

| Command | What it does | Notes |
|---|---|---|
| terraform workspace list | Lists all workspaces | A star marks the current one |
| terraform workspace show | Prints the current workspace name | Handy in scripts and prompts |
| terraform workspace new NAME | Creates a workspace and switches to it | The new state is empty |
| terraform workspace select NAME | Switches to an existing workspace | Add -or-create to create it if missing |
| terraform workspace delete NAME | Deletes a workspace | Refuses if the state still tracks resources |

#### Creating and switching

```bash
terraform workspace new qa-ananya
terraform workspace select -or-create qa-rohit
terraform workspace list
```

*new creates and switches. select -or-create is the safe choice in scripts, because it works whether the workspace exists or not.*

```plaintext
Created and switched to workspace "qa-ananya"!

You're now on a new, empty workspace. Workspaces isolate their state,
so if you run "terraform plan" Terraform will not see any existing state
for this configuration.
Created and switched to workspace "qa-rohit"!
...
  default
  qa-ananya
* qa-rohit
```

#### Deleting safely

```bash
terraform workspace select default
terraform workspace delete qa-rohit
```

*You cannot delete the workspace you are standing in, and you cannot delete default at all.*

```plaintext
Error: Workspace is not empty

Workspace "qa-rohit" is currently tracking the following resource
instances:
  - aws_instance.api
  - aws_s3_bucket.uploads

Deleting this workspace would cause Terraform to lose track of any
associated remote objects, which would then require you to delete them
manually outside of Terraform.
```

*Terraform protects you. Run terraform destroy in that workspace first, then delete it.*

There is a `-force` flag that skips this check, but it leaves real resources running with no state tracking them. That is how forgotten servers end up on the bill.

---

## 3. Where Each Workspace Keeps Its State

With the local backend, the default workspace uses `terraform.tfstate` in your folder, and every other workspace gets `terraform.tfstate.d/NAME/terraform.tfstate`. The name of the workspace you selected is saved in `.terraform/environment`.

With a remote backend, each workspace gets its own object. Here is Samar's S3 backend:

```hcl
terraform {
  backend "s3" {
    bucket               = "hyd-learn-tfstate"
    key                  = "qa/app/terraform.tfstate"
    region               = "ap-south-1"
    encrypt              = true
    use_lockfile         = true
    workspace_key_prefix = "workspaces"
  }
}
```

*workspace_key_prefix defaults to env: when you leave it out. A readable prefix makes the bucket easier to browse.*

![One configuration, main.tf and backend.tf, at the top. It points to three workspaces in a row: default, stored at the plain key with no prefix. qa-ananya, stored under the workspaces/ prefix. qa-rohit, also stored under the workspaces/ prefix. All three live in one S3 bucket, with a separate state per workspace.](../images/terraform-terraform-workspace/1796030227846-972644461.png)

*One configuration, one bucket, one state object per workspace.*

```bash
aws s3 ls s3://hyd-learn-tfstate --recursive
```

*Listing the bucket shows how the backend lays out the states.*

```plaintext
2026-11-20 10:42:18      18342 qa/app/terraform.tfstate
2026-11-24 15:03:51      17981 workspaces/qa-ananya/qa/app/terraform.tfstate
2026-11-25 11:27:09      18110 workspaces/qa-rohit/qa/app/terraform.tfstate
```

*Your dates and sizes will differ. The default workspace has no prefix.*

---

## 4. Using terraform.workspace in Your Code

Inside the configuration, `terraform.workspace` returns the current workspace name. Use it to keep names unique and to pick sizes, so two workspaces never fight over the same bucket name.

```hcl
locals {
  env = terraform.workspace

  sizes = {
    default = "t3.micro"
    staging = "t3.medium"
  }

  instance_type = lookup(local.sizes, local.env, "t3.small")
  name_prefix   = "learnapp-${local.env}"
}

resource "aws_instance" "api" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = local.instance_type

  tags = {
    Name      = "${local.name_prefix}-api"
    Workspace = terraform.workspace
  }
}

resource "aws_s3_bucket" "uploads" {
  bucket = "${local.name_prefix}-uploads"
}
```

*lookup falls back to t3.small for any workspace not in the map, so every QA workspace gets the same size without extra code.*

In workspace `qa-ananya` this creates `learnapp-qa-ananya-api` and the bucket `learnapp-qa-ananya-uploads`. S3 bucket names are global, so without the workspace in the name the second apply would fail with a bucket already exists error.

> **Note**
> 
> Keep the logic light. If your code fills up with conditions like count = terraform.workspace == "prod" ? 3 : 1, the environments have stopped being copies of each other, and separate root folders or modules with variables will be easier to read.

---

## 5. Automating Workspaces in CI

Samar wrapped the commands in a small script that the CI pipeline calls with the branch name. Branch `feature/Quiz_Timer` becomes workspace `qa-feature-quiz-timer`.

```bash
#!/usr/bin/env bash
set -euo pipefail

branch="${1:?usage: qa-env.sh <branch> <apply|destroy>}"
action="${2:?usage: qa-env.sh <branch> <apply|destroy>}"
ws="qa-$(echo "$branch" | tr '[:upper:]' '[:lower:]' | tr '/_' '--' | cut -c1-30)"

terraform init -input=false
terraform workspace select -or-create "$ws"

if [ "$action" = "apply" ]; then
  terraform apply -input=false -auto-approve
else
  terraform destroy -input=false -auto-approve
  terraform workspace select default
  terraform workspace delete "$ws"
fi
```

*qa-env.sh: apply when a pull request opens, destroy and delete when it merges or closes.*

You can also set the `TF_WORKSPACE` environment variable instead of running select. Terraform then uses that workspace for every command in the job, which is handy in pipelines but confusing on a laptop, because the prompt does not show it.

---

## 6. When Workspaces Are the Wrong Tool

CLI workspaces share the same code, the same backend and usually the same cloud credentials. That is perfect for copies that should be identical. It is a poor fit for production.

![Decision flow. Start with a new environment needed. Then ask one question: same code, same account and same access rules? If yes, use a workspace, for QA, feature branches or demos, which are short lived and cheap: destroy, then delete. If no, use a separate root folder with its own backend and own account, which gives strong isolation and is right for production.](../images/terraform-terraform-workspace/1796030239829-633696660.png)

*Workspaces are for many similar copies. Production deserves its own folder, state and account.*

| Need | CLI workspaces | Separate root folders |
|---|---|---|
| Many identical short lived copies | Excellent fit | Lots of copying |
| Different AWS accounts per env | Awkward, same backend and provider setup | Natural fit |
| Different people allowed to apply | Hard, same state bucket access | Easy, separate IAM per backend |
| Seeing which env you are in | Only via workspace show | Obvious from the folder path |
| Different resources per env | Gets messy with conditions | Each folder holds what it needs |

HashiCorp's documentation notes that CLI workspaces are not appropriate when deployments need separate credentials and access controls. Also note that a **workspace in HCP Terraform** is a different, bigger idea: it has its own variables, permissions and run history, closer to a separate root folder than to a CLI workspace.

> 💡 **Samar's rule of thumb**
> 
> If a mistake in this environment should never be able to touch production, it needs its own folder, backend and account. If it is a throwaway copy for testing, a workspace is the fastest and cheapest answer.

---

## 7. Samar's QA Environments, Done Properly

Samar deleted the six copied folders and rebuilt the setup in an afternoon.

1. **One folder:** merged the best version of the code into `infra/qa-app` with the S3 backend and `workspace_key_prefix`.
2. **Unique names:** every resource name includes `terraform.workspace`.
3. **Pipeline hooks:** opening a pull request runs `qa-env.sh BRANCH apply`; merging or closing it runs `qa-env.sh BRANCH destroy`.
4. **Tagging:** every resource carries a `Workspace` tag, so the bill shows cost per environment.
5. **Cleanup check:** a weekly job runs `terraform workspace list` and flags any workspace older than 14 days.
6. **Production stays apart:** the production stack lives in `infra/prod` with its own backend in a separate AWS account.

A tester now gets a fresh environment in about 8 minutes, and it disappears when the branch is merged. The forgotten servers are gone, and the QA bill dropped by roughly ₹9,000 a month.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: workspaces separate state, not code, credentials or backends.
- Reality: the default workspace always exists and cannot be deleted.
- Reality: delete refuses while resources remain, which protects you.
- Reality: CLI and HCP Terraform workspaces are different concepts.

**❌ Cons**

- Myth: workspaces give production the same isolation as a separate account.
- Myth: you can delete default once you create your own workspaces.
- Myth: deleting a workspace also destroys its resources.
- Myth: a workspace in HCP Terraform works exactly like a CLI workspace.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Applying without checking the workspace | Changes land in the wrong environment | Run terraform workspace show first, or show it in your prompt |
| Hardcoding resource names | Second workspace fails on duplicate bucket names | Include terraform.workspace in names |
| Using delete -force | Real servers keep running with no state | Destroy first, then delete |
| Putting prod in a workspace next to dev | One wrong select can change production | Give prod its own folder, backend and account |
| Forgetting TF_WORKSPACE is set | Commands silently use another workspace | Unset it on laptops and only set it in CI |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Terraform workspace? | Separate named state for the same config and backend |
| Where is workspace state stored? | terraform.tfstate.d locally; prefixed keys such as env: in S3 |
| How does code know the workspace? | terraform.workspace, used in names, tags and lookups |
| Would you use workspaces for prod? | Usually no; separate folders, backends and accounts for strong isolation |
| What happens if you delete a workspace with resources? | Terraform refuses unless -force, which orphans the resources |

#### A weak answer and a strong one

> Workspaces are for dev, staging and prod. You switch with select.

> A CLI workspace is a separate state for the same configuration and backend. I use them for short lived QA copies: our pipeline runs workspace select -or-create per pull request, names include terraform.workspace, and the job destroys and deletes the workspace on merge. Production lives in its own root folder with its own backend and AWS account, because workspaces share credentials and do not give strong isolation.

The strong answer explains the mechanism, shows a real use, and knows where the tool stops being the right one.

---

## 10. Try This Today

You can try workspaces for free with no cloud account, using the built in `terraform_data` resource.

- **Create:** a folder with `resource "terraform_data" "env" { input = terraform.workspace }` and an output for `terraform_data.env.output`.
- **Apply twice:** run `terraform init` and `terraform apply`, then `terraform workspace new test` and apply again. Compare the outputs.
- **Look inside:** open `terraform.tfstate.d/test/terraform.tfstate` and `.terraform/environment`.
- **Clean up:** try `terraform workspace delete test` from the default workspace, read the error, then destroy inside test and delete again.

---

## 11. Key Takeaways

- A CLI workspace is a separate state for the same code and backend; default always exists.
- new, select -or-create, list, show and delete cover almost all daily use.
- Locally, states live in terraform.tfstate.d; in S3, under a workspace key prefix.
- Put terraform.workspace in names and tags so copies never collide.
- Use workspaces for short lived similar copies, and separate folders and accounts for production.
- Next up is **File Structure**, which shows how to lay out main.tf, variables.tf, outputs.tf and the other files in a clean Terraform project.
