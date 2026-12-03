# Private Modules (Concept)

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-private-modules-concept

Esha was a platform engineer at a logistics company in Pune that moved about 40,000 parcels a day. The company had 23 services on AWS, and every one of them used the same three Terraform modules for the VPC, the RDS database and the ECS service. Those modules lived in a private GitHub repository, and every pipeline downloaded them with a personal access token that a senior engineer had created two years earlier.

On a Monday at 9:40 AM, all 23 pipelines failed at `terraform init` with the same message: *Authentication failed*. The senior engineer had left the company on Friday, IT had disabled the GitHub account, and the token died with it. Releases for six services were blocked for three hours while Esha created a new token from a personal account just to get things moving.

When the pipelines came back, things got worse. Nine services pointed their module source at the `main` branch, and a change merged that morning had renamed a variable. Nine plans failed, and one plan wanted to replace a load balancer. Esha realised the modules were private, but nothing about how they were shared was actually safe. This lesson walks through how Esha fixed both problems.

![Map of this topic. A black header node, Private Modules, points to six parts. The core idea, shared code that is not public. Where they live, Git, a registry or a bucket. Git sources, ssh, https and ref. Auth on laptops and CI, using keys and app tokens. Private registry, versions and constraints. And interview questions, what they really ask.](../images/terraform-private-modules-concept/1796030461036-722198119.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Private Module Actually Is

> 💡 **In one line**
> 
> A private module is an ordinary Terraform module that is shared only inside your organisation, through a private Git repository, a private registry or a private storage bucket, so teams reuse approved code without publishing it to the world.

There is nothing special inside a private module. It has the same `variables.tf`, `main.tf` and `outputs.tf` you saw in the Modules topic. What makes it private is **where it is stored** and **who is allowed to download it**.

Companies keep modules private for good reasons. A module often encodes internal rules: which CIDR ranges are reserved, which KMS key encrypts databases, which tags finance needs for cost reports. Publishing that on the public Terraform Registry would leak details about your network and add nothing for anyone else.

> A private module is a product that your platform team ships to other teams. It needs access control, versions and release notes like any other product.

---

## 2. Where Private Modules Can Live

Terraform supports several source types. These are the ones teams use for private code.

| Option | Source address looks like | Versioning | Good fit |
|---|---|---|---|
| Private Git repo (GitHub, GitLab, Bitbucket) | git::ssh://git@github.com/org/repo.git?ref=v1.4.0 | Git tags through ?ref | Small teams, quick start |
| HCP Terraform private registry | app.terraform.io/org/network/aws | version argument with constraints | Teams already using HCP Terraform |
| Terraform Enterprise (self hosted) | tfe.company.in/org/network/aws | version argument with constraints | Regulated companies that self host |
| Registry in GitLab or JFrog Artifactory | Registry style address on your own host | version argument with constraints | Companies already on those tools |
| S3 or GCS bucket | s3::https://s3.ap-south-1.amazonaws.com/bucket/vpc.zip | Separate file per version | Air gapped or very simple setups |

The big difference is the `version` argument. It only works with registry sources. For Git you pin a tag or commit with `?ref=` instead, and Terraform cannot pick "the newest 1.4.x" for you.

---

## 3. Sourcing a Module From a Private Git Repository

This is the simplest path and where most teams start. Here are the three forms Esha's repositories used.

```hcl
module "network" {
  source = "git::ssh://git@github.com/dakroute/terraform-aws-network.git?ref=v1.4.0"

  name       = "orders-prod"
  cidr_block = "10.20.0.0/16"
}

module "database" {
  source = "git::https://github.com/dakroute/terraform-aws-rds.git?ref=v2.1.3"

  identifier = "orders-prod"
}

module "service" {
  source = "git::https://github.com/dakroute/platform-modules.git//ecs-service?ref=v3.0.2&depth=1"

  service_name = "orders-api"
}
```

*Three private Git sources: SSH, HTTPS, and a subfolder of a bigger repository.*

- **git::ssh://:** clones over SSH using the SSH key loaded on the machine. Good for laptops.
- **git::https://:** clones over HTTPS using a token or Git credential helper. Easier in CI.
- **?ref=v1.4.0:** checks out a tag. It can also be a branch name or a full commit SHA. Always use a tag or SHA, never a branch.
- **//ecs-service:** the double slash means "use this subfolder of the repository" when one repo holds several modules.
- **depth=1:** asks Git for a shallow clone, which makes init faster on big repositories. Use it with a tag or branch, not a commit SHA.

> **Note**
> 
> The `main` branch is a moving target. Every `terraform init -upgrade` or fresh CI runner can pull different code than yesterday. That is exactly how Esha's nine plans broke after one rename.

---

## 4. What terraform init Does With a Private Source

Terraform does not talk to GitHub through any special API. For a Git source it runs the `git` binary on the machine, so whatever credentials Git can use, Terraform can use.

![Flow of terraform init with a private module, in two rows. First row: the module block with a private source and ref, then terraform init reads every source, then git clone runs using your credentials, highlighted in yellow. Second row: the code lands in .terraform/modules as a local copy, modules.json records the module key and source, and finally plan and apply run against that local copy, shown in black.](../images/terraform-private-modules-concept/1796030463990-738853930.png)

*Terraform shells out to git, so access is decided by your Git credentials.*

```bash
terraform init
python3 -m json.tool .terraform/modules/modules.json | head -12
```

*Run init, then look at the file where Terraform records each installed module.*

On a laptop with a working SSH key, the output looks like this. The Terraform version and paths on your machine may differ.

```plaintext
Initializing the backend...

Initializing modules...
Downloading git::ssh://git@github.com/dakroute/terraform-aws-network.git?ref=v1.4.0 for network...
- network in .terraform/modules/network

Initializing provider plugins...

Terraform has been successfully initialized!
{
    "Modules": [
        {
            "Key": "",
            "Source": "",
            "Dir": "."
        },
        {
            "Key": "network",
            "Source": "git::ssh://git@github.com/dakroute/terraform-aws-network.git?ref=v1.4.0",
            "Dir": ".terraform/modules/network"
        }
```

When credentials are missing, the failure comes from Git, not from Terraform. This is what the CI log showed on Esha's bad Monday, trimmed to the useful lines.

```plaintext
Error: Failed to download module

Could not download module "network" (main.tf:1) source code from
"git::https://github.com/dakroute/terraform-aws-network.git?ref=v1.4.0":
error downloading 'https://github.com/dakroute/terraform-aws-network.git?ref=v1.4.0':
/usr/bin/git exited with 128: Cloning into '.terraform/modules/network'...
remote: Invalid username or token.
fatal: Authentication failed for 'https://github.com/dakroute/terraform-aws-network.git/'
```

---

## 5. Authentication on Laptops and in CI

Engineers on laptops usually clone over SSH with their own key. Test access before blaming Terraform.

```bash
ssh -T git@github.com
git ls-remote --tags git@github.com:dakroute/terraform-aws-network.git
```

*If git ls-remote lists the tags, terraform init will be able to clone the module too.*

```plaintext
Hi esha-dakroute! You've successfully authenticated, but GitHub does not provide shell access.
4c1e9a07d2b35f8e61a0c94b7f2d18e3a5c6b901	refs/tags/v1.3.0
9b02f6e1c7d84a35b2e0f19c6d7a4e8b3f5a2c10	refs/tags/v1.4.0
```

CI is where shortcuts hurt. A personal access token belongs to one person, so it breaks when that person leaves. Esha replaced it with a **GitHub App** installed on the module repositories with read only access to contents. Each pipeline run asks for a short lived token, which expires within an hour.

```yaml
name: terraform-check
on:
  pull_request:
    paths:
      - "infra/**"
permissions:
  contents: read
jobs:
  check:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra/envs/prod
    steps:
      - uses: actions/checkout@v5
      - uses: actions/create-github-app-token@v2
        id: app-token
        with:
          app-id: ${{ vars.TF_MODULES_APP_ID }}
          private-key: ${{ secrets.TF_MODULES_APP_KEY }}
          owner: dakroute
      - name: Let git use the app token for module repos
        env:
          TOKEN: ${{ steps.app-token.outputs.token }}
        run: git config --global url."https://x-access-token:${TOKEN}@github.com/dakroute/".insteadOf "https://github.com/dakroute/"
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - run: terraform validate
```

*.github/workflows/terraform-check.yml: a short lived token per run, wired into Git with insteadOf.*

- **create-github-app-token:** exchanges the app's private key for an installation token scoped to the `dakroute` organisation.
- **insteadOf:** tells Git to rewrite every `https://github.com/dakroute/` URL to one that carries the token, so the module source in your code stays clean.
- **No secrets in source:** the token never appears in `.tf` files, which matters because sources are also written to `modules.json` and logs.

---

## 6. Private Registries and Real Version Constraints

A Git tag works, but every consumer must bump `?ref=` by hand for every patch. A private registry lets callers say "any 1.5 release" and get bug fixes automatically while staying safe from breaking changes.

```hcl
module "network" {
  source  = "app.terraform.io/dakroute/network/aws"
  version = "~> 1.5"

  name       = "orders-prod"
  cidr_block = "10.20.0.0/16"
}
```

*Registry source: hostname, organisation, module name and provider. The version constraint allows 1.5 and above, but not 2.0.*

For HCP Terraform, the module repository must be named `terraform-<PROVIDER>-<NAME>`, for example `terraform-aws-network`, and releases are Git tags that look like semantic versions such as `v1.5.0`. Terraform needs a token for the private host. On a laptop you get one with `terraform login`, and in CI you set an environment variable.

```bash
terraform login app.terraform.io
export TF_TOKEN_app_terraform_io="$HCP_TF_TEAM_TOKEN"
terraform init -upgrade
```

*terraform login saves the token in ~/.terraform.d/credentials.tfrc.json. In CI, the TF_TOKEN_ variable does the same job; dots in the hostname become underscores.*

```plaintext
Initializing the backend...

Initializing modules...
Downloading app.terraform.io/dakroute/network/aws 1.5.2 for network...
- network in .terraform/modules/network

Initializing provider plugins...

Terraform has been successfully initialized!
```

![Release flow of a private module, in two rows. First row: a module pull request is merged after tests pass in CI, then a tag v1.5.0 is pushed, highlighted in yellow, then the private registry publishes version 1.5.0. Second row: the root module declares version ~> 1.5, highlighted in yellow, terraform init picks the newest 1.5.x, and the plan uses tested, pinned code, shown in black.](../images/terraform-private-modules-concept/1796030470763-138298767.png)

*Consumers get patches automatically, but a breaking 2.0 release never arrives by surprise.*

| Constraint | Allows | Use it when |
|---|---|---|
| = 1.5.2 | Only 1.5.2 | You need an exact, frozen version |
| ~> 1.5.2 | 1.5.2 up to, not including, 1.6.0 | Patch fixes only |
| ~> 1.5 | 1.5.0 up to, not including, 2.0.0 | New features but no breaking changes |
| >= 1.5 | Anything 1.5 or newer, including 2.x | Rarely in a root module; it lets breaking changes in |

---

## 7. Esha's Setup, Done Properly

Over two weeks Esha rebuilt how the modules were shared. The steps are the same for any team.

1. **One repository per module:** renamed to `terraform-aws-network`, `terraform-aws-rds` and `terraform-aws-ecs-service`.
2. **CI on every module:** `terraform fmt -check`, `terraform validate` and `terraform test` run on each pull request.
3. **Semantic versions:** a renamed variable now means a new major version, with notes in `CHANGELOG.md`.
4. **Private registry:** the modules were published to the company's HCP Terraform organisation from Git tags.
5. **Machine identity:** pipelines use a team token from a secret store, and Git access uses a GitHub App, not a person.
6. **Constraints in every root:** all 23 services moved from `?ref=main` to `version = "~> 1.5"` style constraints.

> 💡 **What changed**
> 
> The module code barely changed. What changed was ownership: modules got versions, a release process and an identity that does not leave the company. When an engineer moved to another team two months later, not a single pipeline noticed.

The payoff came in March. A new major version of the RDS module renamed two variables. Esha released it as 3.0.0, and the 23 services stayed on 2.x until each team upgraded on its own schedule. Zero failed pipelines, and no surprise replacements in any plan.

---

## 8. Common Myths

**✅ Pros**

- Reality: private only controls who can read the code; it still needs review, tests and versions.
- Reality: a private Git repository with tags is a perfectly good start for a small team.
- Reality: Terraform uses normal Git and HTTPS credentials, so standard secret handling applies.
- Reality: a version constraint protects you only if module owners follow semantic versioning.

**❌ Cons**

- Myth: private modules are internal, so they can skip review and tests.
- Myth: you must buy a private registry before you can share modules.
- Myth: Terraform has its own special login for GitHub repositories.
- Myth: once you use a registry, upgrades can never break anything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing ?ref at main | Any merge changes every consumer's next plan | Pin a tag or commit SHA, or use a registry version |
| CI using a personal access token | Pipelines die when that person leaves | Use a GitHub App, deploy key or team token |
| Putting a token inside the source URL | It leaks into modules.json, logs and Git history | Use insteadOf, a credential helper or TF_TOKEN_ variables |
| Adding version to a Git source | Terraform rejects it; version is for registries only | Use ?ref= for Git sources |
| Breaking changes in a minor release | ~> constraints pull them in automatically | Bump the major version for renamed or removed inputs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you share Terraform modules privately? | Private Git with tags, or a private registry such as HCP Terraform, plus access control |
| Git source vs registry source? | ?ref pinning vs version constraints, naming rules, how init downloads each |
| How does CI authenticate to private modules? | Machine identity, short lived tokens, insteadOf or TF_TOKEN_ variables |
| What does ~> 1.5 mean? | 1.5.0 and above but below 2.0.0 |
| A module change broke ten pipelines. What do you change? | Pin versions, semantic versioning, module CI, staged rollout of upgrades |

#### A weak answer and a strong one

> We keep our modules in a private GitHub repo and point to them from our code.

> Our modules each live in a terraform-aws-name repository with CI running fmt, validate and terraform test. Releases are semantic version tags published to our HCP Terraform private registry, and root modules use constraints like ~> 1.5. Pipelines get access through a GitHub App and a team token, never a personal one. We moved to this after a departed engineer's token broke 23 pipelines in one morning.

The strong answer covers storage, versioning, access and a real incident. Interviewers for platform roles care most about the access and versioning parts.

---

## 11. Try This Today

You can do all of this on a free GitHub account in about 30 minutes, without creating any cloud resources.

- **Create the module:** make a private repository called `terraform-null-greeting` with a `variables.tf` holding a `name` variable and an `outputs.tf` that returns `"Hello, ${var.name}"`.
- **Release it:** commit, then run `git tag v1.0.0` and `git push origin v1.0.0`.
- **Call it:** in a new folder, add a module block with `source = "git::ssh://git@github.com/YOUR_USER/terraform-null-greeting.git?ref=v1.0.0"`, then run `terraform init` and `terraform apply`.
- **Break it on purpose:** temporarily rename your SSH key or test from a machine without one, run `terraform init` again and read the Git error.
- **Change versions:** rename the variable, tag `v2.0.0`, and notice that the caller keeps working until you change `?ref` yourself.

---

## 12. Key Takeaways

- A private module is a normal module stored where only your organisation can read it.
- Git sources pin with `?ref=`; registry sources use `version` with constraints like `~> 1.5`.
- Terraform clones Git sources with the `git` binary, so Git credentials decide access.
- CI should use a machine identity such as a GitHub App or team token, never a personal token.
- Treat private modules as products: tests, semantic versions, changelogs and owners.
- Next up is **Built-in Functions**, which shows the functions Terraform gives you for strings, numbers, collections and encoding, and how to test them in terraform console.
