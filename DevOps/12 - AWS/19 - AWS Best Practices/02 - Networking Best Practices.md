# Networking Best Practices

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-networking-best-practices

Esha was the platform engineer at a B2B payroll software company in Chennai, serving about 1,800 client companies from AWS Mumbai. During the monthly cost review the CFO circled one line: *NAT Gateway, about ₹1.8 lakh*. Esha dug in and found that roughly 38 TB a month was flowing through a single NAT gateway, and most of it was not internet traffic at all. It was the company's own pods pulling container images from ECR and writing reports to S3.

Two weeks later things got worse. A networking problem in one Availability Zone, `ap-south-1a`, lasted about 40 minutes. The app servers in zones 1b and 1c were healthy, but every private subnet sent its outbound traffic through that one NAT gateway in 1a. Salary files for 300 client companies could not reach the banks' SFTP servers, and the support team took calls until midnight. The VPC had been built in a hurry three years ago. Now Esha had to rebuild it properly.

![Map of this topic. A black header node, Networking Best Practices, points to six parts in a dashed box. Plan IP space, with no overlapping CIDRs. Subnets across AZs, public, private and data. Cheap, safe egress, with a NAT gateway per AZ and VPC endpoints. Traffic control with security groups, NACLs and WAF. Connect and observe, with Transit Gateway and Flow Logs. And interview questions, what they really ask.](../images/aws-networking-best-practices/1796024193337-964553833.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Networking Best Practices Mean on AWS

> 💡 **In one line**
> 
> AWS networking best practices mean designing VPCs with planned, non overlapping IP ranges, spreading every tier across at least two Availability Zones, keeping workloads in private subnets, sending traffic to AWS services through endpoints instead of the internet, and logging the traffic so problems can be traced.

Nearly every AWS service you have met in this course sits inside a **VPC**. A sloppy VPC rarely breaks on day one. It breaks later as a surprise bill, an outage in one zone that takes everything down, or a merger where two networks cannot be connected because both use `10.0.0.0/16`. Fixing a VPC after the fact means moving live workloads, so these choices are worth getting right early.

---

## 2. Plan Your IP Space Before the First VPC

Pick ranges from the private RFC 1918 blocks and give every VPC its own range that never overlaps with another VPC, your office network or a partner's network. Overlapping CIDRs cannot be peered or routed through Transit Gateway cleanly. Large organisations use **Amazon VPC IP Address Manager** (IPAM) to hand out ranges from a central pool.

| Network | CIDR | Notes |
|---|---|---|
| Office and VPN users | 192.168.0.0/16 | Never reuse this inside AWS |
| prod VPC, Mumbai | 10.20.0.0/16 | 65,536 addresses, room to grow |
| staging VPC, Mumbai | 10.21.0.0/16 | Same shape as prod, different range |
| dev VPC, Mumbai | 10.22.0.0/16 | Safe to peer with staging later |
| DR VPC, Hyderabad | 10.30.0.0/16 | Different second octet per region |

Remember that AWS reserves 5 addresses in every subnet: the network address, the VPC router, DNS, one for future use and the broadcast address. A `/24` gives you 251 usable IPs, not 256. With EKS, every pod usually takes a VPC IP, so private subnets need to be much larger than server counts suggest.

---

## 3. Subnet Layout Across Availability Zones

The standard production layout has three tiers, each repeated in three Availability Zones.

![Three tier VPC layout from top to bottom. A black node, the internet gateway, which only public subnets use, points to a row of three white public subnets in zones 1a, 1b and 1c, each holding the ALB and a NAT gateway. Below them is a row of three yellow private subnets in 1a, 1b and 1c holding app servers and pods. At the bottom is a black node, database subnets with RDS and no internet route.](../images/aws-networking-best-practices/1796024195282-627838080.png)

*Each tier exists in every AZ, so losing one zone takes out a third of capacity, not everything.*

- **Public subnets:** small, often `/24`. Only load balancers, NAT gateways and maybe a bastion live here. Their route table sends `0.0.0.0/0` to the internet gateway.
- **Private subnets:** large, often `/20` or bigger. EC2 instances, ECS tasks and EKS pods live here with no public IPs. Each one's default route points to the NAT gateway in the same AZ.
- **Database subnets:** RDS, ElastiCache and similar. No route to the internet at all.

Esha described the new prod VPC in Terraform with the widely used community VPC module, plus a free S3 gateway endpoint on the private route tables.

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "prod"
  cidr = "10.20.0.0/16"
  azs  = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]

  public_subnets   = ["10.20.0.0/24", "10.20.1.0/24", "10.20.2.0/24"]
  private_subnets  = ["10.20.16.0/20", "10.20.32.0/20", "10.20.48.0/20"]
  database_subnets = ["10.20.100.0/24", "10.20.101.0/24", "10.20.102.0/24"]

  enable_nat_gateway     = true
  single_nat_gateway     = false
  one_nat_gateway_per_az = true
  enable_dns_hostnames   = true
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.ap-south-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = module.vpc.private_route_table_ids
}
```

*`one_nat_gateway_per_az` creates three NAT gateways, one per zone, and points each private route table at its own zone's NAT.*

---

## 4. Cheap and Safe Egress: NAT per AZ and VPC Endpoints

A NAT gateway lives in one Availability Zone. If every private subnet points at the same one, that zone becomes a single point of failure, and traffic from other zones also pays cross AZ data charges. Esha's first check showed exactly that.

```bash
aws ec2 describe-route-tables \
  --filters Name=vpc-id,Values=vpc-0c1d2e3f4a5b6c7d8 \
  --query 'RouteTables[].[Tags[?Key==`Name`].Value|[0],Routes[?DestinationCidrBlock==`0.0.0.0/0`].NatGatewayId|[0]]' \
  --output text
```

*For each route table, print its Name tag and the NAT gateway its default route uses.*

```plaintext
prod-public	None
prod-private-ap-south-1a	nat-0a11b22c33d44e55f
prod-private-ap-south-1b	nat-0a11b22c33d44e55f
prod-private-ap-south-1c	nat-0a11b22c33d44e55f
```

All three private route tables used the same NAT. The bigger saving came from **VPC endpoints**, which let private subnets reach AWS services without going through NAT at all.

| Endpoint type | Services | Cost | How it works |
|---|---|---|---|
| Gateway endpoint | S3 and DynamoDB only | No charge | Adds a prefix list route to your route tables |
| Interface endpoint (PrivateLink) | ECR, STS, Secrets Manager, SSM, CloudWatch and many more | Hourly per AZ plus per GB | Puts an ENI with a private IP in your subnets |
| NAT gateway | Anything on the internet | Hourly plus per GB processed | Translates private IPs to its Elastic IP |

```bash
aws ec2 describe-vpc-endpoints \
  --filters Name=vpc-id,Values=vpc-0c1d2e3f4a5b6c7d8 \
  --query 'VpcEndpoints[].[ServiceName,VpcEndpointType,State]' --output text
```

*After the rebuild. ECR image pulls need both ECR interface endpoints and the S3 gateway endpoint, because image layers are stored in S3.*

```plaintext
com.amazonaws.ap-south-1.s3	Gateway	available
com.amazonaws.ap-south-1.ecr.api	Interface	available
com.amazonaws.ap-south-1.ecr.dkr	Interface	available
com.amazonaws.ap-south-1.sts	Interface	available
```

![How a pod in a private subnet reaches out, in two rows. Top row: a pod in private subnet 1b needs to call out, and its route table in 1b picks the most specific match, shown in yellow. Second row, three possible paths: S3 or DynamoDB through a free gateway endpoint, ECR, STS and Secrets Manager through an interface endpoint, and anything else through the NAT gateway in the same zone 1b, shown in black.](../images/aws-networking-best-practices/1796024199497-769010731.png)

*Traffic to AWS services should never need the NAT gateway.*

> **Note**
> 
> Every public IPv4 address on AWS, including the Elastic IP on each NAT gateway, has an hourly charge. Count public IPs during cost reviews, and keep app servers on private IPs only.

---

## 5. Traffic Control in Layers

| Control | Works at | Stateful? | Use it for |
|---|---|---|---|
| Security group | Each network interface | Yes | Main allow list; reference other groups, not IP ranges |
| Network ACL | Subnet boundary | No, both directions needed | Coarse deny rules, such as blocking a bad CIDR |
| AWS WAF | ALB, CloudFront, API Gateway | Inspects HTTP requests | SQL injection, bad bots, rate limits |
| AWS Network Firewall | Dedicated firewall subnets | Yes, with Suricata rules | Central egress filtering by domain |

The rule of thumb: the ALB security group allows 443 from the internet, the app group allows its port only from the ALB group, and the database group allows 5432 or 3306 only from the app group. No instance gets port 22 from `0.0.0.0/0`; use Systems Manager Session Manager instead.

---

## 6. Connecting VPCs and Seeing the Traffic

| Option | Best for | Watch out for |
|---|---|---|
| VPC peering | Two or three VPCs talking directly | Not transitive; the mesh grows fast |
| AWS Transit Gateway | Many VPCs, VPN and Direct Connect in one hub | Per attachment and per GB charges |
| AWS PrivateLink | Exposing one service, not a whole network | Works one direction, per service |

When something cannot connect, look before you guess. **VPC Flow Logs** record accepted and rejected connections, and **Reachability Analyzer** checks a path through route tables, security groups and NACLs without sending a single packet.

```bash
aws ec2 create-flow-logs --resource-type VPC \
  --resource-ids vpc-0c1d2e3f4a5b6c7d8 --traffic-type ALL \
  --log-destination-type s3 \
  --log-destination arn:aws:s3:::payroll-network-logs/flow/
aws ec2 create-network-insights-path \
  --source i-0aa11bb22cc33dd44 --destination i-0ee55ff66aa77bb88 \
  --protocol tcp --destination-port 5432
```

*Flow logs to S3 are the cheap option for long retention. A network insights path is then analysed with `start-network-insights-analysis`.*

A few lines from the flow logs, in the default format: version, account, interface, source, destination, ports, protocol, packets, bytes, start, end, action and status. Your values will differ.

```plaintext
2 111122223333 eni-0a1b2c3d4e5f60718 10.20.17.45 10.20.100.23 44120 5432 6 18 4210 1796020000 1796020060 ACCEPT OK
2 111122223333 eni-0f9e8d7c6b5a43210 185.220.101.7 10.20.0.12 51544 22 6 1 60 1796020000 1796020060 REJECT OK
```

---

## 7. Esha's Rebuild, Step by Step

1. **Planned the ranges:** new non overlapping CIDRs for prod, staging and dev, recorded in one shared sheet.
2. **Built the new VPC** with Terraform: three tiers in three AZs and one NAT gateway per AZ.
3. **Added endpoints:** the S3 gateway endpoint plus interface endpoints for ECR, STS and Secrets Manager.
4. **Moved workloads** one service at a time behind the same ALB, watching error rates during each move.
5. **Turned on Flow Logs** to S3 and checked NAT traffic in CloudWatch for a week.
6. **Ran a game day:** blocked traffic in 1a with a test NACL; zones 1b and 1c kept sending salary files.

> 💡 **The result**
> 
> NAT traffic fell from about 38 TB to about 4 TB a month, and the NAT related bill dropped from roughly ₹1.8 lakh to under ₹40,000, even with two extra NAT gateways. When the same kind of zone problem happened again months later, customers did not notice.

---

## 8. Common Myths

**✅ Pros**

- Reality: three NAT gateways cost a few thousand rupees a month; one zone outage costs far more.
- Reality: private subnets plus a load balancer serve the internet perfectly well.
- Reality: endpoints often pay for themselves by cutting NAT processing charges.
- Reality: re-addressing a live VPC is painful, so the CIDR plan matters on day one.

**❌ Cons**

- Myth: one NAT gateway is enough because AWS keeps it available.
- Myth: servers must be in public subnets to serve users.
- Myth: VPC endpoints are an extra cost you can skip.
- Myth: you can always change the IP range later.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using 10.0.0.0/16 everywhere | VPCs and offices cannot be connected later | Plan unique ranges, or use VPC IPAM |
| One NAT gateway for all zones | One zone failure cuts all outbound traffic | One NAT gateway per AZ |
| ECR and S3 traffic through NAT | Large per GB charges for internal traffic | Gateway and interface endpoints |
| Private subnets sized as /24 with EKS | Pods run out of IPs and stay Pending | Use /20 or larger, or a secondary CIDR |
| Debugging by changing rules at random | New holes, same problem | Read Flow Logs and run Reachability Analyzer |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you design a production VPC? | Unique CIDR, three AZs, public, private and data tiers, NAT per AZ, endpoints |
| Why one NAT gateway per AZ? | A NAT gateway is zonal; avoids a single point of failure and cross AZ charges |
| Gateway vs interface endpoint? | Gateway: S3 and DynamoDB, route based, free. Interface: ENI, many services, paid |
| Peering vs Transit Gateway? | Peering is direct and not transitive; TGW is a hub for many VPCs and on premises links |
| A pod cannot reach RDS. How do you debug? | Security groups, NACLs, routes, then Flow Logs and Reachability Analyzer |

#### A weak answer and a strong one

> I would create a VPC with public and private subnets and a NAT gateway so the private servers can reach the internet.

> I start with a unique CIDR, say 10.20.0.0/16, then public, private and database subnets in three AZs. Each private route table uses the NAT gateway in its own zone, so one zone failing does not cut egress everywhere. S3 goes through a free gateway endpoint and ECR through interface endpoints, which in my last project cut NAT traffic from 38 TB to 4 TB a month. Flow Logs go to S3 for debugging.

The strong answer explains why each choice exists and backs it with a real number.

---

## 11. Try This Today

Build a small best practice VPC in about 30 minutes, mostly free.

- **Create:** a VPC with `10.40.0.0/16` and public and private subnets in two AZs using the console's *VPC and more* wizard.
- **Skip the NAT:** set NAT gateways to None to stay free, and add the free S3 gateway endpoint instead.
- **Check routes:** run the `describe-route-tables` query above and confirm the S3 prefix list route on the private route tables.
- **Observe:** turn on Flow Logs to an S3 bucket, launch a free tier instance, and read the ACCEPT and REJECT records.
- **Clean up:** delete the instance and the VPC so no public IPv4 charges keep running.

---

## 12. Key Takeaways

- Plan unique, non overlapping CIDRs for every VPC, office and region before building anything.
- Repeat every tier in at least two, ideally three, Availability Zones.
- Give each AZ its own NAT gateway, and send S3, DynamoDB, ECR and other AWS traffic through VPC endpoints.
- Layer security groups, NACLs and WAF, and use Session Manager instead of open SSH.
- Flow Logs and Reachability Analyzer turn network guesswork into evidence.
- Next up is **Storage Best Practices**, which covers choosing between S3, EBS and EFS, lifecycle rules, backups and keeping storage costs under control.
