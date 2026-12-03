# Availability Zones

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-availability-zones

Vanya ran the cloud setup for an online ethnic wear brand in Jaipur that did a third of its yearly sales in the two weeks before Diwali. The shop ran in the Mumbai Region on six EC2 instances behind a load balancer, with a MySQL database on RDS. On paper it looked solid. In reality the Terraform module written in the early days had one subnet hard coded, so all six servers and the database sat in the same Availability Zone, `ap-south-1a`.

On Dhanteras evening, with about 9,000 shoppers online, the AWS Health Dashboard reported a problem affecting some EC2 instances in a single Availability Zone. It was Vanya's zone. Four of the six servers stopped answering, the database became unreachable, and the shop was down for 52 minutes at peak hour. The sales team later estimated around ₹22 lakh in lost orders. The two other Availability Zones in Mumbai worked perfectly the whole time. The shop just was not in them.

![Map of this topic. A black header node, Availability Zones, points to a dashed group of six parts in two rows. Top row: What an AZ is, isolated data centres. Names and zone IDs, ap-south-1a versus aps1-az1. Zonal and regional, what lives where. Bottom row: Multi AZ design, load balancer, Auto Scaling group and RDS. When an AZ fails, Vanya's sale night outage. Interview questions, what they really ask.](../images/aws-availability-zones/1796032866644-23182740.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Availability Zone Actually Is

> 💡 **In one line**
> 
> An Availability Zone is one or more separate data centres inside an AWS Region, with its own power, cooling and networking, placed far enough from the other zones to avoid shared disasters but close enough for single digit millisecond links between them.

Every Region has several Availability Zones; Mumbai and Hyderabad each have three. AWS keeps the zones in a Region kilometres apart, within about 100 km of each other, and connects them with fast, redundant private fibre. A flood, a fire, a power fault or a network problem in one zone should not spread to the others.

That design gives you a choice. You can put everything in one zone and accept that a single building problem stops your app, or you can spread across zones and survive it. AWS gives you the zones. Using them is your job.

> Availability Zones do not make your app highly available. Spreading your app across them does.

---

## 2. Zone Names and Zone IDs

Each zone has two identifiers. The **zone name**, such as `ap-south-1a`, is what you see in the console and in Terraform. The **zone ID**, such as `aps1-az1`, identifies the physical zone. AWS has historically mapped names to physical zones differently per account, partly to spread load, so `ap-south-1a` in your account may not be the same building as `ap-south-1a` in a partner's account.

```bash
aws ec2 describe-availability-zones --region ap-south-1 \
  --query "AvailabilityZones[].[ZoneName,ZoneId,ZoneType]" \
  --output table
```

*Lists each zone's name, its physical zone ID and its type. Read only and safe on any account.*

On Vanya's account the output looked like this. Your mapping may differ.

```plaintext
----------------------------------------------------
|            DescribeAvailabilityZones             |
+---------------+------------+---------------------+
|  ap-south-1a  |  aps1-az1  |  availability-zone  |
|  ap-south-1b  |  aps1-az3  |  availability-zone  |
|  ap-south-1c  |  aps1-az2  |  availability-zone  |
+---------------+------------+---------------------+
```

| Identifier | Example | Same across accounts? | Use it when |
|---|---|---|---|
| Zone name | ap-south-1a | Not guaranteed | Writing Terraform, CLI and console work in your own account |
| Zone ID | aps1-az1 | Yes, it is the physical zone | Sharing subnets with AWS RAM, matching a vendor's zone, reading Health Dashboard events |
| Local Zone name | ap-south-1-del-1a | Named after its city, Delhi | Placing workloads in the Delhi Local Zone after opting in |

---

## 3. Zonal and Regional: What Lives Where

Some resources live in exactly one zone, and some are spread across zones for you. Knowing which is which tells you where a single zone failure can hurt.

| Resource | Scope | What a zone failure means |
|---|---|---|
| EC2 instance | One AZ, through its subnet | Instances in that zone can go down |
| EBS volume | One AZ | Can only attach to instances in the same zone; restore from a snapshot elsewhere |
| Subnet | One AZ | Plan at least one subnet per zone you use |
| NAT gateway | One AZ | Private subnets in other zones lose internet if they all route through it |
| Application Load Balancer | Nodes in each AZ you enable | Keeps serving from the healthy zones |
| RDS Multi-AZ | Primary in one AZ, standby in another | Fails over to the standby, usually within one to two minutes |
| S3, DynamoDB, SQS | Regional, spread by AWS | Designed to keep working when one zone is lost |

> **Note**
> 
> An EBS volume cannot be attached to an instance in a different zone. When people say a volume is "stuck", this is usually why. Take a snapshot and create a new volume in the zone you need.

---

## 4. Designing Across Availability Zones

The standard pattern is simple: one subnet per zone, servers spread over those subnets, a load balancer in front and a database that keeps a standby in another zone.

![Multi AZ architecture from top to bottom. A yellow node, Application Load Balancer with nodes in all three AZs, points to three white nodes in a row: ap-south-1a with 2 app servers, ap-south-1b with 2 app servers and ap-south-1c with 2 app servers. The middle zone points down to a black node, RDS Multi-AZ, with the primary in 1a and the standby in 1b.](../images/aws-availability-zones/1796032867506-13924033.png)

*Six servers spread two per zone. Losing any one zone removes a third of capacity, not all of it.*

- **Subnets:** one private subnet per zone, each with its own CIDR range.
- **Auto Scaling group:** given all three subnets, so AWS balances instances across the zones and replaces them in healthy zones.
- **Load balancer:** enabled in all three zones with health checks, so it stops sending traffic to failed targets.
- **Database:** RDS with Multi-AZ, which keeps a synchronous standby in a second zone behind the same endpoint name.
- **Outbound internet:** one NAT gateway per zone, with each private subnet routing through the gateway in its own zone.

---

## 5. The Same Design in Terraform

The fix for Vanya's shop started by removing the hard coded zone. The data source reads the zones available in the Region, and every zonal resource is created once per zone.

```hcl
provider "aws" {
  region = "ap-south-1"
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 3)
}

resource "aws_vpc" "shop" {
  cidr_block = "10.20.0.0/16"
}

resource "aws_subnet" "app" {
  count             = length(local.azs)
  vpc_id            = aws_vpc.shop.id
  availability_zone = local.azs[count.index]
  cidr_block        = cidrsubnet(aws_vpc.shop.cidr_block, 8, count.index)
}

resource "aws_launch_template" "app" {
  name_prefix   = "shop-app-"
  image_id      = "ami-0abcdef1234567890"
  instance_type = "t3.medium"
}

resource "aws_autoscaling_group" "app" {
  name                = "shop-app"
  min_size            = 3
  max_size            = 9
  desired_capacity    = 6
  vpc_zone_identifier = aws_subnet.app[*].id
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }
}

resource "aws_db_subnet_group" "shop" {
  name       = "shop-db"
  subnet_ids = aws_subnet.app[*].id
}

resource "aws_db_instance" "shop" {
  identifier                  = "shop-db"
  engine                      = "mysql"
  instance_class              = "db.t3.medium"
  allocated_storage           = 100
  username                    = "shopadmin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.shop.name
  multi_az                    = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "shop-db-final"
}
```

*`cidrsubnet` carves 10.20.0.0/24, 10.20.1.0/24 and 10.20.2.0/24 out of the VPC. `vpc_zone_identifier` spreads the group over all three subnets, and `multi_az = true` adds the standby. The AMI ID is a placeholder.*

After `terraform apply`, one CLI call confirms each subnet landed in a different zone.

```bash
aws ec2 describe-subnets \
  --filters Name=vpc-id,Values=vpc-0a1b2c3d4e5f60718 \
  --query "Subnets[].[SubnetId,AvailabilityZone,AvailabilityZoneId,CidrBlock]" \
  --output table
```

```plaintext
----------------------------------------------------------------------------
|                             DescribeSubnets                              |
+----------------------------+---------------+------------+----------------+
|  subnet-0c3e7a91d2b4f5a10  |  ap-south-1a  |  aps1-az1  |  10.20.0.0/24  |
|  subnet-07f1b2c4e8a9d3b21  |  ap-south-1b  |  aps1-az3  |  10.20.1.0/24  |
|  subnet-0a9d4e6f1c2b7e832  |  ap-south-1c  |  aps1-az2  |  10.20.2.0/24  |
+----------------------------+---------------+------------+----------------+
```

---

## 6. What Happens When a Zone Fails

With the new design in place, a zone problem becomes a chain of automatic reactions instead of an outage.

![Failover flow in two rows. First row from left to right: a grey node, One AZ impaired, servers go quiet. Then Health checks fail, targets marked unhealthy. Then a yellow node, Traffic shifts, healthy AZs serve. That leads to the second row: Auto Scaling replaces servers, then RDS failover, standby promoted, then a black node, Shop stays up, users barely notice.](../images/aws-availability-zones/1796032868366-587453909.png)

*Each step is automatic once the design spreads across zones.*

1. **Detect:** load balancer health checks on the servers in the bad zone start failing.
2. **Route around:** the ALB stops sending requests to unhealthy targets and serves from the other two zones.
3. **Replace:** the Auto Scaling group sees unhealthy instances and launches new ones in the healthy zones.
4. **Fail over data:** if the RDS primary was in the bad zone, RDS promotes the standby and points the same endpoint name at it.
5. **Shift on purpose:** if a zone is only partly broken and health checks still pass, an engineer can move traffic away using Amazon Application Recovery Controller zonal shift.

```bash
aws arc-zonal-shift start-zonal-shift \
  --resource-identifier arn:aws:elasticloadbalancing:ap-south-1:111122223333:loadbalancer/app/shop-alb/4f2a9c1d7e3b8a60 \
  --away-from aps1-az1 \
  --expires-in 2h \
  --comment "Packet loss in aps1-az1, moving shop traffic away"
```

*Zonal shift uses the zone ID, not the zone name, and expires on its own so traffic does not stay shifted by accident.*

You should also test the database side before a real event. `aws rds reboot-db-instance --db-instance-identifier shop-db --force-failover` makes a Multi-AZ instance switch to its standby, which is the safest way to learn how your app behaves during those one to two minutes.

---

## 7. What Multi AZ Costs, and Vanya's Payoff

Spreading across zones is not free, so know the bill before you present the design.

| Item | Extra cost | Why it is usually worth it |
|---|---|---|
| RDS Multi-AZ | Roughly double the instance and storage cost | Automatic failover without a restore |
| NAT gateway per zone | An hourly charge plus data processing for each gateway | One zone failing does not cut internet for the others |
| Traffic between zones | In most Regions a small per GB charge in each direction | Usually a few hundred rupees a month for a typical shop |
| Spare capacity | Run enough servers to survive losing a third | The shop keeps taking orders during an event |

> 💡 **What changed for Vanya**
> 
> The servers, the code and the database engine stayed the same. Vanya removed one hard coded zone, spread six servers two per zone, turned on RDS Multi-AZ and gave each zone its own NAT gateway. A month later an instance level problem hit one zone during a weekend sale. The load balancer routed around it, Auto Scaling replaced two servers, and the only sign of trouble was a short alert in Slack.

---

## 8. Common Myths

**✅ Pros**

- Reality: zones protect you only if your servers, subnets and database are actually spread across them.
- Reality: zone names can map to different physical zones in different accounts; zone IDs are the stable reference.
- Reality: RDS Multi-AZ is for availability, and a failover still takes a minute or two.
- Reality: inter AZ links are fast, usually single digit milliseconds, so most apps never notice.

**❌ Cons**

- Myth: running in a Region with three AZs makes my app highly available.
- Myth: ap-south-1a is the same data centre for every AWS customer.
- Myth: Multi-AZ RDS means zero downtime and also works as a read replica.
- Myth: spreading across AZs makes the app noticeably slower.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding one zone in Terraform | Everything sits in one data centre | Read zones with the aws_availability_zones data source |
| One NAT gateway for all private subnets | A zone failure cuts internet for every zone | One NAT gateway per zone with matching route tables |
| Single AZ database behind a multi AZ app | The database becomes the single point of failure | Turn on RDS Multi-AZ |
| Running exactly enough servers | Losing a zone overloads the rest | Size for losing one zone, for example 6 servers across 3 zones |
| Comparing zone names across accounts | Two teams think they share a zone but do not | Compare zone IDs such as aps1-az1 |

---

## 10. Interview Questions on This Topic

Availability Zone questions are where interviewers check whether you have designed for failure or only read about it.

| Question | What a strong answer includes |
|---|---|
| What is an Availability Zone? | One or more isolated data centres in a Region with separate power and networking |
| Zone name vs zone ID? | Names can map differently per account; IDs are the physical zone |
| How do you make a web app survive an AZ failure? | Subnets per zone, ASG across them, ALB with health checks, RDS Multi-AZ, NAT per zone |
| Can an EBS volume move to another AZ? | Not directly; snapshot it and create a new volume in the target zone |
| How do you test AZ resilience? | Force an RDS failover, use zonal shift, or run AWS Fault Injection Service experiments |

#### A weak answer and a strong one

> I deploy in ap-south-1, which has three AZs, so the app is highly available.

> I spread servers over three AZs through an Auto Scaling group, put an ALB with health checks in front, run RDS Multi-AZ and give each zone its own NAT gateway. I size for losing one zone and test it with a forced RDS failover. We learned this after a 52 minute outage when everything sat in ap-south-1a.

The weak answer confuses what AWS offers with what the team built. The strong one names each layer and shows the candidate has seen the failure.

---

## 11. Try This Today

VPCs and subnets cost nothing, so this exercise is free if you delete the instances at the end.

- **List zones:** run the `describe-availability-zones` command and write down your name to ID mapping for ap-south-1.
- **Build the network:** create a VPC with three subnets, one per zone, in the console or with the Terraform above trimmed to the VPC and subnets.
- **Spread instances:** launch two free tier eligible instances in different zones and confirm with `describe-instances` that their zones differ.
- **Clean up:** terminate the instances and delete the VPC so nothing keeps running.

---

## 12. Key Takeaways

- An Availability Zone is one or more isolated data centres inside a Region, with fast links to the other zones.
- Zone names are per account labels; zone IDs like aps1-az1 identify the physical zone.
- EC2, EBS, subnets and NAT gateways are zonal, so spread them deliberately.
- Load balancer, Auto Scaling across subnets, RDS Multi-AZ and a NAT gateway per zone is the standard pattern.
- Size for losing one zone and test failover before a sale or a launch does it for you.
- Next up is **Edge Locations**, which moves outside the Region to the sites that serve content and DNS close to your users.
