# Provider Versioning

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-provider-versioning

Samar was a cloud engineer at an insurance tech company in Chennai that served about 3.5 lakh policy holders. Its AWS setup was spread across 14 Terraform root modules, and every one of them declared the AWS provider as `version = ">= 5.0"`. The `.terraform.lock.hcl` file was listed in `.gitignore` because someone thought it was a generated file, like a build folder.

For a long time nothing went wrong, because every new 5.x release was compatible. Then a new major version of the AWS provider came out. On the next Monday morning, fresh CI runners ran `terraform init`, saw that 6.x satisfied `>= 5.0`, and installed it. All 14 pipelines went red with errors about unsupported arguments. One module that did produce a plan wanted to replace two resources because a default had changed. A claims settlement release that was due at noon slipped to the next day.

Samar's laptop still had the old 5.x provider cached, so everything looked fine there, which made the morning even more confusing. This lesson is about the fix: proper provider constraints, a committed lock file, and upgrades that happen when you choose.

![Map of this topic. A black header node, Provider Versioning, points to six parts. The core idea, allowed versus chosen. Version constraints, the tilde arrow 6.0 in required_providers. The lock file, exact version and hashes. Upgrading providers, init -upgrade on purpose. Major upgrades, the upgrade guide way. And interview questions, what they really ask.](../images/terraform-provider-versioning/1796031710431-647665811.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Provider Versioning Actually Is

> 💡 **In one line**
> 
> Provider versioning is controlling which release of each provider plugin Terraform uses: a version constraint in `required_providers` says which releases are allowed, and the committed lock file records the exact release and checksums that were chosen.

Providers are separate programs. The AWS provider, the AzureRM provider and the Google provider each ship on their own schedule, often weekly, independent of the Terraform CLI. Every release can add resources, fix bugs, change defaults or, in a major version, remove things.

So there are two questions, and Terraform answers them with two different tools. **Which versions are acceptable?** That is the constraint you write. **Which exact version are we using today?** That is the lock file Terraform writes. Samar's team had a weak answer to the first and no answer to the second.

> The constraint is the rule. The lock file is the decision. You need both in Git.

---

## 2. Writing Provider Constraints

Constraints live in `required_providers` inside the `terraform` block. Always give a `source` as well, so Terraform knows exactly which provider you mean.

```hcl
terraform {
  required_version = "~> 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}
```

*versions.tf in a root module. `~> 6.0` allows any 6.x release but never 7.0.*

| Constraint | What it allows | Verdict for a root module |
|---|---|---|
| none | Any release, including the next major | Never do this |
| `>= 5.0` | 5.x, 6.x, 7.x and so on | Samar's mistake: majors arrive on their own |
| `~> 6.0` | 6.0 up to, not including, 7.0 | Good default: new features and fixes, no breaking majors |
| `~> 6.74.0` | 6.74.x patch releases only | Stricter, more upgrade pull requests |
| `= 6.74.0` | Exactly one release | Rarely needed, the lock file already does this |

> **Note**
> 
> For a reusable module, write a minimum such as `version = ">= 6.0"`. Terraform combines the constraints from the root module and every child module, so tight pins in modules collide with each other.

When constraints collide, `terraform init` stops. Here a root module asks for `~> 3.6` of the random provider and an old child module asks for `~> 2.0`. The output is from Terraform 1.17 on a laptop.

```plaintext
Initializing provider plugins...
- Finding hashicorp/random versions matching "~> 2.0, ~> 3.6"...

Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider
hashicorp/random: no available releases match the given constraints ~> 2.0,
~> 3.6
```

```bash
terraform providers
```

*Shows which module asks for which version, so you know which one to fix.*

```plaintext
Providers required by configuration:
.
├── provider[registry.terraform.io/hashicorp/random] ~> 3.6
└── module.old
    └── provider[registry.terraform.io/hashicorp/random] ~> 2.0
```

---

## 3. The Lock File: What Terraform Actually Chose

The first time you run `terraform init`, Terraform picks the newest release that matches all constraints and writes `.terraform.lock.hcl`. This is a real entry produced by `terraform init` with `~> 6.0` in late 2026; your version and hashes will differ.

```hcl
provider "registry.terraform.io/hashicorp/aws" {
  version     = "6.74.0"
  constraints = "~> 6.0"
  hashes = [
    "h1:GGkXKbt7+sXkQXj3O1PUmnYW+/9N94EXSLcN1DqD/Uk=",
    "zh:0195ddb9287fe55c791d473cb8f9d4a14652d3f355790ad8ad52d76636b21b3d",
    "zh:03b01f71035a843b1e7c9b487be345a9b13cf2bd48d859ba0eb33690158b6ad5",
  ]
}
```

*Shortened: the real entry lists many more `zh:` hashes.*

- **version:** the exact release every future init will reuse.
- **constraints:** the constraint that was in force when it was locked, kept for reference.
- **zh: hashes:** checksums of the official release zip files from the registry, one for each platform.
- **h1: hashes:** checksums of the unpacked package contents, recorded for platforms Terraform has actually installed or locked.

On the next init, Terraform reuses the locked version instead of looking for a newer one, and checks the download against the hashes. If someone tampers with a provider package, the check fails.

```plaintext
Initializing provider plugins...
- Reusing version 6.74.0 of hashicorp/aws from the dependency lock file
- Using previously-installed hashicorp/aws v6.74.0
```

![How terraform init picks a provider, top to bottom. A white node, required_providers with aws version tilde arrow 6.0, leads to terraform init, which reads the constraint and the lock file. A yellow question node asks whether a lock file entry is present and matching. If yes, Terraform reuses 6.74.0 and checks hashes. If no, or if init -upgrade is used, Terraform installs the newest 6.x and rewrites the lock entry. Both paths end at a black node: the same provider build on every machine.](../images/terraform-provider-versioning/1796031712877-298924435.png)

*Without a committed lock file, every fresh CI runner takes the right hand path.*

---

## 4. Committing the Lock File for Every Platform

The lock file belongs in Git, next to `versions.tf`. Remove it from `.gitignore` if it is there. Only the `.terraform/` folder, which holds the downloaded binaries, stays ignored.

There is one catch. If engineers use Apple silicon Macs and CI runs on Linux, the `h1:` hashes recorded on a Mac do not cover Linux. Lock all the platforms you use in one go.

```bash
terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64
```

*Downloads each platform's package from the registry and records its checksums without installing anything.*

```plaintext
- Fetching hashicorp/aws 6.74.0 for linux_amd64...
- Retrieved hashicorp/aws 6.74.0 for linux_amd64 (signed by HashiCorp)
- Fetching hashicorp/aws 6.74.0 for linux_arm64...
- Retrieved hashicorp/aws 6.74.0 for linux_arm64 (signed by HashiCorp)
- Fetching hashicorp/aws 6.74.0 for darwin_arm64...
- Retrieved hashicorp/aws 6.74.0 for darwin_arm64 (signed by HashiCorp)
- Obtained hashicorp/aws checksums for linux_amd64; Additional checksums for this platform are now tracked in the lock file
- Obtained hashicorp/aws checksums for linux_arm64; Additional checksums for this platform are now tracked in the lock file
- Obtained hashicorp/aws checksums for darwin_arm64; All checksums for this platform were already tracked in the lock file

Success! Terraform has updated the lock file.

Review the changes in .terraform.lock.hcl and then commit to your
version control system to retain the new checksums.
```

---

## 5. Upgrading Providers on Purpose

With a lock file in place, nothing upgrades by accident. When you do want newer releases, ask for them explicitly.

```bash
terraform init -upgrade
git diff .terraform.lock.hcl
terraform plan
```

*`-upgrade` ignores the locked versions and picks the newest release allowed by your constraints, then rewrites the lock file.*

In a folder whose lock file still pointed at an older 6.x release, the init step printed this:

```plaintext
Initializing provider plugins...
- Finding hashicorp/aws versions matching "~> 6.0"...
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)
```

If you change a constraint so the locked version no longer fits and run a plain `init`, Terraform refuses and tells you what to do. This is from a test with the random provider locked at 3.9.1 and the constraint changed to `~> 3.5.0`:

```plaintext
Error: Failed to query available provider packages

Could not retrieve the list of available versions for provider
hashicorp/random: locked provider registry.terraform.io/hashicorp/random
3.9.1 does not match configured version constraint ~> 3.5.0; must use
terraform init -upgrade to allow selection of new versions
```

Many teams let a bot open the upgrade pull requests. Dependabot and Renovate both understand Terraform. Here is a weekly Dependabot setup for all root modules under `infra/`:

```yaml
version: 2
updates:
  - package-ecosystem: "terraform"
    directories:
      - "/infra/*"
    schedule:
      interval: "weekly"
```

*.github/dependabot.yml. Each pull request still runs your normal plan check, so a reviewer sees the effect.*

---

## 6. Major Version Upgrades Without Drama

Minor and patch releases are usually safe with a quick plan review. Major releases are where providers remove deprecated arguments and change defaults. HashiCorp publishes an upgrade guide for each major AWS provider release in the registry docs, and it is the most useful page you can read that week.

![Major provider upgrade in three rows of two steps, read left to right. First row: read the guide, the Version 6 Upgrade Guide, then move to the latest 5.x first and clear deprecation warnings. Second row, both yellow: bump the constraint to tilde arrow 6.0 on a branch, then run init -upgrade and plan and fix every error. Third row: review the diff for surprise replacements, then apply to dev and then prod with the lock file committed, shown as a black final node.](../images/terraform-provider-versioning/1796031714622-576694188.png)

*Deprecation warnings in the last 5.x release are a preview of the errors in 6.0.*

1. **Read the upgrade guide** for the new major version and list every change that touches resources you use.
2. **Move to the newest 5.x release first** and fix every deprecation warning in the plan output.
3. **Change the constraint** to `~> 6.0` on a branch, one root module at a time, starting with dev.
4. **Run `terraform init -upgrade` and `terraform plan`**, then fix errors until the plan runs cleanly.
5. **Read the plan line by line.** Any *must be replaced* needs an explanation before merging.
6. **Commit the lock file** with the code change, apply to dev, then stage, then prod.

---

## 7. Samar's Fix, Replayed

The same afternoon, Samar pinned every root module back to `~> 5.0`, removed the lock file line from `.gitignore`, ran `terraform providers lock` for Linux and Mac in each of the 14 folders, and committed. All 14 pipelines went green within an hour because they now installed exactly the locked 5.x release.

Two weeks later the team did the major upgrade properly, following the steps above. It took four pull requests over three days. The two replacements were caught in review and handled with a code change before any apply. Since then Dependabot raises a provider pull request each week, and nobody has had a surprise Monday.

> 💡 **What changed**
> 
> The provider kept releasing at the same speed. What changed was who decides when an upgrade happens. With a tight constraint and a committed lock file, a new release is a pull request someone reviews, not something a fresh CI runner discovers on its own.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: the lock file is a deliberate decision and must be committed.
- Reality: >= alone lets every future major version in.
- Reality: a lock file also verifies checksums, so it protects the supply chain.
- Reality: init -upgrade only moves within your constraints, never past them.

**❌ Cons**

- Myth: .terraform.lock.hcl is a generated file, so it belongs in .gitignore.
- Myth: >= 5.0 is safe because providers stay backward compatible.
- Myth: the lock file only matters for picking a version.
- Myth: running init -upgrade can jump to any new major release.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ignoring the lock file in Git | Each fresh runner picks its own version | Commit .terraform.lock.hcl with the code |
| Only a lower bound in root modules | A new major arrives without warning | Use ~> 6.0 style constraints |
| Locking only on a Mac | Linux CI fails the checksum check | Run providers lock for every platform |
| Skipping the upgrade guide | Hours spent decoding errors one by one | Read it and clear warnings on the last minor first |
| Upgrading all modules at once | One bad change blocks every team | Upgrade one root module at a time |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Constraint versus lock file? | The constraint says what is allowed, the lock file records the exact chosen release and hashes |
| Should the lock file be committed? | Yes, for every root module, with hashes for every platform you run on |
| What does terraform init -upgrade do? | Ignores locked versions, picks the newest within constraints, rewrites the lock |
| Why not >= 5.0 in a root module? | It allows the next major release with breaking changes |
| How do you do a major provider upgrade? | Upgrade guide, latest minor first, branch, plan, review replacements, apply per environment |

#### A weak answer and a strong one

> We set the provider version in Terraform so it does not change.

> Root modules use a constraint like ~> 6.0 for the AWS provider, and the .terraform.lock.hcl file is committed with hashes for Linux and Mac, so every runner installs the same build and verifies its checksum. Reusable modules only set minimums. Upgrades come through Dependabot pull requests that run plan. For a major version, we read the upgrade guide, clear deprecation warnings on the last minor, then upgrade one root module at a time from dev to prod.

The strong answer separates the rule from the decision, mentions checksums and shows a calm process for majors.

---

## 10. Try This Today

This needs only the Terraform CLI and an internet connection to the public registry. No cloud account is involved.

- **Lock:** create versions.tf with the `hashicorp/random` provider at `~> 3.6`, run `terraform init` and read `.terraform.lock.hcl`.
- **Reuse:** run `terraform init` again and spot the line that says it is reusing the version from the lock file.
- **Break:** change the constraint to `~> 3.5.0` and run init. Then try `terraform init -upgrade` and see the lock file change.
- **Multi platform:** run `terraform providers lock -platform=linux_amd64 -platform=darwin_arm64` and count the new `h1:` lines.

---

## 11. Key Takeaways

- A provider constraint says which releases are allowed; the lock file records the exact release and its checksums.
- In root modules use constraints like ~> 6.0; in reusable modules set only a minimum.
- Commit .terraform.lock.hcl and lock it for every platform your team and CI use.
- Upgrade with terraform init -upgrade on purpose, ideally through bot pull requests that run plan.
- For a major version, read the upgrade guide, clear warnings on the last minor, and move one root module at a time.
- Next up is **Code Formatting**, which shows how terraform fmt and a few team rules keep every file in the repo looking the same.
