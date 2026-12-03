# Auto Scaling (Concept)

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-auto-scaling-concept

Samar ran infrastructure for a food delivery startup in Bengaluru. Traffic had a clear shape: quiet at 4 AM, a lunch peak from 12:30 to 2:30, and a much bigger dinner peak from 7:30 to 10:30. To be safe, the team kept 12 `c6i.xlarge` instances running all day and all night behind an Application Load Balancer. That was about ₹1.3 lakh a month in compute, and at 4 AM most of those servers sat at 3% CPU.

Then came the IPL final on a Sunday night. Orders hit three times a normal dinner. Twelve servers were not enough, CPU sat at 95%, and checkout took nine seconds. Samar launched extra instances by hand from the console, but each one needed the right AMI, subnet, security group and target group, and by the time eight were ready, 25 minutes had passed. About 14% of orders failed in that window.

The next morning Samar wrote down the real requirement: fewer servers when it is quiet, more when it is busy, and nobody clicking anything at 9 PM. That is exactly what an EC2 Auto Scaling group does, and this lesson builds one in Terraform.

![Map of this topic. At the top is a black header node, Auto Scaling with Terraform. It points to six parts. Min, max and desired, the three numbers. Scaling policies, target, step and schedule. Launch templates, what each server looks like. Health and refresh, replacing bad servers. Samar's IPL final, where 14% of orders failed. And interview questions, what they really ask.](../images/terraform-auto-scaling-concept/1796031690397-633682711.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Auto Scaling Means

> 💡 **In one line**
> 
> An EC2 Auto Scaling group keeps a fleet of identical instances between a minimum and a maximum size, replaces any instance that becomes unhealthy, and changes the fleet size on its own based on metrics or a schedule.

Auto Scaling does two separate jobs. The first is **self healing**: if an instance fails its health check, the group terminates it and launches a fresh one. This works even if you never scale. The second is **elasticity**: a scaling policy watches a metric such as average CPU and raises or lowers the number of instances.

The Auto Scaling service itself has no extra charge. You pay only for the instances, volumes and CloudWatch alarms it uses. Saving money comes from running fewer instances when traffic is low.

---

## 2. The Pieces and How They Connect

An Auto Scaling setup on AWS is built from a few resources, each with one job.

- **Launch template (aws_launch_template):** the recipe for one instance: AMI, instance type, security groups, IAM instance profile and user data.
- **Auto Scaling group (aws_autoscaling_group):** which subnets to use, the min, max and desired counts, and which target groups new instances join.
- **Scaling policy (aws_autoscaling_policy):** the rule that changes desired capacity, usually by tracking a metric.
- **Scheduled action (aws_autoscaling_schedule):** a change at a fixed time, such as more servers before dinner.

![How the pieces connect, from top to bottom. A CloudWatch metric, the average CPU of the group, feeds a scaling policy that changes desired capacity. A launch template holding the AMI, instance type and user data feeds the Auto Scaling group, which has min 3 and max 20 and is shown in yellow. The scaling policy also points into the group. The group launches instances in two Availability Zones in private subnets. Those instances are registered automatically in the ALB target group, shown in black.](../images/terraform-auto-scaling-concept/1796031696978-788313696.png)

*The launch template says what to launch. The group says how many. The policy says when to change that number.*

---

## 3. Min, Max and Desired Capacity

Every group is controlled by three numbers. Getting them right is most of the design work.

| Setting | Meaning | Samar's value and why |
|---|---|---|
| min_size | The group never goes below this | 3, one per AZ plus one spare, enough for 4 AM |
| max_size | The group never goes above this | 20, a hard ceiling on cost even if a bug spikes CPU |
| desired_capacity | How many it should run right now | Starts at 3; the policy moves it between min and max |
| health_check_grace_period | Seconds to wait before health checks count | 120, the time the app needs to start |
| default_instance_warmup | Seconds before a new instance's metrics count | 120, so booting servers do not skew CPU |

Desired capacity is the number that moves. When a policy decides more servers are needed, it raises desired capacity, and the group launches instances until the actual count matches. When load drops, it lowers desired capacity and the group terminates the extra instances.

---

## 4. The Launch Template

The launch template replaces Samar's manual console steps. Every instance the group starts is built from it.

```hcl
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_launch_template" "orders" {
  name_prefix            = "orders-api-"
  image_id               = data.aws_ami.al2023.id
  instance_type          = "c6i.xlarge"
  vpc_security_group_ids = [aws_security_group.app.id]
  user_data              = filebase64("${path.module}/user_data.sh")

  iam_instance_profile {
    name = aws_iam_instance_profile.orders_api.name
  }

  metadata_options {
    http_tokens = "required"
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "orders-api"
    }
  }
}
```

*lt.tf: the recipe for every orders API server.*

- **image_id:** the latest Amazon Linux 2023 AMI found by the data source. Many teams bake their own AMI with Packer so boot is faster.
- **user_data:** a script that runs on first boot to pull and start the app. `filebase64` encodes it, as launch templates expect.
- **http_tokens = "required":** forces IMDSv2 for instance metadata, which blocks a common credential theft trick.
- **No subnet here:** the group picks subnets, so one template works in every Availability Zone.

Launch templates are versioned. Every change creates a new version number, which matters when you roll out a new AMI.

---

## 5. The Auto Scaling Group

```hcl
resource "aws_autoscaling_group" "orders" {
  name                      = "orders-api"
  min_size                  = 3
  max_size                  = 20
  desired_capacity          = 3
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [aws_lb_target_group.orders.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120
  default_instance_warmup   = 120

  launch_template {
    id      = aws_launch_template.orders.id
    version = aws_launch_template.orders.latest_version
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 90
    }
  }

  tag {
    key                 = "team"
    value               = "orders"
    propagate_at_launch = true
  }

  lifecycle {
    ignore_changes = [desired_capacity, min_size]
  }
}
```

*asg.tf: three to twenty servers across the private subnets, wired to the ALB target group.*

- **vpc_zone_identifier:** private subnets in two or more AZs. The group spreads instances evenly across them.
- **target_group_arns:** every new instance is registered in the ALB target group, and removed instances are deregistered. No attachments to manage by hand.
- **health_check_type = "ELB":** the group also trusts the ALB's health check. With the default `EC2`, an instance whose app has crashed but whose VM is fine is never replaced.
- **instance_refresh:** when the launch template version changes, Terraform starts a rolling replacement that keeps at least 90% of capacity healthy.
- **ignore_changes:** the policy and the schedule change desired capacity and min size all day. Without this, every `terraform apply` would reset them and undo live scaling.

---

## 6. Scaling Policies: Target, Step, Scheduled, Predictive

| Policy type | How it decides | Good for |
|---|---|---|
| Target tracking | Keeps a metric near a target, like a thermostat | Most web apps; start here |
| Step scaling | Adds or removes a set number per alarm breach size | Fine control when target tracking is too blunt |
| Simple scaling | One change, then waits for a cooldown | Older setups; prefer the two above |
| Scheduled action | Changes min, max or desired at a set time | Known peaks like dinner or a sale at noon |
| Predictive scaling | Forecasts load from past daily and weekly patterns | Regular cycles where boot time hurts |

Samar used target tracking on average CPU, plus two scheduled actions so the group is already larger before the dinner rush.

```hcl
resource "aws_autoscaling_policy" "cpu50" {
  name                   = "cpu-50"
  autoscaling_group_name = aws_autoscaling_group.orders.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 50
  }
}

resource "aws_autoscaling_schedule" "dinner" {
  scheduled_action_name  = "dinner-peak"
  autoscaling_group_name = aws_autoscaling_group.orders.name
  min_size               = 8
  max_size               = 20
  desired_capacity       = 8
  recurrence             = "0 19 * * *"
  time_zone              = "Asia/Kolkata"
}

resource "aws_autoscaling_schedule" "late_night" {
  scheduled_action_name  = "late-night"
  autoscaling_group_name = aws_autoscaling_group.orders.name
  min_size               = 3
  max_size               = 20
  desired_capacity       = 3
  recurrence             = "30 23 * * *"
  time_zone              = "Asia/Kolkata"
}
```

*scaling.tf: track 50% CPU all day, and raise the floor to 8 from 7 PM to 11:30 PM IST.*

Target tracking creates its own CloudWatch alarms; you do not write them. A target of 50% leaves room for the 3 to 5 minutes a new server needs to boot. Other predefined metrics include `ALBRequestCountPerTarget`, which suits apps limited by requests rather than CPU.

![Target tracking in action, in two rows. First row, left to right: the dinner rush starts and CPU climbs to 78%. The alarm fires because CPU is above target, shown in yellow. Desired capacity goes up from 6 to 9. Second row, left to right: new instances boot and user data starts the app. They pass the ALB health checks and join the target group, shown in yellow. CPU settles near 50% and users see no slowdown, shown in black.](../images/terraform-auto-scaling-concept/1796031698011-154021537.png)

*Scaling takes minutes, not seconds. A target below your pain point covers the gap.*

---

## 7. Watching It Work and Samar's Rollout

During the next match, Samar checked the group from a terminal. These outputs are from that night; your IDs and times will differ.

```bash
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names orders-api \
  --query 'AutoScalingGroups[0].[MinSize,DesiredCapacity,MaxSize,length(Instances)]' \
  --output text
```

```plaintext
8	9	20	9
```

```bash
aws autoscaling describe-scaling-activities \
  --auto-scaling-group-name orders-api \
  --max-items 1 \
  --query 'Activities[0].[StatusCode,Description,Cause]' \
  --output json
```

```plaintext
[
    "Successful",
    "Launching a new EC2 instance: i-0c4f2a9e81b7d3c55",
    "At 2026-11-28T14:35:58Z a monitor alarm TargetTracking-orders-api-AlarmHigh-6c1d0e7a-2b4f-4f7e-9a51-0d3c8b2e7f11 in state ALARM triggered policy cpu-50 changing the desired capacity from 8 to 9.  At 2026-11-28T14:36:10Z an instance was started in response to a difference between desired and actual capacity, increasing the capacity from 8 to 9."
]
```

The Cause field tells the whole story: which alarm fired, which policy ran and how desired capacity moved. Note that the times are in UTC; 14:35 UTC is 8:05 PM in India.

Samar rolled this out in steps.

1. **Make servers disposable:** move sessions to ElastiCache and uploads to S3 so any instance can be terminated safely.
2. **Write the launch template:** AMI, instance type, profile and a user data script that starts the app.
3. **Create the group with min 12:** match the old fleet first, attached to the existing target group.
4. **Drain the old servers:** deregister the hand made instances once the group's instances are healthy.
5. **Add policies:** target tracking at 50% CPU and the dinner schedule.
6. **Lower the floor:** after a quiet week, drop min to 3 and watch the bill.

> 💡 **What changed**
> 
> At the next big match the group went from 8 to 17 instances in about 12 minutes without anyone touching the console, checkout stayed under 800 ms, and failed orders stayed near zero. The average fleet across the month was about six servers, so the compute bill fell from about ₹1.3 lakh to roughly ₹70,000.

---

## 8. Common Myths

**✅ Pros**

- Reality: a new instance needs minutes to boot, run user data and pass health checks, so plan for that gap.
- Reality: Auto Scaling has no charge of its own; you pay only for the instances it runs.
- Reality: a group of one with min 1 and max 1 still gives you automatic replacement of a dead server.
- Reality: scale in terminates instances, so anything stored only on local disk is lost.

**❌ Cons**

- Myth: auto scaling reacts instantly to any spike.
- Myth: Auto Scaling groups are a paid add on.
- Myth: auto scaling is only useful for big fleets.
- Myth: instances in a group can keep sessions and uploads on their own disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No ignore_changes on desired_capacity | Every apply resets the fleet to the number in code | Ignore desired_capacity and any size a schedule changes |
| health_check_type left as EC2 behind an ALB | Instances with a crashed app are never replaced | Use ELB so the target group health check counts |
| Grace period shorter than app start time | New instances are killed before they finish booting, in a loop | Set the grace period above the real start time |
| Changing the template with no refresh | Old instances keep running the old AMI for weeks | Use instance_refresh or a rolling deploy |
| max_size too close to min_size | The group hits the ceiling during a real peak | Leave real headroom and alert at max |
| Target CPU at 85% | Users feel the slowdown before new servers are ready | Start around 50% and tune with data |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are min, max and desired? | Floor, ceiling and current target; policies move desired between the two |
| Launch template versus launch configuration? | Templates are versioned and current; launch configurations are the old, retired way |
| Why health_check_type ELB? | So an instance failing the ALB check is replaced, not just one with a dead VM |
| Which scaling policy would you start with? | Target tracking on CPU or request count per target, plus schedules for known peaks |
| Why ignore_changes on desired_capacity? | Scaling changes it at runtime; Terraform must not fight the policy |
| How do you roll out a new AMI? | New template version and an instance refresh with a minimum healthy percentage |

#### A weak answer and a strong one

> Auto scaling adds servers when traffic goes up. I set a minimum and a maximum and AWS handles the rest.

> I write a launch template and an Auto Scaling group across private subnets in two AZs, attached to the ALB target group with health_check_type set to ELB. I use target tracking at about 50% CPU, scheduled actions for known peaks, ignore_changes on desired capacity, and instance refresh to roll out new AMIs. At my last job that took us from a fixed fleet of 12 to an average of six, and peak nights scaled on their own.

The strong answer covers healing, scaling, the Terraform detail that trips people up and a real number.

---

## 11. Try This Today

Run this with `t3.micro` instances and destroy it the same day; free tier credits on a new account cover it.

- **Write:** a launch template whose user data installs nginx, and a group with min 1, max 3, desired 1 across two subnets.
- **Self heal:** terminate the instance from the console and watch the group launch a replacement within a couple of minutes.
- **Scale:** add a target tracking policy at 40% CPU, connect with Session Manager and run `yes > /dev/null &` twice to burn CPU.
- **Watch:** run `aws autoscaling describe-scaling-activities --auto-scaling-group-name YOUR_GROUP` and read the Cause field.
- **Clean up:** stop the load, then run `terraform destroy`.

---

## 12. Key Takeaways

- An Auto Scaling group heals the fleet by replacing unhealthy instances and resizes it with policies.
- The launch template says what to launch; min, max and desired say how many.
- Behind an ALB, set target_group_arns and health_check_type = "ELB" so app failures trigger replacement.
- Start with target tracking around 50% CPU, add schedules for known peaks, and keep instances stateless.
- Use ignore_changes on desired capacity and instance_refresh for new template versions.
- Next up is **Route53 (Concept)**, which gives this load balanced, auto scaled service a real domain name with alias records and health checks.
