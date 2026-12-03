# Code Formatting

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-code-formatting

Vanya was one of three platform engineers at a health insurance startup in Pune. The Terraform repo described about 380 AWS resources in the Mumbai region, and eleven developers sent changes to it every week. Nobody had ever agreed on how the code should look. Some files used two spaces, some used four, a few used tabs, and every editor in the team had its own idea of what "tidy" meant.

One Tuesday a developer opened a pull request to add a new port for the claims database. Their editor had quietly re indented nine files on save, so GitHub showed 1,140 changed lines. Buried inside was a four line change that set the Postgres security group rule to `0.0.0.0/0` instead of `10.20.0.0/16`. Two reviewers scrolled through the wall of whitespace and approved it in six minutes. The database was not publicly accessible, so no data leaked, but the security team found the open rule three days later and Vanya spent the next two days writing an incident report.

The fix was not a stricter reviewer. It was making sure that a diff only ever contained the change someone actually meant to make.

![Map of this topic. A black header node, Code Formatting, points to six parts. What fmt fixes, indents, alignment and quotes. What fmt leaves, order, names and file layout. Team conventions, one shape for every block. Enforcing it, with the editor, a hook and CI. Vanya's hidden change, 1,140 lines where only 4 mattered. And interview questions, what they really ask.](../images/terraform-code-formatting/1796030921323-388927303.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Code Formatting Means in a Terraform Team

> 💡 **In one line**
> 
> Code formatting is the team practice of keeping every Terraform file in one agreed shape, using terraform fmt for layout and a few written conventions for what fmt does not decide, and enforcing both automatically so humans never argue about style.

You met `terraform fmt` earlier in this course as a command. This topic is about the habit around it. A single engineer can run fmt by hand. A team of eleven cannot rely on everyone remembering, so formatting has to happen by itself in the editor, again at commit time, and once more in CI as a gate nobody can skip.

Formatting is not about beauty. It is about **review quality**. When every file has the same shape, a pull request shows only real changes, and a reviewer can spend their attention on what matters: a CIDR range, a deletion flag, an instance size.

> A formatter does not make bad code good. It makes bad code impossible to hide behind whitespace.

---

## 2. What fmt Fixes, and What It Leaves to You

It helps to know exactly where the tool stops, because that boundary decides what your team still needs to agree on.

| terraform fmt fixes | terraform fmt leaves alone |
|---|---|
| Indentation, always two spaces per level | The order of arguments inside a block |
| Alignment of the = sign across consecutive arguments | Resource names such as ClaimsWorkerInstance |
| Spacing around operators and inside brackets | Which file a block lives in |
| Interpolation only strings, so "${var.ami}" becomes var.ami | Blank lines you add or forget between groups |
| Files ending in .tf, .tfvars and .tftest.hcl | Whether a variable has a description or a type |

fmt is deliberately safe. It never changes what the code means, so it can run on every save without risk. The flip side is that it will happily keep `count` at the bottom of a resource and a CamelCase name at the top, because moving or renaming things could change behaviour.

---

## 3. The Conventions Teams Agree On

HashiCorp publishes a Terraform style guide, and most teams adopt a short version of it. Vanya's team wrote theirs on one page. The most useful rule is the order of things inside a block.

![The order of arguments inside a resource block, from top to bottom. First, in yellow, meta arguments such as count, for_each and provider. Then plain arguments such as ami, instance_type and subnet_id. Then nested blocks such as root_block_device and ingress. Then tags, near the end where they are easy to scan. Last, in black, lifecycle and depends_on, which always go at the bottom.](../images/terraform-code-formatting/1796030922810-24703651.png)

*Meta arguments first, lifecycle last, with a blank line between each group.*

The other conventions cover names and files:

- **Names:** use snake_case nouns, and do not repeat the type. `aws_instance.claims_worker`, not `aws_instance.ClaimsWorkerInstance`.
- **Variables:** always give a `type` and a `description`, in the order type, description, default, sensitive, then any validation block.
- **Outputs:** description first, then value, then sensitive if needed.
- **Strings:** use double quotes, and avoid wrapping a plain reference in `"${}"`.

| File | What goes in it |
|---|---|
| terraform.tf | The terraform block: required_version and required_providers |
| providers.tf | provider blocks such as provider "aws" |
| main.tf | Resources and data sources, or split into network.tf, compute.tf as it grows |
| variables.tf | Every variable block, in alphabetical order |
| outputs.tf | Every output block, in alphabetical order |
| locals.tf | Shared locals, when there are more than a handful |
| backend.tf | The backend configuration for remote state |

---

## 4. Before and After: One Resource Done Right

Here is a real block from Vanya's repo before any cleanup. It works, but it is hard to read and every editor would show it differently.

```hcl
resource "aws_instance" "ClaimsWorkerInstance" {
    ami = "${data.aws_ami.al2023.id}"
  tags = {
      Name = "claims-worker-${count.index}"
  }
  lifecycle {
    ignore_changes = [ami]
  }
    instance_type = var.worker_type
  count = var.worker_count
  root_block_device {
  volume_size = 30
  volume_type = "gp3"
  encrypted = true
  }
  subnet_id = var.private_subnet_ids[count.index]
}
```

*compute.tf before: mixed indentation, an interpolation only string and no grouping.*

#### Step one: let fmt do its part

```bash
terraform fmt compute.tf
```

*Rewrites the file in place and prints its name if anything changed.*

This is what fmt produced, using Terraform 1.17 on a Mac. Look at what moved and what did not.

```plaintext
resource "aws_instance" "ClaimsWorkerInstance" {
  ami = data.aws_ami.al2023.id
  tags = {
    Name = "claims-worker-${count.index}"
  }
  lifecycle {
    ignore_changes = [ami]
  }
  instance_type = var.worker_type
  count         = var.worker_count
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }
  subnet_id = var.private_subnet_ids[count.index]
}
```

Indentation is fixed, the `"${}"` wrapper is gone and the = signs line up where arguments sit next to each other. But `count` is still buried in the middle, `lifecycle` sits above the arguments, and the name is still CamelCase.

#### Step two: apply the team conventions

```hcl
resource "aws_instance" "claims_worker" {
  count = var.worker_count

  ami           = data.aws_ami.al2023.id
  instance_type = var.worker_type
  subnet_id     = var.private_subnet_ids[count.index]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "claims-worker-${count.index}"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}
```

*compute.tf after: count first, arguments grouped and aligned, blocks next, lifecycle last.*

Renaming a resource changes its address in state. Without help, plan would destroy the running servers and create new ones. A `moved` block tells Terraform it is the same resource under a new name.

```hcl
moved {
  from = aws_instance.ClaimsWorkerInstance
  to   = aws_instance.claims_worker
}
```

*Plan now shows the instances as moved, with no destroy and no create.*

---

## 5. Formatting an Old Repo Once

Turning on enforcement in a repo that was never formatted would make the next ten pull requests fail for reasons their authors did not cause. Do one dedicated formatting change first, with no other edits in it.

```bash
git switch -c chore/terraform-fmt
terraform fmt -recursive
git diff --stat | tail -1
git commit -am "Format all Terraform files with terraform fmt"
git push -u origin chore/terraform-fmt
```

*`-recursive` walks every subfolder, including modules.*

```plaintext
 47 files changed, 604 insertions(+), 604 deletions(-)
```

Equal insertions and deletions are a good sign: fmt rewrote lines, it did not add or remove any logic. Reviewers can confirm that by running `terraform plan` on the branch and seeing *No changes* for every environment.

A big formatting commit makes `git blame` point at the formatter instead of the person who wrote each line. Git has a fix for that. After the change is merged, record its hash in a file that blame skips.

```bash
git switch main
git pull
git log -1 --format=%H --grep="Format all Terraform files" >> .git-blame-ignore-revs
git add .git-blame-ignore-revs
git commit -m "Ignore the formatting commit in git blame"
git config blame.ignoreRevsFile .git-blame-ignore-revs
```

*Use the hash that landed on main, because a squash merge creates a new one.*

GitHub reads a `.git-blame-ignore-revs` file at the repo root automatically in its blame view, so the whole team gets the benefit without any setup.

---

## 6. Enforcing It in Three Layers

Vanya set up three layers. Each one catches what the previous one missed, and only the last one is a hard gate.

![How formatting is enforced, in two rows. First row: the editor formats on save, then a pre-commit hook runs terraform_fmt on commit, then git push opens a pull request. Second row: the CI gate, in yellow, runs fmt -check -diff. If files are unformatted it leads to a red build, in grey, with exit code 3 and the diff shown. If everything is formatted it leads to a green build, in black, where the reviewer sees only the real change.](../images/terraform-code-formatting/1796030924183-260272282.png)

*The editor and the hook make it easy; CI makes it certain.*

#### Layer 1: the editor

```json
{
  "[terraform]": {
    "editor.defaultFormatter": "hashicorp.terraform",
    "editor.formatOnSave": true
  },
  "[terraform-vars]": {
    "editor.defaultFormatter": "hashicorp.terraform",
    "editor.formatOnSave": true
  }
}
```

*.vscode/settings.json, committed to the repo. It uses the official HashiCorp Terraform extension, which calls terraform fmt under the hood.*

#### Layer 2: the pre-commit hook

```yaml
repos:
  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.99.0
    hooks:
      - id: terraform_fmt
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v5.0.0
    hooks:
      - id: end-of-file-fixer
      - id: trailing-whitespace
```

*.pre-commit-config.yaml. Pin each rev to the latest release tag when you set it up.*

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files
```

*`pre-commit install` adds the hook to .git/hooks. The last line runs every hook once over the whole repo.*

A hook lives on each laptop, and anyone can skip it with `git commit --no-verify` or simply never install it. That is why it cannot be the final word.

#### Layer 3: the CI gate

```yaml
name: terraform-format

on:
  pull_request:
    paths:
      - "**/*.tf"
      - "**/*.tfvars"

permissions:
  contents: read

jobs:
  fmt:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
          terraform_wrapper: false
      - name: Check formatting
        run: terraform fmt -check -diff -recursive -no-color
```

*.github/workflows/terraform-format.yml. It needs no cloud credentials and finishes in seconds.*

When a file is not formatted, the job log shows the file name, the exact diff and then the failure. This is what Vanya's team saw on a GitHub hosted runner:

```plaintext
modules/rds/main.tf
--- old/modules/rds/main.tf
+++ new/modules/rds/main.tf
@@ -1,6 +1,6 @@
 resource "aws_db_instance" "claims" {
-  identifier = "claims-prod"
-  instance_class = var.instance_class
-  engine         = "postgres"
+  identifier        = "claims-prod"
+  instance_class    = var.instance_class
+  engine            = "postgres"
   allocated_storage = 100
 }
Error: Process completed with exit code 3.
```

Exit code 0 means everything is formatted and exit code 3 means at least one file is not. Showing `-diff` in the log means the author knows exactly what to fix without guessing.

#### Conventions fmt cannot enforce

Names are the one convention worth automating beyond fmt. TFLint ships with a Terraform ruleset that can check them.

```hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

rule "terraform_naming_convention" {
  enabled = true
  format  = "snake_case"
}
```

*.tflint.hcl at the repo root. Running tflint in the same CI job then flags names like ClaimsWorkerInstance.*

---

## 7. Vanya's Repo, Replayed Properly

Here is how the team got from the Tuesday incident to clean reviews, in about one working day.

1. **Write the conventions:** one page in the repo README covering block order, names, file layout and variable rules.
2. **Format once:** a single pull request ran `terraform fmt -recursive` on 47 files, and plan showed *No changes* in dev, staging and prod.
3. **Hide it from blame:** the merged hash went into `.git-blame-ignore-revs`.
4. **Editor and hook:** settings.json and .pre-commit-config.yaml were committed, and everyone ran `pre-commit install` once.
5. **Gate in CI:** the format workflow became a required status check under the branch protection rules for main.
6. **Replay the risky change:** the same Postgres rule change, sent again as a test, showed up as a 4 line diff. Both reviewers spotted `0.0.0.0/0` in the first minute.

> 💡 **What changed**
> 
> Nobody became a more careful reader. The team simply removed every line from the diff that was not a real change, so the one dangerous line had nowhere to hide. Over the next month the average Terraform pull request in the repo dropped from about 300 changed lines to under 40.

---

## 8. Common Myths

**✅ Pros**

- Reality: formatting decides how easy it is to spot a risky change in review, which is a safety issue.
- Reality: fmt never changes meaning, so a correct fmt only change always plans as No changes.
- Reality: fmt fixes layout only; order, names and files still need written conventions.
- Reality: a hook can be skipped, so only a required CI check guarantees formatting.

**❌ Cons**

- Myth: formatting is cosmetic and not worth a CI step.
- Myth: running fmt on prod code is risky and might change infrastructure.
- Myth: once fmt passes, the code follows the style guide.
- Myth: a pre-commit hook on every laptop is enough enforcement.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mixing formatting with a real change in one PR | The real change hides inside hundreds of whitespace lines | Format in its own PR, then make the change |
| Running fmt without -recursive | Files inside modules/ and envs/ stay unformatted | Use terraform fmt -recursive at the repo root |
| Turning on the CI gate before formatting the repo | Every open PR fails for files its author never touched | Format everything once, then enable the gate |
| Renaming resources for style without moved blocks | Plan wants to destroy and recreate live servers | Add a moved block for every renamed address |
| Different Terraform versions on laptops and in CI | Small fmt differences make the gate flap | Pin one version in CI and in a .terraform-version file |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you keep Terraform code consistent in a team? | fmt for layout, a short written style guide, enforcement in editor, hook and CI |
| What does terraform fmt not do? | It does not reorder arguments, rename resources or move blocks between files |
| How do you introduce fmt into an old repo? | One format only PR, plan shows No changes, .git-blame-ignore-revs, then enable the gate |
| Why is a pre-commit hook not enough? | It is local and skippable; a required CI check is the real guarantee |
| How does fmt -check behave in CI? | Lists unformatted files, exits 3, and -diff shows exactly what would change |

#### A weak answer and a strong one

> We run terraform fmt before pushing so the code looks clean.

> We treat formatting as part of review safety. Editors format on save, a pre-commit hook runs terraform_fmt, and a required GitHub Actions check runs terraform fmt -check -diff -recursive, which exits 3 if anything is off. fmt only handles layout, so we also follow a one page style guide for block order and snake_case names, with TFLint checking names. When we adopted it, one format only PR touched 47 files, plan showed no changes, and our average Terraform diff fell from about 300 lines to under 40.

The strong answer explains why formatting matters, names each layer and its weakness, knows the exit code, separates layout from conventions and ends with a measured result.

---

## 11. Try This Today

This takes about 20 minutes, runs fully offline and needs no cloud account.

- **Set up:** create an empty Git repo and paste the messy block from section 4 into compute.tf.
- **Check:** run `terraform fmt -check -diff`, read the diff, then run `echo $?` and confirm it prints 3.
- **Fix:** run `terraform fmt`, then reorder the block by hand to match the clean version and rename it to snake_case.
- **Hook:** install pre-commit, add the config from section 6, break the indentation again and try to commit. Watch the hook fix the file and stop the commit.
- **Gate:** push the repo to a free GitHub account with the workflow file, open a pull request with a badly indented file and read the failed job log.

---

## 12. Key Takeaways

- Consistent formatting keeps pull requests small, so risky changes cannot hide behind whitespace.
- terraform fmt fixes indentation, alignment and interpolation only strings, and never changes meaning.
- Block order, snake_case names and file layout need a short written convention, with TFLint for names.
- Format an old repo in one dedicated PR, confirm plan shows No changes, and add the hash to .git-blame-ignore-revs.
- Enforce in three layers: format on save, a pre-commit hook and a required CI check using fmt -check -diff -recursive.
- Next up is **Code Validation**, which layers validate, TFLint, security scanning and Terraform's own checks into one pipeline that catches real mistakes before plan.
