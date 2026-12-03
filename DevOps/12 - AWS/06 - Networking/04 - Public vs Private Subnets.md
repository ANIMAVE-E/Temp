# Public vs Private Subnets

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-public-vs-private-subnets

Harsh was the only DevOps engineer at a home decor brand in Jaipur that sold online to about 3.4 lakh customers. The AWS setup had been built in a hurry before Harsh joined: one VPC in Mumbai, subnets with tidy names like `public-web-1a` and `private-db-1a`, and a PostgreSQL database running on an EC2 instance in the subnet called private.

Then the quarterly security audit came back. A testing firm from Pune had connected to port 5432 on a public IP address that belonged to the database server. The PostgreSQL logs showed about 9,000 failed login attempts from bot addresses over three days. Nobody had got in, but the finding was marked critical and the founders wanted an answer by Monday. How could anything reach a server in a private subnet?

The answer took ten minutes to find. The subnet was private only in its name. Its route table had a route to the internet gateway, the subnet handed out public IPs automatically, and someone had once opened 5432 to the world in the security group for a quick test. This lesson explains exactly what makes a subnet public or private, so a name never fools you again.

![Map of this topic. At the top is a black header node, Public vs Private Subnets, pointing to six parts. What makes it public, one route to the IGW. Check and build, AWS CLI and Terraform. Three things for internet, gateway, route and public IP. An exposed database, Harsh's audit finding. What goes where, ALB public and database private. And interview questions, what they really ask.](../images/aws-public-vs-private-subnets/1796033067459-933322559.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Makes a Subnet Public or Private

> 💡 **In one line**
> 
> A public subnet is a subnet whose route table sends internet traffic (0.0.0.0/0) to an internet gateway; a private subnet has no such route, so nothing inside it can be reached directly from the internet.

AWS has no checkbox called "public subnet". The only thing that technically decides it is the **route table** the subnet is associated with. If that route table has a route whose target starts with `igw-`, the subnet is public. If it does not, the subnet is private.

Names, tags and CIDR ranges mean nothing to the network. A subnet tagged `private-db-1a` with a route to an internet gateway is a public subnet. That one fact caused Harsh's audit finding.

For IPv6 the rule is the same: a `::/0` route to an internet gateway makes a subnet public.

---

## 2. The Three Things an Instance Needs to Reach the Internet

A public subnet is necessary but not enough. For an instance to be reachable from the internet, all of these must be true.

![Decision flow for whether an instance is reachable from the internet. First question: is an internet gateway attached to the VPC, one per VPC. If no, it is not reachable, no way in or out. If yes, the yellow key question: does the subnet's route table have a route for 0.0.0.0/0 to the igw. If no, it is a private subnet with no direct internet path. If yes: does the instance have a public IPv4 or Elastic IP. If no, it is in a public subnet but unreachable, there is nothing to connect to. If yes: does the security group allow it, and the NACL too. If yes, the black final node says it is reachable from the internet, on that port only.](../images/aws-public-vs-private-subnets/1796033068646-584089579.png)

*Every answer must be yes for traffic from the internet to reach an instance.*

- **An internet gateway attached to the VPC:** the VPC's single door to the internet.
- **A route to that gateway:** `0.0.0.0/0 → igw-...` in the route table of the instance's subnet.
- **A public address:** a public IPv4 address assigned at launch, or an Elastic IP.
- **Firewall rules that allow it:** the security group on the instance and the network ACL on the subnet.

The subnet setting **Auto assign public IPv4 address** (`MapPublicIpOnLaunch` in the API) decides whether new instances get a public IP by default. Subnets in the default VPC have it turned on. Subnets you create have it off unless you change it.

> **Note**
> 
> Since February 2024 AWS charges about 0.005 US dollars per hour for every public IPv4 address, roughly 3.65 dollars a month each. Private servers are now cheaper as well as safer.

---

## 3. What Goes in Each Subnet

Put something in a public subnet only if the internet must start connections to it, or it carries traffic out to the internet. Everything else goes private.

| Resource | Subnet | Why |
|---|---|---|
| Application Load Balancer (internet facing) | Public | Customers connect to it directly on 443 |
| NAT gateway | Public | It needs the internet gateway route to send private traffic out |
| Bastion host, if you still use one | Public | Admins SSH to it; better replaced by Session Manager |
| EC2 or ECS app servers | Private | Only the load balancer should talk to them |
| RDS, Aurora, self managed databases | Private | Only the app tier should reach port 3306 or 5432 |
| Lambda functions attached to a VPC | Private | Lambda network interfaces never get public IPs |

Private does not mean cut off. Every route table has a `local` route for the whole VPC, so private servers still talk to the load balancer and each other. Through a NAT gateway they can also call package mirrors or payment APIs, while nobody outside can start a connection to them.

---

## 4. Checking a Subnet With the AWS CLI

Never trust the name. The outputs below are from AWS CLI v2 in ap-south-1; your IDs will differ.

#### Which subnets hand out public IPs?

```bash
aws ec2 describe-subnets \
  --filters Name=vpc-id,Values=vpc-0c4e1a7b9d2f53816 \
  --query 'Subnets[].[Tags[?Key==`Name`]|[0].Value,SubnetId,CidrBlock,MapPublicIpOnLaunch]' \
  --output text
```

*The JMESPath query picks the Name tag, ID, CIDR and the auto assign setting for each subnet.*

```plaintext
public-web-1a	subnet-07b2e9c4a1f3d5068	10.0.1.0/24	True
private-db-1a	subnet-0e5a3c71b9d2f4086	10.0.11.0/24	True
private-app-1a	subnet-0a9d4e2c7b1f63058	10.0.21.0/24	False
```

The second line is the first warning sign: a private named subnet handing out public IPs.

#### Which routes does that subnet actually use?

```bash
aws ec2 describe-route-tables \
  --filters Name=association.subnet-id,Values=subnet-0e5a3c71b9d2f4086 \
  --query 'RouteTables[].Routes[].[DestinationCidrBlock,GatewayId,State]' \
  --output text
```

This prints nothing. The subnet has **no explicit association**, so it silently uses the VPC's **main route table**, which you look up separately.

```bash
aws ec2 describe-route-tables \
  --filters Name=vpc-id,Values=vpc-0c4e1a7b9d2f53816 Name=association.main,Values=true \
  --query 'RouteTables[].Routes[].[DestinationCidrBlock,GatewayId,State]' \
  --output text
```

```plaintext
10.0.0.0/16	local	active
0.0.0.0/0	igw-0d81f6a2c4b97e350	active
```

The main route table sends `0.0.0.0/0` to an internet gateway, so every subnet without its own association, including `private-db-1a`, is public. This is what Harsh found.

#### Turn off public IPs for a subnet

```bash
aws ec2 modify-subnet-attribute \
  --subnet-id subnet-0e5a3c71b9d2f4086 \
  --no-map-public-ip-on-launch
```

*This affects only instances launched later.*

---

## 5. Building Both Kinds in Terraform

In code the difference is one route block. Here is a minimal pair in one Availability Zone; production repeats them in at least two.

```hcl
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "shop-prod"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-1a"
  }
}

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "ap-south-1a"

  tags = {
    Name = "private-1a"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "public-rt"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "private-rt"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}
```

*Checked with `terraform fmt` and `terraform validate`.*

- **map_public_ip_on_launch:** only on the public subnet.
- **aws_route_table.public:** its one route makes `public-1a` public.
- **aws_route_table.private:** only the automatic local route; a NAT route comes later.
- **Explicit associations:** nothing depends on the main route table.

---

## 6. How Traffic Flows in a Two Tier Layout

Almost every AWS web application ends up with this layout.

![Traffic flow in a two tier layout. Top row: a customer browser opens https://shop.example.in, the traffic enters through the internet gateway, the VPC's front door, highlighted yellow, and reaches the load balancer in a public subnet on port 443. The load balancer forwards to the second row: app servers in a private subnet on port 8080, highlighted yellow, which talk to PostgreSQL in a private subnet on port 5432, shown as the black final node. A dotted line labelled apt and API calls goes from the app servers to a NAT gateway in a public subnet, which is outbound only.](../images/aws-public-vs-private-subnets/1796033069875-242575916.png)

*Requests enter through the load balancer. Private servers go out only through NAT.*

|  | Public subnet | Private subnet |
|---|---|---|
| Route for 0.0.0.0/0 | Internet gateway (igw-) | NAT gateway (nat-) or none |
| Instances get public IPs | Usually yes | No |
| Internet can start a connection in | Yes, if SG and NACL allow | No |
| Instances can reach the internet | Yes, directly | Only through NAT or not at all |
| Typical residents | ALB, NAT gateway, bastion | App servers, databases, caches |

> 💡 **Two layers, not one**
> 
> Subnet placement decides whether the internet can reach a server at all. Security groups decide which ports and sources are allowed. Harsh's team had neither: the subnet was public and the security group was open. Use both, so one mistake alone never exposes a database.

---

## 7. Harsh's Fix, Step by Step

Harsh had the weekend: fix the exposure first, then rebuild so it could not happen again.

1. **Stop the bleeding:** removed the `0.0.0.0/0` rule on port 5432 from the database security group and allowed 5432 only from the app servers' security group.
2. **Fix the main route table:** created a separate `public-rt` with the internet gateway route, explicitly associated the two web subnets with it, then deleted the internet route from the main route table.
3. **Turn off auto assign:** ran `modify-subnet-attribute --no-map-public-ip-on-launch` on every private subnet.
4. **Move the database:** took a snapshot, restored it to an RDS for PostgreSQL instance in two private subnets with *Publicly accessible* set to No, and switched the app's connection string.
5. **Prove it from outside:** from a MacBook on a mobile hotspot, `nc -vz -w 5` against the old public IP on 5432 timed out.
6. **Codify it:** imported the VPC into Terraform so every new subnet has an explicit route table association in code review.

The connection test from the MacBook looked like this.

```plaintext
nc: connectivity test to 13.235.48.112 port 5432 [tcp/postgresql] failed: Operation timed out
```

On Monday Harsh sent the founders the before and after route tables. The retest came back clean, and releasing six unneeded public IPv4 addresses saved about 22 dollars a month.

---

## 8. Common Myths

**✅ Pros**

- Reality: only the route table decides it. A subnet with a route to an internet gateway is public, whatever it is called.
- Reality: an instance in a public subnet without a public IP cannot be reached from the internet.
- Reality: private servers still reach the internet outbound through a NAT gateway.
- Reality: subnets without an explicit association follow the main route table, so a change there affects them all.

**❌ Cons**

- Myth: naming a subnet private, or picking a 10.x range, makes it private.
- Myth: everything in a public subnet is exposed to the internet.
- Myth: a private subnet can never download updates or call external APIs.
- Myth: editing the main route table only affects the subnets you are thinking about.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting the subnet name | A private named subnet is public in reality | Check the route table the subnet actually uses |
| Leaving subnets on the main route table | One edit to main changes many subnets at once | Explicitly associate every subnet with a named table |
| Auto assign public IP on private subnets | Servers get public IPs and a monthly charge | Turn it off on every private subnet |
| Putting the database in a public subnet | One open security group rule exposes it | Private subnets plus SG rules that reference the app SG |
| One public and one private subnet only | A single Availability Zone failure takes the app down | Create each tier in at least two zones |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a subnet public? | Its route table has 0.0.0.0/0 pointing to an internet gateway, nothing else |
| Is an instance in a public subnet always reachable? | No, it also needs a public IP and SG and NACL rules that allow the port |
| How does a private server download patches? | Outbound through a NAT gateway in a public subnet, or through VPC endpoints for AWS services |
| Where do you put an ALB, app and database? | ALB public, app and database private, each across two or more AZs |
| A subnet shows no route table association. Why? | It uses the main route table implicitly |

#### A weak answer and a strong one

> A public subnet is connected to the internet and a private subnet is not. We put web servers in public and databases in private.

> A subnet is public only because its route table sends 0.0.0.0/0 to an internet gateway. An instance there still needs a public IP and open security group rules to be reachable. Private subnets have no such route and go out through a NAT gateway. I once found a database in a subnet named private that was actually using the main route table with an internet route, so now I always check the effective route table, not the name.

The strong answer names the mechanism, separates subnet from instance, and shows real experience with the main route table trap.

---

## 11. Try This Today

Build a public and a private subnet and prove the difference in about 30 minutes. VPCs, subnets, route tables and internet gateways cost nothing; a t3.micro or t2.micro instance is within the free tier for eligible accounts.

- **Create:** a VPC with `10.0.0.0/16`, an internet gateway attached to it, and two subnets in one zone.
- **Route:** create `public-rt` with `0.0.0.0/0` to the gateway and associate only the first subnet with it.
- **Launch:** one small instance in each subnet with a public IP, and a security group that allows SSH only from your own IP.
- **Test:** SSH to the public one works. SSH to the private one times out, even though it has a public IP.
- **Inspect:** run the `describe-route-tables` commands from section 4 and match the output to what you saw, then delete everything.

---

## 12. Key Takeaways

- A subnet is public only because its route table sends 0.0.0.0/0 to an internet gateway. Names and tags change nothing.
- Reaching an instance from the internet needs an attached gateway, that route, a public IP and firewall rules that allow the port.
- Subnets without an explicit association use the main route table, so always associate them on purpose.
- Load balancers and NAT gateways go public; app servers, databases and caches go private, across at least two zones.
- Private does not mean isolated: the local route connects the VPC, and NAT gives outbound internet access.
- Next up is **Route Tables**, which looks closely at routes, targets, associations and how AWS picks the most specific route for every packet.
