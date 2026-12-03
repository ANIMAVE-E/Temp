# Public Registry Modules

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-public-registry-modules

Yuvan was the only cloud engineer at a Chennai startup that delivered office lunches, about 6,000 tiffins a day across three cities. The team was moving from a single EC2 server to a proper production network in the Mumbai region, and Yuvan wrote the VPC in Terraform from scratch: three availability zones, public and private subnets, NAT, route tables. It took four days and about 380 lines.

Two weeks after launch, during the Saturday lunch rush, roughly one in three image uploads and payment callbacks started failing. Only tasks running in `ap-south-1c` were affected. After two hours and about 1,800 unhappy customers, Yuvan found it: one private subnet had no route table association, so it had no route to the NAT gateway and could not reach the internet. One missing resource in 380 lines.

In the postmortem, the CTO asked why the company was hand writing a VPC that thousands of teams had already built. Yuvan had heard of the public Terraform Registry but did not trust code from strangers. This lesson is about how Yuvan learned to use public modules properly: pick them carefully, read them, pin them and wrap them.

![Map of this topic. A black header node, Public Registry Modules, points to six parts. The core idea, tested code you can call. Reading an address, namespace, name and provider. How init fetches it, from the registry to GitHub. Choosing well, signals you can trust. Wrap, do not fork, with your defaults on top. And interview questions, what they really ask.](../images/terraform-public-registry-modules/1796031933173-752760459.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Public Registry Is

> 💡 **In one line**
> 
> The public Terraform Registry at registry.terraform.io is a free catalogue of providers and modules, where anyone can publish a module from a public GitHub repository and anyone can call it by a short address and a version.

A **public registry module** is ordinary Terraform code, usually a set of resources wired together for a common job such as a VPC, an EKS cluster or an S3 bucket. The registry adds three things on top of a plain Git repository: a short address, semantic versions taken from Git tags, and a documentation page listing inputs, outputs and dependencies.

The best known example is the `terraform-aws-modules` collection, an open source community project with modules for VPC, EKS, RDS, S3 and more. Its VPC module alone shows over 237 million downloads on the registry as of late 2026. Those are not HashiCorp products; they are community code under the Apache 2.0 licence, and you are responsible for what you run.

> A popular public module has been through more real production networks than any VPC code you will write this week. That is its value, and also why you still need to read it.

---

## 2. Reading a Registry Address

A registry source has three parts, with an optional hostname in front and an optional submodule path at the end.

| Part | Example | Meaning |
|---|---|---|
| Hostname (optional) | registry.terraform.io | Left out for the public registry; needed for private ones |
| Namespace | terraform-aws-modules | The publisher, usually a GitHub organisation or user |
| Name | vpc | What the module builds |
| Provider | aws | The main provider it targets |
| Submodule (optional) | //modules/vpc-endpoints | A folder inside the module repository |

So `terraform-aws-modules/vpc/aws` and `registry.terraform.io/terraform-aws-modules/vpc/aws` are the same module. The repository behind it must be named `terraform-<PROVIDER>-<NAME>`, here `terraform-aws-vpc`, and every release is a Git tag such as `v6.9.0`.

---

## 3. Calling a Registry Module

This is how Yuvan's 380 lines became one module call, plus a submodule for an S3 gateway endpoint so private subnets reach S3 without paying for NAT traffic.

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.28"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = "tiffinbox-prod"
  cidr = "10.40.0.0/16"

  azs             = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  private_subnets = ["10.40.1.0/24", "10.40.2.0/24", "10.40.3.0/24"]
  public_subnets  = ["10.40.101.0/24", "10.40.102.0/24", "10.40.103.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    environment = "prod"
    team        = "platform"
  }
}

module "endpoints" {
  source  = "terraform-aws-modules/vpc/aws//modules/vpc-endpoints"
  version = "6.9.0"

  vpc_id = module.vpc.vpc_id

  endpoints = {
    s3 = {
      service         = "s3"
      service_type    = "Gateway"
      route_table_ids = module.vpc.private_route_table_ids
    }
  }
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}
```

*envs/prod/main.tf: the public VPC module and one of its submodules, both pinned to the same exact version.*

- **version = "6.9.0":** an exact pin. Production upgrades go through a pull request and a reviewed plan, as in the Module Versioning topic.
- **azs and subnets:** three zones and matching lists of private and public CIDRs. The module creates the subnets, route tables and every association, which is exactly the part Yuvan missed.
- **single_nat_gateway = true:** one NAT gateway for all private subnets. It is cheaper but is a single point of failure; `one_nat_gateway_per_az = true` is the highly available option.
- **//modules/vpc-endpoints:** a submodule in the same repository, called with the same version.
- **module.vpc.private_route_table_ids:** outputs from one module feed inputs of another, so the two stay wired together.

The module's `versions.tf` asks for `hashicorp/aws >= 6.28`, so the root module's provider constraint must allow that. If you set an older provider version, init fails before anything runs.

---

## 4. How terraform init Fetches It

The registry does not store the code. It stores versions and a pointer to the code, and Terraform follows the pointer.

![How terraform init installs a public registry module, in two rows. First row: the module block with source and version, then the registry API lists all versions, then Terraform picks 6.9.0, the newest version that matches, highlighted in yellow. Second row: the registry answers with an X-Terraform-Get header holding a Git URL and commit, then git clone fetches the code from GitHub, and the local copy in .terraform/modules is used, shown in black.](../images/terraform-public-registry-modules/1796031934675-993554200.png)

*The registry hands out a Git address pinned to a commit. The code itself comes from GitHub.*

```bash
curl -sI https://registry.terraform.io/v1/modules/terraform-aws-modules/vpc/aws/6.9.0/download | grep -i x-terraform-get
```

*Ask the registry where version 6.9.0 lives. No login is needed for public modules.*

```plaintext
x-terraform-get: git::https://github.com/terraform-aws-modules/terraform-aws-vpc?ref=de96717ffa9ef9315ea14687055c0d53f85db5c6
```

Running `terraform init` on the configuration above prints the following. This came from a laptop in late 2026; your provider version will differ.

```plaintext
Initializing the backend...
Initializing modules...
Downloading registry.terraform.io/terraform-aws-modules/vpc/aws 6.9.0 for endpoints...
- endpoints in .terraform/modules/endpoints/modules/vpc-endpoints
Downloading registry.terraform.io/terraform-aws-modules/vpc/aws 6.9.0 for vpc...
- vpc in .terraform/modules/vpc

Initializing provider plugins...
- Finding hashicorp/aws versions matching ">= 6.28.0, ~> 6.28"...
- Installing hashicorp/aws v6.74.0...
- Installed hashicorp/aws v6.74.0 (signed by HashiCorp)

Terraform has been successfully initialized!
```

Notice the provider line: Terraform combined the root constraint `~> 6.28` with the module's `>= 6.28` and picked the newest provider that satisfies both.

---

## 5. Choosing a Module You Can Trust

Anyone with a GitHub account can publish to the public registry. Popular does not mean safe, and new does not mean bad. Yuvan used this checklist before adopting anything.

| Signal | Where to look | Red flag |
|---|---|---|
| Publisher | Namespace and source repository | A personal account with no other modules or history |
| Maintenance | Release dates and CHANGELOG.md | No release for years while the provider moved on |
| Issues and pull requests | GitHub repository | Many open bugs with no replies |
| Provider requirements | versions.tf and the registry page | Pinned to an old provider major you cannot use |
| Examples | The examples/ folder | No examples, so you are the first real user |
| Licence | LICENSE file | No licence, or one your company cannot accept |
| What it runs | The .tf files themselves | Provisioners, local-exec or external data sources |

You can read the basic facts straight from the registry API:

```bash
curl -s https://registry.terraform.io/v1/modules/terraform-aws-modules/vpc/aws | jq '{version, published_at, downloads, source}'
```

```plaintext
{
  "version": "6.9.0",
  "published_at": "2026-11-25T14:53:24.924151Z",
  "downloads": 237190758,
  "source": "https://github.com/terraform-aws-modules/terraform-aws-vpc"
}
```

---

## 6. Read the Code Before You Trust It

After `terraform init`, the exact code you will run sits in `.terraform/modules`. Read it there, because that is what will touch your account.

```bash
ls .terraform/modules/vpc
grep -rnE 'provisioner|local-exec|data "external"|data "http"' .terraform/modules/ || echo "nothing found"
```

*List what came down, then look for code that runs commands or calls out to the network during plan or apply.*

```plaintext
CHANGELOG.md  LICENSE  README.md  docs  examples  main.tf  modules  outputs.tf  variables.tf  versions.tf  vpc-flow-logs.tf  wrappers
nothing found
```

- **provisioner and local-exec:** run commands on the machine doing the apply, which in CI may hold cloud credentials.
- **external and http data sources:** can run programs or call URLs during `terraform plan`, before anyone approves anything.
- **Size:** this VPC module has over 200 input variables. Read the ones you set, and check the defaults of the ones you do not.

> **Note**
> 
> Treat a public module like any third party dependency in your application. You would not add an npm package with ten downloads to a payment service without reading it. The same rule applies here, with higher stakes, because Terraform runs with cloud admin rights.

---

## 7. Wrap, Do Not Fork

A public module is built for everyone, so its defaults are generic. Copying it into your repository and editing it, a fork, means you stop getting fixes. The better pattern is a thin **wrapper module** that calls the public module with your company's rules.

```hcl
variable "name" {
  description = "Name prefix for the VPC and its subnets."
  type        = string
}

variable "cidr" {
  description = "A /16 range for the VPC."
  type        = string
}

variable "environment" {
  description = "dev, staging or prod."
  type        = string
}

data "aws_availability_zones" "available" {
  state = "available"
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.name
  cidr = var.cidr
  azs  = slice(data.aws_availability_zones.available.names, 0, 3)

  private_subnets = [for i in range(3) : cidrsubnet(var.cidr, 8, i + 1)]
  public_subnets  = [for i in range(3) : cidrsubnet(var.cidr, 8, i + 101)]

  enable_nat_gateway     = true
  single_nat_gateway     = var.environment != "prod"
  one_nat_gateway_per_az = var.environment == "prod"

  tags = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnets
}
```

*modules/network/main.tf: a company wrapper that hides 200 inputs behind three.*

- **Three inputs instead of 200:** teams only choose a name, a CIDR and an environment.
- **Zones from a data source:** `aws_availability_zones` takes the first three zones in whatever region the caller's provider uses, so nothing is hard coded.
- **cidrsubnet:** carves /24 subnets from the /16. For `10.40.0.0/16`, private subnets become 10.40.1.0/24 to 10.40.3.0/24 and public ones 10.40.101.0/24 to 10.40.103.0/24.
- **NAT by environment:** one shared NAT gateway in dev and staging to save money, one per zone in prod for availability.

When the public module ships a fix, the wrapper bumps one version line, releases its own new version, and every team gets the fix through the normal upgrade flow.

---

## 8. Yuvan's Network, Done Properly

![Checklist for adopting a public module, in two rows. First row: who publishes it, looking at the org, repository and licence, then is it still maintained, looking at releases and issues, then read the code to make sure there are no surprises inside, highlighted in yellow. Second row: pin an exact version and upgrade by pull request, then wrap it with company defaults, highlighted in yellow, and finally it is ready for prod as known, tested code, shown in black.](../images/terraform-public-registry-modules/1796031935522-667317697.png)

*Each step is cheap. Skipping them is how a stranger's code ends up running with your admin credentials.*

1. **Pick the module:** `terraform-aws-modules/vpc/aws`, after checking its publisher, recent releases, licence and examples.
2. **Read it:** `terraform init`, then a look through `.terraform/modules/vpc` and the grep for provisioners and external calls.
3. **Wrap it:** the `modules/network` wrapper with three inputs and NAT per zone in prod.
4. **Build alongside:** a new VPC next to the old one, with the hand written code kept only until the move finished.
5. **Prove it:** `terraform plan` showed every private subnet with its own route table association and route to a NAT gateway.
6. **Move traffic:** services were redeployed into the new subnets zone by zone over one week, and the old VPC was destroyed.

> 💡 **What changed**
> 
> Yuvan stopped measuring progress by lines written. The new network had about 40 lines of company code on top of a module that thousands of teams run every day. Yuvan's job moved from writing route tables to choosing, reading and pinning code, which is what a senior engineer does with any dependency.

The next Saturday rush went through without a single failed upload. A month later the module team shipped a fix for a flow log edge case; Yuvan read the CHANGELOG, bumped the version in the wrapper, and the plan showed exactly the expected change.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: anyone can publish, so you judge the publisher and the code, not the listing.
- Reality: popular modules are often better tested than code written in a hurry for one project.
- Reality: an exact pin and a reviewed upgrade keep you in control of every change.
- Reality: a thin wrapper keeps upstream fixes and adds your rules on top.

**❌ Cons**

- Myth: if it is on the registry, HashiCorp has reviewed it.
- Myth: real engineers write every resource themselves.
- Myth: using someone else's module means losing control of your infrastructure.
- Myth: to change one default you have to fork the module.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No version on a public module | A new major version arrives on the next fresh init | Pin an exact version and upgrade by pull request |
| Choosing by search rank alone | You adopt an abandoned or unsafe module | Check publisher, releases, issues and licence |
| Never reading .terraform/modules | Provisioners or external calls run with your credentials | Read and grep the downloaded code |
| Forking to change a default | You lose every upstream fix | Wrap the module and set inputs |
| Root provider pinned too old | init fails on the module's minimum provider version | Check versions.tf and align your constraint |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a registry source address contain? | Optional hostname, namespace, name, provider, optional //submodule |
| How does init download a registry module? | Registry API picks the version, X-Terraform-Get points to Git, code lands in .terraform/modules |
| How do you decide whether to trust a public module? | Publisher, maintenance, issues, licence, provider requirements, reading the code |
| Fork or wrap? | Wrap with company defaults so upstream fixes still arrive |
| Why can a public module be risky in CI? | Provisioners and external data sources run with the pipeline's cloud credentials |

#### A weak answer and a strong one

> I search the registry, pick the module with the most downloads and use the latest version.

> I check who publishes it, how recently it was released, open issues, the licence and its provider requirements, then read the downloaded code for provisioners or external calls. I pin an exact version and wrap it in a small company module with our defaults. We replaced a hand written VPC that had a missing route table association with the community VPC module this way.

The strong answer treats the module as a dependency with a review process, and shows the candidate knows what the module actually saves you from.

---

## 11. Try This Today

This is free and needs no AWS account, because you stop before `terraform plan`.

- **Step 1:** open the `terraform-aws-modules/vpc/aws` page on registry.terraform.io and note the latest version, its required inputs and its outputs.
- **Step 2:** copy the VPC module block from this lesson into an empty folder, then run `terraform init -backend=false` and `terraform validate`.
- **Step 3:** run `terraform modules`, list `.terraform/modules/vpc` and run the grep for provisioners and external data sources.
- **Step 4:** open `examples/simple` inside the downloaded module and compare it with your own call.

---

## 12. Key Takeaways

- The public registry gives modules a short address, semantic versions and a docs page; the code itself lives on GitHub.
- An address is namespace/name/provider, with an optional hostname and //submodule.
- Anyone can publish, so check the publisher, maintenance, licence and code before adopting a module.
- Pin exact versions in production and read what lands in .terraform/modules.
- Wrap public modules with company defaults instead of forking them.
- Next up is **Private Modules (Concept)**, which covers how companies share their own modules internally with private Git repositories and private registries.
