# ignore_changes

*Terraform › Meta Arguments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-ignore-changes

Samar ran the platform team at a food delivery startup in Hyderabad. The orders API ran on Amazon ECS with Fargate, and Application Auto Scaling grew it from 4 tasks in the afternoon to about 18 during the dinner rush from 7 to 10 PM. All of it was defined in Terraform, including `desired_count = 4` on the ECS service, because that was the number on the day the service was created.

One Friday at 8:15 PM a teammate needed to open a port in a security group and ran `terraform apply`. The plan showed two changes. One was the port. The other was `desired_count = 18 -> 4`. It looked like a small number change, so it was approved. ECS stopped 14 tasks in seconds, the four survivors hit 100% CPU, and about 2,300 orders failed in the 11 minutes it took autoscaling to recover. Terraform had done exactly what the code said. The code was simply claiming a number that another system owned.

![Map of this topic. A black header node reads ignore_changes and points to a dashed box with six parts. What it tells Terraform, leave these attributes alone. Syntax and forms, lists, map keys and all. Who else changes things, autoscaling, CI and tools. Traps to avoid, your own edits ignored. Reading the plan, before and after the fix. Interview questions, what they really ask.](../images/terraform-ignore-changes/1796031300756-824667679.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What ignore_changes Tells Terraform

> 💡 **In one line**
> 
> ignore_changes is a lifecycle meta argument that lists resource attributes Terraform should not try to update, so differences between the configuration and the real object for those attributes never turn into planned changes.

Terraform normally treats the code as the single truth. If the real value differs from the config, the next plan pulls it back. That is great for drift you did not want. It is a problem when another system is *supposed* to change the value: an autoscaler, a deployment pipeline, a backup tool that writes tags, or a cloud feature that rotates something.

With `ignore_changes` you split ownership. Terraform creates the resource with the value in the code, and from then on another system owns that attribute. Everything else on the resource is still fully managed.

---

## 2. Who Else Changes Your Resources

| Resource and attribute | Who changes it | Why Terraform should leave it |
|---|---|---|
| `aws_ecs_service.desired_count` | Application Auto Scaling | Load decides the task count, not the code |
| `aws_autoscaling_group.desired_capacity` | EC2 Auto Scaling policies | Same idea for EC2 fleets |
| `aws_ecs_service.task_definition` | A CI pipeline that registers new revisions | Each deploy creates a newer revision than the code knows |
| `tags["LastBackup"]` on a resource | A backup or cost tool | The tool rewrites the tag daily |
| `aws_instance.ami` from a `most_recent` data source | A newer AMI published by the vendor | Without ignoring it, every new AMI replaces the server |

---

## 3. Syntax and Forms

Here is Samar's ECS service after the fix, along with the autoscaling setup that owns the task count. It is written for the AWS provider version 6.

```hcl
resource "aws_ecs_service" "orders" {
  name            = "orders-api"
  cluster         = aws_ecs_cluster.prod.id
  task_definition = aws_ecs_task_definition.orders.arn
  desired_count   = 4
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [aws_security_group.orders.id]
  }

  lifecycle {
    ignore_changes = [desired_count, task_definition]
  }
}

resource "aws_appautoscaling_target" "orders" {
  service_namespace  = "ecs"
  resource_id        = "service/${aws_ecs_cluster.prod.name}/${aws_ecs_service.orders.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  min_capacity       = 4
  max_capacity       = 24
}

resource "aws_appautoscaling_policy" "orders_cpu" {
  name               = "orders-cpu-60"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.orders.service_namespace
  resource_id        = aws_appautoscaling_target.orders.resource_id
  scalable_dimension = aws_appautoscaling_target.orders.scalable_dimension

  target_tracking_scaling_policy_configuration {
    target_value = 60

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}
```

*desired_count = 4 is still used once, when the service is first created. After that, autoscaling owns it.*

- **A list of attributes:** `ignore_changes = [desired_count, task_definition]`. Names are written bare, without quotes.
- **One key in a map:** `ignore_changes = [tags["LastBackup"]]` ignores only that tag. Other tags stay managed.
- **Everything:** `ignore_changes = all` makes Terraform create the resource and then never update it. Use it rarely.

> **Note**
> 
> Like other lifecycle settings, the list must be written directly. You cannot build it from a variable, a local or a function call.

---

## 4. How Terraform Decides

During a plan Terraform refreshes the real object, compares it with the config, then drops any difference on an ignored attribute before deciding the action.

![Decision flow. On the top row are two white boxes side by side: config says desired_count = 4, and AWS really has 18 tasks after scaling. Both feed a white box, Terraform compares during refresh and plan, which leads to a yellow decision: is desired_count in ignore_changes? If yes, a black box says no update planned, 18 tasks keep running. If no, a grey box says plan 18 to 4, 14 tasks stopped.](../images/terraform-ignore-changes/1796031301507-268278278.png)

*The comparison still happens. ignore_changes only removes the result for the listed attributes.*

Two details matter. First, it only affects **updates**. When the resource is created, or replaced for some other reason, Terraform uses the config value. Second, it ignores differences in **both directions**, including changes you make to the code yourself.

---

## 5. Reading the Plan Before and After

This is the plan from that Friday night, before the fix. The outputs are from Terraform 1.17 against the AWS provider; IDs are trimmed and yours will differ.

```plaintext
  # aws_ecs_service.orders will be updated in-place
  ~ resource "aws_ecs_service" "orders" {
      ~ desired_count = 18 -> 4
        id            = "arn:aws:ecs:ap-south-1:123456789012:service/prod/orders-api"
        name          = "orders-api"
        # (14 unchanged attributes hidden)
        # (3 unchanged blocks hidden)
    }

  # aws_security_group_rule.orders_9090 will be created
  + resource "aws_security_group_rule" "orders_9090" {
      + from_port = 9090
      + to_port   = 9090
      + type      = "ingress"
        # (6 more attributes)
    }

Plan: 1 to add, 1 to change, 0 to destroy.
```

After adding `desired_count` to `ignore_changes`, the same apply at 8:15 PM plans only the security group rule.

```bash
terraform plan -out=tfplan
```

```plaintext
aws_ecs_service.orders: Refreshing state... [id=arn:aws:ecs:ap-south-1:123456789012:service/prod/orders-api]

  # aws_security_group_rule.orders_9090 will be created
  + resource "aws_security_group_rule" "orders_9090" {
      + from_port = 9090
      + to_port   = 9090
      + type      = "ingress"
        # (6 more attributes)
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

> 💡 **Read every changed number**
> 
> A line like 18 -> 4 is never cosmetic on a live service. If a value in the plan is one that some other system sets, that is a sign the attribute needs ignore_changes or should not be in the code at all.

---

## 6. Splitting Ownership on One Resource

The healthiest way to think about ignore_changes is ownership. Each attribute should have exactly one owner.

![Ownership of one resource. A black box at the top reads aws_ecs_service.orders, one resource with three owners. It points to three boxes: Terraform owns the network and load balancer settings, in white. Auto Scaling owns desired_count, in yellow. The CI pipeline owns task_definition, in yellow.](../images/terraform-ignore-changes/1796031302246-623444918.png)

*Yellow attributes are listed in ignore_changes because another system owns them.*

Samar's team deploys with a pipeline that registers a new task definition and updates the service. That is why `task_definition` is also ignored. Without it, every `terraform apply` would roll the service back to the revision Terraform last knew.

The same idea applies far beyond ECS. Two other patterns show up in almost every company. The first is a backup or FinOps tool that stamps its own tag on every server. The second is an EC2 instance whose AMI comes from a data source with `most_recent = true`. When the vendor publishes a new image, the AMI ID changes, and because `ami` forces replacement, Terraform would rebuild the server on the next apply.

```hcl
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "reports" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"

  tags = {
    Name = "reports-worker"
    Team = "finance"
  }

  lifecycle {
    ignore_changes = [ami, tags["LastBackup"]]
  }
}
```

*New AMIs no longer replace the server, and the backup tool's tag no longer shows up as drift. Name and Team stay managed.*

For the AMI case, ignoring is a deliberate trade off. The server stops following new images, so you need another plan for patching, such as a scheduled rebuild or an image pipeline that you roll out on purpose. Write that decision down, because six months later nobody remembers why the instance is still on an old image.

---

## 7. Traps to Avoid

- **Your own edit is ignored:** change `desired_count = 4` to `6` and the plan says *No changes*. Change the minimum in `aws_appautoscaling_target` instead, since that is the real owner.
- **Using all as a shortcut:** `ignore_changes = all` hides real drift, such as someone opening port 22 in the console.
- **Replacement still uses the config:** if the resource is replaced for another reason, it comes back with `desired_count = 4`, so keep that value sensible.
- **Hiding a bug:** ignoring a value that changes on every plan because of a typo or a provider quirk only hides the real problem. Fix the config first.

This is what the first trap looks like when Samar's teammate tries to raise the base count in code.

```plaintext
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

---

## 8. Rolling It Out Safely

1. **List the owners:** for each resource, write down which attributes another system changes.
2. **Add ignore_changes narrowly:** list only those attributes, never `all` by default.
3. **Run a plan:** confirm the unwanted changes, like `18 -> 4`, have disappeared and nothing else changed.
4. **Move the knobs:** base capacity now lives in `min_capacity` on the autoscaling target.
5. **Document it:** a short README line per ignored attribute stops the next engineer from wondering why code edits do nothing.

Samar also added one habit to code review. Whenever a plan shows a changed number or ID on a live resource, the reviewer asks one question before approving: who set the current value? If the answer is a system other than Terraform, the pull request is not ready until ownership is sorted out, either with a narrow ignore or by moving the value to its real owner.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: the initial create still uses the value in the code.
- Reality: it ignores your own code changes to that attribute too.
- Reality: other attributes on the same resource stay fully managed.
- Reality: it is the standard pattern for autoscaled counts and CI managed revisions.

**❌ Cons**

- Myth: ignored attributes are never sent to the cloud at all.
- Myth: it only ignores changes made outside Terraform.
- Myth: once you ignore one attribute, Terraform stops managing the resource.
- Myth: needing ignore_changes always means your Terraform is badly designed.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No ignore on an autoscaled count | Every apply shrinks the fleet back to the code value | Ignore desired_count and set limits on the scaling target |
| Using ignore_changes = all | Real drift and console edits go unnoticed | List the exact attributes |
| Ignoring the whole tags map | Your own tag changes stop applying | Ignore only the key, like tags["LastBackup"] |
| Editing an ignored value and expecting a change | Plan says No changes and people get confused | Change it at its real owner, or remove the ignore briefly |
| Trying to build the list from a variable | Validate fails | Write the attribute names directly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does ignore_changes do? | Stops Terraform planning updates for listed attributes, after creation |
| Give a real use case | ECS desired_count with autoscaling, or task_definition updated by CI |
| Does it ignore your own code changes? | Yes, differences in both directions are dropped |
| What does all do and why avoid it? | Never updates the resource; hides real drift |
| How do you ignore one tag? | `ignore_changes = [tags["Key"]]` |

#### A weak answer and a strong one

> ignore_changes makes Terraform ignore changes to a resource.

> ignore_changes lists attributes another system owns. On an ECS service I ignore desired_count because Application Auto Scaling sets it, and task_definition because our pipeline deploys new revisions. Terraform still uses the code value at create time, but after that it never plans updates for those attributes, including my own edits. I avoid all because it hides drift like a security group opened in the console.

The strong answer names real owners, mentions the create time behaviour and the both directions trap, and shows judgement about `all`.

---

## 11. Try This Today

This takes ten minutes on your laptop with the built in `terraform_data` resource. No cloud account is needed.

- **Create:** a resource `terraform_data "svc"` with `input = { desired_count = 2 }` and run `terraform init` and `terraform apply`.
- **See normal behaviour:** change it to 6 and run `terraform plan`. You will see an in place update.
- **Add the ignore:** add `lifecycle { ignore_changes = [input] }`, plan again, and read *No changes*.
- **Think it through:** write two sentences on which real attribute in your own project has a second owner.

---

## 12. Key Takeaways

- ignore_changes lists attributes that Terraform should never update after the resource is created.
- Use it when another system owns the value: autoscaling counts, CI deployed revisions, tool written tags.
- It ignores differences in both directions, so your own edits to that attribute also do nothing.
- Ignore single map keys where you can, and avoid ignore_changes = all.
- Samar's team now changes base capacity on the scaling target, and evening applies no longer cut the fleet.
- Next up is **Local-Exec**, which runs a command on the machine running Terraform when a resource is created or destroyed.
