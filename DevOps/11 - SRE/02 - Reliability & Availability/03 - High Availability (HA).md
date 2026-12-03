# High Availability (HA)

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-high-availability-ha

Sara ran infrastructure at a logistics startup in Chennai. Its dispatch API told 3,000 delivery drivers where to go next, and the whole thing lived on one EC2 instance in `ap-south-1a`, with PostgreSQL installed on the same machine. It had worked for two years. Everyone joked that the server was lucky.

One Tuesday at 11:40 AM the luck ran out. The instance failed its system status check after a hardware fault on the underlying host, and its EBS volume was impaired too. Sara rebuilt the server from the previous night's snapshot in another zone, which took 2 hours and 10 minutes. For that whole time 3,000 drivers stood outside warehouses with nothing on their screens. About 14,000 deliveries ran late, client brands charged ₹9 lakh in late delivery penalties, and the morning's orders had to be typed in again from the driver apps. The CTO asked one question in the review: why could one machine stop the whole company? This lesson is the answer Sara gave, and the system Sara built next.

![Map of this topic. A black header node says High Availability (HA) and points to six parts. What HA means, no single failure stops you. Single points of failure and failure domains. HA on AWS, an ALB, three AZs and Multi-AZ. HA on Kubernetes, replicas spread over zones. Testing failover, Sara's dispatch redesign. Interview questions, what they really ask.](../images/sre-high-availability-ha/1796025017302-368591099.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What High Availability Actually Means

> 💡 **In one line**
> 
> High availability is designing a system so that the failure of any single component, such as a server, a disk or a whole data centre, does not take the service down for users.

In the previous topic you learned to measure availability. High availability, usually shortened to **HA**, is how you design for a high number. It is not a product you buy or a checkbox in a console. It is an architecture choice built from three ingredients that must all be present:

- **Redundancy:** more than one copy of every important part, so there is something to fail over to.
- **Failure detection:** health checks that notice quickly and automatically when a copy stops working.
- **Automatic failover:** traffic moves to the healthy copies without a human typing commands at 3 AM.

Two servers with no health checks are not HA, because users keep hitting the dead one. Health checks with nothing to fail over to are not HA either. Sara's old setup had none of the three.

> HA is not about preventing failure. It is about making failure boring.

---

## 2. Single Points of Failure and Failure Domains

A **single point of failure** (SPOF) is any component whose failure alone stops the service. The first HA exercise is always the same: draw the request path and circle every box that has only one copy.

| Common SPOF | What happens when it fails | Typical HA fix |
|---|---|---|
| One app server | Every request fails | Several instances behind a load balancer |
| One database instance | Writes and reads stop | Primary with a standby and automatic failover, such as RDS Multi-AZ |
| One availability zone | Everything in that zone goes down together | Spread instances and subnets across at least two, ideally three AZs |
| One NAT gateway | Private servers lose internet access | One NAT gateway per AZ |
| One person who knows the system | Nobody can fix it on their holiday | Runbooks and shared on call |

Copies only help if they do not fail together. A **failure domain** is a group of things that can break at the same time: a host, a rack, an availability zone, a whole region. Three instances on the same physical host share one failure domain. AWS Mumbai, `ap-south-1`, has three availability zones, each with separate power, cooling and networking, so spreading across `ap-south-1a`, `1b` and `1c` protects you from a single zone failure.

> **Note**
> 
> Plan capacity as N+1. If peak traffic needs two instances, run three across three zones. Losing one zone then leaves exactly enough capacity, instead of overloading the survivors.

---

## 3. Active Active or Active Passive

There are two basic shapes for redundancy, and most real systems use both: active active for stateless app servers, active passive for databases.

|  | Active active | Active passive |
|---|---|---|
| How it works | All copies serve traffic at once | One copy serves, a standby waits |
| Failover time | Seconds, the load balancer just stops sending to the dead copy | Usually tens of seconds to a few minutes while the standby is promoted |
| Cost | Every copy does useful work | The standby mostly sits idle |
| Good fit | Stateless web and API servers | Databases, queues, anything with one writer |
| Example | Three app instances behind an ALB | RDS Multi-AZ primary and standby |

---

## 4. An HA Setup on AWS

Here is the design Sara proposed. Nothing in it is exotic; it is the standard pattern most AWS workloads should start from.

![AWS high availability architecture from top to bottom. Driver apps, 3,000 phones on mobile data, connect to an Application Load Balancer with nodes in all three AZs, shown in black. The load balancer sends traffic to three app instances, one each in ap-south-1a, ap-south-1b and ap-south-1c. All three app instances connect to the RDS primary in ap-south-1a, shown in yellow. A dashed synchronous copy arrow goes from the primary to the RDS standby in ap-south-1b, which takes over if the primary fails.](../images/sre-high-availability-ha/1796025018571-750464955.png)

*Every layer has more than one copy, and the copies live in different zones.*

The Terraform below shows the important parts. Subnets, the launch template and security groups are left out to keep it short.

```hcl
resource "aws_lb" "dispatch" {
  name               = "dispatch-alb"
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.alb.id]
}

resource "aws_lb_target_group" "dispatch" {
  name     = "dispatch-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health/ready"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_autoscaling_group" "dispatch" {
  name                = "dispatch-asg"
  min_size            = 3
  max_size            = 6
  desired_capacity    = 3
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = [aws_lb_target_group.dispatch.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.dispatch.id
    version = "$Latest"
  }
}

resource "aws_db_instance" "dispatch" {
  identifier                  = "dispatch-db"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 100
  multi_az                    = true
  db_subnet_group_name        = aws_db_subnet_group.dispatch.name
  username                    = "dispatch"
  manage_master_user_password = true
  backup_retention_period     = 7
}
```

*ha.tf: the ALB, target group, Auto Scaling group and a Multi-AZ PostgreSQL database.*

- **subnets on the ALB:** one public subnet per AZ. An Application Load Balancer needs subnets in at least two zones.
- **health_check:** a target is marked unhealthy after 2 failed checks 10 seconds apart, so about 20 seconds.
- **vpc_zone_identifier:** private subnets in all three zones, so the Auto Scaling group spreads instances across them.
- **health_check_type = "ELB":** the Auto Scaling group replaces instances that fail the load balancer check, not only ones that crash.
- **multi_az = true:** RDS keeps a synchronous standby in another zone and switches the database endpoint to it on failure, usually within one to two minutes.

---

## 5. HA on Kubernetes

If your app runs on Kubernetes, the same ideas appear as YAML. Three replicas alone are not enough, because the scheduler may put all three on one node. You have to ask for the spread.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: dispatch-api
  labels:
    app: dispatch-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: dispatch-api
  template:
    metadata:
      labels:
        app: dispatch-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: topology.kubernetes.io/zone
          whenUnsatisfiable: DoNotSchedule
          labelSelector:
            matchLabels:
              app: dispatch-api
      containers:
        - name: dispatch-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/dispatch-api:2.14.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 2
          livenessProbe:
            httpGet:
              path: /health/live
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: dispatch-api
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: dispatch-api
```

*dispatch-ha.yaml: three replicas spread one per zone, probes for failure detection, and a PodDisruptionBudget.*

- **topologySpreadConstraints:** keeps the number of pods per zone within 1 of each other, so three replicas land in three zones.
- **readinessProbe:** takes a pod out of the Service endpoints when it stops answering, which is the failure detection part.
- **livenessProbe:** restarts a container that is stuck, so a hung process does not sit there forever.
- **PodDisruptionBudget:** stops voluntary actions like node drains from taking more than one pod down at a time.

```bash
kubectl apply -f dispatch-ha.yaml
kubectl get pods -l app=dispatch-api -o wide
kubectl get nodes -L topology.kubernetes.io/zone
```

On an EKS cluster in ap-south-1 the output looks like this; names, IPs and versions will differ.

```plaintext
NAME                            READY   STATUS    RESTARTS   AGE   IP            NODE                                         NOMINATED NODE   READINESS GATES
dispatch-api-7c9f8d6b5d-4kq2x   1/1     Running   0          3m    10.0.11.84    ip-10-0-11-37.ap-south-1.compute.internal    <none>           <none>
dispatch-api-7c9f8d6b5d-9wd7m   1/1     Running   0          3m    10.0.12.142   ip-10-0-12-58.ap-south-1.compute.internal    <none>           <none>
dispatch-api-7c9f8d6b5d-tz5lp   1/1     Running   0          3m    10.0.13.29    ip-10-0-13-201.ap-south-1.compute.internal   <none>           <none>

NAME                                         STATUS   ROLES    AGE   VERSION               ZONE
ip-10-0-11-37.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5-eks-113cf36   ap-south-1a
ip-10-0-11-90.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5-eks-113cf36   ap-south-1a
ip-10-0-12-58.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5-eks-113cf36   ap-south-1b
ip-10-0-12-77.ap-south-1.compute.internal    Ready    <none>   12d   v1.33.5-eks-113cf36   ap-south-1b
ip-10-0-13-201.ap-south-1.compute.internal   Ready    <none>   12d   v1.33.5-eks-113cf36   ap-south-1c
ip-10-0-13-215.ap-south-1.compute.internal   Ready    <none>   12d   v1.33.5-eks-113cf36   ap-south-1c
```

One pod per zone, on nodes in `1a`, `1b` and `1c`. The cluster has two nodes per zone on purpose: with `DoNotSchedule`, a pod evicted from a zone that has no other node would stay Pending rather than break the spread.

---

## 6. Testing Failover Before It Tests You

An HA design you have never tested is a guess. Here is what should happen when one instance dies, and how long each step takes with the settings above.

![Failover sequence in two rows. Top row: the instance in ap-south-1a dies from a hardware fault, shown in black. The health check fails twice in 20 seconds. The ALB stops routing to the dead target, shown in yellow. Bottom row: the Auto Scaling group launches a replacement, then the system is back to three healthy instances and users never noticed, shown in black.](../images/sre-high-availability-ha/1796025019481-90377990.png)

*Detection and rerouting take seconds; the replacement happens in the background.*

Sara tested each layer on purpose during a quiet hour, one at a time, with the dashboard open.

```bash
kubectl drain ip-10-0-11-37.ap-south-1.compute.internal --ignore-daemonsets --delete-emptydir-data
aws rds reboot-db-instance --db-instance-identifier dispatch-db --force-failover
```

*The first command empties one node the safe way. The second forces a Multi-AZ database failover to the standby.*

```plaintext
node/ip-10-0-11-37.ap-south-1.compute.internal cordoned
Warning: ignoring DaemonSet-managed Pods: kube-system/aws-node-8xk2p, kube-system/kube-proxy-q7m4d
evicting pod default/dispatch-api-7c9f8d6b5d-4kq2x
pod/dispatch-api-7c9f8d6b5d-4kq2x evicted
node/ip-10-0-11-37.ap-south-1.compute.internal drained
```

The evicted pod came back on the other node in `ap-south-1a` within seconds, and the PodDisruptionBudget made sure the other two kept serving. The database failover took about 70 seconds, during which a few writes failed and the app's retry logic sent them again.

> 💡 **HA is a habit, not a diagram**
> 
> Every HA design has a weak spot you have not found yet. Teams that run small, planned failure tests every month find it on a calm afternoon. Teams that never test find it during a real outage, usually on the worst possible day.

---

## 7. Sara's Redesign, Step by Step

1. **Map the SPOFs:** one instance, one zone, one database on the same disk, and Sara as the only person who knew the setup.
2. **Split the database out:** move PostgreSQL to RDS with Multi-AZ, so the app servers hold no state.
3. **Add the load balancer:** an ALB with subnets in all three Mumbai zones and a deep `/health/ready` check.
4. **Run three app instances:** an Auto Scaling group across three private subnets, N+1 for peak traffic.
5. **Test each failure:** terminate an instance, force an RDS failover, and time every step.
6. **Write it down:** a short runbook so anyone on call can handle the next incident.

The monthly bill went up by about ₹38,000, which the CTO compared with the ₹9 lakh from one morning. Four months later, an instance in `ap-south-1a` failed again on a busy Saturday. The ALB stopped sending it traffic in about 20 seconds, the Auto Scaling group replaced it in under 4 minutes, and not a single driver called the support line. Sara found out from the alert summary on Monday.

---

## 8. Common Myths

**✅ Pros**

- Reality: two copies in the same zone or on the same host can fail together.
- Reality: HA protects against component and zone failures; a bad deploy or deleted table still needs backups and rollbacks.
- Reality: HA only works if failover is automatic and tested.
- Reality: most services need multi AZ, not multi region; pick based on the cost of downtime.

**❌ Cons**

- Myth: two servers automatically means high availability.
- Myth: an HA system cannot lose data or go down.
- Myth: a standby is enough even if nobody has tried failing over.
- Myth: every service needs active active across several regions.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All replicas in one zone | One zone outage takes everything down | Spread across zones with subnets or topology spread |
| Exactly enough capacity | Losing one copy overloads the rest | Plan N+1 for peak traffic |
| State on the app server | Failover loses sessions or uploads | Keep state in a database, cache or object storage |
| Shallow health checks | Broken instances still get traffic | Check the real dependencies in the readiness path |
| Never testing failover | The standby fails on the day you need it | Run planned failover tests regularly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is high availability? | No single failure stops the service: redundancy, detection, automatic failover |
| What is a single point of failure? | Any part with one copy whose failure stops the service, with examples |
| Active active vs active passive? | Both serve versus standby waits; failover time, cost and where each fits |
| How would you make a web app HA on AWS? | ALB across AZs, Auto Scaling group over subnets, RDS Multi-AZ, no state on servers |
| Is HA the same as disaster recovery? | No; HA handles component and zone failure, DR handles region loss and data loss |

#### A weak answer and a strong one

> High availability means running two servers so if one goes down the other one works.

> HA means no single failure takes the service down. It needs redundancy, health checks and automatic failover, and the copies must sit in separate failure domains. On AWS I would put an ALB across three AZs, an Auto Scaling group with N+1 capacity, and RDS Multi-AZ, then test it by terminating an instance and forcing a database failover. We did exactly that after a single instance outage cost us 2 hours.

The strong answer names all three ingredients, mentions failure domains, gives a concrete design and proves it with a test.

---

## 11. Try This Today

About 40 minutes on a laptop, free, using kind (Kubernetes in Docker).

- **Create a cluster:** make a kind cluster with three worker nodes and label them `topology.kubernetes.io/zone=zone-a`, `zone-b` and `zone-c` with `kubectl label node`.
- **Deploy:** apply the Deployment above with the image changed to `nginx:1.27`, port 80 and probe path `/`, and confirm one pod per node.
- **Break it:** run `kubectl drain` on one worker and watch the pod go Pending. Then explain why, using what you learned about `DoNotSchedule`.
- **Fix it:** change `whenUnsatisfiable` to `ScheduleAnyway` or add a second node in that zone, and drain again.

---

## 12. Key Takeaways

- High availability means no single component failure stops the service for users.
- It needs three things together: redundancy, failure detection and automatic failover.
- Copies must live in separate failure domains, such as different availability zones.
- Use active active for stateless servers and active passive, like RDS Multi-AZ, for databases.
- An untested failover is a guess, so test each layer on purpose and plan N+1 capacity.
- Next up is **Redundancy**, which goes deeper into the first ingredient: how many copies you need, where to put them and how to keep them in sync.
