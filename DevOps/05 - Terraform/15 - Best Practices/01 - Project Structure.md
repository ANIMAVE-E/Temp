# Project Structure

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-project-structure

Saanvi was a platform engineer at a telemedicine startup in Chennai with about 12 lakh registered patients. All of its AWS infrastructure lived in one Terraform folder called `terraform/`, with three CLI workspaces: dev, staging and prod. The prod state held 640 resources, from the VPC to every Lambda function, and five teams shared it.

A plan took 14 minutes because Terraform refreshed all 640 resources every time. Only one person could apply at once, so the lock became a queue in the team chat. Then one Tuesday at 11 AM, the busiest hour for doctor consultations, an engineer meant to resize the staging database. The terminal still had the `prod` workspace selected from a debugging session the day before. The prod RDS instance restarted, and video consultations failed for 18 minutes.

Nobody had typed anything unusual. The structure itself made the mistake easy. Saanvi spent the next month reshaping the repository so that each environment and each layer of infrastructure had its own folder, its own state and its own owners. This lesson walks through that layout.

![Map of this topic. At the top is Project Structure. Below it are six parts: why structure matters, blast radius and speed. A layout that scales, with modules, envs and global folders. Splitting into stacks, by lifecycle and owner. Sharing between stacks, with SSM and remote state. Workspaces or folders, and moving resources. And interview questions, what they really ask.](../images/terraform-project-structure/1796031628891-677302982.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Project Structure Means

> 💡 **In one line**
> 
> Terraform project structure is how you split code and state across folders and repositories, so that each environment and each layer of infrastructure can be planned, reviewed and applied on its own, with a small blast radius.

An earlier lesson covered the files inside one root module: `main.tf`, `variables.tf`, `outputs.tf` and friends. This lesson is one level up. It is about how many root modules you have, where reusable modules live, and how state is divided between them.

Every root module is a folder where you run `terraform init`, and every root module has exactly one state per backend key. So the folder layout is really a decision about state boundaries, and state boundaries decide what a single mistake can touch.

> Structure your folders the way you want failures to be contained.

---

## 2. Signs Your Structure Has Outgrown Itself

| Symptom | What it usually means |
|---|---|
| Plans take more than five minutes | Too many resources in one state, all refreshed every run |
| Teams wait for each other's locks | Unrelated infrastructure shares one state |
| A small change shows a huge plan | Code for different lifecycles lives together |
| People ask which workspace is selected | Environments are separated only by a hidden setting |
| Everyone reviews every pull request | No folder ownership, so no clear reviewers |
| Copy paste between env folders drifts | Shared logic is not in versioned modules |

Saanvi's old setup hit five of these six. None of them is a Terraform bug. They are all layout problems.

---

## 3. A Layout That Scales

This is the layout Saanvi moved to. It is a common pattern for one company repository with several environments in separate AWS accounts.

```plaintext
infra-live/
├── modules/
│   ├── network/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   ├── eks-cluster/
│   └── postgres/
├── envs/
│   ├── dev/
│   │   ├── network/
│   │   ├── cluster/
│   │   └── data/
│   ├── staging/
│   │   └── ...
│   └── prod/
│       ├── network/
│       │   ├── backend.tf
│       │   ├── providers.tf
│       │   └── main.tf
│       ├── cluster/
│       └── data/
├── global/
│   ├── iam/
│   └── dns/
└── .github/
    ├── CODEOWNERS
    └── workflows/
```

*One folder per environment and stack. Each leaf folder under envs and global is a root module with its own state.*

- **modules/:** reusable building blocks with no backend and no provider configuration. They only take variables and return outputs.
- **envs/ENV/STACK/:** thin root modules. Each one sets the backend, the provider for that account and calls modules with that environment's values.
- **global/:** things that exist once per company, such as IAM roles for CI and Route 53 hosted zones.
- **.github/:** CODEOWNERS for review rules and workflows that plan only the folders a pull request changed.

> **Note**
> 
> Some teams keep modules in a separate repository and pin them with a Git tag, such as `?ref=v2.3.0`. That is worth it once several repositories or teams consume the same modules. Starting with one repository is perfectly fine.

---

## 4. Splitting Into Stacks

A **stack** is one root module with one state. Saanvi split prod into stacks using two questions: what changes together, and who owns it.

![Stacks and their dependencies from top to bottom. Global holds IAM roles and DNS zones. It feeds network, which holds the VPC, subnets and NAT, highlighted in yellow. Network feeds two stacks side by side: cluster, with EKS and node groups, and data, with RDS and Redis. Cluster feeds apps, which changes most often, shown in black.](../images/terraform-project-structure/1796031631187-338098388.png)

*Slow moving foundations at the top, fast moving stacks at the bottom. Arrows show which stack reads values from which.*

| Stack | Owner | How often it changes | Resources in prod |
|---|---|---|---|
| global/iam | Platform | A few times a month | About 35 |
| prod/network | Platform | Rarely | About 60 |
| prod/cluster | Platform and SRE | Weekly | About 90 |
| prod/data | Data platform | Monthly, very carefully | About 40 |
| prod/apps | Product teams | Many times a week | About 400 across several stacks |

The rule of thumb: things that change often should not share state with things that are dangerous to change. The database should never be in the same plan as a Lambda environment variable.

---

## 5. One Environment Folder in Detail

Here is `envs/prod/network`. It has three short files and no logic of its own.

```hcl
terraform {
  required_version = ">= 1.11"

  backend "s3" {
    bucket       = "tele-tfstate-prod"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*backend.tf. The key matches the folder path, so anyone can find the state for a folder.*

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = "ap-south-1"
  allowed_account_ids = ["222233334444"]

  default_tags {
    tags = {
      env   = "prod"
      stack = "network"
    }
  }
}
```

*providers.tf. allowed_account_ids makes this folder refuse to run against any account except prod.*

```hcl
module "network" {
  source = "../../../modules/network"

  name       = "tele-prod"
  cidr_block = "10.40.0.0/16"
  private_subnets = {
    "ap-south-1a" = "10.40.1.0/24"
    "ap-south-1b" = "10.40.2.0/24"
    "ap-south-1c" = "10.40.3.0/24"
  }
}

resource "aws_ssm_parameter" "vpc_id" {
  name  = "/tele/prod/network/vpc_id"
  type  = "String"
  value = module.network.vpc_id
}

resource "aws_ssm_parameter" "private_subnet_ids" {
  name  = "/tele/prod/network/private_subnet_ids"
  type  = "StringList"
  value = join(",", module.network.private_subnet_ids)
}
```

*main.tf. It calls the shared module with prod values and publishes two outputs for other stacks.*

Running it uses `-chdir`, so the folder you are working on is always written in the command itself:

```bash
terraform -chdir=envs/prod/network init -input=false
time terraform -chdir=envs/prod/network plan -input=false
```

In the CI runner, with the lock file committed, the output looks like this; trimmed for length, and your IDs and timings will differ.

```plaintext
Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.

Initializing modules...
- network in ../../../modules/network

Initializing provider plugins...
- Reusing previous version of hashicorp/aws from the dependency lock file
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)

Terraform has been successfully initialized!
...
module.network.aws_vpc.this: Refreshing state... [id=vpc-0c5e2a7d41b9f3e86]
module.network.aws_subnet.private["ap-south-1a"]: Refreshing state... [id=subnet-0a91c4e27b3d58f10]
...
No changes. Your infrastructure matches the configuration.

real	0m41.302s
```

The same check used to take 14 minutes. Only about 60 resources are refreshed now, not 640.

---

## 6. Sharing Values Between Stacks

Once stacks are split, the cluster stack needs the VPC ID that the network stack created. There are three common ways to pass it.

```hcl
data "aws_ssm_parameter" "vpc_id" {
  name = "/tele/prod/network/vpc_id"
}

data "aws_ssm_parameter" "private_subnet_ids" {
  name = "/tele/prod/network/private_subnet_ids"
}

locals {
  vpc_id     = data.aws_ssm_parameter.vpc_id.value
  subnet_ids = split(",", data.aws_ssm_parameter.private_subnet_ids.value)
}
```

*In envs/prod/cluster/main.tf the values are read back from SSM Parameter Store and passed to the EKS module.*

| Method | How it works | Trade off |
|---|---|---|
| SSM Parameter Store | Producer writes parameters, consumer reads them | Consumer needs read access to a few parameters only |
| terraform_remote_state | Consumer reads the producer's outputs from its state | Consumer needs read access to the whole state, secrets included |
| Data source lookup | Find the VPC by tags, such as env and stack | No coupling to state, but tags must be reliable |

Saanvi chose SSM because it fits the least privilege work from the last lesson: the cluster role can read two parameters without ever touching the network state file.

> 💡 **Folders are a contract**
> 
> Once a team owns a folder, its outputs become a small public contract for other stacks. Keep that contract tiny and stable, like a few IDs and ARNs, and everything behind it stays free to change.

---

## 7. Workspaces, Folders or a Wrapper Tool

| Approach | How environments differ | Good for | Watch out for |
|---|---|---|---|
| CLI workspaces | Same code and backend, state under env:/NAME/ | Short lived copies, feature test stacks | The selected workspace is invisible; same credentials for all |
| Folder per env and stack | Separate root modules calling shared modules | Most teams with real prod accounts | Some repeated wiring in each folder |
| One root, tfvars and backend files | terraform init -backend-config=prod.s3.tfbackend plus -var-file | Identical environments | Easy to pair the wrong tfvars with the wrong backend |
| Terragrunt | Wrapper generates backend and inputs per folder | Many stacks and accounts | One more tool for the team to learn |

HashiCorp's own documentation notes that CLI workspaces are not a good fit when environments need separate credentials and access controls. That was exactly Saanvi's incident.

#### Moving resources without recreating them

Splitting 640 resources into stacks must not destroy anything. Terraform 1.7 and later make this declarative with `import` and `removed` blocks.

```hcl
import {
  to = module.network.aws_vpc.this
  id = "vpc-0c5e2a7d41b9f3e86"
}

import {
  to = module.network.aws_subnet.private["ap-south-1a"]
  id = "subnet-0a91c4e27b3d58f10"
}
```

*In the new envs/prod/network folder, import blocks adopt the existing VPC and subnets.*

```hcl
removed {
  from = module.network

  lifecycle {
    destroy = false
  }
}
```

*In the old folder, the removed block drops the module from that state without destroying the real resources.*

1. Create the new stack folder and copy in the module call.
2. Add `import` blocks and run plan; it must show only imports, with 0 to add and 0 to destroy.
3. Apply the new stack.
4. In the old root, replace the module call with a `removed` block and `destroy = false`.
5. Plan the old root; it should only forget resources, then apply.
6. Delete the import and removed blocks in a later pull request once both states are clean.

#### How a change flows now

![Flow of a change in two rows. First row: a pull request edits envs/prod/data. CI finds the changed folder, only prod/data. It plans one stack, 40 resources in about one minute, highlighted in yellow. Second row: CODEOWNERS asks the data team to review and approve, and the apply locks only the prod/data state, shown in black.](../images/terraform-project-structure/1796031632576-887364875.png)

*Each pull request touches one folder, gets one plan and needs one team's approval.*

```plaintext
/modules/            @your-org/platform
/global/             @your-org/platform
/envs/*/network/     @your-org/platform
/envs/*/cluster/     @your-org/platform @your-org/sre
/envs/*/data/        @your-org/data-platform
```

*The CODEOWNERS file. The last matching pattern wins, so put general rules first and specific ones later.*

Three months later the payoff was clear. Average plan time dropped from 14 minutes to under a minute, teams stopped waiting on one lock, and a wrong environment became hard to hit by accident: the path `envs/prod` is in every command and the provider refuses any other account.

---

## 8. Common Myths

**✅ Pros**

- Reality: small root modules plan faster and limit what one apply can break.
- Reality: workspaces suit temporary copies; real environments usually need separate folders and accounts.
- Reality: a little repeated wiring per environment is the price of clear, visible differences.
- Reality: import and removed blocks let you restructure without recreating resources.

**❌ Cons**

- Myth: one big root module is simpler to manage.
- Myth: workspaces are the standard way to separate dev and prod.
- Myth: any repetition between environment folders is bad.
- Myth: once state is created, the structure is fixed forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Everything in one state | Slow plans, shared locks, huge blast radius | Split by environment and by stack |
| Prod and dev as workspaces in one account | A forgotten workspace switch hits prod | Separate folders, accounts and allowed_account_ids |
| Backend or provider blocks inside modules | Modules cannot be reused across environments | Configure them only in root modules |
| Logic duplicated in each env folder | Environments drift apart quietly | Put logic in modules, keep env folders thin |
| Stacks reading each other's full state | Wide read access to secrets | Publish a few outputs to SSM |
| Splitting into dozens of tiny stacks at once | Endless cross stack wiring | Split where lifecycle or owner really differs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you structure Terraform for many environments? | Shared modules, thin root modules per env and stack, state per folder |
| Workspaces or directories? | Workspaces share code and credentials; directories give visible, separate config |
| How do you decide stack boundaries? | Lifecycle, ownership, blast radius, plan time |
| How do stacks share values? | SSM or data lookups, terraform_remote_state with its access trade off |
| How do you split a big state safely? | import and removed blocks, plan shows no destroys |

#### A weak answer and a strong one

> I keep all the Terraform code in one folder and use workspaces for dev, staging and prod.

> Reusable logic lives in modules. Each environment has its own folder per stack, network, cluster, data and apps, each with its own backend key, provider for that account and owners in CODEOWNERS. Stacks share a few outputs through SSM. When we split a 640 resource state, we used import and removed blocks so nothing was recreated, and plan time dropped from 14 minutes to under one.

The strong answer explains why each boundary exists and gives a real before and after. Interviewers often follow up on how the migration was done safely, so be ready with the import and removed steps.

---

## 11. Try This Today

Practise the whole idea locally in about 30 minutes, with no cloud account and no cost, using the built in `terraform_data` resource and local state.

- **Build the tree:** create `modules/app` plus `envs/dev/app` and `envs/prod/app`; the module has one `terraform_data` resource whose input is a variable.
- **Apply both:** run `terraform -chdir=envs/dev/app init` and `apply`, then the same for prod, and notice each folder gets its own state file.
- **Forget safely:** in `envs/dev/app`, replace the module call with a `removed` block that has `destroy = false`, run plan and read how Terraform says it will forget the resource instead of destroying it.
- **Compare:** try the same with `terraform workspace new prod` in one folder and see where the state goes.

---

## 12. Key Takeaways

- Folder layout decides state boundaries, and state boundaries decide blast radius.
- Keep logic in modules and keep env folders thin: backend, provider and module calls.
- Split stacks by lifecycle and owner, with each environment in its own folder and account.
- Share a few values through SSM and move resources with import and removed blocks.
- Saanvi's 14 minute shared plan became a one minute plan per stack with no workspace surprises.
- Next up is **Module Design**, which shows how to write the modules in that modules folder so they stay small, clear and easy to reuse.
