# Multi-Availability Zone Deployment (Concept)

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-multi-availability-zone-deployment-concept

Aditya was a platform engineer at an online test preparation company in Pune. About 2.3 lakh students used the app every evening to take mock exams. The whole backend ran in the AWS Mumbai region on eight EC2 servers and one PostgreSQL database on RDS. It had worked for three years, and nobody had looked closely at where those servers actually sat.

One Sunday at 7:40 PM, during a national mock test with 41,000 students online, everything stopped. The AWS Health Dashboard showed a problem in a single Availability Zone. That should have been a minor event, but all eight servers and the database lived in that one zone. The app was down for 52 minutes, support got over 3,000 angry messages, and the company refunded ₹6.8 lakh in test credits. The next morning the CTO asked Aditya a simple question: why did a problem in one building take down the whole product?

![Map of this topic. A black header node reads Multi-AZ Deployment and points to six parts. What an AZ is, isolated data centres. The reference design, LB, app and database. Failover in practice, when a zone dies. Kubernetes and zones, spread and PDBs. Costs and traps, cross-AZ data and disks. Interview questions, what they really ask.](../images/sre-multi-availability-zone-deployment-concept/1796026931681-859304562.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-AZ Deployment Means

> 💡 **In one line**
> 
> **Multi-AZ deployment** means running copies of every critical part of a system in two or more Availability Zones of the same cloud region, so that the loss of any one zone does not take the service down.

An **Availability Zone** (AZ) is one or more data centres with their own power, cooling and networking, physically separated from the other zones in the region, often by many kilometres. Zones in a region are joined by fast private fibre, so a request between them usually takes a few milliseconds or less.

All three big clouds use this idea, with slightly different names.

| Cloud | Name used | Example in India |
|---|---|---|
| AWS | Availability Zones | ap-south-1 (Mumbai) has ap-south-1a, 1b and 1c |
| Microsoft Azure | Availability zones | Central India offers zones 1, 2 and 3 |
| Google Cloud | Zones | asia-south1 (Mumbai) has asia-south1-a, b and c |

A **region** is a whole geography like Mumbai or Hyderabad. Multi-AZ protects you from a zone failure, which is common enough to plan for. Surviving the loss of an entire region is a separate and much harder project called multi-region, which this lesson does not cover.

---

## 2. Why One Zone Is a Single Point of Failure

Inside one zone you can have many servers, but they share the same building level risks: a power fault, a cooling problem, a bad network change or a fibre cut. If everything lives in one zone, those risks hit everything at once. That is what happened to Aditya.

Availability maths makes the point. If one zone gives you, say, 99.9% availability for your setup, two independent zones that can each carry the load push the chance of both being down at the same moment far lower. Real failures are never fully independent, but this is still the cheapest big reliability win most teams can get.

> **Note**
> 
> Being in three zones only helps if each zone can actually serve traffic on its own. Three app servers in three zones talking to one database in a single zone still has a single point of failure.

---

## 3. The Reference Design

Here is the shape most teams use for a web service on AWS. The same pattern applies on Azure and Google Cloud with different product names.

![Architecture from top to bottom. Users send app and website traffic to a yellow load balancer node that has nodes in all three AZs. The load balancer sends traffic to three white boxes side by side: AZ a, AZ b and AZ c, each with 2 app servers. All three point to a black database primary node in AZ a, which keeps a synchronous copy on a standby replica in AZ b.](../images/sre-multi-availability-zone-deployment-concept/1796026932558-94022092.png)

*Every layer exists in more than one zone. Only the database primary is in one zone at a time, and it has a standby ready.*

- **Load balancer:** an Application Load Balancer needs subnets in at least two AZs and places its own nodes in each one. Cross zone load balancing is on by default for ALB, so traffic spreads evenly across all healthy targets.
- **App tier:** an Auto Scaling group with subnets in all three zones. It spreads instances evenly and replaces failed ones in healthy zones.
- **Database:** RDS Multi-AZ keeps a synchronous standby in another zone. On failure RDS promotes the standby and points the same DNS endpoint at it. AWS documents this failover as typically taking one to two minutes for a standard Multi-AZ instance.
- **Networking:** one NAT gateway per zone, because a NAT gateway lives in a single zone. Sharing one NAT gateway means private servers in other zones lose internet access if its zone fails.

#### The same design in Terraform

```hcl
resource "aws_autoscaling_group" "api" {
  name                = "exam-api"
  min_size            = 6
  max_size            = 12
  desired_capacity    = 6
  vpc_zone_identifier = [aws_subnet.private_a.id, aws_subnet.private_b.id, aws_subnet.private_c.id]
  target_group_arns   = [aws_lb_target_group.api.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.api.id
    version = "$Latest"
  }
}

resource "aws_db_instance" "main" {
  identifier                  = "exam-db"
  engine                      = "postgres"
  instance_class              = "db.r6g.large"
  allocated_storage           = 200
  multi_az                    = true
  username                    = "examadmin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.private.name
  backup_retention_period     = 7
}
```

*Three subnets in three zones for the app, and `multi_az = true` for the database. `health_check_type = "ELB"` lets the group replace servers the load balancer marks unhealthy.*

---

## 4. Checking Where Things Actually Run

Aditya's first job was simply to look. These read only commands show which zones exist and where your servers sit. The outputs are examples from an AWS account in Mumbai; your IDs will differ.

```bash
aws ec2 describe-availability-zones --region ap-south-1 \
  --query 'AvailabilityZones[].[ZoneName,ZoneId,State]' --output table
```

```plaintext
-------------------------------------------
|        DescribeAvailabilityZones        |
+--------------+------------+-------------+
|  ap-south-1a |  aps1-az1  |  available  |
|  ap-south-1b |  aps1-az3  |  available  |
|  ap-south-1c |  aps1-az2  |  available  |
+--------------+------------+-------------+
```

Notice that the zone name and the zone ID do not line up neatly. AWS maps names like ap-south-1a to physical zones differently for each account. When you coordinate with another team or account, compare **zone IDs**, not names.

```bash
aws ec2 describe-instances --region ap-south-1 \
  --filters Name=tag:app,Values=exam-api Name=instance-state-name,Values=running \
  --query 'Reservations[].Instances[].[InstanceId,Placement.AvailabilityZone]' --output text
```

```plaintext
i-0a1b2c3d4e5f60718	ap-south-1a
i-0b2c3d4e5f6071829	ap-south-1a
i-0c3d4e5f607182930	ap-south-1a
i-0d4e5f60718293a41	ap-south-1a
```

Every server in one zone. On Kubernetes, the equivalent check is the standard zone label on nodes.

```bash
kubectl get nodes -L topology.kubernetes.io/zone
```

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION   ZONE
ip-10-0-11-20.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5   ap-south-1a
ip-10-0-21-87.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5   ap-south-1b
ip-10-0-31-45.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5   ap-south-1c
```

---

## 5. Spreading Kubernetes Pods Across Zones

Nodes in three zones are not enough. The scheduler can still put all replicas of a deployment on nodes in one zone. A **topology spread constraint** tells it to keep the replicas balanced, and a **PodDisruptionBudget** stops node drains from removing too many at once.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-api
spec:
  replicas: 6
  selector:
    matchLabels:
      app: exam-api
  template:
    metadata:
      labels:
        app: exam-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: exam-api
      containers:
        - name: api
          image: registry.example.in/exam/api:2.8.1
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: exam-api-pdb
spec:
  minAvailable: 4
  selector:
    matchLabels:
      app: exam-api
```

*`maxSkew: 1` means no zone may have more than one replica above any other zone. `DoNotSchedule` keeps a pod Pending rather than break the balance.*

Storage needs care too. An EBS volume lives in one zone, so a pod using it can only run in that zone. Setting `volumeBindingMode: WaitForFirstConsumer` on the StorageClass makes Kubernetes create the volume in the zone where the pod is scheduled instead of picking a zone first.

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3-zonal
provisioner: ebs.csi.aws.com
volumeBindingMode: WaitForFirstConsumer
parameters:
  type: gp3
```

---

## 6. What Happens When a Zone Fails

![Failover sequence in two rows. Top row: a black node, AZ a fails because power or network is lost, leads to health checks fail and targets are marked unhealthy, which leads to a yellow node where traffic shifts to AZ b and AZ c. That continues to the second row: the database fails over and the standby becomes primary, then auto scaling refills with new servers in b and c, and finally a black node, the service stays up and users barely notice.](../images/sre-multi-availability-zone-deployment-concept/1796026933210-821648009.png)

*With a proper multi-AZ design, a zone failure becomes a short blip instead of an outage.*

The hidden requirement is **capacity**. If six servers are spread two per zone and each runs at 60% CPU, losing a zone leaves four servers to carry 100% of the load. Each jumps to about 90%, right when auto scaling is still launching replacements and maybe struggling because every other customer in that region is doing the same.

AWS calls the fix **static stability**: run enough spare capacity in the remaining zones that they can absorb the loss without needing to launch anything new. With three zones, a simple rule is to keep normal peak utilisation below about 60%, so two zones can carry the full load.

> 💡 **Plan for N minus one**
> 
> Ask one question about every layer: if one zone vanished right now, could the other zones handle peak traffic with what is already running? If the answer depends on launching new servers during the incident, the design is not yet statically stable.

---

## 7. Costs and Traps

| Item | Single AZ | Multi-AZ | Why it matters |
|---|---|---|---|
| App servers | N servers | Often 1.3 to 1.5 times N for spare capacity | Spare capacity is the price of static stability |
| RDS database | One instance | Roughly double the instance cost | You pay for the standby even when idle |
| Cross-AZ traffic | Free inside one zone | Charged per GB in each direction | Chatty services between zones add up |
| NAT gateways | One | One per zone | Each has an hourly charge plus data processing |
| EBS volumes | Zonal | Still zonal | Need replication or snapshots to move zones |

Cross-AZ data transfer is the trap teams notice on the bill. On AWS it is typically about $0.01 per GB in each direction. A service that sends 50 TB a month between zones pays roughly $1,000, or about ₹85,000, just for that traffic. Zone aware caches help, but never move everything back into one zone to save money.

---

## 8. Aditya's Rebuild, and the Next Zone Failure

Over three weeks Aditya moved the platform to the design in this lesson, step by step and without downtime.

1. **Map the gaps:** list every component and its zone with the commands from section 4.
2. **Fix networking:** create private subnets and a NAT gateway in ap-south-1b and 1c.
3. **Spread the app:** point the Auto Scaling group at all three subnets with 9 servers, three per zone, at about 55% peak CPU.
4. **Protect the database:** convert RDS to Multi-AZ with `modify-db-instance --multi-az` during a quiet window.
5. **Test it:** run a game day using AWS Fault Injection Service in a staging account to simulate losing one zone.
6. **Watch it:** add a dashboard of healthy targets per zone and an alert when any zone drops below two.

Four months later another zone level event hit the Mumbai region during an evening test. This time the load balancer stopped sending traffic to the affected zone within about 30 seconds, the remaining six servers ran at around 80% CPU, and the RDS standby took over in just under two minutes. A few hundred requests failed and were retried by the app. Students saw a short spinner. Nobody needed a refund, and the cloud bill had gone up by only about 22%.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: zone failures happen often enough that cloud providers design around them, and so should you.
- Reality: every layer, including NAT, database and caches, must exist in more than one zone.
- Reality: you need spare capacity in the surviving zones, not just presence in them.
- Reality: multi-AZ protects against a zone failure, not against a region outage or a bad deploy.

**❌ Cons**

- Myth: cloud data centres never go down, so one zone is fine.
- Myth: putting app servers in three zones makes the whole system multi-AZ.
- Myth: once you are in three zones, auto scaling will handle any failure.
- Myth: multi-AZ is the same as disaster recovery.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One NAT gateway for all zones | Its zone fails and every private server loses outbound access | One NAT gateway per zone with matching route tables |
| Single AZ database behind a multi-AZ app | The app survives but has nothing to talk to | Use RDS Multi-AZ or a replicated database |
| Running at 85% in every zone | Survivors overload when one zone is lost | Keep peak below about 60% with three zones |
| No topology spread on Kubernetes | All replicas land in one zone | Use topologySpreadConstraints on the zone label |
| Never testing failover | First real test happens during a live outage | Run a game day in staging every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Availability Zone? | Isolated data centres with own power and network, low latency links, inside one region |
| Multi-AZ vs multi-region? | Zone failure versus region failure, cost and complexity, sync versus async data |
| How does RDS Multi-AZ work? | Synchronous standby in another zone, automatic failover, same DNS endpoint |
| How do you spread pods across zones? | topologySpreadConstraints on topology.kubernetes.io/zone, PDBs, zone aware storage |
| What is static stability? | Enough capacity already running in surviving zones to absorb a zone loss |

#### A weak answer and a strong one

> Multi-AZ means we deploy in more than one zone so it is highly available.

> Multi-AZ means every critical layer runs in at least two zones of one region: the load balancer, an Auto Scaling group across three subnets, RDS with a synchronous standby, and a NAT gateway per zone. I also size for N minus one so two zones can carry peak load, and I test it with a fault injection game day. It protects against a zone failure, not a region outage.

The strong answer names each layer, mentions capacity and testing, and is honest about the limit of the design.

---

## 11. Try This Today

This exercise uses only read only commands and costs nothing on an AWS free tier account.

- **See your zones:** run the `describe-availability-zones` command from section 4 for `ap-south-1` and note the zone IDs.
- **Audit one service:** list where your instances, RDS databases (`aws rds describe-db-instances --query 'DBInstances[].[DBInstanceIdentifier,MultiAZ,AvailabilityZone]'`) and NAT gateways live.
- **Try topology spread:** on a kind cluster with three worker nodes, label them with `topology.kubernetes.io/zone` values a, b and c, apply the deployment from section 5 and check pod placement with `kubectl get pods -o wide`.
- **Write it down:** for each layer, answer: what happens if one zone disappears right now?

---

## 12. Key Takeaways

- An Availability Zone is an isolated group of data centres inside a region, linked to its neighbours by fast private networking.
- Multi-AZ means every critical layer exists in at least two zones, including the database and NAT.
- Load balancer health checks and database failover move traffic away from a failed zone automatically.
- Plan for N minus one: the surviving zones must carry peak load with capacity already running.
- Watch the costs of cross-AZ traffic and standby resources, and test failover before you need it.
- Next up is **Latency**, which opens the performance module and shows how to measure response time properly with percentiles instead of averages.
