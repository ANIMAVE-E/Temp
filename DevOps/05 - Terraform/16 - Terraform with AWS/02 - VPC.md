# VPC

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-vpc

Aarav joined a logistics startup in Hyderabad as its second platform engineer. The company tracked about 9,000 delivery bikes in real time, and everything ran in AWS Mumbai across three accounts: production, staging and a new analytics account. Every VPC had been created by hand in the console over two years, and every one of them used the same range, `10.0.0.0/16`, because that was the value the console wizard suggested.

The trouble started when the data team asked for a private link between production and analytics, so their Spark jobs could read from a replica database without going over the internet. VPC peering refused to connect two VPCs with overlapping ranges. The only fix was to build a new analytics VPC with a different range and move 23 EC2 instances, two RDS databases and a Redshift cluster into it. That migration took Aarav eleven working days and one weekend, and a NAT gateway left running in the old VPC added about ₹4,000 to the bill before anyone noticed. Aarav decided that no VPC would ever again be created by clicking, and that every range would be planned in code first.

![Map of this topic. A black header node, VPC with Terraform, points to a dashed group of six parts. What a VPC is, your private AWS network. Gateway and routes, the way out to the internet. Planning the CIDR, pick ranges that never clash. Variables and outputs, one module for many environments. Your first aws_vpc, with DNS, tags and plan output. And interview questions, what they really ask.](../images/terraform-vpc/1796031427962-919231840.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VPC Actually Is

> 💡 **In one line**
> 
> A VPC (Virtual Private Cloud) is your own isolated network inside one AWS region, defined by a private IP range, and every subnet, route table, security group and server you launch lives inside it.

When you create a VPC you choose an IPv4 address range in CIDR notation, such as `10.20.0.0/16`. AWS reserves that range for you in that region, and nothing outside the VPC can reach anything inside it unless you add a path such as an internet gateway, a peering connection, a Transit Gateway or a VPN.

A VPC belongs to one region but spans all the Availability Zones in that region. The subnets you carve out of it are tied to a single zone each, which is the next topic. The VPC itself costs nothing. You pay for what you put inside it: NAT gateways, public IPv4 addresses, load balancers and servers.

Every AWS account also gets a **default VPC** in each region with the range `172.31.0.0/16` and public subnets in every zone. It is handy for a quick test, but in real companies it is usually left unused, because everything in it is public by default and every account has the same range.

---

## 2. Planning the CIDR Block Before Writing Code

Aarav's whole migration came from one unplanned number. The range you choose cannot be changed later. You can add secondary ranges, but the primary one is fixed, and in Terraform changing `cidr_block` on `aws_vpc` destroys and recreates the VPC along with everything inside it.

| Private range (RFC 1918) | Size | Typical use |
|---|---|---|
| 10.0.0.0/8 | About 16.7 million addresses | Most company VPCs, split into one /16 per VPC |
| 172.16.0.0/12 | About 1 million addresses | Sometimes used by office networks and Docker |
| 192.168.0.0/16 | 65,536 addresses | Home routers and small offices, avoid for VPCs |

AWS allows a VPC range between `/16` (65,536 addresses) and `/28` (16 addresses). A simple plan that works for most teams is one `/16` per VPC from the `10.0.0.0/8` block, written in a shared document or in an IPAM pool, so production, staging, analytics and the office VPN never overlap.

| VPC | Region | CIDR | Notes |
|---|---|---|---|
| prod | ap-south-1 (Mumbai) | 10.20.0.0/16 | Main production workloads |
| staging | ap-south-1 (Mumbai) | 10.30.0.0/16 | Same layout as prod |
| analytics | ap-south-1 (Mumbai) | 10.40.0.0/16 | Peers with prod |
| dr | ap-south-2 (Hyderabad) | 10.50.0.0/16 | Disaster recovery copy |
| office VPN | On premises | 10.100.0.0/16 | Reserved so it never clashes |

---

## 3. Your First VPC in Terraform

Here is the smallest useful VPC. It goes in `main.tf` next to the provider block you met in the previous topic.

```hcl
terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "prod-vpc"
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

*A VPC with DNS turned on and clear tags. The provider is pinned to the 6.x series.*

- **cidr_block:** the primary IPv4 range. Changing it later forces a new VPC.
- **enable_dns_support:** lets instances use the Amazon DNS resolver. It is true by default.
- **enable_dns_hostnames:** gives instances DNS names. It is false by default for new VPCs, and services such as private hosted zones and interface VPC endpoints need it true.
- **instance_tenancy:** not set here, so it stays `default` (shared hardware). Setting `dedicated` costs much more.
- **tags:** the `Name` tag is what the console shows. Tags also drive cost reports.

Run `terraform init` and then `terraform plan`. With Terraform 1.x and the AWS provider 6.x the plan looks like this, trimmed to the important lines:

```plaintext
Terraform will perform the following actions:

  # aws_vpc.main will be created
  + resource "aws_vpc" "main" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.20.0.0/16"
      + default_security_group_id            = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + main_route_table_id                  = (known after apply)
      + tags                                 = {
          + "Environment" = "prod"
          + "ManagedBy"   = "terraform"
          + "Name"        = "prod-vpc"
        }
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

Notice `main_route_table_id` and `default_security_group_id`. AWS creates these for you along with the VPC, and the next section deals with them.

---

## 4. What Comes With a VPC, and the Way Out

A new VPC is an empty, closed box. AWS quietly adds three things to it: a **main route table** that only knows the local route, a **default network ACL** that allows all traffic, and a **default security group** that allows traffic from itself and all outbound traffic. Nothing can reach the internet until you add an internet gateway and a route to it.

![Path into a VPC in two rows. Top row: a black node, Internet, users and AWS APIs, points to a white node, Internet gateway, attached to the VPC, which points to a yellow node, Route table, sending 0.0.0.0/0 to the gateway. The route table points down to the second row: a white node, Subnets, slices of 10.20.0.0/16, which points to a white node, Security groups, a firewall per resource. Below them is a grey node, Created by AWS, the main route table, network ACL and default security group that come with every VPC.](../images/terraform-vpc/1796031429186-61446721.png)

*The VPC holds everything. The internet gateway and a route are what open a door to the outside.*

```hcl
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "prod-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "prod-public-rt"
  }
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "prod-default-do-not-use"
  }
}
```

*An internet gateway, a public route table, and the default security group taken over with no rules.*

The `aws_default_security_group` resource is special. Terraform does not create a new group; it adopts the one AWS made and removes every rule because none are listed. Anything accidentally launched with the default group now gets no traffic at all, which is what security scanners such as AWS Security Hub recommend.

Terraform reads the references such as `aws_vpc.main.id` and builds the order for you. Nobody writes `depends_on` here.

![Creation order Terraform works out from references. Top row: a yellow node, aws_vpc.main, created first, then a white node, aws_internet_gateway, which needs vpc_id, then a white node, aws_route_table, which needs vpc_id and the gateway. Second row: a white node, aws_default_security_group, rules stripped, then a black node, Outputs, vpc_id for the next stack.](../images/terraform-vpc/1796031430298-264343578.png)

*References decide the order. The VPC comes first because everything else points at its id.*

---

## 5. Variables, Validation and Outputs

Aarav needed the same VPC for prod, staging and analytics with different ranges. Hardcoding values means three copies of the file. Variables fix that, and a validation block stops a wrong range before any API call is made.

```hcl
variable "environment" {
  type        = string
  description = "prod, staging or analytics"
}

variable "vpc_cidr" {
  type        = string
  description = "Primary IPv4 range for the VPC"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && tonumber(split("/", var.vpc_cidr)[1]) <= 20
    error_message = "vpc_cidr must be a valid IPv4 CIDR of /20 or larger, for example 10.20.0.0/16."
  }
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "vpc_cidr" {
  value = aws_vpc.main.cidr_block
}

output "public_route_table_id" {
  value = aws_route_table.public.id
}
```

*variables.tf and outputs.tf. In main.tf the VPC now uses var.vpc_cidr and var.environment.*

```hcl
environment = "staging"
vpc_cidr    = "10.30.0.0/16"
```

*staging.tfvars, used with terraform apply -var-file=staging.tfvars*

After `terraform apply -var-file=staging.tfvars` finishes, `terraform output` prints values like these; your ids will differ:

```plaintext
public_route_table_id = "rtb-0c41e7a9d2f3b8e15"
vpc_cidr = "10.30.0.0/16"
vpc_id = "vpc-0a7f3c91e5b2d4806"
```

Other stacks, such as the subnet, database or EKS code, read these outputs through remote state or data sources instead of copying ids by hand.

> **Note**
> 
> Keep each environment in its own state file, either with separate folders or separate backends. A single state holding prod and staging means one bad apply can touch both.

---

## 6. Raw Resources or the Community VPC Module

Many teams use the popular `terraform-aws-modules/vpc/aws` module from the public registry instead of writing every resource. Both approaches are valid.

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "prod"
  cidr = "10.20.0.0/16"

  azs             = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  public_subnets  = ["10.20.0.0/24", "10.20.1.0/24", "10.20.2.0/24"]
  private_subnets = ["10.20.16.0/20", "10.20.32.0/20", "10.20.48.0/20"]

  enable_nat_gateway = true
  single_nat_gateway = true
}
```

*The community module builds the VPC, subnets, gateways and routes from a few inputs.*

|  | Your own aws_vpc resources | Community VPC module |
|---|---|---|
| Learning value | High, you see every piece | Low, much is hidden |
| Lines of code | 100 to 200 for a full network | About 20 |
| Control | Full, nothing extra is created | Many inputs, defaults to learn |
| Upgrades | You own every change | Read release notes before bumping major versions |
| Best for | Learning, unusual layouts, strict reviews | Standard layouts, small teams moving fast |

Learn the raw resources first, as this module does. Then the module stops being magic and you can read its plan with confidence.

---

## 7. Aarav's Network, Rebuilt Properly

Here is how Aarav set up the three accounts once the migration was over. The whole thing now takes about four minutes per environment.

1. **Write the range plan:** prod `10.20.0.0/16`, staging `10.30.0.0/16`, analytics `10.40.0.0/16`, office VPN `10.100.0.0/16`, stored in the repo README.
2. **One network folder:** `aws_vpc`, `aws_internet_gateway`, the route table and `aws_default_security_group`, driven by variables.
3. **Validate early:** the validation block rejects anything smaller than `/20`, and code review checks the range against the plan.
4. **Plan per environment:** `terraform plan -var-file=analytics.tfvars` with a separate state per account.
5. **Protect it:** `lifecycle { prevent_destroy = true }` on the prod VPC so a careless change to `cidr_block` fails instead of wiping the network.
6. **Connect:** peering between prod and analytics now works on the first try because the ranges never overlap.

> 💡 **What changed**
> 
> The VPC itself was always simple. What changed was that the range became a reviewed decision written in code, so a clash is caught in a pull request instead of eleven days into a migration.

---

## 8. Common Myths

**✅ Pros**

- Reality: a VPC is free; NAT gateways, public IPv4 addresses and endpoints are what cost money.
- Reality: the primary CIDR is fixed, so planning it is the most important decision in this topic.
- Reality: a new VPC has no internet access until you add a gateway and a route.
- Reality: the default VPC is fine for quick tests but not for production workloads.

**❌ Cons**

- Myth: every VPC adds a monthly charge, so use as few as possible.
- Myth: you can always resize the VPC range later in the console.
- Myth: creating a VPC makes servers inside it reachable from the internet.
- Myth: the default VPC is good enough because AWS made it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using 10.0.0.0/16 everywhere | Peering and VPN fail because ranges overlap | Keep a written range plan per VPC |
| Choosing a tiny range like /24 | IPs run out once EKS pods arrive | Start with a /16 for real workloads |
| Leaving enable_dns_hostnames false | Private DNS and interface endpoints misbehave | Set both DNS flags to true |
| Editing cidr_block in prod code | Terraform plans to destroy the whole VPC | Add a secondary CIDR and use prevent_destroy |
| Ignoring the default security group | Resources launched with it can talk freely | Adopt it with aws_default_security_group and strip rules |

---

## 10. Interview Questions on This Topic

VPC questions come up in almost every AWS and Terraform interview, often as a whiteboard exercise.

| Question | What a strong answer includes |
|---|---|
| What is a VPC? | Isolated network per region, CIDR range, spans all zones, subnets per zone |
| How do you pick a VPC CIDR? | RFC 1918 range, /16 to /28 limits, no overlap with other VPCs or on premises |
| What happens if you change cidr_block in Terraform? | Forces replacement of the VPC; use secondary CIDRs instead |
| What does AWS create with a VPC? | Main route table, default network ACL, default security group |
| How does a VPC reach the internet? | Internet gateway plus a 0.0.0.0/0 route in the subnet's route table |

#### A weak answer and a strong one

> A VPC is a private network in AWS. I create it with Terraform using aws_vpc and a CIDR block.

> A VPC is an isolated network in one region with a fixed primary CIDR, so I plan ranges across all accounts first, usually one /16 each from 10.0.0.0/8. In Terraform I create aws_vpc with both DNS flags on, add an internet gateway and route table, adopt the default security group with no rules, and protect the prod VPC with prevent_destroy. I learned this after we had to rebuild a VPC because its range overlapped with another account.

The strong answer shows planning, the right resources and a real lesson learned. That is what separates someone who has run networks from someone who has read about them.

---

## 11. Try This Today

This costs nothing, because a VPC, an internet gateway and route tables are free. Do not add a NAT gateway for this exercise.

- **Set up:** install Terraform and the AWS CLI, then configure a free tier account with `aws configure`.
- **Write:** the `aws_vpc`, `aws_internet_gateway`, `aws_route_table` and `aws_default_security_group` blocks from this lesson with your own range.
- **Plan and apply:** run `terraform plan`, read every line, then `terraform apply` and open the VPC console to find your tags.
- **Break it on purpose:** change `cidr_block` and run `terraform plan`. Look for *must be replaced* in the output.
- **Clean up:** run `terraform destroy` when you are done.

---

## 12. Key Takeaways

- A VPC is an isolated network in one region; subnets inside it each belong to one Availability Zone.
- The primary CIDR cannot change, so plan non overlapping ranges across every account and on premises network first.
- Set both DNS flags to true, tag everything and pin the AWS provider version.
- A VPC has no internet path until you add an internet gateway and a 0.0.0.0/0 route.
- Adopt the default security group with no rules, and protect production VPCs with prevent_destroy.
- Next up is **Subnets**, which shows how to slice this VPC into public and private subnets across Availability Zones with cidrsubnet and for_each.
