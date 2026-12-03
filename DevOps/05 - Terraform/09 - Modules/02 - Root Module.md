# Root Module

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-root-module

Vanya joined a health tech startup in Hyderabad that ran an appointment booking app for 140 clinics. All of its AWS infrastructure lived in one Terraform folder called `infra/`: dev, staging and prod together, 610 resources and one state file in S3. Every `terraform plan` took about eight minutes, and the output often ran past 600 lines. People had learnt to scroll to the last line and look for the summary.

One Tuesday at 11 AM a developer ran apply to resize a dev instance. Nobody noticed that the plan also carried a prod change merged a week earlier, a database class upgrade meant for Sunday night. It went out with the dev change. The prod database restarted in the middle of clinic hours and the booking app was down for six minutes while about 2,300 patients tried to book. In the post incident review, Vanya wrote one sentence on the whiteboard: *our root module is our blast radius*.

![Map of this topic. At the top is Root Module, in a black box. Below it are six parts in two rows. The working directory, where plan and apply run, highlighted. One root, one state and one blast radius, highlighted. What lives only here: backend, providers and tfvars. Vanya's split into dev, staging and prod roots. A clean root, file by file, using envs/prod. Interview questions, what they really ask.](../images/terraform-root-module/1796030764206-680152243.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Root Module Actually Is

> 💡 **In one line**
> 
> The root module is the set of .tf files in the working directory where you run terraform init, plan and apply; it is the entry point that configures the backend and providers, receives variable values, calls child modules and owns exactly one state.

There is no keyword that marks a folder as the root. Position decides it. If you run `terraform plan` inside `envs/prod`, then `envs/prod` is the root module for that run. If you ran it inside `modules/network` instead, that folder would become a root, with its own empty state, which is almost never what you want.

Every Terraform project has at least one root module, even a single `main.tf` with one resource and no module blocks at all. Bigger repositories often have several root modules side by side, one per environment or per system, each with its own state.

> Where you type terraform apply decides what you can break.

---

## 2. What Belongs Only in the Root

Child modules should be reusable building blocks. The root is where you make decisions for one real deployment. A few things only work, or only make sense, at the root.

| Item | Why it belongs in the root | What happens elsewhere |
|---|---|---|
| backend block | Only the root's backend decides where state is stored | A backend block in a child module is ignored with a warning |
| provider configuration | Region, credentials and default tags are deployment choices | Provider blocks inside a child stop it from using count or for_each |
| terraform.tfvars and -var | They set values for root variables only | Child variables get values only from module block arguments |
| import blocks | Terraform only accepts them in the root module | Inside a child they cause an error |
| Outputs you can query | terraform output and terraform_remote_state read root outputs | Child outputs are visible only to the caller |
| .terraform folder and lock file | init writes them into the working directory | A child folder does not get its own |

> **Note**
> 
> Variable files load from the working directory. Terraform reads `terraform.tfvars` and any `*.auto.tfvars` automatically there, and `-var-file` for anything else. A `terraform.tfvars` placed inside a child module folder is simply ignored.

---

## 3. A Clean Root Module, File by File

After the incident, Vanya rebuilt the layout so each environment became its own root. Reusable code moved into `modules/`.

```plaintext
infra/
  modules/
    network/
    app/
  envs/
    dev/
    staging/
    prod/
      backend.tf
      providers.tf
      variables.tf
      terraform.tfvars
      main.tf
      outputs.tf
```

*Three root modules under envs/ share the same two child modules.*

#### backend.tf

```hcl
terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "medibook-tf-state"
    key          = "envs/prod/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
    encrypt      = true
  }
}
```

*Each root gets a different key, so dev, staging and prod never share a state file. use_lockfile turns on S3 native locking.*

#### providers.tf and variables.tf

```hcl
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      environment = var.environment
      managed_by  = "terraform"
    }
  }
}
```

*Child modules inherit this provider configuration automatically, including the default tags.*

```hcl
variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "environment" {
  type = string
}

variable "instance_type" {
  type = string
}
```

#### terraform.tfvars, main.tf and outputs.tf

```hcl
environment   = "prod"
instance_type = "t3.large"
```

*terraform.tfvars holds the values that make this root prod. The dev root has its own file with t3.small.*

```hcl
module "network" {
  source      = "../../modules/network"
  environment = var.environment
  cidr        = "10.30.0.0/16"
}

module "app" {
  source        = "../../modules/app"
  environment   = var.environment
  subnet_ids    = module.network.private_subnet_ids
  instance_type = var.instance_type
}
```

*The root mostly wires modules together and passes one module's outputs into another.*

```hcl
output "vpc_id" {
  value = module.network.vpc_id
}

output "app_instance_ids" {
  value = module.app.instance_ids
}
```

---

## 4. One Root, One State

No matter how many child modules a root calls, everything lands in the single state file of that root. Child modules do not have their own state. Their resources are simply recorded with a `module.` prefix.

![How a root module ties things together, from top to bottom. terraform.tfvars and -var set root variables only and feed the root module envs/prod, which holds the backend and provider config, in black. The root calls module.network with the VPC and subnets, and module.app with two EC2 instances, both highlighted, and defines root outputs vpc_id and app_instance_ids. All three lead to one state file at envs/prod/terraform.tfstate, in black.](../images/terraform-root-module/1796030765411-862590482.png)

*Values come in at the root, modules hang off the root, and everything is stored in the root's one state.*

Run these from the repository root. The `-chdir` flag makes Terraform treat `envs/prod` as the working directory without a `cd`. The outputs below come from the trimmed example root shown above, with its five resources; your IDs will differ.

```bash
terraform -chdir=envs/prod state list
```

```plaintext
module.app.aws_instance.app[0]
module.app.aws_instance.app[1]
module.network.aws_subnet.private[0]
module.network.aws_subnet.private[1]
module.network.aws_vpc.this
```

```bash
terraform -chdir=envs/prod output
```

```plaintext
app_instance_ids = [
  "i-0123456789abcdef0",
  "i-0fedcba9876543210",
]
vpc_id = "vpc-0a1b2c3d4e5f67890"
```

Only root outputs show up here. If another team needs the VPC ID, they read it from this root's state with a `terraform_remote_state` data source, and that also only sees root outputs. A child module output that the root does not re export stays invisible.

---

## 5. One Big Root or Many Small Roots

How you split roots is one of the most important design choices in a Terraform repository.

|  | One root for everything | One root per environment |
|---|---|---|
| State files | One, with every resource | One per environment |
| Blast radius of an apply | Every environment at once | Only the environment you are in |
| Plan time with 600 resources | Minutes, every time | Only that environment's share |
| Access control | Anyone who can plan dev can touch prod | IAM can lock the prod state and role |
| Code reuse | Often copy paste inside one folder | Shared child modules, different tfvars |
| Risk of a surprise in the plan | High, plans are huge | Low, plans are short and focused |

Teams also split by system, for example a `network` root that changes rarely and an `apps` root that changes daily. The rule of thumb is simple: things that change together and can fail together can share a root.

---

## 6. Vanya's Split, Step by Step

Vanya could not destroy and recreate live databases to change folders. Two Terraform features did the job safely: `removed` blocks (Terraform 1.7 and later) make the old root forget resources without deleting them, and `import` blocks (1.5 and later) let a new root adopt existing resources.

![The split in two rows. Top row, left to right: the old root infra/ with 610 resources, in grey. Then import blocks, where the new roots adopt the resources, highlighted. Then removed blocks, where the old root forgets them without destroying anything. One arrow leads down to the result, three new roots side by side: envs/dev with fast plans, envs/staging with its own state, and envs/prod with its own access, in black.](../images/terraform-root-module/1796030767091-594094266.png)

*Adopt in the new root, then forget in the old root. No resource is destroyed along the way.*

1. **Freeze changes:** announce a two hour window with no applies to `infra/`.
2. **Create the new roots:** build `envs/dev`, `envs/staging` and `envs/prod` with their own backend keys.
3. **Write import blocks in each new root:** one per existing resource, with the real AWS IDs.
4. **Plan the new root:** it must show only imports, with nothing to add or destroy.
5. **Apply the new root, then forget in the old one:** add `removed` blocks with `destroy = false` and apply.
6. **Repeat per environment:** dev first, then staging, and prod last after a clean dry run.

```hcl
import {
  to = module.network.aws_vpc.this
  id = "vpc-0a1b2c3d4e5f67890"
}

import {
  to = module.app.aws_instance.app[0]
  id = "i-0123456789abcdef0"
}
```

*Two of the five import blocks in envs/prod/imports.tf for the example root. Import blocks live in the root but can target resources inside child modules.*

```plaintext
  # module.network.aws_vpc.this will be imported
  ...
  # module.app.aws_instance.app[0] will be imported
  ...
Plan: 5 to import, 0 to add, 0 to change, 0 to destroy.
```

*Shortened plan for envs/prod. Five resources adopted, nothing created or destroyed.*

```hcl
removed {
  from = module.dev_network

  lifecycle {
    destroy = false
  }
}
```

*In the old infra/ root. Terraform drops these objects from its state and leaves them running in AWS.*

```plaintext
  # module.dev_network.aws_vpc.this will no longer be managed by Terraform
  ...
Plan: 0 to add, 0 to change, 0 to destroy.

Warning: Some objects will no longer be managed by Terraform
```

*The warning is expected here. It is exactly what Vanya wanted.*

Two weeks later the dev plan took about 70 seconds and printed fewer than 80 lines. A prod change could only be applied from the prod pipeline, which used a role that developers could not assume. When the next big database change came, it went out on Sunday night as planned, from the prod root, and nothing else moved.

> 💡 **What really changed**
> 
> The resources were the same and the child modules were the same. Only the boundary moved. Choosing the root module is choosing what a single apply is allowed to touch.

---

## 7. Common Myths

**✅ Pros**

- Reality: any folder you run Terraform in is a root module, even one with no module blocks.
- Reality: child modules share the root's state; their resources carry a module. prefix.
- Reality: a repository can have many roots, each with its own backend key and state.
- Reality: tfvars files set root variables; children only get what module blocks pass.

**❌ Cons**

- Myth: a project only has a root module once it starts calling child modules.
- Myth: every child module keeps its own separate state file.
- Myth: a repository should have exactly one root module.
- Myth: a terraform.tfvars file inside a child module folder sets its variables.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running plan inside a modules/ folder | Terraform starts a new empty state and wants to create everything | Run from the root, or use terraform -chdir=envs/prod |
| Putting all environments in one root | A dev apply can push a prod change | One root per environment with its own state |
| Copying the same backend key into two roots | Two roots overwrite each other's state | Give every root a unique key |
| Configuring providers inside child modules | count and for_each on that module stop working | Configure providers in the root only |
| Forgetting to re export a child output | terraform output and remote state cannot see it | Add a root output that points to the child output |

---

## 9. Interview Questions on This Topic

Root module questions usually turn into a discussion about how you lay out a real repository.

| Question | What a strong answer includes |
|---|---|
| What is the root module? | The working directory where commands run; entry point that owns the state |
| Do child modules have their own state? | No, they live in the root's state under a module. prefix |
| Where should providers and the backend go? | In the root, so children stay reusable |
| How do you separate dev and prod? | Separate root modules with separate backend keys and access |
| How do you move resources between roots safely? | removed blocks with destroy = false, then import blocks in the new root |

#### A weak answer and a strong one

> The root module is the main folder of the Terraform project.

> The root module is whatever working directory I run init, plan and apply in. It configures the backend and providers, gets values from tfvars, calls child modules and owns one state, so it is also the blast radius of an apply. At my last job we had one root for every environment and a dev apply restarted the prod database. We split into envs/dev, staging and prod with their own S3 keys, using import and removed blocks so nothing was recreated.

The strong answer defines the root by position, lists what it owns and connects it to state and blast radius. The incident and the migration path show real judgement, not just vocabulary.

---

## 10. Try This Today

This exercise uses the free `local` provider, so you need no cloud account. It takes about 20 minutes.

- **Create a child module:** make `modules/note` with a variable `env` and a `local_file` that writes `${path.root}/${var.env}.txt`.
- **Create two roots:** make `envs/dev` and `envs/prod`, each calling `../../modules/note`, each with its own `terraform.tfvars`.
- **Run each root:** `terraform -chdir=envs/dev init` and `terraform -chdir=envs/dev apply`, then the same for prod.
- **Compare states:** run `terraform -chdir=envs/dev state list` and the same for prod, and confirm each root has its own `terraform.tfstate`.
- **Break it on purpose:** run `terraform plan` inside `modules/note` and read why it asks for `env` and plans to create a fresh file.

---

## 11. Key Takeaways

- The root module is the working directory where you run Terraform; position, not syntax, makes it the root.
- The backend, provider configuration, tfvars, import blocks and queryable outputs belong to the root.
- A root owns exactly one state, and child module resources live inside it with a module. prefix.
- The root is the blast radius of an apply, so split roots by environment or by system.
- removed blocks with destroy = false and import blocks move resources between roots without recreating them.
- Next up is **Child Module**, which covers how a called module gets its inputs, providers and outputs, and how to call it many times.
