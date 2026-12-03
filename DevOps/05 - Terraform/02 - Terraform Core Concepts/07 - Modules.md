# Modules

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-modules

Aadhya was the senior DevOps engineer at a health insurance technology company in Chennai. Five product teams ran their services on AWS, and each team had its own Terraform folder for dev, staging and prod. Every folder started life as a copy of somebody else's folder. By the time Aadhya joined, there were 11 slightly different copies of the same VPC, subnet and security group code.

Then a large hospital partner asked for a security review before signing. The auditor found SSH open to `0.0.0.0/0` in 7 of the 11 copies and VPC flow logs switched off in 9. The fix itself was a few lines, but it had to be made 11 times, in 11 pull requests, reviewed by five teams. It took three weeks. In the same quarter, a new team asked for an environment, and it took two full days of copying, renaming and debugging a missing route.

Aadhya's manager put it plainly: "We do not have one network. We have eleven, and they only look alike." The tool for turning eleven copies into one tested piece of code is the Terraform module.

![Map of this topic. A black header node, Modules, points to six parts. The core idea, a folder you can call. Sources and versions, local, registry and Git. Module structure, inputs, resources and outputs. Refactoring safely with moved blocks. Calling a module with the module block. And interview questions, what they really ask.](../images/terraform-modules/1796030219379-236116094.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Module Actually Is

> 💡 **In one line**
> 
> A Terraform module is a folder of .tf files that takes inputs through variables, creates resources, and returns values through outputs, so you can call the same tested code many times with different settings.

You have already been writing modules without knowing it. The folder where you run `terraform plan` is the **root module**. Any module that the root calls with a `module` block is a **child module**. A child can call its own children too, but most teams keep the tree one or two levels deep.

If locals are like helper variables inside a function, a module is the function itself. Variables are its parameters, resources are its body and outputs are its return values. Nothing inside a module is visible from outside unless an output exposes it.

---

## 2. The Shape of a Good Module

Terraform does not force any file names, but the community standard layout makes every module easy to read. This is Aadhya's repository after the cleanup.

```plaintext
infra/
├── modules/
│   └── network/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── versions.tf
│       └── README.md
└── envs/
    ├── dev/
    │   └── main.tf
    ├── staging/
    │   └── main.tf
    └── prod/
        └── main.tf
```

- **main.tf:** the resources the module creates.
- **variables.tf:** every input, with a type and a description. Inputs without a default are required.
- **outputs.tf:** the values callers are allowed to read.
- **versions.tf:** the Terraform version and provider requirements. A reusable module states a minimum version with `>=` and leaves exact pinning to the root.
- **README.md:** what the module does, its inputs and outputs, and an example call.

---

## 3. Writing a Child Module

Here is a simplified version of the network module: one VPC and one public subnet per CIDR. The real one also turned on flow logs and had no SSH rule at all, which is exactly why the audit findings disappeared.

```hcl
variable "name" {
  type        = string
  description = "Prefix for every resource name, for example claims-prod"
}

variable "cidr_block" {
  type        = string
  description = "CIDR range for the VPC"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "One CIDR per public subnet"
}

variable "azs" {
  type        = list(string)
  description = "Availability zones, same length as public_subnet_cidrs"
}

variable "tags" {
  type    = map(string)
  default = {}
}
```

*modules/network/variables.tf: four required inputs and one optional.*

```hcl
resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = true

  tags = merge(var.tags, { Name = "${var.name}-vpc" })
}

resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(var.tags, { Name = "${var.name}-public-${count.index + 1}" })
}
```

*modules/network/main.tf: the resource name this is a common convention when a module creates one main resource of a type.*

```hcl
output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}
```

*modules/network/outputs.tf: the splat expression returns a list of all subnet IDs.*

Notice there is no `provider "aws"` block in the module. The module inherits the provider configuration from whoever calls it. A module that configures its own provider cannot be used with `count`, `for_each` or `depends_on`, so keep provider blocks in the root.

---

## 4. Calling the Module

The production folder now shrinks to a single module block plus whatever is unique to production.

```hcl
module "network" {
  source = "../../modules/network"

  name                = "claims-prod"
  cidr_block          = "10.40.0.0/16"
  public_subnet_cidrs = ["10.40.1.0/24", "10.40.2.0/24"]
  azs                 = ["ap-south-1a", "ap-south-1b"]

  tags = {
    Team        = "claims"
    Environment = "prod"
  }
}

resource "aws_security_group" "alb" {
  name   = "claims-prod-alb"
  vpc_id = module.network.vpc_id
}

output "public_subnet_ids" {
  value = module.network.public_subnet_ids
}
```

*envs/prod/main.tf (terraform and provider blocks for ap-south-1 left out).*

![Module tree. The root module, envs/prod, shown in black, is where you run plan. It calls module network from modules/network, highlighted in yellow, and also owns a root resource, aws_security_group.alb. The network module creates aws_vpc.this, one VPC, and aws_subnet.public, one subnet per CIDR. A dotted arrow labelled output vpc_id goes from the network module to the security group, which uses it.](../images/terraform-modules/1796030220810-151978216.png)

*The root calls the module, and the module hands back only what its outputs expose.*

Every time you add a module or change its `source`, run `terraform init` again. Init copies or downloads the module into `.terraform/modules`. This is what it prints for a local module; the provider lines that follow are trimmed.

```plaintext
Initializing the backend...

Initializing modules...
- network in ../../modules/network

Initializing provider plugins...
```

After an apply, the state shows each child resource with a module prefix. This output is from `terraform state list`:

```plaintext
aws_security_group.alb
module.network.aws_subnet.public[0]
module.network.aws_subnet.public[1]
module.network.aws_vpc.this
```

---

## 5. How a Module Call Works

![How a module call flows, in two rows. First row: the module block gives a source and inputs, terraform init installs the module, and the arguments become variables, var.x, highlighted in yellow. Second row: the child resources get addresses prefixed with module.network, outputs, highlighted in yellow, are the only way out, and the root reads module.network.vpc_id, shown in black.](../images/terraform-modules/1796030222167-436647589.png)

*Arguments go in as variables, values come out as outputs, and nothing else crosses the boundary.*

- **Arguments are variables:** every argument in the module block except the meta arguments must match a `variable` in the child. A missing required one fails with *Missing required argument*.
- **Outputs are the only door:** writing `module.network.aws_vpc.this.id` in the root fails with *Unsupported attribute*. Add an output instead.
- **Meta arguments work on modules:** `count`, `for_each`, `depends_on` and `providers` can be set on a module block, so one block can create a network per region or per team.
- **Dependencies are automatic:** because the security group reads `module.network.vpc_id`, Terraform creates the VPC first. No `depends_on` needed.

---

## 6. Module Sources and Versions

The `source` argument tells init where to find the module. These are the ones you will meet at work.

| Source type | Example source | How you pin a version | Good for |
|---|---|---|---|
| Local path | ../../modules/network | Not needed, it is the same repo | Modules used by one repository |
| Public Terraform Registry | terraform-aws-modules/vpc/aws | version = "~> 6.0" | Well known community modules |
| Git over HTTPS or SSH | git::https://github.com/example-org/tf-modules.git//network?ref=v1.4.0 | ?ref= a tag or commit | Shared modules across many repos |
| Private registry | app.terraform.io/example-org/network/aws | version = "~> 1.4" | Teams on HCP Terraform or Terraform Enterprise |
| S3 bucket | s3::https://s3.ap-south-1.amazonaws.com/example-tf-modules/network.zip | A new object key per release | Air gapped or AWS only setups |

The `version` argument only works with registry sources. For Git, the `?ref=` part does the pinning, and the double slash `//network` picks a sub folder inside the repository. Here is a popular public module used for staging:

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "claims-staging"
  cidr = "10.50.0.0/16"

  azs             = ["ap-south-1a", "ap-south-1b"]
  private_subnets = ["10.50.1.0/24", "10.50.2.0/24"]
  public_subnets  = ["10.50.101.0/24", "10.50.102.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true
}
```

*A registry module: read its inputs on the registry page before using it, and always pin the version.*

> **Note**
> 
> A NAT gateway is billed per hour plus per GB processed, even in staging. single_nat_gateway = true keeps it to one instead of one per availability zone, which is a common saving outside production.

---

## 7. Aadhya's Migration, Step by Step

The scary part was not writing the module. It was moving 11 live environments into it without deleting a single VPC. If you just cut `aws_vpc.main` from the root and call a module, Terraform sees one resource gone and a new one wanted, and plans a destroy and create. The fix is a `moved` block, available since Terraform 1.1.

```hcl
moved {
  from = aws_vpc.main
  to   = module.network.aws_vpc.this
}

moved {
  from = aws_subnet.public
  to   = module.network.aws_subnet.public
}
```

*moved.tf: tells Terraform the same real objects now live at new addresses.*

```plaintext
  # aws_vpc.main has moved to module.network.aws_vpc.this
    resource "aws_vpc" "this" {
        id   = "vpc-0c3e5a7b9d1f24680"
        tags = {
            "Environment" = "prod"
            "Name"        = "claims-prod-vpc"
            "Team"        = "claims"
        }
        # (18 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

1. **Build the module** in `modules/network` with flow logs on and no SSH rule, and tag it `v1.0.0` in Git.
2. **Pick the smallest environment first:** claims dev, with two subnets.
3. **Replace the copied resources** with one module block and add `moved` blocks for each old address.
4. **Run terraform init, then terraform plan.** The goal is moves only and zero destroys. Any `destroy` line means an address or an input is wrong.
5. **Apply, then repeat** for the other ten environments, smallest to largest, prod last.
6. **Keep the moved blocks** for a release or two so any teammate with an old branch is safe, then remove them.

Six weeks later the auditor came back. The SSH and flow log findings were gone from all 11 environments, because they now came from one place. When the next team asked for an environment, Aadhya wrote one module block and the plan was reviewed and applied in about 20 minutes.

> 💡 **What changed**
> 
> The AWS resources did not change at all, the moved blocks made sure of it. What changed was ownership: one module, one version tag, one review. A fix made once now reaches every team on their next version bump.

---

## 8. Common Myths

**✅ Pros**

- Reality: every Terraform configuration is already a module, the root module.
- Reality: moving resources into a module is safe with moved blocks; nothing is recreated.
- Reality: a module is worth it when the same pattern is used at least twice or needs one owner.
- Reality: public modules are code you run in your account; read them and pin versions like any dependency.

**❌ Cons**

- Myth: modules are an advanced feature for big companies only.
- Myth: refactoring into modules always destroys and recreates resources.
- Myth: every single resource should be wrapped in its own module.
- Myth: registry modules are official and safe to use unpinned.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting init after adding a module | Plan fails with a Module not installed error | Run terraform init whenever source changes |
| No version on a registry module | A new major release changes inputs or resources on the next init | Pin with version = "~> 6.0" and upgrade on purpose |
| Reading a child resource directly | Unsupported attribute error in the root | Expose it with an output in the child |
| Provider blocks inside the child | count and for_each on the module stop working | Configure providers in the root only |
| Moving code into a module without moved blocks | Plan shows destroy and create for live resources | Add moved blocks and expect zero destroys |
| Wrapping one resource in a thin module | Extra layers with no reuse or rules added | Module a real pattern, not a single resource |

---

## 10. Interview Questions on This Topic

Modules are a favourite topic because they show whether you have worked on a real multi environment setup.

| Question | What a strong answer includes |
|---|---|
| What is the difference between a root and a child module? | Root is where you run commands; children are called with module blocks |
| How does a root module read a value from a child? | Only through the child's outputs, as module.name.output |
| How do you version modules? | version for registry sources, ?ref= tag for Git, semantic version tags |
| How do you move existing resources into a module safely? | moved blocks, then a plan with zero destroys |
| Should a reusable module have a provider block? | No, inherit from the root; provider blocks block count and for_each |

#### A weak answer and a strong one

> A module is a group of resources. We use modules to reuse code.

> A module is a folder with variables as inputs, resources inside and outputs as the only way out. The root module calls children with a module block, and I pin registry modules with version and Git modules with a ref tag. On my last project I moved eleven copied VPC setups into one network module using moved blocks, with zero resources recreated, and audit findings dropped to zero.

The strong answer covers inputs and outputs, versioning and the safe refactor, then backs it with a result.

---

## 11. Try This Today

You can practise modules on your laptop with the `hashicorp/local` provider, which writes files instead of cloud resources. No account and no cost.

```hcl
variable "team" {
  type = string
}

variable "env" {
  type = string
}

resource "local_file" "readme" {
  filename = "${path.root}/out/${var.team}-${var.env}.txt"
  content  = "Team ${var.team} runs in ${var.env}\n"
}

output "file_path" {
  value = local_file.readme.filename
}
```

*modules/greeting/main.tf: a tiny child module.*

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

module "dev" {
  source = "./modules/greeting"
  team   = "claims"
  env    = "dev"
}

module "prod" {
  source = "./modules/greeting"
  team   = "claims"
  env    = "prod"
}

output "files" {
  value = [module.dev.file_path, module.prod.file_path]
}
```

*main.tf in the root folder: the same module called twice.*

- **Run:** `terraform init` and look for the two `Initializing modules` lines, then `terraform plan`, which should end with *Plan: 2 to add*.
- **Apply:** run `terraform apply`, then `terraform state list` to see `module.dev.local_file.readme`.
- **Refactor:** rename the module block `dev` to `development`, add a `moved` block, and confirm the plan shows a move, not a replace.

---

## 12. Key Takeaways

- A module is a folder with variables in, resources inside and outputs out; the folder you run commands in is the root module.
- Call a child with a `module` block, run `terraform init`, and read its values as `module.name.output`.
- Pin registry modules with `version` and Git modules with `?ref=`.
- Keep provider blocks in the root so modules work with `count` and `for_each`.
- Use `moved` blocks to bring existing resources into a module with zero destroys.
- Next up is **State File**, which explains the file where Terraform remembers every resource, including all those `module.network` addresses.
