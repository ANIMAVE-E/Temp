# Subnets

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-subnets

Esha was the DevOps engineer at an insurance tech company in Pune that handled motor policy renewals for about 4 lakh customers. The AWS setup looked fine on the console: a custom VPC, nine EC2 app servers, a PostgreSQL database on RDS. But every one of those resources sat in a single subnet, `10.20.0.0/20`, and that subnet lived in `ap-south-1a`.

One Tuesday morning that Availability Zone had a problem. Nothing was wrong with the code, but the instances in 1a stopped answering health checks, and so did the database. For 52 minutes no customer could renew a policy, and around 18,000 renewals queued up in reminder emails that pointed to an error page. Mumbai had two other healthy zones the whole time. The company simply had nothing in them.

Esha's first attempt at a fix hit two walls. Creating a load balancer across zones failed, and turning on RDS Multi AZ failed, both with errors about Availability Zone coverage. The missing piece was not a service. It was subnets.

![Map of this topic. At the top is a black header node, Subnets, pointing to six parts. What a subnet is, one slice in one zone. Build them in code, with the CLI, Terraform and cidrsubnet. Public, private and isolated, decided by the route table. All eggs in 1a, Esha's 52 minute outage. Sizing each tier, small public and big private. And interview questions, what they really ask.](../images/aws-subnets/1796033904956-454182416.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Subnet Actually Is

> 💡 **In one line**
> 
> A subnet is a range of IP addresses carved out of a VPC's CIDR block that lives in exactly one Availability Zone, and every EC2 instance, RDS instance, load balancer node or Lambda network interface in a VPC gets its address from one.

The VPC is the whole network. Subnets are the rooms inside it. You never launch anything into a VPC directly; you always pick a subnet, and that choice decides three things at once: which Availability Zone the resource runs in, which IP range it gets an address from, and which route table controls its traffic.

Each subnet has its own CIDR block that must sit inside the VPC range and must not overlap any other subnet. AWS keeps five addresses in each one, so a `/24` gives 251 usable addresses, exactly as the CIDR topic showed.

> Pick the subnet, and you have picked the zone, the address and the routes. That is why subnet design is architecture, not admin work.

---

## 2. One Subnet, One Availability Zone

A VPC spans every zone in its Region, but a subnet never does. If you want an application to survive a zone failure, you need subnets in at least two zones, and in practice three.

There is a detail many engineers miss. Zone names like `ap-south-1a` are mapped to physical zones differently in each AWS account. The real, shared identifier is the **AZ ID**. When two accounts must line up, for example for shared subnets or cross account latency, compare AZ IDs, not names.

```bash
aws ec2 describe-availability-zones --region ap-south-1 \
  --query 'AvailabilityZones[].[ZoneName,ZoneId]' --output text
```

*Mumbai has three zones with IDs aps1-az1, aps1-az2 and aps1-az3.*

```plaintext
ap-south-1a	aps1-az1
ap-south-1b	aps1-az3
ap-south-1c	aps1-az2
```

That output is from Esha's account. In another account, `ap-south-1b` may point to a different AZ ID.

---

## 3. Public, Private and Isolated Subnets

AWS has no subnet type setting. What a subnet can reach depends on the route table it uses, and every subnet uses exactly one.

![How a subnet's behaviour is decided. A black node, a subnet, asks which route table applies. First question: is it explicitly associated with a custom route table? If yes, that custom table and its routes apply. If no, the main route table is applied silently, shown in grey. Both lead to the yellow key question: where does 0.0.0.0/0 go? If it goes to an internet gateway, it is a public subnet, reachable with a public IP. If it goes to a NAT gateway, it is a private subnet with outbound only access. If there is no such route, it is an isolated subnet with no internet at all, shown as the black final node.](../images/aws-subnets/1796033913294-434815886.png)

*The route table, not the name, decides what a subnet is.*

| Kind | Default route | Typical residents |
|---|---|---|
| Public | 0.0.0.0/0 to an internet gateway | Internet facing load balancers, NAT gateways, bastion hosts |
| Private | 0.0.0.0/0 to a NAT gateway | App servers, EKS nodes, Lambda functions in the VPC |
| Isolated | Only the local VPC route | Databases, caches, anything that never calls out |

The next topic goes deep on public versus private. For now remember that a subnet with no explicit association quietly uses the VPC's **main route table**, so whatever routes sit in the main table apply to it.

---

## 4. Sizing Subnets for Each Tier

Subnets cannot be resized after creation, so size them for growth. A common pattern uses small public subnets and large private ones.

| Tier | Suggested size | Usable addresses | Why |
|---|---|---|---|
| Public | /24 | 251 | Only load balancer nodes and NAT gateways live here |
| App or Kubernetes | /20 or /19 | 4,091 or 8,187 | Auto scaling and pods consume addresses fast |
| Data | /24 | 251 | Few databases, but each needs a subnet per zone |
| Endpoints | /26 or /27 | 59 or 27 | Interface endpoints take one address per zone each |

> **Note**
> 
> Leave gaps in the plan. Esha kept 10.20.64.0 to 10.20.199.255 unused so new tiers, such as a separate Kubernetes subnet, can be added later without overlap.

---

## 5. Creating Subnets: AWS CLI and Terraform

#### With the AWS CLI

```bash
aws ec2 create-subnet --vpc-id vpc-0e7a3c5b9d1f24680 \
  --cidr-block 10.20.1.0/24 --availability-zone ap-south-1b \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=public-ap-south-1b}]' \
  --query 'Subnet.{Id:SubnetId,Az:AvailabilityZone,Cidr:CidrBlock,Free:AvailableIpAddressCount}'
```

*Create one subnet in zone 1b and print the useful fields.*

```plaintext
{
    "Id": "subnet-0f3b8d2a6c4e19570",
    "Az": "ap-south-1b",
    "Cidr": "10.20.1.0/24",
    "Free": 251
}
```

```bash
aws ec2 modify-subnet-attribute --subnet-id subnet-0f3b8d2a6c4e19570 --map-public-ip-on-launch
```

*Only for public subnets: new instances here get a public IPv4 address automatically. New subnets have this off.*

#### With Terraform

Writing nine subnets by hand invites typos. Terraform's built in `cidrsubnet(prefix, newbits, netnum)` function calculates each range, and `for_each` creates one subnet per zone.

```hcl
locals {
  azs = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "policy-vpc" }
}

resource "aws_subnet" "public" {
  for_each                = { for i, az in local.azs : az => i }
  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.key
  cidr_block              = cidrsubnet(aws_vpc.main.cidr_block, 8, each.value)
  map_public_ip_on_launch = true
  tags                    = { Name = "public-${each.key}", Tier = "public" }
}

resource "aws_subnet" "app" {
  for_each          = { for i, az in local.azs : az => i }
  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 4, each.value + 1)
  tags              = { Name = "app-${each.key}", Tier = "app" }
}

resource "aws_subnet" "data" {
  for_each          = { for i, az in local.azs : az => i }
  vpc_id            = aws_vpc.main.id
  availability_zone = each.key
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 8, each.value + 200)
  tags              = { Name = "data-${each.key}", Tier = "data" }
}

resource "aws_db_subnet_group" "main" {
  name       = "policy-db"
  subnet_ids = [for s in aws_subnet.data : s.id]
}
```

*Adding 8 bits to a /16 gives /24s; adding 4 bits gives /20s. netnum picks which block.*

You can check what `cidrsubnet` returns without touching AWS by running `terraform console`.

```bash
echo 'cidrsubnet("10.20.0.0/16", 4, 1)' | terraform console
echo 'cidrsubnet("10.20.0.0/16", 8, 200)' | terraform console
```

```plaintext
"10.20.16.0/20"
"10.20.200.0/24"
```

![The subnet layout Esha built, as a grid. At the top a black node, policy-vpc 10.20.0.0/16 with three zones and three tiers. First row, the public tier: Public 1a 10.20.0.0/24, Public 1b 10.20.1.0/24 and Public 1c 10.20.2.0/24. Second row, the app tier in yellow: App 1a 10.20.16.0/20, App 1b 10.20.32.0/20 and App 1c 10.20.48.0/20. Third row, the data tier: Data 1a 10.20.200.0/24, Data 1b 10.20.201.0/24, and Data 1c 10.20.202.0/24 in grey as the spare. Arrows run down the middle column from the VPC to Public 1b, App 1b and Data 1b.](../images/aws-subnets/1796033911826-116425870.png)

*Columns are zones, rows are tiers: load balancers and NAT gateways in public, EC2 in app, RDS in data. Losing one column still leaves two working copies.*

---

## 6. Services That Need Subnets in Several Zones

Many managed services refuse to start with subnets in only one zone. That is AWS protecting you from Esha's outage.

| Service | Subnet requirement | What you see if you ignore it |
|---|---|---|
| Application Load Balancer | At least two subnets in two different zones | Error asking for subnets in two Availability Zones |
| RDS DB subnet group | Subnets covering at least two zones | DBSubnetGroupDoesNotCoverEnoughAZs |
| EC2 Auto Scaling group | One or more subnets; spread needs several zones | Works, but every instance lands in one zone |
| Amazon EKS cluster | Subnets in at least two zones | Cluster creation is rejected |
| Interface VPC endpoint | One subnet per zone you want served | Clients in other zones cross zones or fail |

Esha's original RDS error looked like this:

```plaintext
An error occurred (DBSubnetGroupDoesNotCoverEnoughAZs) when calling the CreateDBSubnetGroup operation: The DB subnet group doesn't meet Availability Zone (AZ) coverage requirement. Current AZ coverage: ap-south-1a. Add subnets to cover at least 2 AZs.
```

> 💡 **Spread by default**
> 
> Whenever you pass subnets to a service, pass one per zone and at least two zones. An Auto Scaling group given three subnets balances instances across them and replaces lost capacity in the healthy zones on its own.

---

## 7. Esha's Rebuild, Done Properly

Esha rebuilt the network in Terraform over one sprint and moved workloads with about 10 minutes of planned downtime.

1. **Map the zones:** listed zone names and AZ IDs for the account, then chose all three Mumbai zones.
2. **Create nine subnets:** public, app and data in each zone using `cidrsubnet`, with a gap left for future tiers.
3. **Attach route tables:** public subnets to a table with the internet gateway, app subnets to per zone tables with a NAT gateway, data subnets to a table with only the local route.
4. **Spread the app:** an Auto Scaling group across the three app subnets behind an Application Load Balancer in the three public subnets.
5. **Fix the database:** a DB subnet group over the data subnets, then RDS Multi AZ with the standby in another zone.
6. **Check the result:** listed every subnet with its free addresses.

```bash
aws ec2 describe-subnets --filters Name=vpc-id,Values=vpc-0e7a3c5b9d1f24680 \
  --query 'Subnets[].[Tags[?Key==`Name`]|[0].Value,AvailabilityZone,CidrBlock,AvailableIpAddressCount]' \
  --output text | sort
```

```plaintext
app-ap-south-1a	ap-south-1a	10.20.16.0/20	4085
app-ap-south-1b	ap-south-1b	10.20.32.0/20	4086
app-ap-south-1c	ap-south-1c	10.20.48.0/20	4086
data-ap-south-1a	ap-south-1a	10.20.200.0/24	250
data-ap-south-1b	ap-south-1b	10.20.201.0/24	250
data-ap-south-1c	ap-south-1c	10.20.202.0/24	251
public-ap-south-1a	ap-south-1a	10.20.0.0/24	248
public-ap-south-1b	ap-south-1b	10.20.1.0/24	248
public-ap-south-1c	ap-south-1c	10.20.2.0/24	248
```

Four months later one zone had trouble again. The load balancer stopped sending traffic to the unhealthy zone, the Auto Scaling group launched replacements in the other two, and renewals carried on. Customers never noticed. Esha found out from a CloudWatch alarm, not from an angry support queue.

---

## 8. Common Myths

**✅ Pros**

- Reality: a subnet always lives in exactly one Availability Zone.
- Reality: the route table decides public or private, not a setting or a name.
- Reality: subnets cannot be resized; you create a new one and move resources.
- Reality: ap-south-1a in your account can be a different physical zone in another account.

**❌ Cons**

- Myth: one large subnet can stretch across all zones of the Region.
- Myth: there is a public or private switch when you create a subnet.
- Myth: you can grow a full subnet by editing its CIDR.
- Myth: zone names mean the same physical zone in every account.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Everything in one subnet in one zone | One zone problem takes the whole app down | One subnet per tier per zone, in at least two zones |
| Tiny /27 subnets for apps | Auto scaling and pods run out of addresses | Use /20 or larger for app and Kubernetes tiers |
| Leaving subnets on the main route table | Changes to the main table silently affect them | Explicitly associate every subnet with a named table |
| Turning on auto assign public IP everywhere | Private servers get public IPs and a bill | Enable it only on public subnets |
| Hand typing every CIDR | Overlaps and gaps creep in | Use cidrsubnet in Terraform or a script |

---

## 10. Interview Questions on This Topic

Subnet questions usually lead into high availability design, so expect follow ups.

| Question | What a strong answer includes |
|---|---|
| Can a subnet span Availability Zones? | No, one subnet per zone; spread by using several subnets |
| What makes a subnet public? | Its route table sends 0.0.0.0/0 to an internet gateway |
| How many usable IPs in a /24 subnet? | 251, because AWS reserves five |
| Which route table does a new subnet use? | The main route table, until you associate another |
| How would you lay out subnets for a web app? | Public, app and data tiers in each of three zones, sized for growth |

#### A weak answer and a strong one

> Subnets divide the VPC into smaller networks. We usually make a public one and a private one.

> A subnet is a slice of the VPC CIDR in exactly one Availability Zone, and its route table decides whether it is public, private or isolated. For a web app I create public, app and data subnets in each of three zones with cidrsubnet in Terraform, put the ALB in the public ones, an Auto Scaling group in the app ones and an RDS Multi AZ subnet group in the data ones. I did this after an app in a single subnet went down for 52 minutes when one zone failed.

The strong answer links subnets to zones and routing, gives a concrete layout, and shows the candidate learned it from a real failure.

---

## 11. Try This Today

Subnets, route tables and VPCs are free. Skip NAT gateways to keep the bill at zero.

- **Find your zones:** run the `describe-availability-zones` command above in AWS CloudShell and note your AZ IDs.
- **Build a grid:** in a test VPC `10.60.0.0/16`, create a public `/24` and an app `/20` in each of two zones.
- **Prove the rule:** try to create a load balancer with only one subnet and read the error, then add the second subnet.
- **Practise cidrsubnet:** run `terraform console` and work out the third /20 and the tenth /24 inside `10.60.0.0/16`, then clean up the test VPC.

---

## 12. Key Takeaways

- A subnet is a slice of the VPC CIDR that lives in exactly one Availability Zone.
- The subnet you pick decides the zone, the IP address and the route table for a resource.
- Route tables make a subnet public, private or isolated; unassociated subnets use the main table.
- Build one subnet per tier per zone, keep public subnets small and app subnets large.
- Load balancers, RDS subnet groups and EKS need subnets in at least two zones.
- Next up is **Public vs Private Subnets**, which shows exactly what puts a subnet on the internet and what belongs in each kind.
