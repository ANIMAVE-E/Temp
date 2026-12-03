# Module Structure

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-structure

Charvi was the newest platform engineer at a freight logistics startup in Pune. The company ran its trucking app on AWS, and all the networking lived in one Terraform module called `modules/network`. That module was a single `main.tf` file of 1,140 lines. Variables sat between resources, outputs were scattered at the bottom, and somewhere in the middle there was a `provider "aws"` block with `region = "ap-south-1"` typed in by hand.

The cost of that mess showed up slowly. A developer who joined in March needed three full days just to work out which values the module expected. Then the CTO asked for a disaster recovery copy of the network in Singapore. Charvi called the module a second time with Singapore settings, ran apply, and everything looked fine. Nine days later the AWS bill showed a second VPC and a NAT gateway sitting idle in Mumbai, about ₹1,100 wasted, and no network at all in Singapore. The hard coded provider inside the module had quietly ignored the region the caller wanted.

Nothing in Terraform was broken. The module simply had no structure. This lesson covers the layout that fixes that: which files a module has, what goes in each one, what must never go inside a child module, and how Terraform actually reads the folder.

![Map of this topic. A black header node, Module Structure, points to six parts. The standard files, main, variables and outputs. What stays out, providers, backend and tfvars. Docs and examples, the README and examples folder. Charvi's refactor, from one file to a clean module. How Terraform reads it, every .tf file in one folder. And interview questions, what they really ask.](../images/terraform-module-structure/1796031050427-127469121.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Module Structure Actually Means

> 💡 **In one line**
> 
> Module structure is the standard way of laying out a Terraform module folder, with inputs in variables.tf, resources in main.tf, results in outputs.tf, version limits in versions.tf and a README, so anyone can understand and safely call the module without reading every resource.

A module in Terraform is just a folder of `.tf` files. Terraform does not care how you name those files. You could put everything in `everything.tf` and it would work. The structure is a convention, and HashiCorp documents it as the **standard module structure**. Public registry modules, company internal modules and most open source code follow it.

The reason is simple. A module is a contract between the person who writes it and every person who calls it. The caller needs three answers fast: what can I pass in, what do I get back, and which versions does it need. A standard layout puts each answer in a predictable file.

> A good module tells you how to use it before you open main.tf.

---

## 2. The Standard Files and What Goes in Each

![Anatomy of a module folder. A black node, modules/network, one folder, sits at the top. Below it a row of three files: variables.tf in yellow for inputs, flows into main.tf in white for resources, which flows into outputs.tf in yellow for results. Below that row are three supporting parts: versions.tf for version limits, README.md for how to use it, and in grey, the examples and tests folders for usage and checks.](../images/terraform-module-structure/1796031051663-976880938.png)

*Inputs go in, resources do the work, outputs come out. Everything else documents or protects that contract.*

| File or folder | What it holds | Rule of thumb |
|---|---|---|
| main.tf | Resources, data sources, locals, calls to nested modules | The work happens here; split into network.tf or iam.tf only when it grows large |
| variables.tf | Every variable block with type and description | If a caller can set it, it lives here |
| outputs.tf | Every output block with description | If a caller can read it, it lives here |
| versions.tf | terraform block with required_version and required_providers | Use minimum versions like >= 5.0, not exact pins |
| README.md | Purpose, a usage snippet, inputs and outputs | Expected by the public registry and shown on the module page |
| examples/ | Small root configurations that call the module | Each example is its own folder you can init and plan |
| tests/ | *.tftest.hcl files for terraform test | Run by terraform test, never by plan or apply |
| modules/ | Nested submodules used by this module | A nested module without a README is treated as internal |

---

## 3. Writing the Core Files

Here is Charvi's network module after the cleanup. First the version limits. A child module states the minimum it needs and leaves exact pinning to the root module that calls it.

```hcl
terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}
```

*modules/network/versions.tf. A requirement, not a provider configuration. There is no region here.*

Next the inputs. Every variable has a type and a description, and only values that truly differ per caller are required.

```hcl
variable "name" {
  description = "Prefix for every resource name, for example shipfast-prod"
  type        = string
}

variable "cidr_block" {
  description = "IPv4 CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones, one private subnet in each"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR for each private subnet, same order as azs"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "tags" {
  description = "Extra tags added to every resource"
  type        = map(string)
  default     = {}
}
```

*modules/network/variables.tf*

Then the resources. Naming the main resource `this` is a common convention when a module creates one of something.

```hcl
locals {
  common_tags = merge(var.tags, { Module = "network" })
}

resource "aws_vpc" "this" {
  cidr_block           = var.cidr_block
  enable_dns_hostnames = true
  tags                 = merge(local.common_tags, { Name = var.name })
}

resource "aws_subnet" "private" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]
  tags              = merge(local.common_tags, { Name = "${var.name}-private-${count.index + 1}" })
}
```

*modules/network/main.tf*

Finally the outputs, the only values a caller can see from outside.

```hcl
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, same order as azs"
  value       = aws_subnet.private[*].id
}
```

*modules/network/outputs.tf*

---

## 4. README, Examples and Tests

The three core files make the module work. The supporting files make it usable by other people.

#### README.md

A short README answers what the module creates, shows one usage block and lists inputs and outputs. Many teams generate the inputs and outputs tables with the open source `terraform-docs` tool so they never go stale. It writes between two marker comments, `BEGIN_TF_DOCS` and `END_TF_DOCS`, that you place in the README once.

```bash
terraform-docs markdown table --output-file README.md --output-mode inject .
```

*Run inside the module folder. Inject mode replaces only the section between the markers.*

#### examples/

Each example is a tiny root module that calls the module with `source = "../.."`. It doubles as living documentation and as something CI can run `terraform validate` against.

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "network" {
  source = "../.."

  name = "example"
  azs  = ["ap-south-1a", "ap-south-1b"]
}

output "vpc_id" {
  value = module.network.vpc_id
}
```

*modules/network/examples/basic/main.tf. A provider block is fine here because an example is a root module.*

#### tests/

Since Terraform 1.6, `terraform test` runs `.tftest.hcl` files from the `tests` folder. With `mock_provider` (Terraform 1.7 and later) a plan based test needs no AWS credentials at all.

```hcl
mock_provider "aws" {}

variables {
  name = "test"
  azs  = ["ap-south-1a", "ap-south-1b"]
}

run "creates_two_private_subnets" {
  command = plan

  assert {
    condition     = length(aws_subnet.private) == 2
    error_message = "Expected one private subnet per default CIDR."
  }
}
```

*modules/network/tests/defaults.tftest.hcl*

```bash
cd modules/network
terraform init -backend=false
terraform test
```

```plaintext
tests/defaults.tftest.hcl... in progress
  run "creates_two_private_subnets"... pass
tests/defaults.tftest.hcl... tearing down
tests/defaults.tftest.hcl... pass

Success! 1 passed, 0 failed.
```

That is the output on a laptop with Terraform 1.x installed. No cloud account is touched because the mock provider fakes every AWS response.

---

## 5. How Terraform Reads a Module Folder

The loading rules explain why the layout is only a convention.

![How a module is loaded, in two rows. First row: a module block with a source path, then terraform init, which writes modules.json, then in yellow, load the folder, every .tf file. Second row: in yellow, one config, with subfolders ignored, then in black, terraform plan, showing addresses under module.network.](../images/terraform-module-structure/1796031053107-989023703.png)

*Terraform merges every .tf file in the folder into one configuration. File names never change behaviour.*

- **Every file in the folder:** Terraform loads all `.tf` and `.tf.json` files in the module directory and treats them as one configuration. The order of files does not matter.
- **Not subfolders:** files inside `examples/`, `tests/` or `modules/` are not part of this module. Nested modules load only when a `module` block calls them.
- **Local paths are not copied:** for a source starting with `./` or `../`, init reads the folder in place and records it in `.terraform/modules/modules.json`. Registry and Git sources are downloaded into `.terraform/modules/`.

Here is init in Charvi's `envs/prod` folder, which calls the module twice. Output is from Terraform on macOS; your version numbers will differ.

```bash
cd envs/prod
terraform init
cat .terraform/modules/modules.json
```

```plaintext
Initializing the backend...
Initializing modules...
- network in ../../modules/network
- network_dr in ../../modules/network
Initializing provider plugins...
- Finding hashicorp/aws versions matching ">= 5.0.0, ~> 6.0"...
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)

Terraform has been successfully initialized!

{"Modules":[{"Key":"","Source":"","Dir":"."},{"Key":"network","Source":"../../modules/network","Dir":"../../modules/network"},{"Key":"network_dr","Source":"../../modules/network","Dir":"../../modules/network"}]}
```

The version constraint line combines the module's `>= 5.0` with the root's `~> 6.0`. Terraform picks one provider version that satisfies every module in the tree, which is exactly why child modules should state a minimum instead of an exact pin.

---

## 6. What Stays Out of a Child Module

A child module is meant to be called. Some things belong only to the root module, the folder where you run `terraform apply`.

| Item | Belongs in | Why not in the child module |
|---|---|---|
| provider block with region or credentials | Root module | The caller cannot override it, and modules with their own provider blocks cannot use count, for_each or depends_on |
| backend block | Root module | Terraform ignores it in a child module; state belongs to the root |
| terraform.tfvars | Root module | Only the root reads tfvars files; inside a module it is silently ignored |
| .terraform.lock.hcl | Root module | The lock file records provider versions for the whole run |
| .terraform/ and *.tfstate | Nowhere in Git | Local cache and state, add them to .gitignore |

This was the bug in Charvi's story. The old module had `provider "aws" { region = "ap-south-1" }` inside it, so every call used Mumbai. With the provider block removed, the root module decides the region and passes a provider in:

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "singapore"
  region = "ap-southeast-1"
}

module "network" {
  source = "../../modules/network"

  name = "shipfast-prod"
  azs  = ["ap-south-1a", "ap-south-1b"]
}

module "network_dr" {
  source = "../../modules/network"
  providers = {
    aws = aws.singapore
  }

  name       = "shipfast-dr"
  cidr_block = "10.20.0.0/16"
  azs        = ["ap-southeast-1a", "ap-southeast-1b"]

  private_subnet_cidrs = ["10.20.1.0/24", "10.20.2.0/24"]
}
```

*envs/prod/main.tf. The providers map hands the Singapore configuration to the second call.*

> 💡 **Why the layout prevents bugs**
> 
> When providers, backends and tfvars live only in the root, a module cannot surprise its caller. Every decision about where and how resources are created is visible in the one folder where apply runs. Structure is not tidiness for its own sake; it is how a module stays predictable.

---

## 7. Charvi's Refactor, Step by Step

Charvi restructured the module in one afternoon without touching a single real resource.

1. **Create the files:** `versions.tf`, `variables.tf`, `outputs.tf` and `README.md` next to the old `main.tf`.
2. **Move blocks, do not rename them:** cut every `variable` block into variables.tf and every `output` block into outputs.tf. Resource names stay exactly the same.
3. **Delete the provider block** from the module and add `required_providers` in versions.tf instead.
4. **Add an example and a test** under `examples/basic` and `tests/`.
5. **Format and validate:** `terraform fmt -recursive` then `terraform validate` in the root.
6. **Plan prod:** the Mumbai network must show no changes. Moving a block between files never changes its address.

```bash
terraform fmt -recursive
terraform validate
terraform plan
```

*Run in envs/prod before the Singapore call is added.*

```plaintext
Success! The configuration is valid.

module.network.aws_vpc.this: Refreshing state... [id=vpc-0a3f9c27e41b6d580]
module.network.aws_subnet.private[0]: Refreshing state... [id=subnet-04d1e8a2b7c93f615]
module.network.aws_subnet.private[1]: Refreshing state... [id=subnet-0b62f5c9d0e7a1834]

No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration and
found no differences, so no changes are needed.
```

Those IDs are from Charvi's prod account; yours will differ. Only after this clean plan did Charvi add the `network_dr` block from section 6. The next plan showed one VPC and two subnets to add under `module.network_dr` in Singapore. Charvi applied it, and deleted the stray Mumbai VPC and NAT gateway by hand. The new developer that month read the README and called the module correctly within an hour.

---

## 8. Common Myths

**✅ Pros**

- Reality: the layout is a convention; Terraform merges every .tf file, so it is for humans and tools.
- Reality: even a one resource module benefits, because every module in the repo then looks the same.
- Reality: child modules declare required_providers and receive provider configurations from the caller.
- Reality: splitting a file changes no addresses, so plan shows no changes.

**❌ Cons**

- Myth: Terraform needs files named main.tf and variables.tf to work.
- Myth: small modules do not need structure.
- Myth: every module should configure its own provider and region.
- Myth: reorganising files will recreate resources.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Provider block with region inside a child module | Caller cannot change region; count and for_each stop working on the module | Declare required_providers only and pass providers from the root |
| Exact version pin like = 5.31.0 in a module | Two modules with different pins cannot be used together | Use a minimum such as >= 5.0 in modules; pin in the root |
| terraform.tfvars inside the module folder | Values are silently ignored when the module is called | Set inputs in the module block of the root |
| Expecting files in subfolders to load | Resources in modules/network/extra/ never appear in plan | Keep module files in one folder or call nested modules explicitly |
| No descriptions on variables and outputs | Callers must read main.tf to guess meanings | Write a description on every variable and output |

---

## 10. Interview Questions on This Topic

Module structure questions often come right after "what is a module" and quickly test whether you have written real ones.

| Question | What a strong answer includes |
|---|---|
| What files does a standard module have? | main.tf, variables.tf, outputs.tf, versions.tf, README, plus optional examples, tests and nested modules |
| Does Terraform require those file names? | No, it loads every .tf file in the folder; names are a convention |
| Should a child module have a provider block? | No region or credentials; only required_providers, with configs passed from the root |
| Where do version pins go? | Minimums in modules, tight constraints and the lock file in the root |
| How do you test a module? | examples for validate, terraform test with .tftest.hcl, mock_provider for credential free plans |

#### A weak answer and a strong one

> A module has main.tf, variables.tf and outputs.tf because Terraform needs those files.

> Terraform loads every .tf file in a module folder as one config, so the layout is a convention: inputs in variables.tf, resources in main.tf, outputs in outputs.tf, minimum versions in versions.tf, and a README. Provider configuration, backend and tfvars stay in the root. I once found a hard coded provider region in a shared module that sent a DR network to the wrong region; removing it and passing providers from the root fixed it, and plan confirmed no changes to prod.

The strong answer corrects the file name myth and ends with a real bug the candidate fixed.

---

## 11. Try This Today

This takes about 30 minutes and needs no cloud account, only Terraform installed locally.

- **Build the folder:** create `modules/network` with the four core files from section 3 and a `tests/defaults.tftest.hcl`.
- **Run the test:** `terraform init -backend=false` then `terraform test` inside the module. The mock provider means no AWS credentials are used.
- **Break it on purpose:** add a file `modules/network/extra/more.tf` with a resource and see that `terraform validate` and the test ignore it.
- **Rename a file:** rename `main.tf` to `network.tf` and run the test again. It still passes, which proves file names are only a convention.

---

## 12. Key Takeaways

- A module is one folder; Terraform merges every .tf file in it and ignores subfolders.
- variables.tf holds inputs, main.tf holds resources, outputs.tf holds results and versions.tf holds minimum versions.
- README, examples and tests make a module usable and safe to change.
- Provider configurations, backend blocks, tfvars and the lock file belong only in the root module.
- Moving blocks between files never changes resource addresses, so a clean refactor plans with no changes.
- Next up is **Module Inputs**, which shows how to design the variables a module accepts, with types, defaults, optional attributes and validation.
