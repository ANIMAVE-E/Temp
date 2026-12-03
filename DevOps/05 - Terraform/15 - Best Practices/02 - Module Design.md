# Module Design

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-design

Advik joined a logistics SaaS company in Pune as its second platform engineer. On day one Advik was handed the crown jewel: a Terraform module called `platform`. It had 1,900 lines, 86 variables and created everything a product team could ever want, a VPC, an RDS database, a Redis cluster, an ECS service, S3 buckets, CloudFront and a pile of IAM roles. Seven teams used it. Nobody fully understood it.

The cracks showed quickly. The pricing team only needed one S3 bucket, but calling `platform` meant filling 31 required variables and getting a VPC with three NAT gateways and a Redis cluster they never used, about ₹16,000 a month of waste. Then a small change for the orders team, a new boolean called `enable_read_replica`, made the plan for four other teams show their databases being replaced. A single `terraform plan` took 11 minutes. People were scared to touch it.

Advik's manager asked a simple question in the sprint review: "Can we make this safe again?" The answer was not a new tool. It was module design, the set of habits that decide what goes inside a module, what comes in, what goes out and how it changes over time.

![Map of this topic. A black header node, Module Design, points to a dashed box with six parts in two rows of three. The first row has one job per module, small and focused, in yellow. Signs of a bad module, 86 variables and 7 teams. Inputs and outputs, with types, defaults and validation. The second row has composition, where the root wires modules together, in yellow. Versions and moved blocks, to refactor without destroy. Interview questions, what they really ask, in grey.](../images/terraform-module-design/1796030738447-336290478.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Module Design Means

> 💡 **In one line**
> 
> Module design is the practice of giving every Terraform module one clear job, a small typed set of inputs, useful outputs and a versioned release, so that teams can combine modules safely instead of fighting one giant module.

You already know how to write a module: a folder of `.tf` files that another configuration calls with a `module` block. Design is about the decisions on top of that. Which resources belong together? What should the caller be allowed to change? What should the module hand back? How do you change it next year without breaking seven teams?

A good test is the name. If you can describe a module in a few words, "a PostgreSQL database on RDS with backups and a security group", it is probably well designed. If the honest description is "everything a service needs", it is doing too much.

> A module is an API for infrastructure. Design it the way you would design a function other people will call.

---

## 2. Signs a Module Needs Redesigning

Advik made a list of what was wrong with `platform`. Every item on it is a common warning sign.

| Warning sign | What it looked like in platform | What it usually means |
|---|---|---|
| Very long variable list | 86 variables, 31 required | Several jobs are packed into one module |
| Feature flags everywhere | enable_redis, enable_cdn, enable_vpc | Callers want different subsets, so split it |
| Vague name | platform, common, infra | Nobody can say what it creates |
| Huge plans | 11 minute plan, 140 resources | One state and one module carry too much |
| Changes hit unrelated teams | A replica flag replaced other databases | Unrelated resources share the same code path |
| Provider block inside the module | provider "aws" with a fixed region | Callers cannot choose region or account |

> **Note**
> 
> A module that only wraps a single resource with the same arguments adds nothing. HashiCorp's own guidance is to avoid thin wrappers and build modules around a real unit of architecture.

---

## 3. The Shape of a Well Designed Module

Good modules follow the standard module structure from the Terraform docs. Anyone opening the folder knows where to look.

```plaintext
terraform-aws-database/
  README.md
  main.tf
  variables.tf
  outputs.tf
  versions.tf
  examples/
    basic/
      main.tf
  tests/
    defaults.tftest.hcl
```

*A reusable module repository. examples/ shows real usage and tests/ holds terraform test files.*

- **main.tf:** the resources for one job. In this case the subnet group, security group and DB instance.
- **variables.tf:** every input with a type, a description and, where it makes sense, a default and a validation rule.
- **outputs.tf:** what callers need next: IDs, ARNs, endpoints. Nothing more.
- **versions.tf:** `required_version` and `required_providers`. No `provider` block with a region or credentials.
- **README.md:** what the module creates, a usage example and the inputs and outputs table, often generated with the open source `terraform-docs` tool.

![How data flows through a module from top to bottom. The caller passes inputs such as name, vpc_id and subnet_ids. variables.tf applies types, defaults and validation, highlighted in yellow. main.tf creates only the resources for one job. outputs.tf returns IDs, ARNs and endpoints, highlighted in yellow. At the bottom, in black, the caller uses the outputs and wires them into other modules.](../images/terraform-module-design/1796030750741-182392727.png)

*Inputs and outputs are the module's public contract. main.tf is the private implementation.*

---

## 4. Designing the Interface: Inputs and Outputs

Advik rebuilt the database part of `platform` as its own module. The inputs file is where most of the design happens.

```hcl
variable "name" {
  description = "Short service name used in every resource name, for example orders"
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,20}$", var.name))
    error_message = "name must be 3 to 21 lowercase letters, digits or hyphens."
  }
}

variable "vpc_id" {
  description = "VPC the database runs in"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "instance_class" {
  description = "RDS instance size"
  type        = string
  default     = "db.t4g.medium"
}

variable "backup" {
  description = "Backup settings; every field has a safe default"
  type = object({
    retention_days = optional(number, 7)
    window         = optional(string, "18:30-19:30")
  })
  default  = {}
  nullable = false
}

variable "tags" {
  description = "Extra tags added to every resource"
  type        = map(string)
  default     = {}
}
```

*modules/database/variables.tf: three required inputs, everything else has a sensible default.*

- **Few required inputs:** only `name`, `vpc_id` and `subnet_ids`. A new team can start in five lines.
- **Dependencies come in as inputs:** the module does not create its own VPC. It receives `vpc_id`, so it works with any network. This is called dependency inversion.
- **optional() with defaults:** since Terraform 1.3, object attributes can be optional with a default, so callers set only `retention_days` and keep the default window (18:30 UTC is midnight IST).
- **nullable = false:** passing `null` falls back to the default instead of breaking the module.
- **validation:** bad values fail at plan time with a clear message, not halfway through an apply.

```hcl
output "endpoint" {
  description = "Host and port the app connects to"
  value       = aws_db_instance.this.endpoint
}

output "security_group_id" {
  description = "Add ingress rules here to let the app in"
  value       = aws_security_group.this.id
}

output "master_secret_arn" {
  description = "Secrets Manager ARN holding the admin password"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
```

*modules/database/outputs.tf: return what the next module needs, not every attribute.*

```hcl
terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}
```

*modules/database/versions.tf: a module states the provider range it supports. The root module configures the provider.*

Here is the validation rule doing its job. Someone passed `Orders_DB` as the name, and `terraform validate` in the root folder caught it on Terraform 1.17:

```plaintext
Error: Invalid value for variable

  on main.tf line 12, in module "database":
  12:   name       = "Orders_DB"
    ├────────────────
    │ var.name is "Orders_DB"

name must be 3 to 21 lowercase letters, digits or hyphens.

This was checked by the validation rule at
../../modules/database/variables.tf:5,3-13.
```

---

## 5. Composition Over One Giant Module

Instead of one module with flags for everything, Advik built small modules and let each environment's root module connect them. The root module is the only place that knows the whole picture.

```hcl
module "network" {
  source = "git::https://github.com/shipfast/terraform-aws-network.git?ref=v1.4.0"

  name     = "orders"
  cidr     = "10.20.0.0/16"
  az_count = 3
}

module "database" {
  source = "git::https://github.com/shipfast/terraform-aws-database.git?ref=v2.1.0"

  name       = "orders"
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.private_subnet_ids
  backup     = { retention_days = 14 }
  tags       = { team = "orders", env = "prod" }
}
```

*envs/prod/main.tf: each module is pinned to a Git tag, and outputs of one feed inputs of the next.*

![Composition of modules. At the top, in black, the root module envs/prod/main.tf calls the network module, highlighted in yellow, which creates the VPC and private subnets. The network module's vpc_id and subnet_ids flow into the database module, which creates RDS PostgreSQL. The network module's subnet_ids also flow into the app module, which runs an ECS service. The database module's endpoint flows into the app module.](../images/terraform-module-design/1796030752013-469064712.png)

*Modules never reach into each other. The root module passes outputs from one into inputs of the next.*

Terraform builds the dependency graph from these references. Because `module.database` uses `module.network.vpc_id`, the network is created first. You get the right order without any `depends_on`.

> 💡 **Keep the tree shallow**
> 
> Terraform's docs recommend a mostly flat module tree: the root calls modules, and modules rarely call other modules. Deep nesting makes the wiring hard to follow and turns a small change into a hunt through three folders.

---

## 6. Versioning and Refactoring Safely

A shared module is software, so it gets releases. Advik's team tags each module repository with semantic versions: a patch for fixes, a minor for new optional inputs, a major for anything that renames inputs or replaces resources.

| Source style | Example | When to use it |
|---|---|---|
| Local path | source = "../../modules/database" | Modules that live in the same repository as the roots |
| Git tag | source = "git::https://github.com/shipfast/terraform-aws-database.git?ref=v2.1.0" | Shared modules without a registry |
| Registry with version | source = "terraform-aws-modules/vpc/aws" and version = "~> 6.0" | Public Registry or a private registry in HCP Terraform |

The other half is refactoring without destroying things. When Advik moved the orders database out of `platform` into the new module, the resource address changed. Without help, Terraform would plan to destroy the old database and create a new, empty one. A `moved` block tells Terraform it is the same object at a new address.

```hcl
moved {
  from = module.platform.aws_db_instance.main
  to   = module.database.aws_db_instance.this
}
```

*Placed in the root module that calls both modules. Available since Terraform 1.1.*

```plaintext
  # module.platform.aws_db_instance.main has moved to module.database.aws_db_instance.this
    resource "aws_db_instance" "this" {
        id                                    = "db-7QK2M4XRZ5ABCDEF"
        tags                                  = {
            "env"  = "prod"
            "team" = "orders"
        }
        # (60 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

*Shortened plan output from the orders production root. The attribute counts and IDs will differ for you.*

That last line is the one that lets you sleep. Zero to destroy means the move is pure bookkeeping in state.

---

## 7. Advik's Split, Step by Step

Advik did not rewrite everything in one go. The split took three weeks, one team at a time.

1. **Map the resources:** `terraform state list` for each team, grouped into network, database, cache, service and bucket.
2. **Write focused modules:** five new repositories, each with variables, outputs, versions, an example and a README.
3. **Tag v1.0.0** on each module and call them from a new root per team and environment.
4. **Add moved blocks** for every resource that changed address.
5. **Plan and read it:** the goal is 0 to destroy. Any replace means a missing moved block or a changed argument.
6. **Apply in staging first**, then production, then delete the old module call.
7. **Retire platform** once no root calls it.

The pricing team now calls only the bucket module with two required inputs. The three NAT gateways and the Redis cluster are gone, saving that ₹16,000 a month. Each team's plan finishes in about 90 seconds, and the orders team can add a read replica without any other team's plan showing a change.

---

## 8. Common Myths

**✅ Pros**

- Reality: a few small modules composed in a root are easier to read, test and reuse.
- Reality: a module with a single input and a single resource is usually just extra indirection.
- Reality: moved blocks let you change addresses with zero destroys.
- Reality: modules should accept providers from the caller, not configure their own.

**❌ Cons**

- Myth: one module with flags for every feature is the most reusable design.
- Myth: every resource should be wrapped in its own module.
- Myth: once a module is in use you can never restructure it.
- Myth: a module should set its own region and credentials to be self contained.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adding a flag for every new request | The module grows to dozens of inputs nobody understands | Split it into focused modules and compose them |
| Creating dependencies inside the module | The database module also builds a VPC, so it cannot join an existing one | Accept vpc_id and subnet_ids as inputs |
| Untyped variables with no description | Callers guess, and wrong values fail during apply | Add type, description, defaults and validation |
| Using main or a branch as the source ref | A teammate's push changes production plans overnight | Pin a tag like ?ref=v2.1.0 or a version constraint |
| Renaming resources without moved blocks | Plan shows databases being destroyed and recreated | Add a moved block for every changed address |
| Outputting whole resource objects | Callers depend on internals you later want to change | Output only the IDs and values callers need |

---

## 10. Interview Questions on This Topic

Module design questions are common for mid level DevOps and platform roles, because they show whether you have maintained Terraform beyond a single project.

| Question | What a strong answer includes |
|---|---|
| What makes a good Terraform module? | One clear job, few required typed inputs, useful outputs, README and examples, pinned versions |
| Why not put a provider block in a module? | Callers must choose region and account; modules with their own provider config cannot use count, for_each or depends_on |
| How do you share modules across teams? | Separate repositories or a private registry, semantic version tags, pinned refs in callers |
| How do you refactor a module in use? | moved blocks for changed addresses, plan shows 0 to destroy, roll out environment by environment |
| When would you not create a module? | Thin wrappers around one resource, or code used exactly once with no reuse in sight |

#### A weak answer and a strong one

> I put all the infrastructure in one module so every team can reuse it by passing variables.

> I design modules around one unit of architecture, like a network or a database. Dependencies such as vpc_id come in as typed, validated inputs, and outputs return only what the next module needs. The root module composes them, and shared modules are tagged with semantic versions. When I split a 1,900 line module last quarter, I used moved blocks so every plan showed 0 to destroy.

The strong answer covers scope, the interface, composition and versioning, then proves it with a real refactor.

---

## 11. Try This Today

You can practise module design without an AWS account, using the free `hashicorp/local` provider. It takes about 20 minutes.

- **Create a module:** make `modules/note` with a variable `name` that has a validation rule, a `local_file` resource writing `notes/${var.name}.txt`, and an output `path`.
- **Call it twice:** in a root `main.tf`, add `module "alpha"` and `module "beta"`, then run `terraform init` and `terraform apply`.
- **Break the validation:** pass `Bad_Name` and read the error from `terraform validate`.
- **Refactor safely:** rename `module "alpha"` to `module "first"`, add a `moved` block from `module.alpha` to `module.first`, and confirm the plan shows 0 to add and 0 to destroy.

---

## 12. Key Takeaways

- A well designed module has one job you can describe in a few words.
- Keep required inputs few, typed, described and validated, and pass dependencies like vpc_id in from the caller.
- Output only what the next module needs, and keep provider configuration in the root module.
- Compose small modules in a shallow tree instead of growing one module with feature flags.
- Version shared modules with tags, pin them in callers, and use moved blocks so refactors destroy nothing.
- Next up is **Naming Conventions**, which shows how to name resources, variables, modules and cloud objects so everything stays readable as the code grows.
