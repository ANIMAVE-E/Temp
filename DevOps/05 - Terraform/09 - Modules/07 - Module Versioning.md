# Module Versioning

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-versioning

Advik was a platform engineer at an online pharmacy in Hyderabad that delivered about 25,000 orders a day. The platform team owned a shared Terraform module called `rds-postgres`, published in the company's private registry. Fourteen services used it, and not one of them had a `version` argument in the module block. It had worked for a year, so nobody thought about it.

On a Thursday evening the module team released 3.0.0. They had renamed the database resource inside the module from `this` to `main` and made a new variable required. On Friday at 11 AM the orders service pipeline ran on a fresh CI runner, `terraform init` pulled the newest release, and the plan said *1 to add, 0 to change, 1 to destroy*. The resource being destroyed was the production Postgres database with 380 GB of order history.

Advik was the reviewer on that pull request and caught the destroy line with the approve button one click away. Two other pipelines had already failed with a missing variable error. Nothing was lost that day, but it was pure luck. This lesson shows how Advik put proper module versioning in place so luck was no longer part of the process.

![Map of this topic. A black header node, Module Versioning, points to six parts. The core idea, pin what you download. Semantic versions, major, minor and patch. Constraints and refs, the version argument versus ?ref. init and -upgrade, what Terraform picks. Releasing safely, tags and moved blocks. And interview questions, what they really ask.](../images/terraform-module-versioning/1796030729292-869447841.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Module Versioning Actually Is

> 💡 **In one line**
> 
> Module versioning means every module release gets a version number, and every caller states which versions it accepts, so `terraform init` downloads known, tested code instead of whatever was published last.

A module is code that someone else changes. The moment two or more root modules depend on it, every change to the module is a change to all of them. Versioning gives you a clear line between **the module author releasing** a change and **each caller adopting** it.

There are two halves to the job. The author tags releases and follows a numbering rule. The caller writes a constraint such as `version = "~> 2.4"` or a Git `?ref=v2.4.1`. If either half is missing, you are back to Advik's Friday.

> A module without a version is a dependency on the future. You do not know what you are running until init has already downloaded it.

---

## 2. Semantic Versioning for Modules

Almost every Terraform module uses **semantic versioning**: `MAJOR.MINOR.PATCH`, for example `2.4.1`. The number tells callers how risky an upgrade is. The hard part is knowing what counts as breaking for a module.

| Bump | Example | What changed in the module | Risk for callers |
|---|---|---|---|
| PATCH | 2.4.0 to 2.4.1 | Bug fix, a better description, a tag value corrected | Plan should show no changes or only the fix |
| MINOR | 2.4.1 to 2.5.0 | New optional variable with a safe default, new output | Safe to adopt, nothing removed |
| MAJOR | 2.5.0 to 3.0.0 | Renamed or removed variable or output, new required variable | Callers must change code |
| MAJOR | 2.5.0 to 3.0.0 | Resource renamed or split, default that forces replacement | Plan may destroy real infrastructure |
| MAJOR | 2.5.0 to 3.0.0 | Minimum provider or Terraform version raised | Callers may need to upgrade providers first |

Advik's module team released 3.0.0, which was correct numbering. The failure was on the caller side: with no constraint, a major release flowed straight into production plans.

---

## 3. Two Ways to Pin: version or ?ref

How you pin depends on where the module comes from. Registry sources (the public Terraform Registry, HCP Terraform, Terraform Enterprise and other registries that speak the same protocol) use the `version` argument. Git sources pin a tag, branch or commit inside the URL.

```hcl
module "orders_db" {
  source  = "app.terraform.io/dawaghar/rds-postgres/aws"
  version = "~> 2.4"

  identifier = "orders-prod"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.8.0"

  name = "orders-prod"
  cidr = "10.20.0.0/16"
}

module "alerts" {
  source = "git::https://github.com/dawaghar/terraform-aws-alerts.git?ref=v1.3.2"

  service_name = "orders-api"
}
```

*A private registry module with a range, a public registry module pinned exactly, and a Git module pinned to a tag.*

|  | Registry source with version | Git source with ?ref |
|---|---|---|
| How you pin | version = "~> 2.4" | ?ref=v2.4.1 or ?ref= |
| Ranges allowed | Yes, Terraform picks the newest match | No, one exact tag, branch or commit |
| Getting patch fixes | Automatic within the range | Edit the ref by hand for every release |
| Strongest pin | An exact version such as 2.4.1 | A full commit SHA, which cannot be moved |
| Where it breaks | Wide ranges such as >= 2.0 | ?ref=main or no ref at all |

Do not mix the two. If you add `version` to a Git source, Terraform assumes you meant a registry address and stops. This is real output from a recent Terraform release, trimmed:

```plaintext
Error: Invalid registry module source address

  on main.tf line 2, in module "alerts":
   2:   source  = "git::https://github.com/dawaghar/terraform-aws-alerts.git?ref=v1.3.2"

Failed to parse module registry address: a module registry source address
must have either three or four slash-separated components.

Terraform assumed that you intended a module registry source address because
you also set the argument "version", which applies only to registry modules.
```

> **Note**
> 
> A Git tag can be deleted and pushed again pointing at different code. If you need a pin nobody can move, use the full commit SHA in `?ref=` and note the matching tag in a comment in your pull request description.

---

## 4. Version Constraint Operators

The `version` argument takes one or more conditions separated by commas. All of them must be true.

| Constraint | Allows | Typical use |
|---|---|---|
| 6.8.0 or = 6.8.0 | Only 6.8.0 | Production roots that upgrade through reviewed pull requests |
| ~> 6.8.0 | 6.8.0 up to, not including, 6.9.0 | Patch fixes only |
| ~> 6.8 | 6.8.0 up to, not including, 7.0.0 | Features and fixes, no new major |
| >= 6.8, < 7.0 | Same as ~> 6.8, written out | When you want the range to be obvious |
| != 6.8.1 | Everything except 6.8.1 | Skip one release with a known bug |
| No version argument | The newest release at init time | Never in a shared or production setup |

The `~>` operator, often called the pessimistic operator, lets only the rightmost number you wrote increase. Writing `~> 6.8` and `~> 6.8.0` look almost the same but allow very different ranges, so read them slowly. Pre-release versions such as `3.0.0-beta1` are only picked when you name them with an exact constraint, so a beta never sneaks into a range.

---

## 5. What terraform init Actually Picks

This part surprises people. Terraform resolves constraints at install time, and it keeps an already installed copy if that copy still matches. The flow looks like this:

![How terraform init chooses a module version. At the top, the module block with version ~> 2.4 leads to terraform init, which reads the constraint. Below that is the check, does the installed copy still match, highlighted in yellow. It has two outcomes: yes, keep 2.4.1 with no download, or no or -upgrade, fetch the newest 2.x from the registry. Both lead to the final black node, plan and apply use that exact copy.](../images/terraform-module-versioning/1796030730610-183507705.png)

*A matching local copy is kept. A fresh CI runner has no local copy, so it always gets the newest match.*

You can see this on your own laptop with the public VPC module and no AWS account, because `terraform get` only downloads modules. These are real outputs from late 2026; the version numbers will have moved on when you try it.

```bash
terraform get
terraform modules
cat .terraform/modules/modules.json
```

*Download modules, list them with their resolved versions, then see where Terraform records what it installed.*

```plaintext
Downloading registry.terraform.io/terraform-aws-modules/vpc/aws 6.9.0 for vpc...
- vpc in .terraform/modules/vpc

Modules declared by configuration:
.
└── "vpc"[registry.terraform.io/terraform-aws-modules/vpc/aws] 6.9.0 (~> 6.8)

{"Modules":[{"Key":"","Source":"","Dir":"."},{"Key":"vpc","Source":"registry.terraform.io/terraform-aws-modules/vpc/aws","Version":"6.9.0","Dir":".terraform/modules/vpc"}]}
```

With `~> 6.8`, Terraform picked 6.9.0, the newest match. Now pin `version = "6.8.0"`, run `terraform get`, then change back to `~> 6.8` and run it again. The second run prints nothing, because 6.8.0 still matches the range. Only an explicit upgrade moves it:

```bash
terraform get -update
terraform init -upgrade
```

*Both ignore the installed copy and fetch the newest version allowed by each constraint. init -upgrade also upgrades providers within their constraints.*

Ask for a major version that does not exist and init fails with a clear message:

```plaintext
Error: Unresolvable module version constraint

  on main.tf line 1:
   1: module "vpc" {

There is no available version of module
"registry.terraform.io/terraform-aws-modules/vpc/aws" (main.tf:1) which
matches the given version constraint. The newest available version is
6.9.0.
```

---

## 6. Modules Are Not in the Lock File

Many engineers assume `.terraform.lock.hcl` freezes module versions the way it freezes providers. It does not. The dependency lock file records **providers only**.

```bash
grep -E '^(provider|module)' .terraform.lock.hcl
```

```plaintext
provider "registry.terraform.io/hashicorp/aws" {
```

So a range like `~> 2.4` means a CI runner can install 2.4.1 on Monday and 2.5.0 on Tuesday from the same commit. Teams handle this in one of two ways.

- **Exact pins in production roots:** write `version = "2.4.1"` and let a bot such as Dependabot or Renovate open a pull request when 2.4.2 appears. Every upgrade is a reviewed plan.
- **Narrow ranges with saved plans:** use `~> 2.4.1` for patches only, and always apply the saved plan file that was reviewed, never a fresh one.

```yaml
version: 2
updates:
  - package-ecosystem: "terraform"
    directory: "/infra/envs/prod"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 5
```

*.github/dependabot.yml: weekly pull requests that bump pinned Terraform module and provider versions.*

> 💡 **Why exact pins win in production**
> 
> A range is a promise from the module author that minor releases are safe. An exact pin plus a bot pull request turns that promise into a plan someone actually reads. For a database holding 380 GB of orders, Advik wanted the plan, not the promise.

---

## 7. Releasing a New Module Version Safely

Versioning is also the author's job. Advik sat with the module team and agreed on a release checklist.

![Release and upgrade flow in two rows. First row: a breaking change is merged in the module, then a CHANGELOG entry and moved block are written before release, highlighted in yellow, then the tag v3.0.0 is pushed. Second row: callers stay on ~> 2.4 for now, then an upgrade branch sets version ~> 3.0, highlighted in yellow, and finally the plan shows 0 to destroy, in black.](../images/terraform-module-versioning/1796030732620-998723633.png)

*The author ships a safe major release. Each caller upgrades on its own schedule.*

#### Declare what the module needs

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}
```

*versions.tf inside the module. Modules state a minimum; the root module chooses the exact provider version.*

#### Keep renames from destroying things

The rename that almost dropped the orders database needed one block. A `moved` block tells Terraform that an object in state now has a new address.

```hcl
resource "aws_db_instance" "main" {
  identifier     = var.identifier
  engine         = "postgres"
  instance_class = var.instance_class
}

moved {
  from = aws_db_instance.this
  to   = aws_db_instance.main
}
```

*main.tf in the module. Callers get the rename without a destroy.*

Without the `moved` block, the plan after upgrading looks like this (trimmed):

```plaintext
  # module.orders_db.aws_db_instance.main will be created
  + resource "aws_db_instance" "main" {

  # module.orders_db.aws_db_instance.this will be destroyed
  # (because aws_db_instance.this is not in configuration)
  - resource "aws_db_instance" "this" {

Plan: 1 to add, 0 to change, 1 to destroy.
```

With it, the same upgrade is a no op for the database:

```plaintext
  # module.orders_db.aws_db_instance.this has moved to module.orders_db.aws_db_instance.main
    resource "aws_db_instance" "main" {
        id                     = "db-4QXHPN2KRZ7TAB3LMEVW6JYCGE"
        # (63 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

#### Tag the release

```bash
git tag -a v3.0.0 -m "rds-postgres 3.0.0: rename db resource, require db_name"
git push origin v3.0.0
```

*Registries such as the public Terraform Registry and HCP Terraform publish a new version when they see a semantic version tag.*

```plaintext
## 3.0.0
BREAKING: new required variable db_name.
BREAKING: aws_db_instance.this renamed to main. A moved block is included, so no replacement.
Upgrade: set db_name, run terraform init -upgrade, check the plan shows 0 to destroy.
```

---

## 8. Advik's Fix, Done Properly

Over the next week Advik rolled out versioning across all 14 services. The steps work for any team.

1. **Find unpinned calls:** `grep -rn 'source *=' infra/` and check each module block for a `version` or `?ref=`.
2. **Pin to what is running:** for each service, `terraform modules` showed the version already installed, which was 2.4.1, so every block got `version = "2.4.1"`.
3. **Add the bot:** a `dependabot.yml` in each repository opens weekly upgrade pull requests.
4. **Fix the release:** the module team shipped 3.0.1 with the missing `moved` block and a clear CHANGELOG.
5. **Upgrade in staging first:** each team set `version = "3.0.1"` and `db_name` in staging, ran `terraform init -upgrade` and `terraform plan`, and confirmed 0 to destroy.
6. **Promote with the same plan:** production used `terraform plan -out=tfplan` and applied exactly that file after review.

Three weeks later the module team released 3.1.0. Dependabot opened 14 pull requests, 12 showed no changes and were merged the same day, and two showed a tag update that the owners approved. Nobody had to watch the clock on a Friday.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the lock file records providers only; module versions come from your constraints every time.
- Reality: a Git tag can be moved; a commit SHA cannot.
- Reality: a major release can be safe when the author ships moved blocks and notes.
- Reality: ~> 2.4 allows every 2.x release, not just 2.4 patches.

**❌ Cons**

- Myth: committing .terraform.lock.hcl freezes my module versions too.
- Myth: a tag in ?ref= is just as fixed as a commit.
- Myth: a major version bump always means rebuilding infrastructure.
- Myth: ~> 2.4 means only 2.4.x patch releases.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No version argument on a registry module | The newest release, even a new major, lands on the next fresh init | Always set version, exact in production |
| ?ref=main on a Git module | Every init can pull different code | Pin a tag or a full commit SHA |
| Using >= 2.0 in a root module | Major releases with breaking changes are allowed | Use ~> 2.4 or an exact pin |
| Renaming resources without moved blocks | Callers see destroy and create on upgrade | Ship a moved block in the same release |
| Upgrading straight in production | Surprises appear where they cost the most | Upgrade staging first and read the plan |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pin a module version? | version argument for registry sources, ?ref with a tag or SHA for Git |
| What does ~> 2.4 allow? | 2.4.0 up to but not including 3.0.0, and how ~> 2.4.0 differs |
| Does the lock file pin modules? | No, providers only, so use exact pins or reviewed saved plans |
| When does init change a module version? | When the installed copy no longer matches, on a fresh runner, or with -upgrade |
| How do you ship a breaking module change safely? | Major bump, CHANGELOG, moved blocks, callers upgrade staging first |

#### A weak answer and a strong one

> I always use the latest version of modules so I get the newest features.

> Registry modules get a version argument and Git modules get a ref with a tag or commit SHA. In production roots I pin exact versions because the lock file does not cover modules, and a bot opens upgrade pull requests so every change is a reviewed plan. Once a module release renamed a database resource; we caught the destroy in the plan and the module team shipped a moved block in a patch release.

The strong answer knows the lock file gap, names a process instead of a habit, and ends with a real incident the candidate understood.

---

## 11. Try This Today

This exercise is free and needs no cloud account, because you never run apply against AWS.

- **Step 1:** create `main.tf` with the public `terraform-aws-modules/vpc/aws` module and `version = "~> 6.8"`, then run `terraform get` and `terraform modules`.
- **Step 2:** pin an older exact version, run `terraform get`, switch back to the range and confirm nothing downloads until you run `terraform get -update`.
- **Step 3:** make a local Git repository with a module that has a `terraform_data` resource, tag it `v1.0.0`, call it with `git::file:///full/path?ref=v1.0.0` and apply locally.
- **Step 4:** rename the resource, tag `v2.0.0`, upgrade and read the destroy in the plan. Then add a `moved` block, tag `v2.0.1` and watch the plan drop to 0 to destroy.

---

## 12. Key Takeaways

- Every module release needs a semantic version, and every caller needs a constraint.
- Registry sources use the version argument; Git sources pin a tag or commit with ?ref.
- ~> 2.4 allows any 2.x from 2.4.0; ~> 2.4.0 allows only 2.4.x patches.
- The lock file covers providers only, so pin exact versions in production or apply reviewed saved plans.
- Authors make major releases safe with a CHANGELOG and moved blocks; callers upgrade in staging first.
- Next up is **Reusable Modules**, which shows how to design a module that many teams can call without forking it.
