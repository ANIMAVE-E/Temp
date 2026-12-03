# Auto Scaling

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-auto-scaling

Charvi was the second DevOps hire at an event ticketing startup in Chennai. The booking site ran on six `c7i.large` EC2 instances behind a load balancer, a number someone had picked a year earlier and never changed. For a normal day, six was plenty. Then a famous music composer announced a Chennai concert, and tickets went on sale at 7 PM on a Friday.

At 7:00 traffic went from about 900 requests per second to 8,200 in four minutes. CPU on all six servers hit 100%, the health checks started timing out, and the site showed errors for 25 minutes while Charvi launched new instances by hand. The founders later estimated ₹38 lakh in lost bookings. The irony hurt even more the next morning: from midnight to 8 AM those same six servers sat at 4% CPU every single night, costing money for nothing.

![Map of this topic. At the top is a black header node, Auto Scaling, pointing to six parts. What it does, capacity follows demand. Scaling policies, target tracking, step and scheduled. The building blocks, launch template, group, min and max. Health and refresh, replacing instances and rolling out changes. Build it with the CLI and with Terraform. And interview questions, what they really ask.](../images/aws-auto-scaling/1796023763860-797305570.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Auto Scaling Actually Does

> 💡 **In one line**
> 
> Amazon EC2 Auto Scaling keeps a group of EC2 instances at the right size by launching instances when demand rises, terminating them when demand falls, and replacing any instance that becomes unhealthy, all within limits you set.

The previous topic made one server bigger. Auto Scaling is horizontal scaling on autopilot. You describe *what* an instance looks like and *how many* you want in different conditions, and AWS keeps the real number matching that, every minute of the day.

It gives you two separate wins:

- **Elasticity:** more instances during a ticket sale, fewer at 3 AM, so you pay for roughly what you use.
- **Self healing:** if an instance crashes or fails its health checks, the group terminates it and launches a fresh one, even when traffic is flat.

Auto Scaling itself has no extra charge. You pay for the EC2 instances, EBS volumes and CloudWatch alarms it uses.

---

## 2. The Building Blocks

Every Auto Scaling setup has the same few parts.

| Part | What it holds | Example |
|---|---|---|
| Launch template | AMI, instance type, security groups, IAM role, user data | tickets-web, version 7 |
| Auto Scaling group (ASG) | Which template, which subnets, size limits | tickets-asg in 3 private subnets |
| Minimum size | The group never goes below this | 2 |
| Maximum size | The group never goes above this | 30 |
| Desired capacity | How many the group aims for right now | Changes all day, for example 4 |
| Scaling policies | Rules that change desired capacity | Keep average CPU near 50% |
| Health checks | How the group decides an instance is broken | EC2 status checks plus ELB checks |

Launch templates replaced the older launch configurations, which AWS no longer offers to new accounts. Templates are versioned, so you can roll forward and back, and they support newer features such as mixed instance types and Spot.

> **Note**
> 
> The minimum and maximum are your safety rails. The minimum protects availability, so set it to at least 2 across two Availability Zones. The maximum protects your bill and your database, which may not survive 200 app servers opening connections at once.

---

## 3. Building a Group With the AWS CLI

#### Step 1: the launch template

The template data lives in a JSON file. The AMI here already has the app installed; user data only starts the service. `UserData` must be base64 encoded.

```json
{
  "ImageId": "ami-0c4f7b2a9d1e83561",
  "InstanceType": "c7i.large",
  "IamInstanceProfile": { "Name": "tickets-web-profile" },
  "SecurityGroupIds": ["sg-0a1b2c3d4e5f60718"],
  "MetadataOptions": { "HttpTokens": "required" },
  "UserData": "IyEvYmluL2Jhc2gKc3lzdGVtY3RsIHN0YXJ0IHRpY2tldHMtd2ViCg==",
  "TagSpecifications": [
    {
      "ResourceType": "instance",
      "Tags": [{ "Key": "Name", "Value": "tickets-web" }]
    }
  ]
}
```

*lt.json. HttpTokens required forces IMDSv2 on every instance the group launches.*

```bash
aws ec2 create-launch-template \
  --launch-template-name tickets-web \
  --launch-template-data file://lt.json
```

#### Step 2: the Auto Scaling group

```bash
aws autoscaling create-auto-scaling-group \
  --auto-scaling-group-name tickets-asg \
  --launch-template 'LaunchTemplateName=tickets-web,Version=$Latest' \
  --min-size 2 --max-size 30 --desired-capacity 2 \
  --vpc-zone-identifier "subnet-0aa11bb22cc33dd44,subnet-0ee55ff66aa77bb88,subnet-0cc99dd00ee11ff22" \
  --target-group-arns arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/tickets-tg/6d0ecf831eec9f09 \
  --health-check-type ELB --health-check-grace-period 120 \
  --default-instance-warmup 120
```

*Three subnets in three Availability Zones, registered with the load balancer's target group, using ELB health checks.*

The single quotes around `$Latest` matter. Without them, bash would try to expand `$Latest` as a variable and send an empty version.

Check the group from the CLI. On a fresh group, after a minute or two, it looks like this; your values will differ.

```bash
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names tickets-asg \
  --query 'AutoScalingGroups[0].[MinSize,MaxSize,DesiredCapacity,length(Instances)]' \
  --output text
```

```plaintext
2	30	2	2
```

---

## 4. Scaling Policies: Telling the Group When to Grow

A group with no policy only self heals; it never changes size. Policies change the desired capacity. There are four kinds you will meet.

| Policy type | How it decides | Use it when |
|---|---|---|
| Target tracking | Keeps a metric near a target, like a thermostat | Default choice for most web and API tiers |
| Step scaling | Adds or removes set amounts as an alarm crosses levels | You need different jumps for 70% and 90% CPU |
| Scheduled scaling | Changes min, max or desired at set times | Known peaks such as a 7 PM sale or office hours |
| Predictive scaling | Forecasts load from past daily and weekly patterns | Traffic repeats and instances take long to boot |

#### Target tracking on CPU

```json
{
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "ASGAverageCPUUtilization"
  },
  "TargetValue": 50.0
}
```

*cpu50.json*

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name tickets-asg \
  --policy-name cpu-50 \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration file://cpu50.json
```

```plaintext
{
    "PolicyARN": "arn:aws:autoscaling:ap-south-1:123456789012:scalingPolicy:7b1d3c2e-5f4a-4b6c-9d8e-0a1b2c3d4e5f:autoScalingGroupName/tickets-asg:policyName/cpu-50",
    "Alarms": [
        {
            "AlarmName": "TargetTracking-tickets-asg-AlarmHigh-1c2d3e4f-5a6b-4c7d-8e9f-0a1b2c3d4e5f",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-tickets-asg-AlarmHigh-1c2d3e4f-5a6b-4c7d-8e9f-0a1b2c3d4e5f"
        },
        {
            "AlarmName": "TargetTracking-tickets-asg-AlarmLow-9f8e7d6c-5b4a-4c3d-2e1f-0a9b8c7d6e5f",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-tickets-asg-AlarmLow-9f8e7d6c-5b4a-4c3d-2e1f-0a9b8c7d6e5f"
        }
    ]
}
```

Target tracking creates and owns two CloudWatch alarms, one high and one low. Do not edit or delete them by hand. When average CPU climbs above the target, the policy works out how many instances bring it back near 50% and raises desired capacity in one step.

![How a scale out happens. Top row: the CPU metric in CloudWatch shows an average of 78%. The alarm owned by the target tracking policy fires. The policy, with a target of 50% CPU, is highlighted in yellow. Second row: desired capacity goes from 4 to 7, also yellow. The group launches new instances from the template, spread across Availability Zones. Finally the instances join the target group, which now gets traffic from the load balancer, shown as the black final node.](../images/aws-auto-scaling/1796023765744-740383601.png)

*The policy never launches instances directly. It changes desired capacity, and the group does the rest.*

For web tiers, `ALBRequestCountPerTarget` is often a better metric than CPU, because it tracks real user load. Scale in is deliberately slower than scale out, so a short dip in traffic does not remove instances you will need again a minute later.

#### Scheduled scaling for a known peak

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name tickets-asg \
  --scheduled-action-name friday-sale-prewarm \
  --start-time 2026-12-04T12:45:00Z \
  --min-size 10 --desired-capacity 10
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name tickets-asg \
  --scheduled-action-name nightly-floor \
  --recurrence '0 0 * * *' --time-zone 'Asia/Kolkata' \
  --min-size 2
```

*A one time action at 6:15 PM IST before a sale, and a daily action at midnight IST that lowers the floor again.*

---

## 5. Health Checks and Instance Lifecycle

Each instance in the group moves through a simple life.

![The life of an instance in an Auto Scaling group, top to bottom. It is launched from the template in the Pending state. It warms up while the app starts and the grace period runs. It becomes InService once it passes ELB health checks, highlighted in yellow. If it later fails health checks, it is marked Unhealthy, shown in grey. It is then terminated and replaced, and the group returns to its desired capacity, shown as the black final node.](../images/aws-auto-scaling/1796023767465-427437199.png)

*Unhealthy instances are not fixed. They are thrown away and replaced.*

- **EC2 health checks:** the default. Only catch hardware and OS level failures, such as a failed status check.
- **ELB health checks:** add the load balancer's view. If `/health` returns 500 because the app hung, the group replaces the instance. Turn this on whenever the group sits behind a load balancer.
- **Grace period:** how long a new instance gets before health checks count. Too short and the group kills instances that are still booting, in a loop.
- **Default instance warmup:** how long before a new instance's metrics count towards scaling decisions, so half started instances do not trigger more scaling.

To roll out a new AMI or config, create a new template version, then start an **instance refresh**. It replaces instances in batches while keeping a healthy percentage in service.

```bash
aws autoscaling start-instance-refresh \
  --auto-scaling-group-name tickets-asg \
  --preferences '{"MinHealthyPercentage": 90, "InstanceWarmup": 120}'
```

```plaintext
{
    "InstanceRefreshId": "5f2c8e1a-3b7d-4e9f-a1c2-6d8e0f4b2a97"
}
```

---

## 6. The Same Setup in Terraform

In real teams the group lives in code. One detail trips people up: once a policy is changing desired capacity, Terraform should not reset it on every apply.

```hcl
resource "aws_launch_template" "web" {
  name_prefix            = "tickets-web-"
  image_id               = var.ami_id
  instance_type          = "c7i.large"
  vpc_security_group_ids = [var.web_sg_id]

  metadata_options {
    http_tokens = "required"
  }
}

resource "aws_autoscaling_group" "web" {
  name                      = "tickets-asg"
  min_size                  = 2
  max_size                  = 30
  desired_capacity          = 2
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120
  default_instance_warmup   = 120

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "cpu-50"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}
```

*ignore_changes on desired_capacity stops Terraform from shrinking the group back to 2 in the middle of a peak.*

---

## 7. Common Myths

**✅ Pros**

- Reality: new instances take a few minutes to boot and warm up, so known peaks need scheduled pre scaling.
- Reality: the app must be stateless; sessions and uploads belong in Redis, DynamoDB or S3.
- Reality: the maximum size is a cost and safety control you choose on purpose.
- Reality: even a fixed size group is worth it for self healing alone.

**❌ Cons**

- Myth: Auto Scaling reacts instantly to any spike.
- Myth: any app can be put in a group without changes.
- Myth: a high maximum is free insurance.
- Myth: Auto Scaling is only useful when traffic changes.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only EC2 health checks behind a load balancer | A hung app keeps getting traffic and errors | Use ELB health checks with a real /health path |
| Grace period shorter than boot time | Instances are killed while starting, in a loop | Measure boot time and add a margin |
| Storing sessions or files on the instance | Users are logged out when scale in removes it | Keep state in Redis, DynamoDB or S3 |
| All subnets in one Availability Zone | One AZ problem takes out the whole group | Spread subnets across two or three AZs |
| Terraform resets desired capacity | An apply during a peak shrinks the fleet | ignore_changes on desired_capacity |

---

## 9. Charvi's Next Sale

Three weeks later the same composer added a second show. Charvi had used the time well.

1. **Made the app stateless:** sessions moved to Amazon ElastiCache, so any instance could serve any user.
2. **Baked an AMI:** the app was preinstalled, cutting instance boot to about 90 seconds.
3. **Built the group:** `tickets-asg` across three AZs, min 2, max 30, ELB health checks, target tracking at 50% CPU.
4. **Pre scaled the sale:** a scheduled action raised the minimum to 10 at 6:15 PM.
5. **Watched it work:** at 7:02 the group grew to 22 instances on its own, p99 latency stayed under 400 ms, and not one request failed.
6. **Let it shrink:** by 10 PM it was back to 4, and the midnight action brought the floor down to 2.

```bash
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name tickets-asg --max-items 3 \
  --query 'Activities[].[StartTime,StatusCode,Description]' --output text
```

```plaintext
2026-12-04T13:33:41.120000+00:00	Successful	Launching a new EC2 instance: i-0e7d6c5b4a3928170
2026-12-04T13:33:41.098000+00:00	Successful	Launching a new EC2 instance: i-0b2c3d4e5f6a71809
2026-12-04T13:32:10.554000+00:00	Successful	Launching a new EC2 instance: i-0a9f8e7d6c5b43120
```

> 💡 **What changed**
> 
> The app servers were the same size as before. What changed was that the number of them stopped being a guess. The fleet now follows real load in both directions, and the monthly EC2 bill fell by about a third because nights ran on two instances instead of six.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are min, max and desired capacity? | Floor, ceiling, current target; policies change desired within the limits |
| Target tracking vs step scaling? | Thermostat on one metric vs fixed jumps at alarm levels |
| How do you handle a known traffic spike? | Scheduled pre scaling, warm AMIs, predictive scaling |
| Why use ELB health checks in an ASG? | Catch app failures that EC2 status checks miss |
| How do you deploy a new AMI to a group? | New template version and an instance refresh with min healthy percentage |

#### A weak answer and a strong one

> Auto Scaling adds servers when CPU is high and removes them when CPU is low.

> An Auto Scaling group launches instances from a versioned launch template and keeps desired capacity between a min and max I choose. I usually use target tracking on CPU or ALB requests per target, ELB health checks so hung apps get replaced, and a grace period longer than boot time. For known peaks like a ticket sale I add a scheduled action, because new instances need a couple of minutes. Rollouts go through an instance refresh.

The strong answer shows the parts, the policy choice, the health check detail and the limits of reactive scaling. Those are exactly the follow up areas interviewers probe.

---

## 11. Try This Today

About 40 minutes. Auto Scaling is free; with free tier eligible `t3.micro` instances this lab fits in the free tier on most accounts.

- **Template:** create a launch template for Amazon Linux 2023 on `t3.micro` with user data that installs and starts nginx.
- **Group:** create a group with min 1, max 3, desired 1 across two default subnets, and add a target tracking policy at 40% CPU.
- **Self healing:** terminate the instance from the console and watch the activity history launch a replacement.
- **Scale out:** SSH in, run `stress-ng --cpu 2 --timeout 900s` after installing it, and watch desired capacity rise.
- **Clean up:** delete the group with `--force-delete`, then the template.

---

## 12. Key Takeaways

- An Auto Scaling group keeps desired capacity between a min and max and replaces unhealthy instances.
- Launch templates define the instance; versions plus instance refresh roll out changes safely.
- Target tracking is the default policy; add scheduled actions for known peaks.
- Use ELB health checks and a grace period longer than boot time.
- Keep the app stateless and the group spread across Availability Zones.
- Next up is **Elastic Load Balancing**, which gives the whole changing fleet one stable address and sends traffic only to healthy instances.
