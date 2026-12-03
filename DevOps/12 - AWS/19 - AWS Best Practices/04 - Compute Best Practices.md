# Compute Best Practices

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-compute-best-practices

Charvi was a site reliability engineer at an event ticketing company in Hyderabad. The booking API ran on 60 `m5.2xlarge` instances that had been launched by hand three years earlier and never touched since. Average CPU sat at 11%. The EC2 line on the bill was about ₹21 lakh a month, and nobody dared to shrink anything because nobody knew which server did what.

Then a famous band announced a Mumbai concert. Sales opened at noon, traffic jumped six times in two minutes, and the fixed fleet could not grow. For 8 minutes users saw 503 errors while 1.4 lakh people refreshed the page. The same week, a security review found port 22 open to the whole internet on 17 instances and the old IMDSv1 metadata service still enabled everywhere. The servers were too big on a normal day, too small on the big day, and too exposed on every day.

This lesson walks through the compute practices Charvi applied over the next two months, and how the next big sale went.

![Map of this topic. At the top is a black header node, Compute Best Practices, pointing to a dashed box with six parts. Compute model, EC2, containers or Lambda, in yellow. Scale and heal with ASG, Spot and health checks, in yellow. Right size it with Compute Optimizer and Graviton. Secure instances with IMDSv2, SSM and golden AMIs. Charvi's ticket sale, from a fixed fleet to an elastic one. And interview questions, what they really ask, in grey.](../images/aws-compute-best-practices/1796034398713-833302051.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compute Best Practices Cover

> 💡 **In one line**
> 
> Compute best practices mean choosing the simplest compute model that fits the workload, sizing it from real metrics, letting it scale and heal automatically, and launching every instance from a hardened, repeatable template with no manual access.

These ideas line up with the AWS Well-Architected Framework, mainly the Performance Efficiency, Reliability, Security and Cost Optimization pillars. They are not exotic. Most teams simply skip them because the first version worked, and nothing forced a second look.

Compute is usually the biggest single line on an AWS bill, so small habits here have large effects on both money and uptime.

---

## 2. Pick the Right Compute Model First

The cheapest server to manage is the one you do not run. Before tuning instances, Charvi asked of every workload which model fits best.

![Decision diagram. A black node, new workload, what does it need, points to a dashed row of three options. AWS Lambda for events that finish in under 15 minutes. ECS on Fargate, in yellow, for containers with no servers to manage. EC2 in an Auto Scaling group when you need full OS control. All three lead to a black node at the bottom: then right size it, measure, tune and repeat.](../images/aws-compute-best-practices/1796034399324-901148982.png)

*Choose the model first; tuning comes after.*

| Model | Best for | You manage | Watch out for |
|---|---|---|---|
| AWS Lambda | Event driven jobs, webhooks, short APIs | Code and memory setting | 15 minute limit, cold starts |
| ECS or EKS on Fargate | Containerised services without node work | Task size, image, scaling rules | Higher per vCPU price than EC2 at steady load |
| ECS or EKS on EC2 | Large container fleets, GPUs, daemons | Nodes, patching, bin packing | Node right sizing and upgrades |
| EC2 in an Auto Scaling group | Legacy apps, custom agents, steady heavy load | OS, AMI, scaling, patching | Drift if anyone changes servers by hand |

Charvi moved the ticket confirmation emails to Lambda and kept the booking API on EC2, because it used a native library that the team was not ready to containerise.

---

## 3. Right Size From Real Numbers

**AWS Compute Optimizer** analyses CloudWatch metrics, by default from the last 14 days, and recommends instance types. Memory is only included if you install the CloudWatch agent, so install it before trusting memory advice.

```bash
aws compute-optimizer get-ec2-instance-recommendations \
  --region ap-south-1 \
  --recommendation-preferences cpuVendorArchitectures=AWS_ARM64 \
  --query 'instanceRecommendations[].[instanceName,currentInstanceType,finding,recommendationOptions[0].instanceType]' \
  --output text
```

*Lists each instance, its current type, the finding and the top recommendation. The preference asks for Graviton options; by default Compute Optimizer suggests types with the current CPU architecture.*

For Charvi's account in Mumbai the result looked like this, trimmed to four rows. Your instances will differ.

```plaintext
booking-api-01	m5.2xlarge	Overprovisioned	m7g.xlarge
booking-api-02	m5.2xlarge	Overprovisioned	m7g.xlarge
search-worker	c5.xlarge	Optimized	c7g.xlarge
reports-batch	r5.large	Underprovisioned	r7g.xlarge
```

- **Graviton first:** AWS Graviton (arm64) instances such as m7g, c7g and m8g usually cost less per hour than similar x86 sizes and often perform better. Most Java, Node.js, Python and Go services run on them after a rebuild for arm64.
- **Current generation:** older families like m4 and t2 cost more for less. Moving m5 to m7g or m7i is often a free win.
- **Burstable with care:** t3 and t4g suit spiky, low average load. If CPU credits keep running out, move to a fixed performance family.
- **Storage too:** move gp2 volumes to gp3, which gives a 3,000 IOPS baseline at a lower price per GB.

---

## 4. Build a Fleet That Scales and Heals

A hand built server cannot grow at noon on sale day. Charvi rebuilt the booking API as an Auto Scaling group spread across three Availability Zones, behind an Application Load Balancer.

![The shape of a well built EC2 fleet, top to bottom. First row: a golden AMI built and patched by EC2 Image Builder feeds a launch template, in yellow, that sets IMDSv2, gp3 volumes and an SSM role. Second row: the Auto Scaling group, in yellow, runs an On-Demand base plus Spot, and ALB health checks replace bad instances. At the bottom, in black, target tracking keeps CPU near 50 percent.](../images/aws-compute-best-practices/1796034400037-560365049.png)

*Every instance comes from the same template, and the group decides how many to run.*

```hcl
resource "aws_launch_template" "api" {
  name_prefix            = "tickets-api-"
  image_id               = var.ami_id
  instance_type          = "m7g.xlarge"
  vpc_security_group_ids = [var.app_sg_id]

  iam_instance_profile {
    name = "tickets-api-ssm"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size = 30
      volume_type = "gp3"
      encrypted   = true
    }
  }
}

resource "aws_autoscaling_group" "api" {
  name                      = "tickets-api"
  min_size                  = 16
  max_size                  = 80
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120

  mixed_instances_policy {
    instances_distribution {
      on_demand_base_capacity                  = 16
      on_demand_percentage_above_base_capacity = 25
      spot_allocation_strategy                 = "price-capacity-optimized"
    }
    launch_template {
      launch_template_specification {
        launch_template_id = aws_launch_template.api.id
        version            = "$Latest"
      }
      override {
        instance_type = "m7g.xlarge"
      }
      override {
        instance_type = "m6g.xlarge"
      }
      override {
        instance_type = "m8g.xlarge"
      }
    }
  }

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 90
    }
  }
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "cpu-50"
  autoscaling_group_name = aws_autoscaling_group.api.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50
  }
}
```

*compute.tf: launch template, Auto Scaling group with mixed instances, and a target tracking policy. The variables live in variables.tf.*

- **on_demand_base_capacity = 16:** 16 On-Demand instances always run, enough for a normal weekday.
- **on_demand_percentage_above_base_capacity = 25:** above the base, one in four instances is On-Demand and three are Spot.
- **price-capacity-optimized:** AWS picks Spot pools with spare capacity and low price, which lowers interruption risk.
- **Three overrides:** more instance types mean more Spot pools to choose from.
- **health_check_type = "ELB":** an instance that fails the load balancer health check is replaced, not just one that stops running.
- **instance_refresh:** a new AMI rolls out gradually while at least 90% of capacity stays healthy.

> **Note**
> 
> Spot instances can be reclaimed with a two minute warning. Keep them for stateless, replaceable work, and keep the baseline on On-Demand or covered by Savings Plans.

---

## 5. Secure Every Instance by Default

The security review found two problems on all 60 servers. Charvi fixed both at the template level so no new instance could repeat them.

#### Require IMDSv2

IMDSv2 needs a session token for metadata requests, which blocks the classic SSRF trick of reading instance role credentials through a vulnerable app. New templates set `http_tokens = "required"`. For existing instances:

```bash
aws ec2 modify-instance-metadata-options \
  --instance-id i-0a3f9c2e71b84d5e6 \
  --http-tokens required --http-endpoint enabled
```

#### Replace SSH with Session Manager

With the SSM Agent and an instance role that includes the `AmazonSSMManagedInstanceCore` policy, engineers connect through AWS Systems Manager. No port 22, no key pairs, and every session can be logged.

```bash
aws ssm start-session --target i-0a3f9c2e71b84d5e6 --region ap-south-1
```

```plaintext
Starting session with SessionId: charvi-0d8f3b5a2c9e71f46
sh-5.2$ 
```

- **Golden AMIs:** EC2 Image Builder bakes the OS, agents and patches into an AMI on a schedule, so instances never drift.
- **Patching:** Systems Manager Patch Manager patches anything long lived; immutable fleets simply roll a new AMI.
- **Least privilege roles:** each fleet gets its own instance profile with only the permissions it needs.

---

## 6. Charvi's Rollout, Step by Step

1. **Measure:** install the CloudWatch agent everywhere and wait two weeks for Compute Optimizer data.
2. **Bake:** build an arm64 golden AMI with Image Builder and run the test suite on m7g.
3. **Template:** write the launch template with IMDSv2, gp3, encryption and the SSM role.
4. **Group:** create the Auto Scaling group with mixed instances and target tracking at 50% CPU.
5. **Shift traffic:** register the group with the load balancer and move traffic over a few days.
6. **Close the door:** remove port 22 from security groups and retire the hand built servers.
7. **Load test:** replay ten times normal traffic and confirm scale out time before the next sale.

For predictable spikes like a sale at noon, Charvi added a **scheduled action** that raises the minimum size at 11:30 AM, because target tracking alone reacts only after load arrives.

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name tickets-api \
  --scheduled-action-name concert-sale-warmup \
  --start-time 2026-12-12T06:00:00Z \
  --min-size 48 --desired-capacity 48
```

*06:00 UTC is 11:30 AM IST. Scheduled action times are in UTC unless you pass a time zone.*

> 💡 **What changed**
> 
> The new fleet runs on smaller, cheaper machines most of the day, yet can grow to 80 instances in a few minutes. Charvi stopped guessing the right size once a year and let metrics and scaling rules decide every minute.

---

## 7. Common Myths

**✅ Pros**

- Reality: bigger instances hide problems; scaling out handles spikes and failures better.
- Reality: Spot works well for stateless tiers when an On-Demand base stays in place.
- Reality: most interpreted and JVM languages run on Graviton with a rebuild and a test run.
- Reality: Session Manager gives shell access with no open ports and full audit logs.

**❌ Cons**

- Myth: pick the biggest instance so you never run out.
- Myth: Spot is too risky for anything in production.
- Myth: moving to ARM means rewriting the application.
- Myth: you need SSH and key pairs to debug servers.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing once at launch | Instances stay oversized for years | Review Compute Optimizer every month |
| One instance type for Spot | That pool runs dry and capacity vanishes | List several types and use price-capacity-optimized |
| EC2 health checks only | Hung apps stay in service | Use ELB health checks in the ASG |
| Leaving IMDSv1 on | SSRF bugs can leak role credentials | Set http_tokens to required in every template |
| Changing servers by hand | Drift breaks scale out and rollbacks | Bake changes into a new AMI and refresh |
| Scaling only on CPU for memory heavy apps | Instances run out of memory before scaling | Publish a memory or request metric and track that |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you right size EC2? | CloudWatch agent for memory, Compute Optimizer, current generation and Graviton, then test |
| When would you use Spot? | Stateless or batch work, mixed instances, several types, On-Demand base |
| Lambda, Fargate or EC2? | Duration, control needed, steady versus spiky load, team skills |
| What is IMDSv2 and why require it? | Session token for metadata, blocks SSRF credential theft |
| How do you handle a known traffic spike? | Scheduled scaling before it, target tracking during it, load test first |

#### A weak answer and a strong one

> We use big instances and add more servers manually when traffic goes up.

> Our booking API runs in an Auto Scaling group across three AZs from a golden arm64 AMI. Sixteen On-Demand instances form the base and Spot covers 75% of anything above, across three instance types. Target tracking keeps CPU near 50%, scheduled actions warm up before big sales, IMDSv2 is required and access is through Session Manager only. That cut our EC2 bill by more than half and handled a six times spike without errors.

The strong answer covers model, sizing, scaling, security and a measured result in under a minute.

---

## 10. Try This Today

Practise the core pattern on the free tier in about an hour.

- **Create:** a launch template for a t3.micro or t4g.micro with IMDSv2 required and an instance profile that has AmazonSSMManagedInstanceCore.
- **Launch:** an Auto Scaling group with min 1, max 3 and a target tracking policy at 50% CPU.
- **Connect:** with `aws ssm start-session` instead of SSH, and run `stress-ng --cpu 2 --timeout 600` if it is installed, or a busy loop.
- **Watch:** the group scale out in the EC2 console, then scale back in after the load stops.
- **Clean up:** set the group to zero and delete it, then delete the launch template.

Three months later the same band added a second show. Charvi's scheduled action warmed the fleet at 11:30, target tracking took it to 66 instances by 12:04, and there were zero 503 errors. The EC2 bill had dropped from ₹21 lakh to about ₹9.5 lakh a month.

---

## 11. Key Takeaways

- Choose the simplest compute model that fits: Lambda, Fargate, or EC2 when you need control.
- Right size from real metrics with Compute Optimizer, and prefer current generation and Graviton instances.
- Run EC2 as Auto Scaling groups with ELB health checks, target tracking and scheduled actions.
- Use Spot for stateless capacity above an On-Demand base, across several instance types.
- Launch from golden AMIs with IMDSv2 required and Session Manager instead of SSH.
- Next up is **Cost Optimization**, which looks at Savings Plans, storage, data transfer and the habits that keep the whole AWS bill under control.
