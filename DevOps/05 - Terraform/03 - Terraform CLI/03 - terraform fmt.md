# terraform fmt

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-fmt

Kartik was a DevOps engineer at an insurance tech company in Gurugram, looking after about 300 AWS resources in a single Terraform repo. Six people edited it. One used VS Code with format on save, one used IntelliJ, two used Vim with different tab settings, and nobody ran any formatter on purpose. Every file looked slightly different, and every pull request carried a little noise.

Then came a two line change to move the orders database to a bigger instance class. The developer's editor reformatted three whole files on save, so the pull request showed 412 changed lines. The reviewer scrolled, saw only spacing, and approved. Buried in that noise was a third real change: `publicly_accessible = true`, copied from a test setup. The RDS instance in Mumbai got a public endpoint, and only its security group kept it safe until a security scan flagged it three days later.

In the post incident review, Kartik's manager did not blame the reviewer. "Nobody can review 412 lines to find three," was the conclusion. "The tool should make the diff honest." That tool was `terraform fmt`.

![Map of this topic. A black header node, terraform fmt, points to six parts. What fmt is, one canonical style. Flags and exit codes, check, diff and recursive. What it changes, spacing, alignment and quotes. Enforcing it, in the editor, a hook and CI. Running it, before and after. And interview questions, what they really ask.](../images/terraform-terraform-fmt/1796029989060-398864703.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform fmt Actually Is

> 💡 **In one line**
> 
> terraform fmt rewrites Terraform files into one canonical style, with consistent indentation, aligned equals signs and tidy expressions, without changing what the configuration does.

Terraform has an official style, and `fmt` applies it mechanically. There are no options to tune it: no tab width setting, no line length, no personal preferences. That is the whole point. If every engineer and every CI job runs the same formatter, every file looks the same, and a diff shows only real changes.

fmt works on `.tf` configuration files, `.tfvars` variable files and `.tftest.hcl` test files. It does not touch JSON variants such as `.tf.json`. It needs no init, no providers, no state and no credentials, so it runs in a second anywhere.

> A formatter does not make code correct. It makes changes visible.

---

## 2. What fmt Changes, and What It Never Touches

![How terraform fmt works, from top to bottom. Files in scope, .tf, .tfvars and .tftest.hcl files, are parsed as HCL; a syntax error stops here. Then the rewrite to canonical style, highlighted in yellow, fixes indentation, aligns equals signs and tidies expressions. Then a decision, which mode. In the default mode, fmt writes the files and lists the changed names. With -check, shown in black, it writes nothing and exits with code 3 if any file differs.](../images/terraform-terraform-fmt/1796029990883-442046527.png)

*fmt either fixes files or, with -check, only reports which ones need fixing.*

| fmt changes | fmt never changes |
|---|---|
| Indentation to two spaces per level | Resource names, values and arguments |
| Alignment of equals signs in a run of single line arguments | The order of blocks or arguments |
| Spaces around = and inside expressions | Comments, except for their indentation |
| Interpolation only strings such as "${var.region}" into var.region | Which resources Terraform creates or destroys |
| Old quoted types such as type = "string" into type = string | Files outside the target folder, unless -recursive is used |

Because fmt never changes meaning, a formatting only commit always produces an empty `terraform plan`. That is a useful check when you format a large repo for the first time.

> **Note**
> 
> Alignment happens in groups. A run of single line arguments is aligned together. A multi line value such as a tags map breaks the run, so the lines after it form a new group.

---

## 3. Running It: Before and After

Here is the orders database file as Kartik found it. The outputs below come from Terraform 1.17 on a Mac; the same command behaves the same on Linux and Windows.

```hcl
resource "aws_db_instance" "orders" {
identifier = "orders-prod"
    engine = "postgres"
  engine_version    =   "16.4"
  instance_class = "db.t4g.medium"
  allocated_storage=100
  multi_az = true
  tags = {
    Team = "payments"
      CostCentre = "cc-104"
  }
}
```

*main.tf before formatting. Valid Terraform, just messy.*

```bash
terraform fmt
```

*Formats every .tf and .tfvars file in the current folder and prints the names of files it changed.*

```plaintext
main.tf
prod.tfvars
```

```hcl
resource "aws_db_instance" "orders" {
  identifier        = "orders-prod"
  engine            = "postgres"
  engine_version    = "16.4"
  instance_class    = "db.t4g.medium"
  allocated_storage = 100
  multi_az          = true
  tags = {
    Team       = "payments"
    CostCentre = "cc-104"
  }
}
```

*main.tf after formatting. Same resource, same values, one standard look.*

Run it again and it prints nothing, because nothing is left to fix. An empty output is the success signal.

#### Subfolders need -recursive

By default fmt only looks at the folder you give it. Modules in `modules/rds` are skipped unless you ask for them.

```bash
terraform fmt -check -recursive
echo $?
```

*Check the whole tree, change nothing, then print the exit code.*

```plaintext
main.tf
modules/rds/variables.tf
prod.tfvars
3
```

#### Old syntax gets tidied too

```bash
printf 'provider "aws" {\nregion = "${var.region}"\n}\n' | terraform fmt -
```

*A single dash reads from standard input and prints the result, which is handy in scripts and editors.*

```plaintext
provider "aws" {
  region = var.region
}
```

---

## 4. Flags and Exit Codes

| Flag | What it does | Typical use |
|---|---|---|
| -recursive | Also processes files in subfolders | Almost always, on the repo root |
| -check | Writes nothing; non zero exit if any file needs formatting | CI gates and pre push checks |
| -diff | Prints a unified diff of what would change | With -check in CI, so the fix is obvious |
| -list=false | Does not print the names of changed files | Quiet scripts |
| -write=false | Does not write files; prints names only | Seeing what would change locally |
| -no-color | Plain output without colour codes | CI logs |
| - (a single dash) | Reads from standard input, writes to standard output | Editor plugins and pipes |

| Exit code | Meaning |
|---|---|
| 0 | Everything is formatted, or fmt fixed it |
| 2 | A file could not be parsed, for example an unclosed block |
| 3 | With -check, at least one file is not formatted |

fmt is also a cheap syntax check. A missing closing brace stops it with exit code 2:

```plaintext
Error: Unclosed configuration block

  on broken.tf line 1, in resource "aws_s3_bucket" "b":
   1: resource "aws_s3_bucket" "b" {

There is no closing brace for this block before the end of the file. This may
be caused by incorrect brace nesting elsewhere in this file.
```

---

## 5. Formatting an Existing Repo for the First Time

Formatting a large repo touches hundreds of lines at once. Do it in one dedicated commit with no other change, so nobody has to review logic and whitespace together.

```bash
git switch -c chore/terraform-fmt
terraform fmt -recursive
git commit -am "Format all Terraform files with terraform fmt"
git rev-parse HEAD >> .git-blame-ignore-revs
```

*One branch, one formatting commit, and its hash saved so blame skips it.*

GitHub reads a `.git-blame-ignore-revs` file in the repo root and hides the listed commits from blame views. Locally, `git config blame.ignoreRevsFile .git-blame-ignore-revs` does the same. Without this, every line in the repo would look like it was last changed by the formatting commit.

Before merging, run `terraform plan` for each environment. It must show *No changes*. If it shows anything, a real change slipped into the formatting commit.

---

## 6. Enforcing It: Editor, Hook and CI

Formatting only works if nobody can skip it. Kartik set up three layers, each catching what the one before missed.

![Three layers that enforce formatting, in two rows. First row: save in VS Code with format on save, then git commit, where a pre-commit hook runs fmt, then the pull request, highlighted in yellow, runs fmt -check -diff. Second row: exit code 3 fails the job and shows the diff, then the developer runs fmt -recursive and commits the result, and finally, in black, a clean review with only real changes.](../images/terraform-terraform-fmt/1796029992141-73589804.png)

*The editor fixes most files, the hook fixes the rest, and CI makes sure nothing unformatted is merged.*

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

*.vscode/settings.json with the HashiCorp Terraform extension installed. Commit it so the whole team gets it.*

#### Layer 2: a pre-commit hook

```yaml
repos:
  - repo: local
    hooks:
      - id: terraform-fmt
        name: terraform fmt
        entry: terraform fmt -recursive
        language: system
        pass_filenames: false
        files: \.(tf|tfvars|tftest\.hcl)$
```

*.pre-commit-config.yaml. If fmt changes a file, pre-commit stops the commit; run git add and commit again.*

#### Layer 3: the CI gate

```yaml
name: terraform-fmt

on:
  pull_request:
    paths:
      - "**.tf"
      - "**.tfvars"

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
      - name: Check formatting
        run: terraform fmt -check -diff -recursive -no-color
```

*.github/workflows/terraform-fmt.yml. The job fails with exit code 3 and the log shows exactly what to fix.*

```plaintext
main.tf
--- old/main.tf
+++ new/main.tf
@@ -1,12 +1,12 @@
 resource "aws_db_instance" "orders" {
-identifier = "orders-prod"
-    engine = "postgres"
-  engine_version    =   "16.4"
-  instance_class = "db.t4g.medium"
-  allocated_storage=100
-  multi_az = true
+  identifier        = "orders-prod"
+  engine            = "postgres"
+  engine_version    = "16.4"
+  instance_class    = "db.t4g.medium"
+  allocated_storage = 100
+  multi_az          = true
   tags = {
-    Team = "payments"
-      CostCentre = "cc-104"
+    Team       = "payments"
+    CostCentre = "cc-104"
   }
 }
Error: Process completed with exit code 3.
```

*A failing CI log for the messy main.tf. The last line is GitHub Actions reporting the exit code.*

---

## 7. Kartik's Repo, Replayed Properly

1. **One formatting commit:** `terraform fmt -recursive` on the whole repo, 1,870 lines changed, plan shows *No changes* in all three environments.
2. **Blame stays useful:** the commit hash goes into `.git-blame-ignore-revs`.
3. **Editor settings:** `.vscode/settings.json` is committed, and the Vim and IntelliJ users add the pre-commit hook.
4. **CI gate:** fmt -check -diff -recursive runs on every pull request and blocks merges on exit code 3.
5. **The next database change:** the pull request shows 2 changed lines, instance class and storage size.
6. **The review:** takes four minutes, and an extra `publicly_accessible` line would now stand out on its own.

> 💡 **What changed**
> 
> The reviewers did not get sharper eyes. The diffs got smaller. Once formatting stopped being anyone's personal choice, every changed line in a pull request meant something, and risky changes had nowhere to hide.

---

## 8. Common Myths

**✅ Pros**

- Reality: fmt only changes layout, so plan shows no changes after a formatting commit.
- Reality: fmt checks the current folder only, so use -recursive for modules.
- Reality: -check never writes files; it only sets the exit code.
- Reality: fmt has no style options, which is why it ends style debates.

**❌ Cons**

- Myth: running fmt can change or break your infrastructure.
- Myth: terraform fmt formats the whole repo by default.
- Myth: fmt -check quietly fixes files in CI.
- Myth: each team should tune fmt to its own taste.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting -recursive | Modules stay unformatted and CI still passes | Run fmt -recursive from the repo root |
| Mixing formatting with logic changes | Real changes hide inside a huge diff | Format in a separate commit first |
| Running fmt without -check in CI | The runner formats its copy and the job passes | Use -check -diff so the job fails |
| Expecting fmt to fix .tf.json files | JSON files are left untouched | Format JSON with jq or keep configs in HCL |
| Treating fmt as validation | A misspelled variable is still perfectly formatted | Run terraform validate after fmt |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform fmt do? | Rewrites .tf, .tfvars and .tftest.hcl files to the canonical style without changing meaning |
| How do you enforce formatting? | Editor format on save, a pre-commit hook and fmt -check -diff -recursive in CI |
| What do the exit codes mean? | 0 clean, 2 parse error, 3 files need formatting with -check |
| fmt vs validate? | fmt is layout only; validate checks references, arguments and types |
| How do you format a big legacy repo? | One dedicated commit, empty plan as proof, hash in .git-blame-ignore-revs |

#### A weak answer and a strong one

> terraform fmt makes the code look nice and I run it sometimes before committing.

> terraform fmt applies Terraform's canonical style to .tf, .tfvars and test files and never changes behaviour, so a formatting commit gives an empty plan. We enforce it in three places: format on save, a pre-commit hook, and terraform fmt -check -diff -recursive in CI, which fails with exit code 3. When we adopted it, we formatted the repo in one commit and added it to .git-blame-ignore-revs. Our pull request diffs dropped to only real changes, which is how we now catch risky lines in review.

The strong answer covers what fmt does, how it is enforced and how it was rolled out, and links it to a real benefit: honest diffs that make reviews safer.

---

## 11. Try This Today

About 15 minutes, no cloud account needed.

- **Create:** a folder with the messy main.tf from section 3 and a `modules/rds/variables.tf` with uneven spacing.
- **Check:** run `terraform fmt -check -recursive` and then `echo $?`. You should see the file names and exit code 3.
- **Preview:** run `terraform fmt -diff -check` and read the diff before anything is written.
- **Fix:** run `terraform fmt -recursive`, then the check again. It should print nothing and exit 0.
- **Break it:** delete a closing brace and run fmt to see exit code 2. Then add the pre-commit hook from section 6 to a test Git repo.

---

## 12. Key Takeaways

- terraform fmt rewrites .tf, .tfvars and .tftest.hcl files into one canonical style and never changes behaviour.
- Use -recursive, or subfolders such as modules are skipped.
- In CI use fmt -check -diff -recursive; exit code 3 means files need formatting, 2 means a parse error.
- Format a legacy repo in one dedicated commit, prove it with an empty plan and list it in .git-blame-ignore-revs.
- Enforce it in the editor, in a pre-commit hook and in CI so diffs show only real changes.
- Next up is **terraform plan**, which compares your code with real state and shows exactly what Terraform will create, change or destroy before anything happens.
