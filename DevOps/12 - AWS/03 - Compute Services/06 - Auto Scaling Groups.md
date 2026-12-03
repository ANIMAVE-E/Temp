# Auto Scaling Groups

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-auto-scaling-groups

Charvi looked after infrastructure for a payroll software company in Pune. About 1,200 small and mid sized businesses ran their monthly salaries on it, and almost all of them did it in the last three working days of the month. The API ran on four `c6i.large` EC2 instances that someone had launched by hand two years earlier, two in each of two Availability Zones, registered in a load balancer target group.

On the last working day of October, at 1:40 AM, the hardware under one of those instances failed. The instance still showed as *running*, but its system status check failed and it stopped answering. The load balancer quietly sent all traffic to the other three. Nobody noticed until 9:30 AM, when HR teams across the country started payroll runs. The three remaining servers sat at 95% CPU, payroll jobs that normally took 15 minutes took 70, and support received more than 300 tickets before lunch. Charvi replaced the broken server by hand at 10:15 AM. The fix took 4 minutes. The waiting took 8 hours.

![Map of this topic. At the top is a black header node, Auto Scaling Groups, pointing to six parts. Min, desired and max, the three numbers. How the group works, compare and correct. Build it with the CLI and Terraform. Health and lifecycle, replacing instances, hooks and standby. Instance refresh, rolling out a new version. And interview questions, what they really ask.](../images/aws-auto-scaling-groups/1796033092859-177628629.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Auto Scaling Group Actually Is

> 💡 **In one line**
> 
> An Auto Scaling group is a set of EC2 instances, launched from a launch template across the subnets you choose, that AWS keeps at a desired count between a minimum and a maximum, replacing unhealthy instances and adding or removing instances when the desired count changes.

The launch template answers *what* an instance looks like and user data answers *how it sets itself up*. The Auto Scaling group, usually shortened to ASG, answers *how many, where, and are they healthy*. It is the piece that makes a fleet look after itself. The group has no charge of its own; you pay for the instances, volumes and alarms it uses.

Every group revolves around three numbers:

| Setting | Meaning | Charvi's value |
|---|---|---|
| Minimum size | The group never runs fewer instances than this | 3, enough to survive losing one AZ |
| Desired capacity | How many the group tries to run right now | 4 on normal days, 8 at month end |
| Maximum size | The hard ceiling, also your cost guard | 12 |

Desired capacity must always sit between the minimum and the maximum. You can change it by hand, on a schedule, or through scaling policies driven by CloudWatch metrics. Scaling policies get their own topic later; this lesson is about the group itself.

---

## 2. How the Group Keeps Its Promise

An ASG is a control loop. Every so often it compares what should exist with what actually exists, and fixes the difference.

![Control loop of an Auto Scaling group. A black node, desired capacity, set by you, a schedule or a policy, feeds a yellow compare node, desired versus healthy running instances. Compare leads to three actions in one row: too few, launch from the template. Too many, terminate by policy. Zones uneven, rebalance across Availability Zones. All three lead to a black final node, steady state, always within min and max.](../images/aws-auto-scaling-groups/1796033094019-643021172.png)

*The group keeps correcting until the real fleet matches the desired count.*

- **Too few:** an instance failed, was terminated or desired went up. The group launches new instances from its launch template.
- **Too many:** desired went down. The termination policy picks which instances go. By default it first picks the AZ with the most instances, then prefers instances on the oldest launch template or configuration.
- **Zones uneven:** the group spreads instances evenly across the subnets you gave it. If one AZ ends up with more, it rebalances, launching new instances before terminating old ones.

This is why Charvi's minimum is 3 across three AZs. If a whole zone has trouble, two healthy instances remain and the group launches replacements in the zones that are fine.

---

## 3. Creating a Group With the CLI

The group needs a launch template, a list of subnets in different AZs and, for a web service, a load balancer target group.

```bash
aws autoscaling create-auto-scaling-group \
  --auto-scaling-group-name payroll-api-asg \
  --launch-template "LaunchTemplateName=payroll-api,Version=\$Default" \
  --min-size 3 \
  --max-size 12 \
  --desired-capacity 4 \
  --vpc-zone-identifier "subnet-0a1b2c3d4e5f60711,subnet-0b2c3d4e5f6071122,subnet-0c3d4e5f607112233" \
  --target-group-arns arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/payroll-api/6d0ecf831eec9f09 \
  --health-check-type ELB \
  --health-check-grace-period 300 \
  --tags Key=team,Value=payroll,PropagateAtLaunch=true
```

*Creates the group in three private subnets, attaches it to a target group and turns on load balancer health checks. On success the command prints nothing.*

- **Version=$Default:** the group follows the template's approved version, not whatever was created last.
- **--vpc-zone-identifier:** one subnet per AZ. This, not the template, decides where instances land.
- **--target-group-arns:** every new instance is registered in the target group automatically, and removed before it is terminated.
- **--health-check-type ELB:** treat an instance as unhealthy when the load balancer says so, not only when EC2 does.
- **PropagateAtLaunch=true:** copy the tag onto every instance the group launches.

```bash
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names payroll-api-asg \
  --query 'AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]' \
  --output table
```

*Lists each instance with its zone, lifecycle state and health.*

About a minute after creation the output looks like this; your IDs will differ:

```plaintext
---------------------------------------------------------------
|                  DescribeAutoScalingGroups                  |
+----------------------+--------------+------------+----------+
|  i-0a1b2c3d4e5f60718 |  ap-south-1a |  InService |  Healthy |
|  i-0b2c3d4e5f6a7b8c9 |  ap-south-1b |  InService |  Healthy |
|  i-0c3d4e5f6a7b8c9d0 |  ap-south-1c |  InService |  Healthy |
|  i-0d4e5f6a7b8c9d0e1 |  ap-south-1a |  Pending   |  Healthy |
+----------------------+--------------+------------+----------+
```

---

## 4. Health Checks and the Instance Lifecycle

Self healing is only as good as the health check behind it. Charvi's old setup had the right instance count on paper, yet one server had been dead for 8 hours.

| Health check type | What marks an instance unhealthy | Catches |
|---|---|---|
| EC2 (always on) | Instance is not running, or a status check fails | Hardware failure, kernel panic, stopped instance |
| ELB (you turn it on) | The target group's health check fails | App crashed, port closed, /health returning 500 |

With only EC2 checks, an instance whose Java process has crashed still looks healthy, because the machine itself is fine. With ELB checks the group sees what the users see. The **health check grace period** tells the group to ignore failures for the first few seconds after launch while the app boots. Set it explicitly to cover your real boot time; Charvi's instances take about 3 minutes, so 300 seconds leaves room.

![Instance lifecycle in two rows. Top row: Pending, launched from the template. Pending:Wait, an optional launch hook, shown in grey. InService, passes health checks, highlighted in yellow. Bottom row: unhealthy or scale in, the instance is chosen to leave. Terminating:Wait, where jobs are drained and logs saved. Terminated, shown as the black final node, and replaced if still needed.](../images/aws-auto-scaling-groups/1796033094994-287599772.png)

*Hooks pause an instance at launch or termination so your own steps can run.*

#### Lifecycle hooks

A hook pauses an instance in a wait state so you can do work first, for example finishing a running payroll job before the instance disappears:

```bash
aws autoscaling put-lifecycle-hook \
  --lifecycle-hook-name drain-jobs \
  --auto-scaling-group-name payroll-api-asg \
  --lifecycle-transition autoscaling:EC2_INSTANCE_TERMINATING \
  --heartbeat-timeout 600 \
  --default-result CONTINUE
```

*Gives each leaving instance up to 10 minutes. If nothing answers, the group continues anyway.*

```bash
aws autoscaling complete-lifecycle-action \
  --lifecycle-hook-name drain-jobs \
  --auto-scaling-group-name payroll-api-asg \
  --instance-id i-0c3d4e5f6a7b8c9d0 \
  --lifecycle-action-result CONTINUE
```

*Your drain script calls this when the jobs are done, so the instance does not wait the full timeout.*

#### Standby and scale in protection

To debug one instance without the group replacing it, move it to Standby: `aws autoscaling enter-standby --auto-scaling-group-name payroll-api-asg --instance-ids i-0a1b2c3d4e5f60718 --should-decrement-desired-capacity`. It leaves the target group but keeps running, and `exit-standby` brings it back. To stop a busy instance being picked during scale in, use `set-instance-protection --protected-from-scale-in`. Protection does not stop health replacement.

---

## 5. Rolling Out a New Version: Instance Refresh

A new launch template version only affects new launches. To replace the instances already running, use an **instance refresh**. It replaces instances in batches while keeping a minimum percentage healthy.

```bash
aws autoscaling start-instance-refresh \
  --auto-scaling-group-name payroll-api-asg \
  --desired-configuration '{"LaunchTemplate":{"LaunchTemplateName":"payroll-api","Version":"5"}}' \
  --preferences '{"MinHealthyPercentage":90,"InstanceWarmup":300,"SkipMatching":true}'
```

*Moves the group to template version 5, keeps at least 90% of capacity healthy, and skips instances already on version 5.*

```bash
aws autoscaling describe-instance-refreshes \
  --auto-scaling-group-name payroll-api-asg \
  --query 'InstanceRefreshes[0].[Status,PercentageComplete,InstancesToUpdate]' \
  --output text
```

Halfway through a refresh of four instances, the output looks like this:

```plaintext
InProgress	50	2
```

If the new version looks wrong, `cancel-instance-refresh` stops it. Instances already replaced stay on the new version, so test a version on one instance first, exactly as in the launch templates topic.

---

## 6. The Same Group in Terraform

In real projects the group lives in code next to its launch template. Charvi's version also adds two scheduled actions for month end.

```hcl
variable "private_subnet_ids" {
  type = list(string)
}

variable "target_group_arn" {
  type = string
}

variable "launch_template_id" {
  type = string
}

variable "launch_template_version" {
  type = string
}

resource "aws_autoscaling_group" "api" {
  name                      = "payroll-api-asg"
  min_size                  = 3
  max_size                  = 12
  desired_capacity          = 4
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = var.launch_template_id
    version = var.launch_template_version
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 90
      instance_warmup        = 300
    }
  }

  tag {
    key                 = "team"
    value               = "payroll"
    propagate_at_launch = true
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}

resource "aws_autoscaling_schedule" "month_end" {
  scheduled_action_name  = "month-end-payroll"
  autoscaling_group_name = aws_autoscaling_group.api.name
  recurrence             = "0 6 28-31 * *"
  time_zone              = "Asia/Kolkata"
  min_size               = 6
  max_size               = 12
  desired_capacity       = 8
}

resource "aws_autoscaling_schedule" "after_payroll" {
  scheduled_action_name  = "after-payroll"
  autoscaling_group_name = aws_autoscaling_group.api.name
  recurrence             = "0 6 2 * *"
  time_zone              = "Asia/Kolkata"
  min_size               = 3
  max_size               = 12
  desired_capacity       = 4
}
```

*Passing the launch template's `latest_version` into `launch_template_version` makes Terraform start an instance refresh whenever the version changes. `ignore_changes` stops each apply from resetting a desired count that a schedule or policy has changed.*

The scheduled actions use a cron expression in India time. From the 28th to the 31st the group runs at least 6 and aims for 8 instances from 6 AM. On the 2nd it returns to 4.

---

## 7. Charvi's Month End, Done Properly

Charvi moved the API into an ASG two weeks before the November payroll window. This is what happened that month:

1. **Spread out:** the group ran across `ap-south-1a`, `1b` and `1c` with a minimum of 3 instead of two hand picked zones.
2. **Real health checks:** ELB health checks on `/health` with a 300 second grace period.
3. **Scheduled capacity:** at 6 AM on the 28th the group went from 4 to 8 instances, before any customer logged in.
4. **The failure:** at 2:10 AM on the 29th one instance stopped answering its health check.
5. **Self healing:** the group marked it unhealthy, terminated it and had a replacement InService in about 6 minutes.
6. **Rollout:** a patched AMI in template version 6 went out on the 3rd through an instance refresh, with no downtime.

> 💡 **What changed**
> 
> The hardware failed just like in October. This time Charvi learned about it from the morning report, not from 300 support tickets. Payroll for 1,240 companies finished on time, and the extra four servers ran only for the five busy days instead of all month.

---

## 8. Common Myths

**✅ Pros**

- Reality: a group with min, desired and max all equal is still valuable, because it replaces failed instances.
- Reality: with only EC2 health checks, a crashed app on a running instance is not replaced.
- Reality: changing the launch template does not touch running instances; an instance refresh does.
- Reality: the group itself is free; you pay for the instances it runs.

**❌ Cons**

- Myth: Auto Scaling groups are only useful when traffic goes up and down.
- Myth: once an ASG exists, every kind of failure is detected automatically.
- Myth: a new launch template version rolls out to the fleet on its own.
- Myth: Auto Scaling is a paid add on that costs extra per group.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| All subnets in one AZ | One zone issue takes out the whole fleet | Give the group one subnet per AZ, at least two AZs |
| Only EC2 health checks for a web app | Crashed apps keep receiving traffic | Use ELB health checks with a real /health endpoint |
| Grace period shorter than boot time | New instances are killed before they finish starting, in a loop | Set the grace period above your measured boot time |
| Maximum set very high with no thought | A bad policy or bug runs up a big bill | Pick a maximum you can afford and alert on it |
| Logging into instances to fix them | Fixes vanish when the group replaces the instance | Fix the template or user data, then refresh |
| Terraform resetting desired capacity | Every apply undoes scaling | Add desired_capacity to ignore_changes |

---

## 10. Interview Questions on This Topic

ASGs are a favourite in AWS and DevOps interviews because they connect EC2, load balancing and reliability.

| Question | What a strong answer includes |
|---|---|
| What are min, desired and max? | Floor, current target and ceiling; desired always between the other two |
| EC2 vs ELB health checks? | EC2 checks the machine, ELB checks the app; use ELB for web services with a grace period |
| How does an ASG survive an AZ failure? | Subnets in several AZs, AZ balancing, a minimum that covers losing one zone |
| How do you deploy a new AMI to an ASG? | New template version, test, then instance refresh with a minimum healthy percentage |
| What is a lifecycle hook used for? | Pausing launch or termination to bootstrap, drain connections or save logs |

#### A weak answer and a strong one

> An Auto Scaling group automatically adds servers when traffic increases and removes them when traffic decreases.

> An ASG keeps a fleet at a desired count between min and max, using a launch template and subnets across several AZs. I use ELB health checks with a grace period above our boot time, so a crashed app is replaced, not just a dead machine. New AMIs go out as a template version and an instance refresh at 90% minimum healthy, and a terminating lifecycle hook drains jobs first. In my last team that turned an 8 hour outage into a 6 minute automatic replacement.

The weak answer describes only scaling. The strong one covers self healing, zones, health check types and safe rollouts, with a real outcome.

---

## 11. Try This Today

This fits in the AWS free tier if you use free tier eligible instances such as `t3.micro` and delete everything afterwards.

- **Prepare:** reuse the launch template from the earlier topic with `t3.micro` and the nginx cloud-config from the user data topic.
- **Create:** a group with min 1, desired 2, max 3 across two default subnets in different AZs.
- **Watch it heal:** terminate one instance from the console and run the describe command every 30 seconds until a new one is InService.
- **Change desired:** run `aws autoscaling set-desired-capacity --auto-scaling-group-name YOUR_GROUP --desired-capacity 3` and watch which AZ gets the new instance.
- **Clean up:** run `aws autoscaling delete-auto-scaling-group --auto-scaling-group-name YOUR_GROUP --force-delete`, which also terminates its instances.

---

## 12. Key Takeaways

- An ASG keeps a fleet at a desired count between a minimum and a maximum, using a launch template.
- Spread the group over subnets in several AZs and set a minimum that survives losing one zone.
- Use ELB health checks with a realistic grace period so crashed apps are replaced, not just dead machines.
- Lifecycle hooks, standby and scale in protection give you control over launches and terminations.
- Running instances change only through replacement, so use an instance refresh to roll out new template versions.
- Next up is **Load Balancer (ALB, NLB, GWLB)**, which explains how traffic reaches these instances and how the three AWS load balancer types differ.
