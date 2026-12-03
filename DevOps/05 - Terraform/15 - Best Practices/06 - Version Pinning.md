# Version Pinning

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-version-pinning

Harsh was a DevOps engineer at an edtech company in Noida with about 2 lakh students on its live class platform. Seven engineers worked on the Terraform code for its AWS setup. Nobody had ever written down which Terraform version to use. One engineer still had 1.5.7 from Homebrew, two had different 1.1x releases, and the CI runner used a Docker image somebody had built a year earlier with an old Terraform baked in.

On a Tuesday a teammate retired an old reporting database by adding a `removed` block, which needs Terraform 1.7 or later. The plan looked perfect on the teammate's laptop. In CI it failed with *Unsupported block type*. On the 1.5.7 laptop it failed the same way. Over two days, 11 pipeline runs failed, three engineers argued about whose machine was "right", and a fee payment feature missed its release window.

Harsh realised the code was fine. The tools were different on every machine. This lesson covers the fix Harsh rolled out: pin the Terraform version in code, use the same version everywhere, and upgrade only on purpose.

![Map of this topic. A black header node, Version Pinning, points to six parts. The core idea, same code and same tools. Three things to pin, the CLI, providers and modules. Constraint syntax, the tilde arrow, greater than or equal, and exact versions. One version everywhere, laptops, CI and Docker. Upgrading on purpose, with a branch and a plan. And interview questions, what they really ask.](../images/terraform-version-pinning/1796031490770-884371814.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Version Pinning Actually Is

> 💡 **In one line**
> 
> Version pinning means writing down, in code, exactly which Terraform CLI, provider and module versions a project accepts, so every laptop and every pipeline runs the same tested tools and gets the same plan.

Terraform code is only half of what decides a plan. The other half is the software running it: the CLI that parses the code, the providers that talk to AWS or Azure, and the modules you call. Change any of them and the same code can behave differently, or stop working.

Pinning turns "whatever happens to be installed" into a clear, reviewed decision. It does not mean never upgrading. It means upgrading in a pull request, on a branch, with a plan you can read, instead of finding out on a Tuesday afternoon.

> If two engineers can run the same commit and get different plans, the project is not really version controlled.

---

## 2. The Three Things You Pin

![Three pinned layers from top to bottom. A yellow node, Terraform CLI, pinned with required_version and a version file. It points to a dashed box holding two white nodes side by side: Providers, pinned with required_providers and the lock file, and Modules, pinned with a version argument or a ?ref tag. The box points to a black node: a reproducible plan, the same result on every machine.](../images/terraform-version-pinning/1796031491866-317691412.png)

*Pin all three layers. Missing any one of them brings back surprises.*

| What | Where you pin it | What breaks if you do not |
|---|---|---|
| Terraform CLI | `required_version` plus a `.terraform-version` file | New syntax fails on old CLIs, old syntax warns or fails on new ones |
| Providers | `required_providers` plus `.terraform.lock.hcl` | A new provider release changes arguments or defaults |
| Modules | `version` for registry modules, `?ref=` for Git | A module author's breaking release lands in your plan |

This lesson focuses on the CLI and the overall habit. Provider pinning and the lock file get a full lesson next.

---

## 3. Pinning the Terraform CLI With required_version

The `required_version` setting lives in the `terraform` block, usually in a file called `versions.tf`. Terraform checks it before doing anything else.

```hcl
terraform {
  required_version = "~> 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"
}

module "alerts" {
  source = "git::https://github.com/example-org/terraform-alerts.git?ref=v2.4.1"
}
```

*A root module's versions.tf that pins all three layers: the CLI, the AWS provider and two modules.*

`~> 1.17.0` accepts 1.17.0, 1.17.2 and any later 1.17 patch, but not 1.18.0. If someone runs an older or newer CLI, Terraform stops straight away. On a Mac with Terraform 1.17.2 and the constraint set to `~> 1.14.0`, `terraform init` prints this:

```plaintext
Error: Unsupported Terraform Core version

  on versions.tf line 2, in terraform:
   2:   required_version = "~> 1.14.0"

This configuration does not support Terraform version 1.17.2. To proceed,
either choose another supported Terraform version or update this version
constraint. Version constraints are normally set for good reason, so updating
the constraint may lead to other errors or unexpected behavior.
```

That message is far more useful than Harsh's *Unsupported block type*. It names the problem directly: wrong CLI, not broken code.

---

## 4. Constraint Syntax You Need to Know

The same operators work for `required_version`, provider versions and registry module versions.

| Constraint | Accepts | Typical use |
|---|---|---|
| `= 1.17.2` or `1.17.2` | Exactly 1.17.2 | Very strict root modules |
| `~> 1.17.0` | 1.17.0 up to, not including, 1.18.0 | Root modules: patch fixes only |
| `~> 1.17` | 1.17 up to, not including, 2.0 | Looser root modules |
| `>= 1.7` | 1.7 and anything newer | Reusable modules: a minimum only |
| `>= 1.7, < 2.0` | 1.7 up to, not including, 2.0 | Same as ~> 1.7, written out |
| `!= 1.16.1` | Anything except 1.16.1 | Skipping one known bad release |

The tilde arrow `~>` is the one people misread. It lets only the **rightmost** number you wrote go up. Write two parts and the minor can rise. Write three parts and only the patch can rise.

> **Note**
> 
> Root modules and reusable modules pin differently. A root module is what you run, so pin it tightly. A reusable module is called by many root modules, so give only a minimum such as `>= 1.7`. Tight pins inside a shared module force every caller onto the same version and cause conflicts.

```hcl
terraform {
  required_version = ">= 1.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}
```

*versions.tf inside a reusable module: minimums only, so callers keep control.*

---

## 5. One Version on Every Laptop

`required_version` blocks the wrong CLI, but engineers still need an easy way to install the right one. A version manager plus a small file in the repo solves that.

```bash
brew install tfenv
echo "1.17.2" > .terraform-version
tfenv install
tfenv use 1.17.2
terraform version
```

*`tfenv install` with no argument reads `.terraform-version`. Commit that file at the root of the repo.*

```plaintext
Terraform v1.17.2
on darwin_arm64
```

- **tfenv:** reads `.terraform-version`. Simple, and focused only on Terraform.
- **mise or asdf:** read `.tool-versions` with a line like `terraform 1.17.2`, handy if you also pin kubectl, Node or Python.
- **Homebrew:** the core formula stopped at 1.5.7 after HashiCorp changed the licence in 2023. Newer releases come from `hashicorp/tap/terraform`. That is exactly how Harsh's teammate ended up on 1.5.7.
- **Docker:** the official image `hashicorp/terraform` has a tag per release. Always use a full tag such as `1.17.2`, never `latest`.

```bash
docker run --rm -v "$PWD":/work -w /work hashicorp/terraform:1.17.2 version
```

*The image's entrypoint is terraform, so the last word is the subcommand.*

---

## 6. The Same Version in CI

CI is where unpinned versions hurt most, because runners change under you. The `hashicorp/setup-terraform` action installs whatever version you give it. If you give none, it installs the latest release. Harsh made the workflow read the same `.terraform-version` file the laptops use, so there is one place to change.

```yaml
name: terraform-checks

on:
  pull_request:
    paths:
      - "infra/**"

permissions:
  contents: read

jobs:
  validate:
    runs-on: ubuntu-24.04
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v4
      - name: Read the pinned version
        id: tfver
        run: echo "version=$(cat .terraform-version)" >> "$GITHUB_OUTPUT"
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: ${{ steps.tfver.outputs.version }}
      - run: terraform version
      - run: terraform fmt -check -recursive
      - run: terraform init -backend=false -input=false
      - run: terraform validate
```

*A pull request check that uses exactly the pinned CLI. The runner image is pinned too: ubuntu-24.04, not ubuntu-latest.*

The `terraform version` step costs one second and saves a lot of guessing. When a pipeline fails, the log shows which CLI ran.

---

## 7. Upgrading On Purpose

Pinning is only half the habit. The other half is upgrading regularly, so you never fall years behind. Harsh's team now upgrades Terraform once a quarter with these steps.

![Flow of the version check, top to bottom. A white node, terraform init on a laptop or CI runner, leads to a yellow node: read required_version, does this CLI match? If yes, init continues as normal and the plan runs on the tested version, shown as a black node. If no, Terraform prints Unsupported Terraform Core version, and the engineer installs the pinned CLI with tfenv reading .terraform-version, which also leads to the plan running on the tested version.](../images/terraform-version-pinning/1796031495018-951623827.png)

*A mismatch stops at init, before any plan or apply can run.*

1. **Read the changelog:** check the release notes and upgrade guide for every minor version you are skipping.
2. **Open a branch:** change `.terraform-version` and `required_version` together, for example to 1.18.x.
3. **Run plan everywhere:** run `terraform plan` in every root module with the new CLI.
4. **Expect no changes:** a CLI upgrade alone should give *No changes*. Anything else needs an explanation before merge.
5. **Merge and announce:** tell the team to run `tfenv install` after pulling.

```plaintext
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

This is what Harsh looks for in every root module before approving a CLI upgrade.

---

## 8. Harsh's Fix, Replayed

The whole change was one pull request and a short message in the team channel. It added `.terraform-version`, set `required_version = "~> 1.17.0"` in each root module, switched CI to read the version file and pinned the Docker image by full tag.

The next time someone opened the repo with the old 1.5.7 CLI, Terraform said exactly what was wrong in the first line, and `tfenv install` fixed it in under a minute. Failed pipelines caused by version mismatches went from 11 in two days to zero over the following quarter.

> 💡 **What changed**
> 
> The code did not change at all. What changed was that the tools running the code became part of the code: a version file and a constraint, reviewed like everything else. Same commit, same CLI, same plan.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: pinning makes upgrades planned and reviewed, not rare.
- Reality: a reusable module should set only a minimum version.
- Reality: required_version only checks; a version manager does the installing.
- Reality: CI runners need pinning even more than laptops do.

**❌ Cons**

- Myth: pinning means you are stuck on old versions forever.
- Myth: every module should pin an exact Terraform version.
- Myth: required_version installs the right Terraform for you.
- Myth: CI always has a sensible Terraform version, so only laptops matter.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No required_version at all | Confusing syntax errors on old CLIs | Pin in every root module's versions.tf |
| Exact pins inside shared modules | Callers cannot upgrade without a module release | Use a minimum like >= 1.7 |
| setup-terraform with no version | CI quietly moves to each new release | Read the version from .terraform-version |
| Docker image tag latest | The CLI changes when the image is pulled again | Use a full tag such as 1.17.2 |
| Never upgrading | A painful jump across many releases later | Upgrade on a schedule, in a branch |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does required_version do? | Fails init early when the CLI does not match, with a clear error |
| What does ~> 1.17.0 allow? | Patch releases of 1.17 only; ~> 1.17 would allow any 1.x from 1.17 |
| How do root and reusable modules differ? | Root modules pin tightly, reusable modules set minimums |
| How do you keep CI and laptops in sync? | One version file read by tfenv or mise and by the CI setup step |
| How do you upgrade Terraform safely? | Changelog, branch, plan in every root module, expect no changes |

#### A weak answer and a strong one

> We use the latest Terraform version so we always get new features.

> Each root module has required_version set to a patch range like ~> 1.17.0, and the exact version lives in .terraform-version. Laptops install it with tfenv, and our GitHub Actions workflow reads the same file for setup-terraform, so everyone runs one CLI. Shared modules only set a minimum. We upgrade quarterly on a branch and expect plan to show no changes in every root module before merging.

The strong answer shows the whole chain, from constraint to installation to CI, and treats upgrades as routine work.

---

## 11. Try This Today

Everything here is free and runs on your own machine.

- **Check:** run `terraform version` and `terraform version -json`. The JSON form is easy to read from scripts.
- **Break it:** in an empty folder, create versions.tf with `required_version` set to one minor below yours and run `terraform init`. Read the error.
- **Fix it:** change the constraint to a `~>` range that includes your version, then run init again.
- **Pin it:** add a `.terraform-version` file, install tfenv or mise, and confirm it picks the version from the file.

---

## 12. Key Takeaways

- Pin three layers: the Terraform CLI, providers and modules.
- required_version in versions.tf stops a mismatched CLI at init with a clear error.
- ~> lets only the rightmost written number rise; root modules pin tightly, reusable modules set minimums.
- Use one .terraform-version file for laptops, CI and Docker tags, and never latest.
- Upgrade on a schedule in a branch, and expect a CLI upgrade alone to show no changes.
- Next up is **Provider Versioning**, which goes deep into provider constraints, the lock file and how to upgrade a provider major version safely.
