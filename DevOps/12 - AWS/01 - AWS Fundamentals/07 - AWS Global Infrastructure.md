# AWS Global Infrastructure

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-global-infrastructure

Harsh was the only DevOps engineer at an edtech startup in Pune that ran a JEE practice platform for about 80,000 students. The first version had been built in a hurry. A developer had logged into the AWS console, kept whatever Region it opened in, and launched everything there. That Region was `us-east-1` in Northern Virginia, roughly 13,000 km away from almost every student.

Nobody noticed during testing on office Wi-Fi. Then the complaints started. A quiz page made 12 API calls, each one crossing the planet and back, and the page took over 3 seconds to load on a decent connection. Students on 4G in smaller towns gave up halfway through mock tests. On top of that, the API ran on two EC2 instances that both sat in the same data centre, so one bad evening could take the whole product down. Harsh was asked a simple question by the founder: "Where should our servers actually be?" Answering it properly meant understanding how AWS is laid out across the world.

![Map of this topic. A black header node, AWS Global Infrastructure, points to a dashed group of six parts in two rows. Top row: Regions, where resources live. Availability Zones, isolated data centres. Edge locations, CloudFront close to users. Bottom row: Exploring it from the CLI, regions, zones and opt in. Choosing where to run, Harsh's slow quiz app. Interview questions, what they really ask.](../images/aws-aws-global-infrastructure/1796032521136-609825487.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Global Infrastructure Actually Is

> 💡 **In one line**
> 
> AWS Global Infrastructure is the physical layout behind every AWS service: Regions in different parts of the world, each made of several isolated Availability Zones, plus hundreds of smaller edge locations that bring some services close to users, all joined by AWS's own private network.

When you click "Launch instance", the virtual machine does not float in a cloud. It runs on a real server, in a real building, in a real city. AWS gives you a clear way to choose that place. You pick a **Region**, and inside it you pick an **Availability Zone**. Services like CloudFront and Route 53 also use **edge locations** that sit in many more cities than Regions do.

This layout exists for two reasons. The first is **latency**: light in fibre takes time, so a server close to users answers faster. The second is **failure isolation**: power cuts, floods and bad deployments happen, and the design keeps one failure inside one small area instead of spreading everywhere.

> Every resource you create has an address in the physical world. Knowing that address is the first step to making it fast and keeping it alive.

---

## 2. The Building Blocks

AWS runs more than 35 Regions and more than 110 Availability Zones, with new ones announced every year. The exact counts change, so always check the official AWS Global Infrastructure page or the CLI instead of memorising a number.

| Building block | What it is | Indian example | What you use it for |
|---|---|---|---|
| Region | A separate geographic area with its own independent set of data centres | ap-south-1 (Mumbai), ap-south-2 (Hyderabad) | Where your EC2, RDS, S3 buckets and VPCs live |
| Availability Zone (AZ) | One or more data centres with independent power, cooling and networking inside a Region | ap-south-1a, ap-south-1b, ap-south-1c | Spreading servers so one data centre failure does not stop the app |
| Edge location | A smaller site that caches content and answers DNS close to users | CloudFront sites in cities such as Mumbai, Chennai, New Delhi and Hyderabad | Fast static content, video, DNS and edge security |
| Local Zone | A small extension of a Region placed in a big city | ap-south-1-del-1a (Delhi), ap-south-1-ccu-1a (Kolkata) | Single digit millisecond latency for nearby users |
| Wavelength Zone and Outposts | AWS compute inside telecom 5G networks, or an AWS rack in your own data centre | Depends on telecom partners and your own site | Very low latency mobile apps, or data that must stay on premises |

![Hierarchy of AWS infrastructure from top to bottom. A white node, Edge locations, CloudFront and Route 53 near users, connects to a black node, AWS global network, private fibre between sites. That leads to a yellow node, Region ap-south-1, Mumbai, fully independent. The Region node points to three white nodes in a row: AZ ap-south-1a, AZ ap-south-1b and AZ ap-south-1c, each with its own power and network.](../images/aws-aws-global-infrastructure/1796032521909-811723019.png)

*Edge locations sit close to users and reach the Region over the AWS network. A Region contains several Availability Zones.*

Every Region launched in recent years starts with at least three Availability Zones. Some older and larger Regions have more; `us-east-1` has six. The AZs in a Region are kilometres apart so a local disaster does not hit all of them, but close enough that the network between them stays in single digit milliseconds.

---

## 3. Global, Regional and Zonal Services

Not every AWS service sits at the same level. This matters the first time you cannot find a resource in the console because you are looking at the wrong Region.

- **Zonal:** lives in one Availability Zone. An EC2 instance, an EBS volume and a subnet each belong to exactly one AZ.
- **Regional:** lives in one Region and AWS spreads it across AZs for you. S3 buckets, DynamoDB tables, Lambda functions, SQS queues and VPCs work this way.
- **Global:** one control plane for the whole account. IAM, Route 53, CloudFront and AWS Organizations are global services.

> **Note**
> 
> There are a few global quirks worth remembering early. A certificate used by CloudFront must be created in ACM in `us-east-1`, whatever Region your app runs in. The S3 console lists all your buckets together, but each bucket still lives in the one Region you picked when you created it.

---

## 4. Exploring the Infrastructure From the CLI

The AWS CLI lets you look at all of this without clicking around. These commands only read information, so they are safe to run on any account. The outputs below come from a personal AWS account in late 2026; your zone mapping may differ.

#### Which Regions can this account use?

```bash
aws ec2 describe-regions --all-regions \
  --query "Regions[?starts_with(RegionName, 'ap-south')].[RegionName,OptInStatus]" \
  --output table
```

*`--all-regions` also lists Regions that are not enabled yet. `OptInStatus` tells you which is which.*

```plaintext
----------------------------------------
|           DescribeRegions            |
+--------------+-----------------------+
|  ap-south-1  |  opt-in-not-required  |
|  ap-south-2  |  not-opted-in         |
+--------------+-----------------------+
```

Mumbai was launched in 2016 and is on for every account. Hyderabad came in 2022, and like every Region launched after March 2019 it is an **opt in Region**: an account administrator must enable it before anything can be created there.

#### Which Availability Zones are inside Mumbai?

```bash
aws ec2 describe-availability-zones --region ap-south-1 \
  --query "AvailabilityZones[].[ZoneName,ZoneId,State]" \
  --output table
```

```plaintext
------------------------------------------
|       DescribeAvailabilityZones        |
+--------------+------------+------------+
|  ap-south-1a |  aps1-az1  |  available |
|  ap-south-1b |  aps1-az3  |  available |
|  ap-south-1c |  aps1-az2  |  available |
+--------------+------------+------------+
```

The **zone name** (ap-south-1b) is a label for your account. The **zone ID** (aps1-az3) identifies the physical zone. Two accounts can see different IDs behind the same name, which is why teams sharing subnets across accounts talk in zone IDs. The next two lessons go deeper into both.

#### What is the full name of a Region?

```bash
aws ssm get-parameter \
  --name /aws/service/global-infrastructure/regions/ap-south-2/longName \
  --query Parameter.Value --output text
```

*AWS publishes public parameters about its own infrastructure in Systems Manager Parameter Store.*

```plaintext
Asia Pacific (Hyderabad)
```

---

## 5. How One Request Uses the Whole Layout

A well built app uses all three layers at once. Here is what happens when a student opens the quiz app after Harsh's fix.

![Request flow in two rows. First row from left to right: Student in Nagpur opens the quiz app, then Route 53 answers DNS from the edge, then a yellow CloudFront edge node serves cached video. The CloudFront node leads to the second row: a yellow Load balancer in ap-south-1, then a black node, App servers spread over 3 AZs.](../images/aws-aws-global-infrastructure/1796032522866-834947887.png)

*DNS and cached video come from the edge. Only dynamic API calls travel to the Region.*

1. **DNS:** the phone asks for the app's address. Route 53 answers from a nearby edge location.
2. **Static content:** videos, images and JavaScript come from a CloudFront edge location, often in the same city.
3. **Dynamic calls:** quiz answers and scores go to an Application Load Balancer in `ap-south-1`.
4. **Spread servers:** the load balancer sends traffic to EC2 instances in three AZs, so losing one AZ only removes a third of capacity.
5. **Data:** the database runs in Multi-AZ mode with a standby copy in another AZ.

---

## 6. Measuring Distance Before Choosing a Region

Guessing is not good enough. Every Region exposes a small health endpoint for DynamoDB, so a few lines of bash can time a TCP connection to each one from wherever your users are.

```bash
#!/usr/bin/env bash
set -euo pipefail
for region in ap-south-1 ap-south-2 ap-southeast-1 eu-central-1 us-east-1; do
  t=$(curl -o /dev/null -s -w '%{time_connect}' "https://dynamodb.${region}.amazonaws.com/ping")
  printf '%-16s %s s\n' "$region" "$t"
done
```

*`%{time_connect}` is the time curl took to open the TCP connection, roughly one network round trip.*

Harsh ran this from a home broadband line in Pune. Your numbers will differ by city and provider, but the shape is always the same.

```plaintext
ap-south-1       0.019834 s
ap-south-2       0.031207 s
ap-southeast-1   0.071562 s
eu-central-1     0.138920 s
us-east-1        0.224615 s
```

A single round trip to Virginia cost about 225 ms. Twelve sequential API calls on the quiz page added up to almost 3 seconds before any work happened. The same calls to Mumbai cost about a quarter of a second in total.

---

## 7. Infrastructure as Code Knows About Regions Too

In Terraform, the Region is part of the provider. A second provider with an `alias` lets one configuration touch two Regions, which is exactly what CloudFront certificates need.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

resource "aws_acm_certificate" "site" {
  provider          = aws.us_east_1
  domain_name       = "learn.example.in"
  validation_method = "DNS"
}

data "aws_availability_zones" "mumbai" {
  state = "available"
}

output "mumbai_zones" {
  value = data.aws_availability_zones.mumbai.names
}
```

*The default provider creates everything in Mumbai. The aliased one creates only the certificate in us-east-1. The data source reads the AZ names so nothing is hard coded.*

> 💡 **What changed for Harsh**
> 
> The code of the app barely changed. Harsh moved the API and database to ap-south-1, spread the servers over three Availability Zones behind a load balancer, and put CloudFront in front of the videos. The quiz page dropped from over 3 seconds to about 0.6 seconds, and the next time one data centre had trouble, students did not notice.

---

## 8. Common Myths

**✅ Pros**

- Reality: every resource lives in a real place you choose, and that choice decides speed and resilience.
- Reality: each Region is independent, so resources do not copy themselves to other Regions.
- Reality: edge locations serve content and DNS, but your EC2 servers and databases still live in a Region.
- Reality: one Region with several AZs is enough for most apps; multi Region comes later with real need.

**❌ Cons**

- Myth: the cloud has no location, so the Region does not matter.
- Myth: AWS automatically keeps a copy of my servers in other Regions.
- Myth: CloudFront edge locations can run my whole backend for me.
- Myth: a serious app must run in many Regions from day one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping the console's default Region | Servers end up on another continent from users | Pick the Region nearest your users and set it in your CLI profile |
| Putting every instance in one AZ | One data centre problem takes down the whole app | Spread instances across at least two, ideally three AZs |
| Searching for resources in the wrong Region | "My instance disappeared" panic | Check the Region selector first, every time |
| Creating a CloudFront certificate in ap-south-1 | CloudFront cannot see the certificate | Request it in us-east-1 |
| Assuming every service exists everywhere | A needed service is missing in the chosen Region | Check service availability for that Region before you commit |

---

## 10. Interview Questions on This Topic

Almost every AWS interview starts here, often as a warm up that quietly tests whether you have run real workloads.

| Question | What a strong answer includes |
|---|---|
| Region vs Availability Zone? | Region is a geographic area; AZs are isolated data centres inside it with separate power and networking |
| What is an edge location? | A site used by CloudFront, Route 53 and similar services to serve users nearby; it does not host your EC2 |
| How do you make an app survive a data centre failure? | Multiple AZs behind a load balancer, Multi-AZ database, Auto Scaling |
| Name a global service and a regional one | IAM, Route 53, CloudFront are global; EC2, RDS, Lambda and S3 buckets are regional |
| What is an opt in Region? | Regions launched after March 2019 that must be enabled per account before use |

#### A weak answer and a strong one

> AWS has many data centres all over the world, so my app is always available.

> AWS is split into Regions, each with at least three isolated Availability Zones, plus edge locations for CloudFront and Route 53. I pick the Region closest to users that also meets data rules and has the services I need, run across three AZs behind a load balancer, and cache static content at the edge. Moving our API from us-east-1 to ap-south-1 cut page load from over 3 seconds to about 0.6.

The weak answer assumes AWS gives availability for free. The strong answer shows that resilience is a design choice and backs it with a real number.

---

## 11. Try This Today

All of this is free. You need an AWS account and the AWS CLI configured with any read only user.

- **List Regions:** run the `describe-regions --all-regions` command above without the filter and count how many Regions are not opted in on your account.
- **List AZs:** run `describe-availability-zones` for `ap-south-1` and note your zone name to zone ID mapping.
- **Measure latency:** save the ping script, run it from your laptop and from a free tier EC2 instance in Mumbai, and compare.
- **Find full names:** use the SSM parameter command to print the long name of three Regions you have never heard of.

---

## 12. Key Takeaways

- AWS is made of Regions, Availability Zones inside them and edge locations closer to users, joined by a private network.
- Choose the Region for latency, data rules, service availability and price; for Indian users that usually means ap-south-1 or ap-south-2.
- Spread workloads across multiple AZs so one data centre failure does not stop the app.
- Know which services are zonal, regional or global, and remember that CloudFront certificates live in us-east-1.
- Measure latency from where your users are instead of guessing.
- Next up is **Regions**, which goes deeper into how Regions are named, isolated and enabled, and how to pick the right one for a real product.
