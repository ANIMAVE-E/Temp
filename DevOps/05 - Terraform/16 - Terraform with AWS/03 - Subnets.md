# Subnets

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-subnets

Saanvi was the only DevOps engineer at a telemedicine startup in Pune that handled about 1.2 lakh video consultations a month. The whole platform lived in one subnet in `ap-south-1a`: eight EC2 instances, a Redis node and a PostgreSQL database on RDS, all with public IP addresses. It had been set up that way during a hackathon, and it worked, so nobody touched it.

Then two things happened in the same month. A large hospital chain, a contract worth about ₹60 lakh a year, sent a security questionnaire, and the first question was whether the database could be reached from the internet. The honest answer was "only the security group stops it". A week later, during an evening rush, the Auto Scaling group could not launch new instances in that one zone and returned `InsufficientInstanceCapacity` for 25 minutes, and video calls queued up. Saanvi had three weeks before the audit. The fix was not a bigger server. It was splitting the network properly into public and private subnets across three Availability Zones, all in Terraform.

![Map of this topic. A black header node, Subnets with Terraform, points to a dashed group of six parts. What a subnet is, one slice in one zone. Routes and NAT, what makes it public. Sizing with cidrsubnet, no manual IP maths. Using the subnets, RDS subnet groups and outputs. for_each subnets, three zones from one block. And interview questions, what they really ask.](../images/terraform-subnets/1796031591919-611080943.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Subnet Is

> 💡 **In one line**
> 
> A subnet is a smaller IP range carved out of a VPC's CIDR block, placed in exactly one Availability Zone, and its route table decides whether the resources inside it can talk to the internet.

In the previous topic you built a VPC with `10.20.0.0/16`. That range is too big and too flat to use directly. Subnets split it into pieces, and every EC2 instance, RDS database, load balancer node and EKS worker is launched into one specific subnet.

Three rules shape everything in this topic. A subnet lives in one zone and cannot span two. Its range must sit inside the VPC range and cannot overlap another subnet. And AWS keeps **5 addresses** in every subnet: the network address, the next three (VPC router, DNS, future use) and the last one. A `/24` has 256 addresses but only 251 you can use.

---

## 2. Public, Private and Isolated Subnets

Here is the part that confuses many beginners. There is no "public" checkbox on a subnet. A subnet is public only because its route table sends `0.0.0.0/0` to an internet gateway.

| Subnet type | Default route | Typical resources | Reachable from internet? |
|---|---|---|---|
| Public | 0.0.0.0/0 to the internet gateway | Load balancers, NAT gateways, bastion hosts | Yes, if the resource has a public IP and the security group allows it |
| Private | 0.0.0.0/0 to a NAT gateway | App servers, EKS nodes, workers | No, but they can reach out for updates and APIs |
| Isolated | Only the local VPC route | Databases, caches | No, and they cannot reach out either |

Saanvi's database was in a public subnet with a public IP, so a single wrong security group rule would have exposed patient data. In a private or isolated subnet there is simply no route in, which is a second, independent layer of protection.

---

## 3. Sizing Subnets with cidrsubnet

Working out subnet ranges by hand is where typos creep in. Terraform's built in `cidrsubnet(prefix, newbits, netnum)` function does the maths. `newbits` is how many bits to add to the prefix, and `netnum` picks which slice. You can try it safely in `terraform console`, which needs no cloud credentials:

```bash
terraform console
> cidrsubnet("10.20.0.0/16", 8, 0)
> cidrsubnet("10.20.0.0/16", 8, 2)
> cidrsubnet("10.20.0.0/16", 4, 1)
> [for n in [1, 2, 3] : cidrsubnet("10.20.0.0/16", 4, n)]
```

*Adding 8 bits to a /16 gives /24 slices. Adding 4 bits gives /20 slices.*

```plaintext
"10.20.0.0/24"
"10.20.2.0/24"
"10.20.16.0/20"
[
  "10.20.16.0/20",
  "10.20.32.0/20",
  "10.20.48.0/20",
]
```

Saanvi chose small `/24` public subnets, because only load balancers and NAT gateways go there, and large `/20` private subnets with 4,091 usable addresses each, because EKS gives every pod its own VPC IP and that eats addresses fast. Private slices start at netnum 1, since the first `/20` (`10.20.0.0/20`) already contains the three public `/24` ranges.

| Prefix | Total addresses | Usable in AWS | Good for |
|---|---|---|---|
| /28 | 16 | 11 | Tiny utility subnets, the AWS minimum |
| /24 | 256 | 251 | Public subnets for ALBs and NAT |
| /20 | 4,096 | 4,091 | Private app and EKS subnets |
| /19 | 8,192 | 8,187 | Very large EKS clusters |

---

## 4. Writing Subnets with for_each

Copying an `aws_subnet` block six times is how drift starts. A map of zones to slice numbers plus `for_each` builds all of them from two blocks. A map keyed by zone name is safer than a list, because adding a zone later does not renumber the others.

```hcl
locals {
  public_subnets = {
    "ap-south-1a" = 0
    "ap-south-1b" = 1
    "ap-south-1c" = 2
  }
  private_subnets = {
    "ap-south-1a" = 1
    "ap-south-1b" = 2
    "ap-south-1c" = 3
  }
}

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, each.value)
  map_public_ip_on_launch = true

  tags = {
    Name = "prod-public-${each.key}"
    Tier = "public"
  }
}

resource "aws_subnet" "private" {
  for_each = local.private_subnets

  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 4, each.value)

  tags = {
    Name = "prod-private-${each.key}"
    Tier = "private"
  }
}
```

*Six subnets from two resource blocks. Each key becomes the zone, each value picks the slice.*

- **availability_zone:** pins the subnet to one zone. Use the zone name, or `availability_zone_id` such as `aps1-az1` if you share subnets across accounts.
- **map_public_ip_on_launch:** gives instances a public IPv4 address automatically. Only set it on public subnets, and remember AWS charges for every public IPv4 address.
- **cidr_block:** computed from the VPC range, so a new environment only needs a different VPC CIDR.

A trimmed `terraform plan` shows the addresses Terraform will use for each subnet:

```plaintext
  # aws_subnet.private["ap-south-1a"] will be created
  + resource "aws_subnet" "private" {
      + availability_zone = "ap-south-1a"
      + cidr_block        = "10.20.16.0/20"
      + id                = (known after apply)
      + vpc_id            = (known after apply)
    }

  # aws_subnet.public["ap-south-1c"] will be created
  + resource "aws_subnet" "public" {
      + availability_zone       = "ap-south-1c"
      + cidr_block              = "10.20.2.0/24"
      + map_public_ip_on_launch = true
    }

Plan: 6 to add, 0 to change, 0 to destroy.
```

![Subnet layout. A black node, VPC 10.20.0.0/16 in ap-south-1 across three zones, sits on top. Below it a row of three yellow public subnets: Public 1a 10.20.0.0/24, Public 1b 10.20.1.0/24 and Public 1c 10.20.2.0/24. Below that a row of three white private subnets: Private 1a 10.20.16.0/20, Private 1b 10.20.32.0/20 and Private 1c 10.20.48.0/20.](../images/terraform-subnets/1796031593237-205355870.png)

*One public and one private subnet in each zone. Small public slices, big private ones.*

---

## 5. Route Tables and NAT Gateways

The subnets exist but none of them is public yet. Public subnets get associated with the public route table from the VPC topic. Private subnets need a **NAT gateway** so servers can download packages and call payment or SMS APIs while nothing on the internet can start a connection to them.

```hcl
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  for_each = aws_subnet.public

  domain = "vpc"
}

resource "aws_nat_gateway" "main" {
  for_each = aws_subnet.public

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = each.value.id

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route_table" "private" {
  for_each = aws_subnet.private

  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[each.key].id
  }
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}
```

*One NAT gateway per zone, and each private subnet routes to the NAT in its own zone.*

Because both maps use the zone names as keys, `aws_nat_gateway.main[each.key]` always picks the NAT in the same zone as the private subnet. The `depends_on` follows the provider documentation advice: a NAT gateway needs the internet gateway attached first. A subnet without any explicit association silently uses the VPC's main route table, which is why every subnet here is associated on purpose.

![Outbound path from a private subnet, in two rows. Top row: a white node, App server in a private subnet with no public IP, points to a yellow node, Private route table, 0.0.0.0/0 to NAT, which points to a yellow node, NAT gateway, sitting in a public subnet. The NAT gateway points down to the second row: a white node, Internet gateway, reached via the public route table, which points to a black node, Internet, where replies come back but no inbound connections are allowed.](../images/terraform-subnets/1796031594198-392032837.png)

*Private servers reach out through the NAT gateway. Nothing on the internet can start a connection back in.*

| NAT layout | Monthly cost | What happens if one zone fails | Use for |
|---|---|---|---|
| One NAT per zone | Three NAT gateways plus data | Other zones keep working | Production |
| Single shared NAT | One NAT gateway plus data, and cross zone transfer | All private subnets lose outbound access | Dev and staging |
| No NAT, VPC endpoints only | Gateway endpoints for S3 and DynamoDB are free | Nothing to fail for those services | Isolated subnets that only talk to AWS services |

> **Note**
> 
> NAT gateways are billed per hour and per GB processed, even when idle, so each one costs a few thousand rupees a month. Add free S3 and DynamoDB gateway endpoints so that traffic skips the NAT.

---

## 6. Using the Subnets: RDS Groups, Outputs and Checks

Other resources need lists of subnet ids. A `for` expression turns the map of subnets into a list.

```hcl
resource "aws_db_subnet_group" "main" {
  name       = "prod-db"
  subnet_ids = [for s in aws_subnet.private : s.id]
}

output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  value = [for s in aws_subnet.private : s.id]
}
```

*RDS needs a subnet group covering at least two Availability Zones.*

After `terraform apply`, check the result with the AWS CLI. This is read only. On Saanvi's account the output looked like this; your ids and counts will differ:

```bash
aws ec2 describe-subnets \
  --filters Name=vpc-id,Values=vpc-0a7f3c91e5b2d4806 \
  --query 'Subnets[].[AvailabilityZone,CidrBlock,AvailableIpAddressCount,MapPublicIpOnLaunch]' \
  --output text
```

*Lists zone, range, free addresses and the public IP setting for every subnet in the VPC.*

```plaintext
ap-south-1a	10.20.0.0/24	250	True
ap-south-1b	10.20.1.0/24	250	True
ap-south-1c	10.20.2.0/24	250	True
ap-south-1a	10.20.16.0/20	4091	False
ap-south-1b	10.20.32.0/20	4091	False
ap-south-1c	10.20.48.0/20	4091	False
```

The public subnets show 250 rather than 251 free addresses because each NAT gateway already uses one.

---

## 7. Saanvi's Network, Rebuilt Properly

1. **Plan the slices:** three `/24` public and three `/20` private ranges, written in the locals map and reviewed in a pull request.
2. **Apply the network:** subnets, route table associations, three NAT gateways and the DB subnet group in one `terraform apply`.
3. **Move the database:** restore an RDS snapshot into the new private subnet group with Multi AZ turned on, and switch off public access.
4. **Move the app:** point the Auto Scaling group at `private_subnet_ids` and the load balancer at `public_subnet_ids`.
5. **Prove it:** from a laptop, `nc -zv` to the database endpoint times out; from an app server it connects.
6. **Answer the audit:** the database has no route from the internet and runs across two zones.

> 💡 **What changed**
> 
> Saanvi did not add a single new firewall rule. The database became safe because its subnet had no path to it, and the app became resilient because the next capacity shortage in one zone only affects one third of the servers.

---

## 8. Common Myths

**✅ Pros**

- Reality: a subnet is public only because its route table points 0.0.0.0/0 at an internet gateway.
- Reality: private subnets still reach out through a NAT gateway or VPC endpoints.
- Reality: each subnet lives in exactly one Availability Zone, so high availability needs one per zone.
- Reality: AWS keeps 5 addresses in every subnet, so a /24 gives 251.

**❌ Cons**

- Myth: you tick a box to make a subnet public.
- Myth: private subnets are completely cut off from the internet.
- Myth: one big subnet can stretch across all zones.
- Myth: a /24 gives you all 256 addresses.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Databases in public subnets | One bad security group rule exposes data | Keep databases in private or isolated subnets |
| Everything in one zone | A zone issue takes the whole app down | One public and one private subnet per zone |
| Using count with a list of zones | Removing a zone renumbers and recreates subnets | Use for_each with a map keyed by zone |
| Forgetting route table associations | Subnets fall back to the main route table | Associate every subnet explicitly |
| Tiny private subnets | EKS pods run out of IPs | Use /20 or larger for app and EKS subnets |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a subnet public? | Its route table sends 0.0.0.0/0 to an internet gateway, not a setting on the subnet |
| How many usable IPs in a /24? | 251, because AWS reserves 5 per subnet |
| How do private instances reach the internet? | NAT gateway in a public subnet, or VPC endpoints for AWS services |
| Why one NAT per zone? | Zone failure isolation and no cross zone data charges |
| count or for_each for subnets? | for_each keyed by zone, so changes do not shift other subnets |

#### A weak answer and a strong one

> Public subnets have internet access and private subnets do not. I create them with aws_subnet.

> A subnet is public because of its route table, not the subnet itself. I build one public /24 and one private /20 per zone using for_each over a map of zones and cidrsubnet, associate every subnet with an explicit route table, and give each zone its own NAT gateway in production. Databases go in private subnets through a DB subnet group. I moved a production RDS database out of a public subnet this way before a hospital audit.

The strong answer explains the routing rule, sizing, availability and a real migration. Interviewers often follow up with "why /20 for private", and EKS pod IPs is the answer they hope to hear.

---

## 11. Try This Today

Subnets, route tables and associations are free. NAT gateways are not, so leave them out of this exercise.

- **Practise the maths:** open `terraform console` and use `cidrsubnet` to carve `10.50.0.0/16` into three `/24` and three `/20` ranges that do not overlap.
- **Build:** add the two `aws_subnet` blocks and the public route table associations to your VPC code from the last topic.
- **Verify:** run the `aws ec2 describe-subnets` command above and confirm the zones and free address counts.
- **Experiment:** remove `ap-south-1b` from the map, run `terraform plan`, and notice that only that zone's subnets are destroyed.
- **Clean up:** run `terraform destroy`.

---

## 12. Key Takeaways

- A subnet is a slice of the VPC range in exactly one Availability Zone, and AWS reserves 5 addresses in each.
- Public or private is decided by the route table: internet gateway for public, NAT gateway or nothing for private.
- Use cidrsubnet and for_each over a map keyed by zone, never copy and paste subnet blocks.
- Run one NAT gateway per zone in production, and use free gateway endpoints for S3 and DynamoDB.
- Keep databases in private subnets through a DB subnet group spanning at least two zones.
- Next up is **Security Groups**, which shows how to control exactly which traffic reaches the resources inside these subnets.
