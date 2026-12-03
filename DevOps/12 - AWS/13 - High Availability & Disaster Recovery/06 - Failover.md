# Failover

*AWS › High Availability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-failover

Vanya was a platform engineer at a quick commerce startup in Gurugram that promised groceries in 10 minutes. On a Friday at 9:05 PM, the busiest slot of the week, one Availability Zone in Mumbai had a networking problem. The team had done the textbook things: the RDS MySQL database was Multi-AZ, and the order service ran 18 ECS tasks across three zones behind an Application Load Balancer.

RDS did its job. The database failed over to the standby in about 75 seconds. Yet customers saw "Something went wrong" for 38 minutes. The Java service kept waiting on connections to the old database host. The Redis cache for carts was a single node in the broken zone. And the only NAT gateway sat in that zone too, so healthy tasks in the other zones could not reach the payment gateway. About 41,000 orders failed, roughly ₹48 lakh of sales. In the postmortem Vanya wrote: "The database failed over. Our system did not."

![Map of this topic. A black header node reads Failover and points to six parts. What failover is, a standby takes over, in yellow. Database and cache, RDS, Aurora and ElastiCache, in yellow. Four steps, detect, decide, switch and reconnect. The client side, timeouts and pools. Every layer, ALB, ASG, NAT and DNS. And interview questions, what they really ask, in grey.](../images/aws-failover/1796034172605-529212550.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Failover Means

> 💡 **In one line**
> 
> Failover is the process of moving work from a failed component to a healthy standby, automatically or by a human decision, so the service keeps running; it is only complete when clients are actually talking to the new component.

Every failover has a **primary** that normally does the work and a **standby** or replica ready to take over. Some standbys sit idle, like the standby of an RDS Multi-AZ instance. Others already serve traffic, like ECS tasks in other zones behind a load balancer, which simply absorb the extra load.

Two more words matter. **Failback** is moving back to the original primary later, which is a second change with its own risk. **Split brain** is when two components both believe they are the primary and both accept writes. Managed AWS services are designed to prevent it, which is one big reason to prefer them over home made failover scripts.

---

## 2. The Four Steps of Every Failover

Whether it is a load balancer target or a whole region, every failover goes through the same four steps. The total downtime is the sum of all four, and most teams only think about the third.

![The four steps of failover in two rows. First row: detect, a check fails twice. Then decide, automatic or human, in yellow. Then switch, the standby is promoted, in yellow. Second row: reconnect, clients find the new primary, then a black outcome node, serving again, then plan the failback.](../images/aws-failover/1796034174679-955043088.png)

*Downtime is detect time plus decide time plus switch time plus reconnect time.*

- **Detect:** health checks or alarms notice the failure. Fast checks mean fast detection, but too sensitive checks cause false failovers.
- **Decide:** automatic for components AWS manages well, like an RDS Multi-AZ instance. Often a human for a whole region, because failing over a region by mistake is expensive.
- **Switch:** the standby is promoted, a DNS record changes, or a load balancer stops sending traffic to a target.
- **Reconnect:** applications drop old connections and open new ones. This is the step that cost Vanya 36 of the 38 minutes.

---

## 3. Failover at Each Layer on AWS

Each AWS building block fails over differently, and some do not fail over at all unless you design for it.

| Layer | How failover works | Typical time | What you must do |
|---|---|---|---|
| ALB targets | Unhealthy targets stop getting new requests | Interval x unhealthy threshold | Good health checks, tasks in 2 or more AZs |
| Auto Scaling group | Replaces unhealthy instances | A few minutes to boot | Use ELB health checks, span AZs |
| RDS Multi-AZ instance | Standby promoted, DNS endpoint updated | Usually 1 to 2 minutes | Connect by endpoint name, never by IP |
| RDS Multi-AZ DB cluster | One of two readable standbys promoted | Often under 35 seconds | Same endpoint rules |
| Aurora | A replica is promoted to writer | Usually well under a minute | Have at least one replica in another AZ |
| ElastiCache Redis OSS or Valkey | Replica promoted with Multi-AZ on | Usually under a minute | At least one replica, automatic failover on |
| NAT gateway | No failover; it is zonal | Not applicable | One NAT gateway per AZ, per AZ route tables |
| Whole region | Route 53 failover routing | Minutes, depends on TTL | Covered in the next topic |

> **Note**
> 
> A single node cache, a single NAT gateway and an EBS volume are all zonal. If the zone goes, they go with it. Vanya's outage was really three single points of failure that nobody had listed.

---

## 4. Health Checks That Tell the Truth

Failover can only be as fast as detection. On an ALB, detection time is roughly the interval multiplied by the unhealthy threshold. Here is the target group Vanya's team settled on, in Terraform.

```hcl
resource "aws_lb_target_group" "api" {
  name        = "orders-api"
  port        = 8080
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  deregistration_delay = 30

  health_check {
    path                = "/healthz"
    port                = "traffic-port"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

variable "vpc_id" {
  type = string
}
```

*Two failed checks 10 seconds apart mark a task unhealthy in about 20 seconds. Three passes are needed before it gets traffic again.*

What the health endpoint checks matters as much as how often it is called.

- **Shallow check:** returns 200 if the process is up and can serve. Good for load balancer health checks.
- **Deep check:** also tests the database, cache and other dependencies. Useful for dashboards and alerts, dangerous for load balancers.

If every task's `/healthz` fails whenever the database blips, the ALB sees all targets as unhealthy at once. An ALB then fails open and sends traffic to all of them anyway, so the check gave you no protection, and an Auto Scaling group using those checks may start replacing perfectly good instances.

---

## 5. Database and Cache Failover, Hands On

You can trigger the same failovers AWS would perform, which is the only honest way to learn how long they take. Do this in staging first.

```bash
aws rds reboot-db-instance --db-instance-identifier orders-db --force-failover

aws rds describe-events --source-type db-instance \
  --source-identifier orders-db --duration 30 \
  --query 'Events[].[Date,Message]' --output text
```

*Force a Multi-AZ failover, then read the RDS events to see how long it took.*

On Vanya's staging database the events looked like this; your timings will differ.

```plaintext
2026-11-27T15:41:08.212000+05:30	Multi-AZ instance failover started.
2026-11-27T15:42:03.874000+05:30	DB instance restarted
2026-11-27T15:42:19.506000+05:30	Multi-AZ instance failover completed.
```

About 71 seconds from start to finish. For Aurora and ElastiCache the commands are different, but the idea is the same.

```bash
aws rds failover-db-cluster --db-cluster-identifier orders-aurora-staging \
  --target-db-instance-identifier orders-aurora-staging-2

aws elasticache test-failover --replication-group-id carts-staging \
  --node-group-id 0001
```

*Promote a chosen Aurora replica, and fail over the primary node of a Redis OSS or Valkey shard.*

---

## 6. The Client Side: Reconnecting Fast

When RDS fails over, the endpoint name stays the same but now points to a different IP address. New connections find the new primary within seconds. Old connections are the problem. If the old host vanished without closing them, the client keeps waiting, and on Linux a stuck TCP connection can take around 15 minutes to give up by default.

![What happens to application connections after a failover. A black node, the RDS endpoint flips to the standby in 1b, branches two ways. Left, in grey, no socket timeout means threads wait on the dead host, which leads to errors for 15 minutes until TCP gives up. Right, in yellow, timeouts and max lifetime mean dead sockets are dropped fast, which leads to errors for only 1 to 2 minutes while new connections succeed.](../images/aws-failover/1796034175688-705439064.png)

*The database fails over in about a minute either way. Client settings decide whether users notice for 2 minutes or 15.*

```yaml
spring:
  datasource:
    url: jdbc:mysql://orders-db.c9x2kq7hz1ab.ap-south-1.rds.amazonaws.com:3306/orders?connectTimeout=3000&socketTimeout=30000
    hikari:
      maximum-pool-size: 20
      connection-timeout: 3000
      validation-timeout: 2000
      max-lifetime: 300000
      keepalive-time: 60000
```

*application.yml for a Spring Boot service using HikariCP and MySQL Connector/J. All times are in milliseconds.*

- **connectTimeout and connection-timeout:** give up on a new connection after 3 seconds instead of hanging.
- **socketTimeout:** abort any query waiting more than 30 seconds on a socket, so threads are freed. Set it above your slowest normal query.
- **max-lifetime:** recycle every connection after 5 minutes, so the pool never holds very old sockets.
- **keepalive-time:** ping idle connections every minute so dead ones are found before a request uses them.

Two AWS options help further. **RDS Proxy** sits between the app and the database, keeps the client connections open and reconnects to the new primary for you. The **AWS Advanced JDBC Wrapper** has a failover plugin that knows the Aurora topology and switches quickly. Either way, also check DNS caching in your runtime and keep it short.

---

## 7. Vanya's Outage, Replayed With a Drill

Vanya refused to wait for the next real outage. The team used AWS Fault Injection Service (FIS) to rehearse failovers in staging, with a CloudWatch alarm as a stop condition.

```json
{
  "description": "Force Aurora failover in staging",
  "targets": {
    "cluster": {
      "resourceType": "aws:rds:cluster",
      "resourceArns": ["arn:aws:rds:ap-south-1:111122223333:cluster:orders-aurora-staging"],
      "selectionMode": "ALL"
    }
  },
  "actions": {
    "failover": {
      "actionId": "aws:rds:failover-db-cluster",
      "targets": { "Clusters": "cluster" }
    }
  },
  "stopConditions": [
    {
      "source": "aws:cloudwatch:alarm",
      "value": "arn:aws:cloudwatch:ap-south-1:111122223333:alarm:orders-5xx-high"
    }
  ],
  "roleArn": "arn:aws:iam::111122223333:role/fis-experiments"
}
```

*fis-aurora.json: one action that fails over the staging Aurora cluster, stopped automatically if the 5xx alarm fires.*

```bash
aws fis create-experiment-template --cli-input-json file://fis-aurora.json
aws fis start-experiment --experiment-template-id EXT6bQz2k9Lr4mWp
```

*Create the template once, then start it during a planned drill.*

After three weeks of fixes and drills, this is what the next zone failure looked like in production.

1. **Detect:** ALB health checks marked tasks in the bad zone unhealthy in about 20 seconds.
2. **Shift:** tasks in the other two zones took the traffic, and the ECS service started replacements there.
3. **Switch:** the database, now on Aurora with a replica in each zone, promoted a new writer in under a minute.
4. **Reconnect:** RDS Proxy held client connections, so the app saw a short pause instead of errors.
5. **Cache:** the Redis replication group promoted its replica in another zone automatically.
6. **Egress:** each zone now had its own NAT gateway, so payment calls never stopped.
7. **Review:** about 1,100 orders retried successfully; total customer impact was under 2 minutes.

> 💡 **What changed**
> 
> Vanya's team stopped asking "Is the database Multi-AZ?" and started asking "What happens at every layer, including our own client code, when one zone disappears?" Then they tested the answer instead of assuming it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi-AZ fails over the database; your app, cache and NAT need their own plan.
- Reality: total downtime includes detection and reconnection, which can be far longer than the switch.
- Reality: aggressive health checks cause false failovers and flapping.
- Reality: an untested failover usually reveals a surprise on the night it is needed.

**❌ Cons**

- Myth: enabling Multi-AZ on RDS makes the whole application highly available.
- Myth: if AWS says failover takes 60 seconds, users see 60 seconds of errors.
- Myth: the faster the health check, the better.
- Myth: failover is automatic, so there is nothing to test.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Connecting to the database by IP | App keeps hitting the old primary after failover | Always use the endpoint DNS name |
| No socket or connection timeouts | Threads hang for many minutes | Set connect and socket timeouts, recycle connections |
| One NAT gateway for all zones | Healthy zones lose internet when one zone fails | One NAT gateway and route table per AZ |
| Single node Redis | Cache and sessions vanish with the zone | Replication group with Multi-AZ automatic failover |
| Deep checks on the load balancer | All targets fail together on a dependency blip | Shallow checks for the ALB, deep checks for alerts |
| Never practising failover | Real timings and gaps stay unknown | Force failovers in staging and run FIS drills |

---

## 10. Interview Questions on This Topic

Failover questions are usually scenario based, and interviewers love to ask what happens after the database switches.

| Question | What a strong answer includes |
|---|---|
| What happens during an RDS Multi-AZ failover? | Standby promoted, endpoint DNS updated, usually 1 to 2 minutes |
| Why can the app stay down after the DB recovers? | Stale connections, no timeouts, DNS caching, connection pools |
| How do you size health checks? | Interval times threshold, shallow versus deep, avoiding flapping |
| What has no failover by default? | NAT gateway, single node cache, EBS volumes, single AZ groups |
| How do you test failover? | Forced failover commands, AWS FIS experiments with stop conditions |

#### A weak answer and a strong one

> We use Multi-AZ RDS, so if a zone goes down AWS automatically fails over and everything keeps working.

> Failover has four parts: detect, decide, switch and reconnect. RDS handles the switch in about a minute, but we also set JDBC connect and socket timeouts, a five minute max lifetime and RDS Proxy so the app reconnects fast. We run one NAT gateway per zone and Redis with a replica in another zone. We test it monthly with FIS, and our last zone failure cost under 2 minutes of impact.

The strong answer looks past the database to every layer and backs the claim with a drill and a number.

---

## 11. Try This Today

You can see failover with your own eyes on the free tier in under an hour.

- **Launch two instances:** two `t3.micro` or `t2.micro` instances in different AZs, each running a tiny web server that prints its AZ.
- **Put an ALB in front:** with a target group using a 10 second interval and an unhealthy threshold of 2.
- **Watch it:** run `while true; do curl -s http://YOUR-ALB-DNS/; sleep 1; done` in a terminal.
- **Break one:** stop the web server on one instance and time how long until every response comes from the other AZ.
- **Clean up:** delete the ALB, target group and instances. A load balancer bills by the hour if you forget it.

---

## 12. Key Takeaways

- Failover moves work from a failed component to a healthy standby, and it is finished only when clients reconnect.
- Downtime is the sum of detect, decide, switch and reconnect.
- RDS, Aurora and ElastiCache fail over automatically; NAT gateways, single node caches and EBS volumes do not.
- Client timeouts, connection recycling and RDS Proxy decide whether a one minute failover becomes a fifteen minute outage.
- Force failovers and run FIS drills so you know the real numbers before an incident.
- Next up is **Route 53 Failover Routing**, which applies the same ideas to DNS so a whole site can move to a standby in another region.
