# VPC

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpc

Aadhya was the first DevOps hire at a healthtech startup in Hyderabad that booked clinic appointments for about 1.2 lakh patients. The AWS account had grown for three years without a plan. Eleven EC2 instances ran in the Mumbai region, production and staging side by side, all inside the default VPC that AWS creates in every account. Every instance had a public IP address. The production PostgreSQL server had one too.

Then a big hospital chain signed up as a partner, and their IT team wanted a Site to Site VPN so the hospital systems could call the booking API privately. Their first email had one line that stopped everything: "Our internal network uses 172.31.0.0/16. Please confirm there is no overlap." That was exactly the address range of the default VPC. Two networks with the same addresses cannot route to each other, and the go live date was three weeks away.

Aadhya also found that a staging test script had once written 4,000 fake appointments into the production database, because nothing in the network kept staging away from production. The fix for both problems was the same: stop treating the network as something AWS hands you, and design a proper VPC.

![Map of this topic. At the top is a black header node, VPC, pointing to six parts. What a VPC is, your own network in AWS. Build one yourself, with the AWS CLI and Terraform. What lives inside, subnets, routes and gateways. A VPN that clashed, Aadhya's partner deadline. The default VPC, handy but not for production. And interview questions, what they really ask.](../images/aws-vpc/1796033503480-32309665.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VPC Actually Is

> 💡 **In one line**
> 
> An Amazon VPC (Virtual Private Cloud) is a logically isolated network that you define inside one AWS Region, where you choose the IP address range, split it into subnets, and control every route in and out.

When you launch an EC2 instance, an RDS database or a Lambda function with VPC access, it gets a private IP address from some network. That network is a VPC. It behaves like the network in a physical data centre, except there are no switches or cables to buy. You describe it in the console, the CLI or Terraform, and AWS builds it in seconds.

Isolation is the key word. Your VPC shares physical hardware with thousands of other AWS customers, but no packet from another customer's VPC can reach yours unless you deliberately connect the two. Inside your own account, two VPCs are also isolated from each other by default. That is the property Aadhya needed to keep staging away from production.

> A VPC is not a server and not a firewall. It is the address space and the set of roads every other networking piece sits on.

---

## 2. Where a VPC Sits: Region, Zones and Subnets

A VPC belongs to exactly one Region, such as `ap-south-1` in Mumbai. Inside that Region it stretches across every Availability Zone. You then cut the VPC's address range into **subnets**, and each subnet lives in exactly one Availability Zone.

![Architecture of a production VPC. At the top, a black node for the Region ap-south-1, Mumbai, and a white node for the internet gateway attached to the VPC, both pointing to the yellow VPC node, prod-vpc, 10.20.0.0/16, which spans all Availability Zones. The VPC points to two public subnets: public subnet 1a, 10.20.0.0/24, holding the load balancer, and public subnet 1b, 10.20.1.0/24, also holding the load balancer. Each public subnet points to a private subnet in the same zone: private subnet 1a, 10.20.10.0/24, and private subnet 1b, 10.20.11.0/24, both holding the app servers and the database.](../images/aws-vpc/1796033504844-243786538.png)

*One VPC per Region, spread across zones through its subnets.*

- **Region:** a VPC never crosses Regions. A second Region needs a second VPC.
- **CIDR block:** the private address range of the VPC, from a /16 (65,536 addresses) down to a /28 (16 addresses). You can add secondary ranges later.
- **Availability Zones:** the VPC covers all of them, so you can place subnets in 1a, 1b and 1c for high availability.
- **Subnets:** slices of the VPC range, one zone each. Whether a subnet is public or private depends on its route table, which later topics cover.

By default an account can create 5 VPCs per Region. This is a soft quota that you can raise through Service Quotas, so it is a sign to plan, not a hard wall.

---

## 3. The Building Blocks Inside a VPC

A VPC on its own carries no traffic anywhere useful. These pieces make it work, and each one gets its own topic later in this module.

| Component | What it does | Scope |
|---|---|---|
| Subnet | Holds instances, gets a slice of the VPC CIDR | One Availability Zone |
| Route table | Decides where packets go next, by destination | Associated with subnets |
| Internet gateway | Connects the VPC to the internet, both directions | One per VPC |
| NAT gateway | Lets private instances call out without being reachable | Lives in one public subnet |
| Security group | Stateful firewall on each network interface | Instance level |
| Network ACL | Stateless allow and deny rules for a subnet | Subnet level |
| VPC endpoint | Private path to services like S3 and DynamoDB | VPC or subnet |
| VPC Flow Logs | Records accepted and rejected traffic for debugging | VPC, subnet or interface |

The VPC itself, its subnets, route tables, internet gateway, security groups and network ACLs cost nothing. You pay for things like NAT gateways, interface endpoints, public IPv4 addresses, VPN connections and data that crosses zones. Aadhya's 11 public IPv4 addresses alone cost about 40 US dollars a month at 0.005 dollars per hour each.

---

## 4. The Default VPC and Why Production Should Leave It

Every account gets a **default VPC** in each Region so you can launch an instance in the first five minutes. It always uses `172.31.0.0/16`, has a `/20` default subnet in every Availability Zone, an attached internet gateway, a route to it, and auto assigned public IPs. In short, every default subnet is public.

Aadhya listed the default VPC and its subnets with the AWS CLI. The output below is from the startup's account in Mumbai; your IDs will differ.

```bash
aws ec2 describe-vpcs --region ap-south-1 \
  --filters Name=is-default,Values=true \
  --query 'Vpcs[].[VpcId,CidrBlock]' --output text

aws ec2 describe-subnets --region ap-south-1 \
  --filters Name=default-for-az,Values=true \
  --query 'Subnets[].[AvailabilityZone,CidrBlock,MapPublicIpOnLaunch]' --output text
```

*`is-default` and `default-for-az` are real filters. `MapPublicIpOnLaunch` shows whether new instances get a public IP.*

```plaintext
vpc-03b7d1e9a2c4f6801	172.31.0.0/16
ap-south-1a	172.31.32.0/20	True
ap-south-1b	172.31.0.0/20	True
ap-south-1c	172.31.16.0/20	True
```

|  | Default VPC | Custom VPC |
|---|---|---|
| CIDR | Always 172.31.0.0/16 | Any range you choose, /16 to /28 |
| Subnets | One public /20 per zone | Public and private, sized by you |
| Public IPs on launch | On by default | Off unless you enable it |
| DNS hostnames | Enabled | Disabled until you enable them |
| Overlap risk | High, every account uses the same range | Low if you keep an address plan |
| Good for | Quick tests and learning | Staging and production |

> **Note**
> 
> Do not delete the default VPC on a whim. Some tools and console wizards expect it. Leave it empty, and build production in a VPC you designed.

---

## 5. Build a VPC Yourself: AWS CLI and Terraform

Aadhya picked `10.20.0.0/16` for production and `10.30.0.0/16` for staging, both private RFC 1918 ranges, and checked them against the hospital's list. The next topic explains how to pick ranges like these.

#### With the AWS CLI

```bash
#!/usr/bin/env bash
set -euo pipefail
REGION=ap-south-1

VPC_ID=$(aws ec2 create-vpc --region "$REGION" \
  --cidr-block 10.20.0.0/16 \
  --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=prod-vpc}]' \
  --query 'Vpc.VpcId' --output text)

aws ec2 modify-vpc-attribute --region "$REGION" --vpc-id "$VPC_ID" --enable-dns-hostnames '{"Value":true}'

IGW_ID=$(aws ec2 create-internet-gateway --region "$REGION" \
  --query 'InternetGateway.InternetGatewayId' --output text)
aws ec2 attach-internet-gateway --region "$REGION" --internet-gateway-id "$IGW_ID" --vpc-id "$VPC_ID"

echo "VPC $VPC_ID with gateway $IGW_ID"
```

*Create the VPC, turn on DNS hostnames so instances get names like ip-10-20-0-15.ap-south-1.compute.internal, then create and attach an internet gateway.*

```plaintext
VPC vpc-0c4e2a91f7d3b6e15 with gateway igw-07f2d4b8c1a9e3602
```

#### With Terraform

In real teams the VPC lives in code, so the next engineer can read the whole network in one file. This uses the official `hashicorp/aws` provider.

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
  region = "ap-south-1"
}

resource "aws_vpc" "prod" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "prod-vpc"
    Env  = "prod"
  }
}

resource "aws_internet_gateway" "prod" {
  vpc_id = aws_vpc.prod.id
  tags   = { Name = "prod-igw" }
}

resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.prod.id
  cidr_block        = "10.20.0.0/24"
  availability_zone = "ap-south-1a"
  tags              = { Name = "prod-public-1a" }
}

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.prod.id
  cidr_block        = "10.20.10.0/24"
  availability_zone = "ap-south-1a"
  tags              = { Name = "prod-private-1a" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.prod.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.prod.id
  }

  tags = { Name = "prod-public-rt" }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

output "vpc_id" {
  value = aws_vpc.prod.id
}
```

*One VPC, one internet gateway, a public and a private subnet in zone 1a, and a route table that makes only the public subnet public.*

Running `terraform apply` prints something like this; IDs and timings will differ.

```plaintext
aws_vpc.prod: Creating...
aws_vpc.prod: Creation complete after 2s [id=vpc-0c4e2a91f7d3b6e15]
aws_internet_gateway.prod: Creating...
aws_subnet.public_a: Creating...
aws_subnet.private_a: Creating...
aws_internet_gateway.prod: Creation complete after 1s [id=igw-07f2d4b8c1a9e3602]
aws_route_table.public: Creating...
aws_subnet.private_a: Creation complete after 1s [id=subnet-0a6c3e8f1b2d4c570]
aws_subnet.public_a: Creation complete after 1s [id=subnet-09d1f5a7c3e2b8146]
aws_route_table.public: Creation complete after 1s [id=rtb-0e4b7c2a9f1d3e685]
aws_route_table_association.public_a: Creating...
aws_route_table_association.public_a: Creation complete after 0s [id=rtbassoc-0b8f3d1e6a2c4f907]

Apply complete! Resources: 6 added, 0 changed, 0 destroyed.

Outputs:

vpc_id = "vpc-0c4e2a91f7d3b6e15"
```

---

## 6. How a Packet Leaves Your VPC

Knowing the path a packet takes is what turns VPC debugging from guessing into checking. Here is an instance in a public subnet calling an external payment API.

![Path of one outbound packet, in two rows. First row: an EC2 instance sends a packet out, it passes the security group, which is stateful and applied per instance, then the network ACL, which is stateless and applied per subnet. Second row: the route table, highlighted yellow, matches 0.0.0.0/0 to the internet gateway. The internet gateway, also yellow, swaps in the instance's public IP. The black final node is the internet, where the packet reaches the API.](../images/aws-vpc/1796033506227-713183105.png)

*Every packet passes the same checkpoints. When traffic fails, one of these is usually the reason.*

- **Security group:** checks outbound rules. Because it is stateful, the reply is allowed back automatically.
- **Network ACL:** checks the subnet's numbered rules. It is stateless, so return traffic on ephemeral ports 1024 to 65535 must also be allowed.
- **Route table:** finds the most specific route for the destination. `0.0.0.0/0` to `igw-...` sends it to the internet gateway.
- **Internet gateway:** replaces the private source IP with the instance's public IP on the way out, and does the reverse for replies.

> 💡 **The debugging habit**
> 
> When something in a VPC cannot connect, walk this path in order: security group, network ACL, route table, gateway, public IP. VPC Flow Logs show ACCEPT or REJECT for each attempt, which tells you whether a firewall or a route is to blame.

---

## 7. Aadhya's Migration, Done Properly

With a clear design, Aadhya moved the startup out of the default VPC over two weekends with about 15 minutes of booking downtime in total.

1. **Write the address plan:** production `10.20.0.0/16`, staging `10.30.0.0/16`, checked against the hospital's `172.31.0.0/16` and the office network.
2. **Build both VPCs in Terraform:** public and private subnets in ap-south-1a and ap-south-1b, DNS hostnames on, flow logs to CloudWatch Logs.
3. **Move stateless servers first:** new app instances from the same AMI in the private subnets, behind an Application Load Balancer in the public subnets.
4. **Move the database:** restore the PostgreSQL data onto a new server in a private subnet of the production VPC, then switch the app's connection string during a short window.
5. **Remove public IPs:** only the load balancer faces the internet. Public IPv4 count dropped from 11 to the load balancer's addresses.
6. **Connect the partner:** a Site to Site VPN from the production VPC to the hospital's 172.31.0.0/16 network. No overlap, so the routes just worked.

Staging now lives in its own VPC with no route to production at all, so a test script physically cannot write to the production database. The hospital went live two days before the deadline.

---

## 8. Common Myths

**✅ Pros**

- Reality: a VPC is free; you pay for NAT gateways, endpoints, public IPs, VPNs and data transfer.
- Reality: a VPC spans every Availability Zone in its Region; subnets are the zonal part.
- Reality: a private subnet is defined by its route table, not by its name or tag.
- Reality: security groups and NACLs filter traffic, while the VPC defines addresses and routes.

**❌ Cons**

- Myth: every VPC you create adds to the monthly bill.
- Myth: a VPC lives inside a single Availability Zone.
- Myth: naming a subnet private makes it private.
- Myth: putting servers in a VPC makes them secure on its own.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production in the default VPC | Everything is public and the range is 172.31.0.0/16 like every other account | Build a custom VPC with public and private subnets |
| Reusing 10.0.0.0/16 for every VPC | Peering, VPN and Transit Gateway fail on overlap later | Keep a written address plan for all VPCs and offices |
| Picking a tiny range like /24 for the VPC | Only 256 addresses, and EKS pods eat them fast | Start with a /16 unless you have a reason not to |
| Forgetting DNS hostnames | Private hosted zones and some endpoints do not resolve | Set enable_dns_support and enable_dns_hostnames to true |
| Clicking the network together in the console | Nobody can rebuild or review it later | Define the VPC in Terraform or CloudFormation |

---

## 10. Interview Questions on This Topic

VPC questions come up in almost every AWS or DevOps interview, usually as the warm up before a design question.

| Question | What a strong answer includes |
|---|---|
| What is a VPC? | Isolated virtual network in one Region, your own CIDR, subnets, routes |
| Is a VPC regional or zonal? | Regional; subnets are tied to one Availability Zone |
| What does the default VPC give you? | 172.31.0.0/16, a public /20 per zone, internet gateway, public IPs on |
| Why avoid overlapping CIDRs? | Peering, VPN and Transit Gateway routing break when ranges overlap |
| What in a VPC costs money? | NAT gateways, interface endpoints, public IPv4, VPN, cross zone data |

#### A weak answer and a strong one

> A VPC is a private network in AWS where we put our servers so they are secure.

> A VPC is a logically isolated network in one Region where I choose the CIDR block, split it into subnets per Availability Zone and control routing through route tables and gateways. At a healthtech startup we moved off the default VPC because its 172.31.0.0/16 range clashed with a partner's network for a Site to Site VPN, so we built separate production and staging VPCs in Terraform with non overlapping ranges.

The strong answer covers scope, addressing and routing, then proves it with a real problem the candidate solved. Interviewers usually follow up on the overlap, so be ready to explain why routing fails.

---

## 11. Try This Today

This exercise uses only free VPC pieces. Do not create a NAT gateway, since that is billed per hour.

- **Look first:** in the VPC console for ap-south-1, open the default VPC and note its CIDR, subnets and route table.
- **Create:** a VPC named `lab-vpc` with `10.50.0.0/16` using the "VPC only" option, then add one subnet `10.50.1.0/24` in ap-south-1a.
- **Check with the CLI:** run `aws ec2 describe-vpcs --query 'Vpcs[].[VpcId,CidrBlock,IsDefault]' --output text` and confirm both VPCs appear.
- **Try Terraform:** copy the Terraform file above, change the CIDR to `10.60.0.0/16`, run `terraform plan`, apply it, then run `terraform destroy`.

---

## 12. Key Takeaways

- A VPC is your isolated network in one AWS Region, with an address range and routes you control.
- Subnets put the VPC into Availability Zones; route tables, gateways and firewalls make traffic flow.
- The default VPC is all public and always 172.31.0.0/16, so keep production in a VPC you designed.
- Plan non overlapping address ranges early, because peering and VPNs depend on it.
- Walk security group, NACL, route table and gateway in order when a connection fails.
- Next up is **CIDR**, which explains how ranges like 10.20.0.0/16 work and how to size them without running out of addresses.
