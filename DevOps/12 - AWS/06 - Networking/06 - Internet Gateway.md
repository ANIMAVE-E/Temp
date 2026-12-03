# Internet Gateway

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-internet-gateway

Vanya was the DevOps engineer at an edtech startup in Indore that ran online mock tests. A state level scholarship test was booked for a Sunday at 9 AM, with 18,000 students expected in the first ten minutes. To keep it away from the everyday platform, Vanya built a fresh VPC on Saturday night in the AWS console: a VPC, subnets, a route table, an internet gateway and six EC2 instances for the exam app. Everything showed green, and Vanya went to sleep at 1 AM.

At 7:20 AM the smoke test failed. The instances could not pull the exam app's container image, `dnf` hung, and SSH from the office timed out. The team lead was on the phone every ten minutes. Vanya opened the VPC console and saw it: the internet gateway's state was *Detached*. Creating a gateway in the console does not connect it to anything. Even after attaching it, two more missing pieces had to be found before the first student could log in.

This lesson covers the internet gateway end to end: what it does, how it turns private addresses into public ones, and every step needed before traffic actually flows.

![Map of this topic. At the top is a black header node, Internet Gateway, pointing to six parts. What it is, the VPC's door to the internet. CLI and Terraform, create, attach and route. Address translation, private IP to public IP. Exam morning outage, Vanya's detached gateway. IGW vs NAT vs EIGW, which gateway when. And interview questions, what they really ask.](../images/aws-internet-gateway/1796033406683-725671065.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Internet Gateway Is

> 💡 **In one line**
> 
> An internet gateway is a managed AWS component you attach to a VPC so that resources with public IP addresses can send traffic to the internet and receive traffic from it.

A new VPC is completely sealed off from the internet. The internet gateway, or IGW, is the only door for direct, two way internet traffic. It does two jobs:

- **A route target:** public subnets point `0.0.0.0/0` (and `::/0` for IPv6) at it in their route tables.
- **Address translation for IPv4:** it maps each instance's private IPv4 address to its public IPv4 or Elastic IP, one to one, in both directions.

AWS runs it for you. It is horizontally scaled, redundant and highly available, and it imposes no bandwidth limit of its own. You never patch it, size it or put two of them in for safety. A VPC can have only one internet gateway attached, and a gateway can be attached to only one VPC at a time.

The default VPC in every Region already has one attached, which is why instances there just work. In a VPC you create, you add it yourself.

---

## 2. How It Translates Addresses

Here is the part that surprises people. An EC2 instance never knows its own public IPv4 address. The operating system only has the private one. The internet gateway rewrites addresses on the way out and on the way back.

![Address translation through an internet gateway. Top row: the instance sends a packet from 10.40.1.25, the yellow node shows the internet gateway rewriting the source to 13.235.71.40, and the website sees 13.235.71.40. Second row: the reply returns to 13.235.71.40, the yellow node shows the internet gateway rewriting the target address to 10.40.1.25, and the black final node shows the instance getting the reply while knowing only its private IP.](../images/aws-internet-gateway/1796033407986-716472630.png)

*The public address lives in the gateway's mapping, not on the instance.*

You can see this yourself. On an Amazon Linux 2023 instance the network interface only shows the private address; your interface name and numbers may differ.

```bash
ip -4 addr show ens5
```

```plaintext
2: ens5: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9001 qdisc mq state UP group default qlen 1000
    altname enp0s5
    inet 10.40.1.25/24 metric 512 brd 10.40.1.255 scope global dynamic ens5
       valid_lft 3412sec preferred_lft 3412sec
```

To learn the public address from inside, ask the instance metadata service using an IMDSv2 token.

```bash
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/public-ipv4
```

```plaintext
13.235.71.40
```

IPv6 works differently. IPv6 addresses in a VPC are globally unique, so the gateway routes them without any translation, and the instance sees its IPv6 address directly.

---

## 3. Creating and Attaching One in the CLI

Getting traffic to flow takes a fixed sequence. Skip any step and nothing works, with no error message telling you which piece is missing.

![The steps before internet traffic flows. Top row: create the gateway, whose state is detached. Attach it to the VPC, one gateway per VPC, in yellow. Add a route for 0.0.0.0/0 to the igw, also yellow. Second row: a public IP on the instance, from auto assign or an Elastic IP. Security group and NACL rules allow the port, such as 443 or 22. The black final node says internet traffic flows in both directions.](../images/aws-internet-gateway/1796033409470-147947570.png)

*Vanya's exam VPC had done only the first step.*

The outputs below are from AWS CLI v2 in ap-south-1; your IDs will differ.

#### Create and check the state

```bash
aws ec2 create-internet-gateway \
  --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=exam-igw}]' \
  --query 'InternetGateway.InternetGatewayId' --output text
```

```plaintext
igw-0a4f7c2e9b13d6850
```

```bash
aws ec2 describe-internet-gateways \
  --internet-gateway-ids igw-0a4f7c2e9b13d6850 \
  --query 'InternetGateways[].[InternetGatewayId,Attachments[0].State,Attachments[0].VpcId]' \
  --output text
```

```plaintext
igw-0a4f7c2e9b13d6850	None	None
```

*No attachment yet. The console shows this as Detached.*

#### Attach it and add the route

```bash
aws ec2 attach-internet-gateway \
  --internet-gateway-id igw-0a4f7c2e9b13d6850 \
  --vpc-id vpc-0e2b7d4c91a3f5068

aws ec2 create-route \
  --route-table-id rtb-0c8e1f3a7d2b49650 \
  --destination-cidr-block 0.0.0.0/0 \
  --gateway-id igw-0a4f7c2e9b13d6850
```

*`attach-internet-gateway` prints nothing on success; `create-route` prints `"Return": true`.*

Run the describe command again and the attachment state reads `available`, which is how the API says attached.

```plaintext
igw-0a4f7c2e9b13d6850	available	vpc-0e2b7d4c91a3f5068
```

#### Detaching has a safety check

AWS refuses to detach a gateway while anything in the VPC still has a public IP or Elastic IP mapped, so you cannot cut off running public servers by accident.

```plaintext
An error occurred (DependencyViolation) when calling the DetachInternetGateway operation: Network vpc-0e2b7d4c91a3f5068 has some mapped public address(es). Please unmap those public address(es) before detaching the gateway.
```

---

## 4. The Same Setup in Terraform

In Terraform the attachment is not a separate step. Setting `vpc_id` on the gateway creates it and attaches it together, which removes Vanya's mistake entirely.

```hcl
resource "aws_vpc" "exam" {
  cidr_block                       = "10.40.0.0/16"
  assign_generated_ipv6_cidr_block = true

  tags = {
    Name = "exam-vpc"
  }
}

resource "aws_internet_gateway" "exam" {
  vpc_id = aws_vpc.exam.id

  tags = {
    Name = "exam-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.exam.id

  tags = {
    Name = "exam-public-rt"
  }
}

resource "aws_route" "ipv4_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.exam.id
}

resource "aws_route" "ipv6_internet" {
  route_table_id              = aws_route_table.public.id
  destination_ipv6_cidr_block = "::/0"
  gateway_id                  = aws_internet_gateway.exam.id
}

resource "aws_egress_only_internet_gateway" "exam" {
  vpc_id = aws_vpc.exam.id
}
```

*Checked with `terraform fmt` and `terraform validate`. Subnets and their associations are left out for space.*

- **aws_internet_gateway:** created and attached in one resource because `vpc_id` is set.
- **Two routes:** one for all IPv4 and one for all IPv6, both to the same gateway.
- **aws_egress_only_internet_gateway:** for private subnets that need outbound IPv6 only; their tables would point `::/0` at it.

---

## 5. Internet Gateway vs NAT Gateway vs Egress Only Gateway

|  | Internet gateway | NAT gateway | Egress only internet gateway |
|---|---|---|---|
| Traffic direction | In and out | Out only, replies allowed back | Out only, replies allowed back |
| IP version | IPv4 and IPv6 | IPv4 (plus NAT64 for IPv6) | IPv6 only |
| Lives in | Attached to the VPC | A public subnet in one zone | Attached to the VPC |
| Used by | Public subnets | Private subnets | Private IPv6 subnets |
| Hourly charge | None | Yes, plus per GB processed | None |
| Needs public IP on instance | Yes, for IPv4 | No | No |

A NAT gateway does not replace an internet gateway. It sits in a public subnet and sends its own traffic out through the internet gateway, so a VPC using NAT still needs an IGW.

> 💡 **Free door, paid traffic**
> 
> The gateway itself costs nothing, but traffic through it is not free. Data transfer out to the internet is billed per GB after a small monthly free allowance, and every public IPv4 address costs about 0.005 dollars an hour. For a big public launch, the bill comes from bytes and addresses, never from the IGW. Organisations that want hard control can also turn on VPC Block Public Access, a setting that blocks traffic through internet gateways across a Region.

---

## 6. Vanya's Fix, Step by Step

1. **Attach the gateway:** 7:26 AM, `attach-internet-gateway`. Still nothing worked.
2. **Check the route:** the subnets were explicitly associated with `exam-public-rt`, which held only the local route. Adding `0.0.0.0/0` to the gateway fixed the route, but SSH still timed out.
3. **Check public IPs:** the subnets had auto assign public IPv4 turned off, so the six app servers had only private addresses.
4. **Fix the design, not just the symptom:** instead of giving each server a public IP, Vanya put an internet facing Application Load Balancer in two public subnets and kept the app servers private.
5. **Verify from outside:** `curl -I` to the load balancer's DNS name from a phone hotspot returned `HTTP/1.1 200 OK` at 8:12 AM.
6. **Write it down:** the exam VPC was rebuilt in Terraform the next week, where the gateway attaches itself.

The test opened at 9 AM sharp. About 17,600 students logged in within twelve minutes, and the six app servers stayed under 40 percent CPU. The post incident note had one line in bold: a gateway that says Detached is not a gateway yet.

---

## 7. Common Myths

**✅ Pros**

- Reality: AWS scales the internet gateway for you; one per VPC is all you can have and all you need.
- Reality: attaching a gateway changes nothing until a route table points at it.
- Reality: the gateway has no hourly charge; you pay for data transfer and public IPv4 addresses.
- Reality: an instance never sees its public IPv4 address; the gateway maps it.

**❌ Cons**

- Myth: a busy VPC needs extra internet gateways for bandwidth or redundancy.
- Myth: once the gateway is attached, every subnet has internet access.
- Myth: the internet gateway is a big line item on the AWS bill.
- Myth: the public IP is configured on the instance's network interface.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating the gateway but not attaching it | It sits Detached and nothing reaches the internet | Attach it, or use Terraform where vpc_id attaches it |
| Attaching without a route | Subnets stay private | Add 0.0.0.0/0 to the igw in the public route table |
| Forgetting public IPs | Instances in a public subnet stay unreachable | Use a load balancer, or assign public IPs on purpose |
| Giving every server a public IP | Larger attack surface and extra IPv4 charges | Keep servers private behind a load balancer and NAT |
| Expecting NAT to work without an IGW | NAT traffic has no way out | Keep the IGW attached when using a NAT gateway |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does an internet gateway do? | Route target for internet traffic and one to one NAT for public IPv4 |
| How many per VPC? Does it need scaling? | One; AWS manages scaling, redundancy and availability |
| Gateway attached, instance unreachable. Why? | Missing route, no public IP, or SG and NACL rules |
| IGW vs NAT gateway? | IGW is two way for public resources; NAT is outbound only for private ones and itself uses the IGW |
| How does IPv6 differ? | No translation; egress only gateway for outbound only IPv6 |

#### A weak answer and a strong one

> An internet gateway connects the VPC to the internet. You create it and then instances can access the internet.

> An internet gateway is a managed, horizontally scaled component, one per VPC. It is the target for 0.0.0.0/0 in public route tables and does one to one translation between an instance's private IPv4 and its public or Elastic IP, so the instance itself never sees the public address. Traffic only flows once it is attached, routed to, the instance has a public IP, and security groups and NACLs allow the port. I once lost nearly an hour on an exam morning to a gateway that was created but never attached.

The strong answer explains translation, lists every required piece and ends with real experience.

---

## 10. Try This Today

Do this in about 20 minutes. Internet gateways are free, and a t3.micro or t2.micro instance is within the free tier for eligible accounts.

- **Create:** a VPC, one subnet with auto assign public IPv4 on, and a route table associated with it.
- **Launch:** a small instance with SSH allowed only from your IP. SSH times out.
- **Create the gateway:** with the CLI and run `describe-internet-gateways`. Note the empty attachment.
- **Attach, then route:** try SSH after each step and notice it only works once both are done.
- **Look inside:** run `ip -4 addr` and the metadata command from section 2, compare the two addresses, then delete everything.

---

## 11. Key Takeaways

- An internet gateway is the VPC's only door for two way internet traffic, with one per VPC and no scaling for you to manage.
- Traffic flows only when the gateway is attached, a route points at it, the instance has a public IP and firewalls allow the port.
- The gateway maps private IPv4 to public IPv4 one to one; instances never see their public address.
- IPv6 needs no translation, and an egress only internet gateway gives private IPv6 subnets outbound access.
- The gateway is free; data transfer and public IPv4 addresses are what you pay for.
- Next up is **NAT Gateway**, which shows how servers in private subnets reach the internet for updates and APIs without anyone being able to connect to them.
