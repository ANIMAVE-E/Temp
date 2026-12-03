# Horizontal Scaling

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-horizontal-scaling

Charvi ran the backend for an online test prep company in Hyderabad. The results API ran on one large EC2 instance, a c6i.4xlarge with 16 vCPUs. On a normal day it sat at 20% CPU. Then came the results of the national mock test. At 10 AM sharp, about 3 lakh students opened the app at once.

By 10:02 CPU was at 98% and pages took 14 seconds to load. The team had already moved to a bigger instance twice that year, and doing it again meant a stop, a resize and a start: six minutes of total downtime in the middle of the rush. Worse, logged in sessions lived in the server's memory, so the resize logged out every student. Social media was full of angry screenshots by 10:15.

The lesson Charvi took away was simple. There is always a bigger instance until there is not, and every resize hurts. The real answer was to stop growing one server and start adding more of them.

![Map of this topic. At the top is Horizontal Scaling. Below it are six parts: scale out versus up, more servers not bigger ones. Stateless servers, state lives outside. Charvi's results day, 3 lakh students at 10 AM. Scaling policies, target tracking and scheduled. A scale out step by step, from alarm to new instance. And interview questions, what they really ask.](../images/aws-horizontal-scaling/1796033696733-382744001.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Horizontal Scaling Actually Is

> 💡 **In one line**
> 
> Horizontal scaling means handling more load by adding more machines of the same kind behind a load balancer, and removing them when load drops, instead of making a single machine bigger.

People call it **scaling out** (adding servers) and **scaling in** (removing them). On AWS the usual building blocks are an **Application Load Balancer** to spread requests, an **Auto Scaling group** to add and remove EC2 instances, and a **launch template** that describes what each new instance looks like.

The same idea applies far beyond EC2. ECS services add tasks, Kubernetes adds pods with the Horizontal Pod Autoscaler, DynamoDB spreads data across partitions, and Aurora adds read replicas. Once the idea clicks for servers, you will see it everywhere.

---

## 2. Scale Out vs Scale Up

|  | Horizontal (scale out) | Vertical (scale up) |
|---|---|---|
| How | Add more instances | Move to a bigger instance type |
| Downtime to change | None, new instances join live | Usually a stop and start |
| Upper limit | Very high, add as many as you need | The largest instance type |
| Failure impact | One instance dies, others keep serving | One instance dies, everything is down |
| App requirement | Servers must be stateless | Works with almost any app |
| Cost pattern | Pay for many small units, scale in at night | Pay for peak size all day |

Vertical scaling is not wrong. It is quick and simple, and many databases still grow that way. But for web and API tiers that see spikes, horizontal scaling wins on availability and cost. The next topic covers vertical scaling properly.

---

## 3. The Rule That Makes It Work: Stateless Servers

A load balancer can send any request to any server. If a student logs in on Instance A and the next click lands on Instance B, B must still know who they are. So anything that must survive between requests has to live outside the server.

![Horizontal scaling architecture. Students using browsers and the mobile app send requests to an Application Load Balancer, highlighted in yellow, which spreads them. The load balancer forwards to an Auto Scaling group, shown as a dashed box, with Instance A in ap-south-1a, Instance B in ap-south-1b and Instance C in ap-south-1c. All instances use shared state outside the servers, shown in a second dashed box: ElastiCache for login sessions, RDS for results data, and S3 for PDF scorecards.](../images/aws-horizontal-scaling/1796033705090-62738863.png)

*Servers become interchangeable once sessions, data and files live outside them.*

| State | Where it used to live | Where it moved |
|---|---|---|
| Login sessions | Server memory | ElastiCache, or a signed token like a JWT |
| Uploaded and generated files | Local disk | S3, or EFS when a shared file system is truly needed |
| Results data | Already in RDS | RDS, with read replicas for heavy reads |
| Scheduled jobs | Cron on the one server | EventBridge Scheduler or a single worker service |

Charvi's Flask API needed only a few lines to move sessions out of memory. Flask Session stores them in Redis compatible ElastiCache, and the cookie only holds a session ID.

```python
import os

import redis
from flask import Flask, session
from flask_session import Session

app = Flask(__name__)
app.config["SECRET_KEY"] = os.environ["SECRET_KEY"]
app.config["SESSION_TYPE"] = "redis"
app.config["SESSION_REDIS"] = redis.from_url(os.environ["SESSION_REDIS_URL"])
Session(app)


@app.get("/me")
def me():
    return {"student_id": session.get("student_id"), "server": os.uname().nodename}
```

*SESSION_REDIS_URL points at the ElastiCache endpoint. The server field in the response shows which instance answered.*

> **Note**
> 
> Sticky sessions on the ALB can hide a stateful app for a while, but they defeat the point. When a sticky instance is terminated during scale in, every user pinned to it loses their session.

---

## 4. Scaling Policies: Target Tracking and Scheduled

An Auto Scaling group keeps the number of instances between a minimum and a maximum. Policies decide where in that range it should be. Charvi first gave the group room to grow and a warmup time, so a fresh instance is not counted in metrics before it is ready.

```bash
aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name results-api-asg \
  --min-size 3 --max-size 30 \
  --default-instance-warmup 120
```

*Minimum 3 keeps one instance in each Availability Zone. Warmup of 120 seconds matches how long the app takes to start.*

#### Target tracking

Target tracking works like a thermostat. You pick a metric and a target, and Auto Scaling adds or removes instances to keep the metric near it. For an API behind an ALB, requests per target usually tracks load better than CPU.

```json
{
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "ALBRequestCountPerTarget",
    "ResourceLabel": "app/results-alb/50dc6c495c0c9188/targetgroup/results-api/943f017f100becff"
  },
  "TargetValue": 800.0
}
```

*tt.json: keep each instance at about 800 requests per minute. The ResourceLabel joins the load balancer and target group IDs.*

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name results-api-asg \
  --policy-name req-per-target-800 \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration file://tt.json
```

```plaintext
{
    "PolicyARN": "arn:aws:autoscaling:ap-south-1:123456789012:scalingPolicy:6a1c2f9e-3b7d-4e55-a0c8-91f2d4b6e7a3:autoScalingGroupName/results-api-asg:policyName/req-per-target-800",
    "Alarms": [
        {
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-results-api-asg-AlarmHigh-2f4c9a1e-7d3b-4c8e-b6a5-0e9d1f2c3b4a",
            "AlarmName": "TargetTracking-results-api-asg-AlarmHigh-2f4c9a1e-7d3b-4c8e-b6a5-0e9d1f2c3b4a"
        },
        {
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-results-api-asg-AlarmLow-8b1e3d5f-2a6c-4f9d-a7e0-5c4b3a2d1e0f",
            "AlarmName": "TargetTracking-results-api-asg-AlarmLow-8b1e3d5f-2a6c-4f9d-a7e0-5c4b3a2d1e0f"
        }
    ]
}
```

AWS creates two CloudWatch alarms for you, AlarmHigh to scale out and AlarmLow to scale in. Do not edit them by hand; change the policy instead.

#### Scheduled scaling

Target tracking reacts to load, but it still needs a few minutes. When you know the spike is coming, scale before it. Results go live at 10 AM IST, which is 04:30 UTC, so Charvi raised the minimum at 9:15 AM IST and lowered it at 2 PM IST.

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name results-api-asg \
  --scheduled-action-name results-day-prewarm \
  --start-time 2026-12-05T03:45:00Z \
  --min-size 12 --max-size 40 --desired-capacity 12

aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name results-api-asg \
  --scheduled-action-name results-day-cooldown \
  --start-time 2026-12-05T08:30:00Z \
  --min-size 3 --max-size 30
```

*Start times are in UTC unless you pass --time-zone. The cooldown action leaves desired capacity alone so target tracking scales in gradually.*

For traffic that repeats daily or weekly, **predictive scaling** can learn the pattern from up to 14 days of history and launch capacity ahead of time. Run it in forecast only mode first to check its guesses.

---

## 5. The Same Setup in Terraform

```hcl
variable "asg_name" {
  type = string
}

variable "alb_resource_label" {
  type = string
}

resource "aws_autoscaling_policy" "requests" {
  name                   = "req-per-target-800"
  autoscaling_group_name = var.asg_name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ALBRequestCountPerTarget"
      resource_label         = var.alb_resource_label
    }
    target_value = 800
  }
}

resource "aws_autoscaling_schedule" "results_prewarm" {
  scheduled_action_name  = "results-day-prewarm"
  autoscaling_group_name = var.asg_name
  min_size               = 12
  max_size               = 40
  desired_capacity       = 12
  start_time             = "2026-12-05T03:45:00Z"
}

resource "aws_autoscaling_schedule" "results_cooldown" {
  scheduled_action_name  = "results-day-cooldown"
  autoscaling_group_name = var.asg_name
  min_size               = 3
  max_size               = 30
  desired_capacity       = -1
  start_time             = "2026-12-05T08:30:00Z"
}
```

*desired_capacity = -1 tells Terraform to leave desired capacity unchanged at that scheduled time.*

Keeping policies in code means the results day plan is reviewed in a pull request, and next year's exam just needs new dates.

---

## 6. How a Scale Out Actually Happens

![Scale out sequence in two rows. First row: requests per target climb to 1,400. The CloudWatch AlarmHigh alarm fires. Auto Scaling raises the desired capacity. Second row: new instances launch from the launch template. Health checks pass and warmup finishes. The ALB sends traffic to them and load per server drops, shown as the final outcome.](../images/aws-horizontal-scaling/1796033707983-290181903.png)

*From metric to new capacity usually takes a few minutes, which is why scheduled scaling helps before known spikes.*

After the event you can see exactly what happened. On Charvi's account the output looked like this; instance IDs and times will differ on yours.

```bash
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name results-api-asg \
  --max-items 4 \
  --query 'Activities[].[StartTime,StatusCode,Description]' \
  --output table
```

```plaintext
---------------------------------------------------------------------------------------------------
|                                    DescribeScalingActivities                                    |
+----------------------------------+------------+-------------------------------------------------+
|  2026-12-05T04:31:12.408000+00:00|  Successful|  Launching a new EC2 instance: i-0f3a9c21b7d4e6a58|
|  2026-12-05T04:31:12.402000+00:00|  Successful|  Launching a new EC2 instance: i-0b72e4d19a6c3f810|
|  2026-12-05T04:27:40.917000+00:00|  Successful|  Launching a new EC2 instance: i-04d8a1f6c2e9b7350|
|  2026-12-05T03:45:06.233000+00:00|  Successful|  Launching a new EC2 instance: i-09e5c7b3a1f2d4686|
+----------------------------------+------------+-------------------------------------------------+
```

The 03:45 launch is the scheduled prewarm. The 04:27 and 04:31 launches are target tracking reacting to the 10 AM rush.

> 💡 **Where the bottleneck goes next**
> 
> Adding web servers moves the pressure downstream. Thirty instances each opening 50 database connections means 1,500 connections, which can exhaust an RDS instance. Charvi added RDS Proxy to pool connections and a read replica for the results queries before results day.

---

## 7. Charvi's Results Day, Replayed

1. **Make the app stateless:** sessions to ElastiCache, scorecard PDFs to S3, the nightly cron to EventBridge Scheduler.
2. **Bake a launch template:** an AMI with the app installed, so a new instance serves traffic within two minutes.
3. **Create the Auto Scaling group:** c6i.large instances across three AZs, minimum 3, maximum 30, behind the ALB with ELB health checks.
4. **Add target tracking:** 800 requests per target per minute.
5. **Schedule the spike:** minimum 12 from 9:15 AM IST, back to 3 at 2 PM IST.
6. **Load test:** replay 2,000 requests a second in staging a week before and watch the group grow.

On the next results day the group started at 12 instances, grew to 21 by 10:06 AM and shrank back to 4 by evening. Pages loaded in under 400 milliseconds, nobody was logged out, and the bill for the day was lower than running the old c6i.4xlarge all month at peak size.

---

## 8. Common Myths

**✅ Pros**

- Reality: the app must be stateless first, or users lose sessions and files.
- Reality: Auto Scaling takes minutes, so schedule capacity before known spikes.
- Reality: more web servers push load to the database, which needs its own plan.
- Reality: smaller instances in several AZs survive failures a single big one cannot.

**❌ Cons**

- Myth: put any app behind a load balancer and it scales.
- Myth: Auto Scaling reacts instantly to a sudden rush.
- Myth: once the web tier scales, the whole system scales.
- Myth: one large instance is safer than many small ones.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sessions in server memory | Users get logged out when traffic moves | Store sessions in ElastiCache or use tokens |
| Scaling on CPU for an IO bound API | CPU stays low while requests queue up | Track ALBRequestCountPerTarget or latency |
| Max size set too low | Group stops growing at the worst moment | Set max with real headroom and watch quotas |
| No warmup time | Starting instances drag the average down and stall scaling | Set default instance warmup to real boot time |
| Ignoring database connections | RDS hits its connection limit at peak | Use RDS Proxy and read replicas |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Horizontal vs vertical scaling? | More machines vs bigger machine, downtime, limits, failure impact |
| What makes an app horizontally scalable? | Stateless servers, sessions and files stored outside |
| Which metric would you scale an API on? | Requests per target or latency, not only CPU, with reasons |
| How do you handle a known spike? | Scheduled scaling to prewarm, then target tracking |
| What breaks after you scale the web tier? | Database connections and hot partitions downstream |

#### A weak answer and a strong one

> Horizontal scaling is adding more servers. We use Auto Scaling so AWS handles it automatically.

> Horizontal scaling adds identical instances behind a load balancer instead of resizing one box, so there is no downtime and one failure does not take everything down. It only works if servers are stateless, so we keep sessions in ElastiCache and files in S3. We scale the API on ALBRequestCountPerTarget, prewarm with scheduled actions before results day, and use RDS Proxy so the database survives 30 instances.

The strong answer explains why, names the precondition, picks a sensible metric and shows the candidate thought about the database too.

---

## 11. Try This Today

This fits in the free tier or free plan credits if you clean up within a couple of hours.

- **Launch template:** Ubuntu 24.04 on a free tier eligible instance type, with user data that installs nginx and stress-ng.
- **Auto Scaling group:** minimum 1, maximum 3, across two subnets, with a target tracking policy on average CPU at 50%.
- **Create load:** connect to the instance and run `stress-ng --cpu 2 --timeout 600`.
- **Watch:** run `aws autoscaling describe-scaling-activities` every few minutes and see new instances launch, then scale in after the load stops. Delete the group when done.

---

## 12. Key Takeaways

- Horizontal scaling adds and removes identical servers behind a load balancer instead of resizing one.
- Servers must be stateless: sessions, files and jobs live outside the instance.
- Target tracking keeps a metric near a target; requests per target often suits APIs better than CPU.
- Scheduled and predictive scaling add capacity before a known spike, because reacting takes minutes.
- Scaling the web tier moves pressure to the database, so plan connections and replicas too.
- Next up is **Vertical Scaling**, which covers when making one machine bigger is the right call and how to do it with the least downtime.
