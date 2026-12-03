# Three-Tier Architecture

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-three-tier-architecture

Myra was a backend engineer at an online test prep startup in Jaipur that ran mock exams for engineering entrance aspirants. Everything lived on one EC2 instance: nginx, a Node.js API and MySQL, all on a single m5.xlarge. It had worked fine for two years with a few hundred students online at a time.

Then the company ran its first all India mock test. At 10:00 AM sharp, 12,000 students clicked Start. CPU hit 100% in under a minute, MySQL ran out of connections, and the page showed a 502 error for 38 minutes. When the server finally came back, 1,900 students had lost their answers because the database had crashed in the middle of writes. Support got more than 600 angry emails that day. The founder asked Myra one question: "How do we make sure the next mock test does not do this?" The answer was to stop running everything on one box.

![Map of this topic. A black header node reads Three-Tier Architecture and points to six parts in a dashed box. The three tiers, web, app and data, in yellow. Scaling each tier, Auto Scaling and Multi-AZ RDS, in yellow. Network layout, public and private subnets, in white. Myra's exam day, 12,000 students at once, in white. Security group chain, ports 443, 8080 and 3306, in white. Interview questions, what they really ask, in grey.](../images/aws-three-tier-architecture/1796023796844-66949760.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Three-Tier Architecture Is

> 💡 **In one line**
> 
> Three-tier architecture splits an application into a web tier that takes requests, an application tier that runs the business logic, and a data tier that stores state, so each tier can be secured, scaled and fixed on its own.

The idea is older than the cloud. What AWS adds is a managed building block for each tier and a network that lets you hide the inner tiers from the internet.

- **Web or presentation tier:** receives traffic from users. On AWS this is usually an Application Load Balancer, often with CloudFront in front and static files in S3.
- **Application or logic tier:** your API code, running on EC2 in an Auto Scaling group, on ECS or EKS, or on Lambda. It holds no permanent data.
- **Data tier:** databases and caches such as Amazon RDS, Aurora, DynamoDB and ElastiCache.

The rule that makes it work: each tier talks only to the tier next to it. Users never reach the database, and the database never talks to the internet.

---

## 2. The Tiers Mapped to AWS Services

| Tier | Common AWS services | Where it lives | How it scales |
|---|---|---|---|
| Web | Application Load Balancer, CloudFront, S3 for static files | Public subnets, edge locations | Managed by AWS automatically |
| Application | EC2 Auto Scaling group, ECS, EKS, Lambda | Private app subnets | Add or remove instances or tasks |
| Data | RDS, Aurora, DynamoDB, ElastiCache | Private data subnets | Bigger instance, read replicas, Multi-AZ |

Notice the last column. The web and app tiers scale out by adding copies. The relational data tier mostly scales up or adds read replicas, because only one primary can accept writes. That difference is why you separate them in the first place.

---

## 3. The Network Layout

A production three-tier setup uses one VPC with three kinds of subnets, repeated in at least two Availability Zones.

- **Public subnets:** have a route to an Internet Gateway. Only the load balancer and NAT gateways live here.
- **Private app subnets:** have no direct inbound path from the internet. Outbound traffic, such as calls to a payment API, goes through a NAT gateway.
- **Private data subnets:** hold the RDS DB subnet group and ElastiCache. They usually need no internet route at all.

![Three-tier request path from top to bottom. A black box, students using browsers and the mobile app, connects to the web tier, an Application Load Balancer in public subnets. That connects to the app tier, an Auto Scaling group in private subnets, highlighted in yellow. The app tier talks to ElastiCache Redis for sessions and hot data, and to the data tier, an RDS primary in Availability Zone a. The primary makes a synchronous copy to a grey RDS standby in Availability Zone b that takes over on failure.](../images/aws-three-tier-architecture/1796023801726-593586699.png)

*Only the load balancer faces the internet. The app and data tiers sit in private subnets across two zones.*

A common sizing for a small VPC with the CIDR 10.20.0.0/16 looks like this:

| Subnet | AZ ap-south-1a | AZ ap-south-1b |
|---|---|---|
| Public | 10.20.0.0/24 | 10.20.1.0/24 |
| Private app | 10.20.10.0/24 | 10.20.11.0/24 |
| Private data | 10.20.20.0/24 | 10.20.21.0/24 |

---

## 4. Chaining the Tiers With Security Groups

Subnets decide where traffic can be routed. Security groups decide who is allowed in. The trick in a three-tier design is to allow traffic from the *security group* of the previous tier, not from IP ranges. Instances come and go with Auto Scaling, but the group stays the same.

```hcl
resource "aws_security_group" "alb" {
  name   = "exam-alb"
  vpc_id = aws_vpc.main.id
}

resource "aws_security_group" "app" {
  name   = "exam-app"
  vpc_id = aws_vpc.main.id
}

resource "aws_security_group" "db" {
  name   = "exam-db"
  vpc_id = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_out" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}
```

*Three groups, each opened only to the group in front of it.*

- **alb_https:** the load balancer accepts HTTPS from anyone.
- **app_from_alb:** the app instances accept port 8080 only from members of the ALB group.
- **db_from_app:** MySQL on 3306 accepts connections only from members of the app group.
- **Egress rules:** Terraform removes the default allow all outbound rule from groups it creates, so outbound traffic must be declared too.

![Security group chain in two rows. Top row, left to right: the internet sends HTTPS on port 443 to the ALB group, which allows 443 from anywhere. The ALB group reaches the app group, which allows port 8080 only from the ALB group, in yellow. Bottom row: the DB group allows 3306 only from the app group, in yellow, leading to a black box saying data stays private with no path from the internet.](../images/aws-three-tier-architecture/1796023805573-446891898.png)

*Each tier trusts only the tier in front of it, by group membership rather than IP address.*

---

## 5. Checking It Works

After Myra deployed the new stack, three quick checks confirmed each tier. The outputs below are from an account in ap-south-1; your IDs will differ.

#### Are the app instances healthy behind the load balancer?

```bash
aws elbv2 describe-target-health \
  --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/exam-app/6d0ecf831eec9f09 \
  --query 'TargetHealthDescriptions[].[Target.Id,Target.Port,TargetHealth.State]' \
  --output text
```

```plaintext
i-0c7a91d2e4b5f6a01    8080    healthy
i-04b2e8f1c3d7a9e52    8080    healthy
i-0f5d3c2b1a9e8d763    8080    healthy
i-09e1a7b3c5d2f4814    8080    healthy
```

#### Is the database private and Multi-AZ?

```bash
aws rds describe-db-instances \
  --db-instance-identifier exam-db \
  --query 'DBInstances[0].[Engine,DBInstanceClass,MultiAZ,PubliclyAccessible]' \
  --output text
```

```plaintext
mysql    db.r6g.large    True    False
```

`MultiAZ True` means a standby copy runs in a second zone. `PubliclyAccessible False` means the endpoint resolves only to a private IP.

#### Does the app tier scale on its own?

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name exam-app \
  --policy-name cpu-50 \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration '{"PredefinedMetricSpecification":{"PredefinedMetricType":"ASGAverageCPUUtilization"},"TargetValue":50.0}'
```

*Target tracking keeps average CPU near 50% by adding or removing instances.*

```plaintext
{
    "PolicyARN": "arn:aws:autoscaling:ap-south-1:111122223333:scalingPolicy:6d8f2c1a-4b3e-4a9d-9f21-0c7e5b2a8d41:autoScalingGroupName/exam-app:policyName/cpu-50",
    "Alarms": [
        {
            "AlarmName": "TargetTracking-exam-app-AlarmHigh-1f2e3d4c-5b6a-4789-8a0b-c1d2e3f4a5b6",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:111122223333:alarm:TargetTracking-exam-app-AlarmHigh-1f2e3d4c-5b6a-4789-8a0b-c1d2e3f4a5b6"
        },
        {
            "AlarmName": "TargetTracking-exam-app-AlarmLow-7a8b9c0d-1e2f-4a3b-8c4d-5e6f7a8b9c0d",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:111122223333:alarm:TargetTracking-exam-app-AlarmLow-7a8b9c0d-1e2f-4a3b-8c4d-5e6f7a8b9c0d"
        }
    ]
}
```

---

## 6. Making Each Tier Survive Failure

- **Web tier:** an ALB is spread across the subnets you give it. Give it subnets in at least two zones.
- **App tier:** keep it stateless. Store sessions in ElastiCache or a signed token, and uploads in S3, so any instance can serve any request and Auto Scaling can kill instances freely.
- **Data tier:** RDS Multi-AZ keeps a synchronous standby and fails over automatically, usually within a minute or two. Read replicas take read traffic off the primary but are asynchronous, so they are not a failover plan on their own.
- **Connections:** hundreds of app instances can exhaust database connections. RDS Proxy pools them, which is exactly what failed in Myra's first exam.

> **Note**
> 
> Stateless is the single most important property of the app tier. If an instance holds something only it knows, such as a student's half written answers in memory, losing that instance loses data.

---

## 7. Myra's Exam Day, Rebuilt

1. **Split the box:** moved MySQL to RDS Multi-AZ on db.r6g.large in private data subnets.
2. **Make the API stateless:** saved answers to the database every 30 seconds and sessions to ElastiCache Redis.
3. **Add the web tier:** put an ALB in public subnets and served static files from S3 through CloudFront.
4. **Scale the app tier:** ran the API in an Auto Scaling group across two zones with a 50% CPU target.
5. **Lock the tiers:** chained the security groups so only the app group could reach port 3306.
6. **Rehearse:** ran a load test with 15,000 virtual users a week before the exam and scaled out ahead of 10 AM.

At the next all India mock test, 14,200 students started at 10:00 AM. The app tier grew from 4 to 11 instances in about six minutes, p95 latency stayed under 400 ms, and when one app instance failed its health check, the load balancer simply stopped sending it traffic. Not one answer sheet was lost.

> 💡 **What changed**
> 
> The code barely changed. Myra separated the parts that need to scale out from the part that must stay consistent, and let each tier fail without taking the others down.

---

## 8. Common Myths

**✅ Pros**

- Reality: the tiers are logical; the app tier can be ECS, EKS or Lambda just as well as EC2.
- Reality: three tiers is still the default shape for most business web apps on AWS.
- Reality: public subnets plus private subnets with security groups is what keeps the database off the internet.
- Reality: Multi-AZ is for availability; read replicas are for read scaling.

**❌ Cons**

- Myth: three-tier means three EC2 instances.
- Myth: three-tier is outdated now that microservices exist.
- Myth: a strong database password is enough to expose RDS publicly.
- Myth: a read replica and a Multi-AZ standby are the same thing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting app instances in public subnets | Every instance is one bad rule away from exposure | Only the ALB and NAT gateways in public subnets |
| Allowing 3306 from 10.0.0.0/16 | Anything in the VPC can reach the database | Allow 3306 only from the app security group |
| Storing sessions on the instance | Users get logged out when Auto Scaling removes it | Use ElastiCache or signed tokens |
| Using a single AZ to save money | One zone issue takes the whole app down | Spread every tier over at least two zones |
| Opening a new DB connection per request | Connections run out under load | Use a connection pool and RDS Proxy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain three-tier architecture on AWS. | Web, app and data tiers, services for each, subnets, two AZs |
| How do you keep the database private? | Private data subnets, PubliclyAccessible false, DB SG allows only the app SG |
| Why must the app tier be stateless? | Auto Scaling replaces instances; sessions in ElastiCache, files in S3 |
| Multi-AZ vs read replica? | Synchronous standby for failover vs asynchronous copies for reads |
| How would you prepare for a known traffic spike? | Load test, scheduled scaling ahead of time, RDS Proxy, warm caches |

#### A weak answer and a strong one

> Three-tier means we have a frontend, a backend and a database on separate servers.

> It separates the web tier, an ALB in public subnets, from the app tier, a stateless Auto Scaling group in private subnets, and the data tier, RDS Multi-AZ in private data subnets, all across two zones. Security groups chain them: 443 to the ALB, 8080 only from the ALB group, 3306 only from the app group. When we rebuilt our exam platform this way, it handled 14,000 concurrent students with no data loss.

The strong answer names the AWS pieces, explains how the tiers are isolated, and proves it with a real number.

---

## 11. Try This Today

You can build a tiny version in about an hour inside the free tier. Delete it when done, because NAT gateways and load balancers are billed by the hour.

- **Network:** create a VPC with the VPC and more option in the console: 2 AZs, 2 public and 2 private subnets.
- **Security groups:** create alb, app and db groups and chain them exactly as in section 4.
- **App tier:** launch one small EC2 instance in a private subnet running `python3 -m http.server 8080`, and register it in a target group.
- **Web tier:** create an ALB in the public subnets and open its DNS name in your browser.
- **Prove isolation:** try to reach the instance's private IP from your laptop. It should time out.

---

## 12. Key Takeaways

- Three-tier splits an app into web, application and data tiers that scale and fail independently.
- Only the load balancer lives in public subnets; app and data tiers stay private across two zones.
- Chain security groups by group reference: 443 to the ALB, the app port from the ALB group, the DB port from the app group.
- Keep the app tier stateless so Auto Scaling can add and remove instances freely.
- Multi-AZ gives failover; read replicas give read capacity; RDS Proxy protects connections.
- Next up is **Microservices**, which shows what happens when you split the application tier itself into many small, independently deployed services.
