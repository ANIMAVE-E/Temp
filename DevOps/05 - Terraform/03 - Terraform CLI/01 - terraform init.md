# terraform init

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-init

Samar ran the platform team at a quick commerce startup in Gurugram. The Terraform code for the whole AWS setup lived in one repo, and every pull request triggered a GitHub Actions pipeline that ran `terraform init` and `terraform plan`. On a busy day that pipeline ran around 40 times. Each run spent close to two minutes inside `init` alone, downloading the AWS provider from scratch, a package of well over 100 MB.

The slow pipeline was only annoying. The real scare came on a Monday. Months earlier someone had added `.terraform.lock.hcl` to `.gitignore` because it "looked like a generated file", and the provider constraint said only `>= 5.0`. A new major version of the AWS provider had just been released. The CI runner picked it up, while every laptop was still on the old one. The pipeline's plan showed 23 resources with changes nobody had written, and a tired reviewer nearly approved it.

Both problems came from not understanding one command that everyone types without thinking. This lesson is about what `terraform init` really does, and how Samar fixed the pipeline properly.

![Map of this topic. At the top is terraform init. Below it are six parts: the core idea, prepare a working folder. What init does, backend, modules and providers. The lock file, .terraform.lock.hcl. Flags that matter, upgrade, reconfigure and readonly. init in CI, cache and pinned versions. And interview questions, what they really ask.](../images/terraform-terraform-init/1796030312920-676187971.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform init Actually Is

> 💡 **In one line**
> 
> `terraform init` prepares a working folder so Terraform can run: it connects to the backend, downloads modules, installs the provider plugins your code needs and records their exact versions in the dependency lock file.

Terraform itself is a single small binary. It does not know how to talk to AWS, Azure or Kubernetes. That knowledge lives in **providers**, separate plugins that `init` downloads. Until `init` has run, `plan` and `apply` refuse to start.

Two facts make `init` easy to live with. It is safe to run again and again, because it only changes the local `.terraform` folder and the lock file, never your infrastructure. And it is the first command in every new clone, every CI job and every folder you `cd` into.

> init never creates a server. It only gets your folder ready to talk to the place where servers are created.

---

## 2. What init Does, Step by Step

Every run follows the same order. Knowing it helps you read the output and spot which step failed.

![What terraform init does, in two rows. First row: terraform init runs in the stack, shown in black, then the backend step connects to state, then the modules step fetches module sources. Second row: the providers step picks and downloads providers, highlighted in yellow, then the lock file records versions and hashes, highlighted in yellow, and finally the folder is ready and plan and apply work, shown in black.](../images/terraform-terraform-init/1796030315060-167910216.png)

*Backend, modules, providers, lock file. The output prints these sections in this order.*

- **Backend:** reads the `backend` block and checks it can reach the state storage. With no block, it uses the local backend.
- **Modules:** every `module` block's `source` is fetched, from a local path, the Terraform Registry or a Git URL, into `.terraform/modules`.
- **Providers:** reads `required_providers`, finds versions that match your constraints and downloads them into `.terraform/providers`.
- **Lock file:** writes or checks `.terraform.lock.hcl` with the chosen version and checksums of each provider.

---

## 3. Your First init, Line by Line

Here is a typical production stack with an S3 backend, one module and the AWS provider.

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {}
}

module "vpc" {
  source = "./modules/vpc"
}
```

*versions.tf and main.tf in infra/prod. The constraint ~> 6.0 allows any 6.x but never 7.0.*

```bash
terraform init -backend-config=prod.s3.tfbackend
```

This output is from a fresh clone on a Linux CI runner; your versions will differ.

```plaintext
Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.

Initializing modules...
- vpc in modules/vpc

Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 6.0"...
- Installing hashicorp/aws v6.20.0...
- Installed hashicorp/aws v6.20.0 (signed by HashiCorp)

Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!
```

Run it a second time and the provider lines change. Terraform now reads the lock file instead of searching for the newest version.

```plaintext
Initializing provider plugins...
- Reusing version 6.20.0 of hashicorp/aws from the dependency lock file
- Using previously-installed hashicorp/aws v6.20.0
```

#### What init leaves behind

| Path | What it holds | Commit to Git? |
|---|---|---|
| .terraform/providers/ | Downloaded provider binaries per platform | No, add .terraform/ to .gitignore |
| .terraform/modules/ | Copies of every module and a modules.json index | No |
| .terraform/terraform.tfstate | Cached backend settings, not your real state | No |
| .terraform.lock.hcl | Chosen provider versions and their checksums | Yes, always |

---

## 4. The Dependency Lock File

The lock file is the fix for Samar's Monday. It pins each provider to an exact version and stores hashes so Terraform can prove the download was not tampered with.

```hcl
provider "registry.terraform.io/hashicorp/aws" {
  version     = "6.20.0"
  constraints = "~> 6.0"
  hashes = [
    "h1:4Xq3HcR8kVb2yP0mN7sLwT5uZf1aE9oJdQ6gK8vYc2s=",
    "zh:0b6a2f4c8e1d3a5b7c9e0f2a4b6c8d0e1f3a5b7c9d1e3f5a7b9c0d2e4f6a8b0c",
  ]
}
```

*A trimmed .terraform.lock.hcl. Real files list many zh hashes, one per platform package.*

- **version:** the exact version every machine will install until someone deliberately upgrades.
- **constraints:** a copy of the constraint from your code, for reference.
- **h1 hashes:** checksums of the unpacked provider for platforms that have been installed or locked.
- **zh hashes:** checksums of the zip packages as published in the registry.

Teams with Mac laptops and Linux runners should record hashes for every platform once, so no machine has to trust a package it cannot verify.

```bash
terraform providers lock \
  -platform=linux_amd64 \
  -platform=darwin_arm64 \
  -platform=windows_amd64
```

*Run on any machine, then commit the updated lock file.*

```plaintext
- Obtained hashicorp/aws checksums for linux_amd64; Additional checksums for this platform are now tracked in the lock file
- Obtained hashicorp/aws checksums for darwin_arm64; All checksums for this platform were already tracked in the lock file
- Obtained hashicorp/aws checksums for windows_amd64; Additional checksums for this platform are now tracked in the lock file

Success! Terraform has updated the lock file.
```

*Trimmed output from a Mac laptop.*

> **Note**
> 
> The lock file covers providers only. Module versions are pinned with the `version` argument on registry modules or a `?ref=` tag on Git sources.

---

## 5. Flags You Will Actually Use

| Flag | What it does | When to use it |
|---|---|---|
| -upgrade | Picks the newest versions allowed by constraints and updates the lock file | Planned provider or module upgrades |
| -backend-config=FILE | Adds backend settings from a file or key=value | Per environment state settings |
| -reconfigure | Ignores saved backend settings, no state copy | Switching a folder to another environment |
| -migrate-state | Copies state from the old backend to the new one | Moving local state to S3 and similar moves |
| -backend=false | Skips the backend step entirely | Lint or validate jobs with no cloud access |
| -lockfile=readonly | Fails instead of changing the lock file | CI, so versions only change through a reviewed commit |
| -input=false | Never waits for a prompt | Any pipeline |
| -plugin-dir=PATH | Installs providers only from a local folder | Air gapped networks |

Here is what `-lockfile=readonly` does when someone adds a provider without committing the lock file update. This error is exactly what you want CI to say.

```plaintext
Error: Provider dependency changes detected

Changes to the required provider dependencies were detected, but the lock
file is read-only. To use and record these requirements, run "terraform init"
without the "-lockfile=readonly" flag.
```

---

## 6. When You Must Run init Again

1. **New clone or new CI job:** the `.terraform` folder does not exist yet.
2. **New or changed provider:** you added one to `required_providers` or changed its constraint.
3. **New or changed module:** a new `module` block or a different `source` or `version`.
4. **Backend change:** new bucket, key or backend type, usually with `-migrate-state` or `-reconfigure`.
5. **Deliberate upgrade:** `terraform init -upgrade`, then review and commit the lock file diff.

If you forget, Terraform tells you. Adding a provider and running plan straight away gives this message on Terraform 1.17:

```plaintext
Error: Inconsistent dependency lock file

The following dependency selections recorded in the lock file are
inconsistent with the current configuration:
  - provider registry.terraform.io/hashicorp/random: required by this configuration but no version is selected

To update the locked dependency selections to match a changed configuration,
run:
  terraform init -upgrade
```

---

## 7. init in a CI Pipeline

Samar's fix had three parts: commit the lock file, run init with `-lockfile=readonly`, and cache providers between runs.

![The fixed CI flow, in two rows. First row: checkout brings the code plus the lock file, then restore cache keyed on the lock file hash, highlighted in yellow, then terraform init with -lockfile=readonly uses the same versions as laptops, highlighted in yellow. Second row: terraform plan shows no surprise changes, then review and apply after approval, shown in black.](../images/terraform-terraform-init/1796030318804-390240060.png)

*The lock file drives both the cache key and the versions CI is allowed to use.*

```yaml
name: terraform-plan

on:
  pull_request:
    paths:
      - "infra/**"

permissions:
  contents: read
  id-token: write

jobs:
  plan:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra/prod
    env:
      TF_PLUGIN_CACHE_DIR: ${{ github.workspace }}/.tf-plugin-cache
      TF_IN_AUTOMATION: "true"
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
      - run: mkdir -p "$TF_PLUGIN_CACHE_DIR"
      - uses: actions/cache@v4
        with:
          path: ${{ env.TF_PLUGIN_CACHE_DIR }}
          key: tf-${{ runner.os }}-${{ hashFiles('infra/prod/.terraform.lock.hcl') }}
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-plan
          aws-region: ap-south-1
      - run: terraform init -input=false -lockfile=readonly -backend-config=prod.s3.tfbackend
      - run: terraform plan -input=false
```

*.github/workflows/terraform-plan.yml. The role ARN is a placeholder.*

- **TF_PLUGIN_CACHE_DIR:** tells init to keep providers in a shared folder and reuse them instead of downloading again.
- **actions/cache:** saves that folder between runs. The key changes only when the lock file changes.
- **-lockfile=readonly:** makes CI fail loudly if the code needs a provider version that is not committed.

With a warm cache, the provider lines in the CI log change to this:

```plaintext
- Reusing version 6.20.0 of hashicorp/aws from the dependency lock file
- Using hashicorp/aws v6.20.0 from the shared cache directory
```

> 💡 **What changed for Samar**
> 
> The same repo, the same 40 runs a day. With the lock file committed and the constraint set to `~> 6.0`, CI and laptops always install the same provider, and upgrades arrive as a reviewed pull request that shows the lock file diff. With the cache, init dropped from about two minutes to around 15 seconds, and the Monday surprise plan could not happen again.

---

## 8. Common Myths and Mistakes

**✅ Pros**

- Reality: init only touches .terraform and the lock file. It never creates or changes cloud resources.
- Reality: the lock file belongs in Git; it is what keeps every machine on the same provider version.
- Reality: plain init reuses locked versions. Only init -upgrade moves to newer ones.
- Reality: .terraform/terraform.tfstate is only cached backend settings, not your state.

**❌ Cons**

- Myth: running init again might break or recreate infrastructure.
- Myth: .terraform.lock.hcl is a generated file and should be ignored.
- Myth: every init quietly upgrades providers to the latest version.
- Myth: the .terraform folder holds your real state and must be backed up.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ignoring .terraform.lock.hcl in Git | CI and laptops drift to different providers | Commit it and review its diffs |
| Committing the .terraform folder | Huge binaries in the repo, wrong platform | Add .terraform/ to .gitignore |
| Constraint like >= 5.0 | A new major version slips in | Use ~> 6.0 style constraints |
| Running init -upgrade in CI | Versions change without review | Upgrade locally, commit, CI uses readonly |
| No plugin cache in CI | Every run downloads providers again | Set TF_PLUGIN_CACHE_DIR and cache it |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform init do? | Backend setup, module download, provider install, lock file |
| Is it safe to run init twice? | Yes, it only changes .terraform and the lock file |
| Should .terraform.lock.hcl be committed? | Yes; it pins exact provider versions and hashes |
| -upgrade vs -reconfigure vs -migrate-state? | Newer providers, forget backend settings, copy state to a new backend |
| How do you speed up init in CI? | Plugin cache via TF_PLUGIN_CACHE_DIR, cached between runs |
| How do you stop CI changing versions? | -lockfile=readonly and upgrades only through reviewed commits |

#### A weak answer and a strong one

> terraform init downloads the providers so you can run terraform plan.

> init prepares the working folder in four steps: it configures the backend, fetches modules, installs providers that match the constraints and writes the dependency lock file with exact versions and hashes. It is safe to rerun. We commit the lock file, use ~> constraints, run init -lockfile=readonly in CI and cache providers with TF_PLUGIN_CACHE_DIR, which took our init from two minutes to about 15 seconds. Upgrades go through init -upgrade on a branch so the lock file diff gets reviewed.

The strong answer shows the order of steps, knows why the lock file matters and connects it to a real CI improvement. Interviewers often follow up with the difference between `-reconfigure` and `-migrate-state`.

---

## 10. Try This Today

You can see every part of `init` in ten minutes, free, with no cloud account. The `random` provider is tiny and needs no credentials.

```hcl
terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_pet" "name" {}
```

*main.tf in an empty folder.*

- **Step 1:** run `terraform init`, then open `.terraform.lock.hcl` and list the `.terraform` folder.
- **Step 2:** run `terraform init` again and spot the *Reusing version* line.
- **Step 3:** add the `hashicorp/local` provider to `required_providers` and run `terraform plan` to see the inconsistent lock file error.
- **Step 4:** run `terraform init -lockfile=readonly` and read the error, then plain `terraform init` and compare the lock file.
- **Step 5:** delete `.terraform`, set `TF_PLUGIN_CACHE_DIR` to a folder that exists, and run init twice to see the shared cache line.

---

## 11. Key Takeaways

- terraform init configures the backend, fetches modules, installs providers and writes the lock file, in that order.
- It is safe to rerun and never touches real infrastructure.
- Commit .terraform.lock.hcl, ignore the .terraform folder, and use ~> style constraints.
- Use -upgrade for planned upgrades, -reconfigure or -migrate-state for backend changes, -backend=false for checks without cloud access.
- In CI, run init with -input=false and -lockfile=readonly, and cache providers with TF_PLUGIN_CACHE_DIR.
- Next up is **terraform validate**, which checks your configuration for syntax and type errors before you ever run a plan.
