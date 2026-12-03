# lifecycle

*Terraform › Meta Arguments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-lifecycle

Yuvan ran infrastructure for a handicrafts marketplace in Jaipur that sold block printed fabric and blue pottery to buyers across India. The web tier was an Auto Scaling group in Mumbai that normally ran 2 instances and scaled itself on CPU. On the first morning of the Diwali sale it had grown to 9 instances, and traffic was holding steady at about 4,000 shoppers a minute.

At 11:20 AM a developer merged a small pull request that added a `CostCentre` tag to the group and ran `terraform apply`. The plan had two changed lines, not one. The second set `desired_capacity` from 9 back to 2, because the code still said 2. The group terminated 7 instances within a minute, checkout pages took 12 seconds to load for the next 18 minutes, and the team later estimated about ₹4 lakh in abandoned carts.

In the same week a reviewer caught a renamed database identifier that would have replaced the orders database. Two near disasters, one cause: Terraform was doing exactly what the code said, and the code had no rules about how changes should happen. Those rules live in the `lifecycle` block.

![Map of this topic. At the top is lifecycle. Below it are six parts: what lifecycle is, rules inside a resource. Replacement control, order and triggers. prevent_destroy, refuse risky deletes. Conditions, precondition and postcondition. ignore_changes, let outside changes stay. And interview questions, what they really ask.](../images/terraform-lifecycle/1796031846008-423229092.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What lifecycle Actually Is

> 💡 **In one line**
> 
> `lifecycle` is a nested meta-argument block inside a resource that changes how Terraform plans that resource: the order of replacement, which deletes to refuse, which attribute changes to ignore, what should force a replacement, and which conditions must hold.

Like `count`, `depends_on` and `provider`, lifecycle belongs to Terraform, not to the AWS plugin. It goes inside a `resource` block, and its condition checks can also go inside `data` blocks. It has six settings:

| Setting | What it does | Since | Typical use |
|---|---|---|---|
| create_before_destroy | Builds the replacement before deleting the old object | Early versions | Certificates, launch templates, security groups |
| prevent_destroy | Fails the plan if the resource would be destroyed | Early versions | Databases, state buckets, KMS keys |
| ignore_changes | Ignores differences in listed attributes | Early versions | ASG desired size, tags set by other tools |
| replace_triggered_by | Replaces this resource when another one changes | Terraform 1.2 | Recreate instances when config changes |
| precondition | Checks an assumption before the resource is planned | Terraform 1.2 | Right AMI architecture, right region |
| postcondition | Checks a guarantee after the resource is read or created | Terraform 1.2 | VPC has DNS support, bucket is encrypted |

One rule covers all of them: lifecycle values must be literal. Terraform reads them while building the dependency graph, before variables are evaluated, so `prevent_destroy = var.protect` is rejected.

---

## 2. Where lifecycle Acts in a Plan

Terraform first compares your code, the state file and what really exists in the cloud. That gives a raw diff. Lifecycle rules then shape that diff before you ever see the plan.

![Where lifecycle acts, from top to bottom. In black, config versus state versus the real world, where Terraform builds a raw diff. In yellow, lifecycle rules are applied per resource at plan time. Three rules sit side by side: ignore_changes drops listed fields, prevent_destroy errors on delete, and replacement rules set order and triggers. All three lead to the final plan in black, which is what apply will really do.](../images/terraform-lifecycle/1796031847905-912358736.png)

*Lifecycle never changes the cloud directly. It changes the plan.*

That is why every lifecycle problem shows up in `terraform plan` first. If you read plans carefully, lifecycle settings are visible and predictable.

---

## 3. prevent_destroy: Refuse Dangerous Deletes

Here is the orders database with two layers of protection. `prevent_destroy` is a Terraform check; `deletion_protection` is an AWS setting that even the console respects.

```hcl
resource "aws_db_instance" "orders" {
  identifier                  = "shop-orders"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 100
  username                    = "shopadmin"
  manage_master_user_password = true
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "shop-orders-final"

  lifecycle {
    prevent_destroy = true
  }
}
```

*Any plan that would destroy or replace this database now fails before apply.*

When the renamed identifier came back in a later pull request, CI ran the plan and stopped with this error. The output is from Terraform 1.x:

```plaintext
Error: Instance cannot be destroyed

  on rds.tf line 1:
   1: resource "aws_db_instance" "orders" {

Resource aws_db_instance.orders has lifecycle.prevent_destroy set, but the
plan calls for this resource to be destroyed. To avoid this error and continue
with the plan, either disable lifecycle.prevent_destroy or reduce the scope
of the plan using the -target option.
```

> **Note**
> 
> prevent_destroy only works while the resource block is in your code. If someone deletes the whole block, the lifecycle rule goes with it and the plan happily destroys the database. That is why deletion_protection on the AWS side matters too. The next lessons cover this in depth.

---

## 4. ignore_changes: Let Other Systems Own a Field

Yuvan's Auto Scaling group had two owners for one number. Terraform set `desired_capacity` at creation, and the scaling policy changed it all day. Every plan saw the difference as drift and tried to undo it.

![Yuvan's incident in two rows. First row, left to right: sale traffic makes the ASG scale from 2 to 9. A small tag change is applied with terraform apply, shown in yellow. The plan resets desired capacity from 9 to 2. Second row: 7 instances are terminated at once. Checkout slows for 18 minutes. The fix, shown in black, is ignore_changes.](../images/terraform-lifecycle/1796031849722-672913093.png)

*Two owners for one field means every apply is a fight. ignore_changes ends it.*

This is the plan that went out that morning, trimmed:

```plaintext
  # aws_autoscaling_group.web will be updated in-place
  ~ resource "aws_autoscaling_group" "web" {
      ~ desired_capacity = 9 -> 2
        id               = "shop-web"
        name             = "shop-web"
        # (28 unchanged attributes hidden)

      + tag {
          + key                 = "CostCentre"
          + propagate_at_launch = true
          + value               = "storefront"
        }
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

The fix is to tell Terraform that the field belongs to someone else after creation:

```hcl
resource "aws_autoscaling_group" "web" {
  name                = "shop-web"
  min_size            = 2
  max_size            = 12
  desired_capacity    = 2
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.web.id
    version = aws_launch_template.web.latest_version
  }

  tag {
    key                 = "CostCentre"
    value               = "storefront"
    propagate_at_launch = true
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}
```

*Terraform still sets desired_capacity when it creates the group, then leaves it to the scaling policy.*

- **A list of attributes:** names without quotes, like `[desired_capacity, tags["LastScanned"]]`. A map key can be ignored on its own.
- **all:** `ignore_changes = all` ignores every attribute after creation. Use it rarely, because Terraform then stops managing the resource in practice.
- **Not a security tool:** the real value still changes outside Terraform. You are only choosing not to fight it.

---

## 5. Controlling Replacement: create_before_destroy and replace_triggered_by

Some changes cannot happen in place, so Terraform replaces the resource. By default it destroys the old one first. Two settings change that story.

```hcl
variable "app_version" {
  type = string
}

resource "terraform_data" "app_version" {
  input = var.app_version
}

resource "aws_instance" "worker" {
  ami           = data.aws_ami.app.id
  instance_type = "t3.small"
  subnet_id     = var.private_subnet_ids[0]
  user_data     = templatefile("${path.module}/worker.sh.tftpl", { version = var.app_version })

  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [terraform_data.app_version]
  }
}
```

*A new app version builds a fresh worker before the old one goes away.*

- **create_before_destroy:** flips the order: build the replacement, then destroy the old object. The plan marks it `+/-` instead of `-/+`.
- **replace_triggered_by:** lists resources or their attributes. When any of them changes, this resource is replaced too. It cannot reference variables directly, which is why `terraform_data` sits in between.

Why bother? On its own, a change to `user_data` is applied in place by the AWS provider, by stopping and starting the instance, unless you set `user_data_replace_on_change`. The worker would go offline and come back with a script that only runs on first boot. With the trigger, a new version gives a clean machine instead. In the plan you see the reason spelled out:

```plaintext
  # aws_instance.worker will be replaced due to changes in replace_triggered_by
+/- resource "aws_instance" "worker" {
      ~ id        = "i-0c4f9a27e8b1d3f56" -> (known after apply)
      ~ user_data = "3f1a9c..." -> "8b02de..."
        # (31 unchanged attributes hidden)
    }

Plan: 1 to add, 1 to change, 1 to destroy.
```

create_before_destroy has enough traps of its own, especially with unique names, that it gets the whole next lesson.

---

## 6. precondition and postcondition: Fail Early, With a Clear Message

Conditions turn your assumptions into checks. A **precondition** runs before Terraform plans the resource; a **postcondition** runs after it reads or creates it and can use `self`.

```hcl
data "aws_ami" "app" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["shop-worker-*"]
  }
}

data "aws_vpc" "main" {
  id = var.vpc_id

  lifecycle {
    postcondition {
      condition     = self.enable_dns_support
      error_message = "The VPC must have DNS support enabled for RDS endpoints to resolve."
    }
  }
}

resource "aws_instance" "batch" {
  ami           = data.aws_ami.app.id
  instance_type = "t3.small"
  subnet_id     = var.private_subnet_ids[0]

  lifecycle {
    precondition {
      condition     = data.aws_ami.app.architecture == "x86_64"
      error_message = "The AMI must be built for x86_64 to run on t3 instances."
    }
  }
}
```

*If a Graviton AMI ever matches the filter, the plan stops instead of launching a machine that will not boot.*

When the check fails, Terraform shows the values it used, which makes the cause obvious. Shape of the output on Terraform 1.x:

```plaintext
Error: Resource precondition failed

  on main.tf line 29, in resource "aws_instance" "batch":
  29:       condition     = data.aws_ami.app.architecture == "x86_64"
    ├────────────────
    │ data.aws_ami.app.architecture is "arm64"

The AMI must be built for x86_64 to run on t3 instances.
```

---

## 7. Yuvan's Fix, Done Properly

After the sale, Yuvan went through every critical resource and asked one question: how should this thing change, and who else touches it?

1. **List the owners:** desired_capacity belongs to the scaling policy, so it goes into `ignore_changes`.
2. **Protect stateful data:** `prevent_destroy` plus `deletion_protection` on the orders database and the state bucket.
3. **Order replacements:** `create_before_destroy` on the launch template and the load balancer certificate.
4. **Write checks:** a precondition on the AMI architecture and a postcondition on the VPC.
5. **Prove it:** run the same tag change against a scaled group and confirm the plan has one changed line.
6. **Make plans visible:** CI posts the plan on every pull request, so nobody applies a surprise again.

> 💡 **The real lesson**
> 
> Terraform is not careless. It enforces the code exactly. lifecycle is how you write down the things your team knows but the code did not: that a database must never go, that an autoscaler owns a number, that a certificate must exist before the old one leaves.

On the next sale day the group grew to 11 instances. Two applies went out during the peak, each with a single changed line, and nobody outside the team noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: lifecycle only shapes the plan; the cloud is untouched until apply.
- Reality: prevent_destroy disappears with the resource block, so keep provider side protection too.
- Reality: ignore_changes still lets Terraform set the value at creation.
- Reality: lifecycle values must be literals, never variables.

**❌ Cons**

- Myth: lifecycle settings are sent to AWS and enforced there.
- Myth: prevent_destroy makes a resource impossible to delete.
- Myth: ignore_changes means Terraform never sets that attribute at all.
- Myth: you can switch prevent_destroy per environment with a variable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Managing desired_capacity in code with autoscaling on | Every apply resets the group size | ignore_changes = [desired_capacity] |
| Trusting prevent_destroy alone for a database | Deleting the block deletes the database | Add deletion_protection and backups too |
| prevent_destroy = var.protect | Variables not allowed error | Use a literal true, or separate root modules per environment |
| ignore_changes = all to hide noisy diffs | Real drift goes unnoticed for months | List only the fields another system owns |
| replace_triggered_by = [var.app_version] | Rejected, it needs a resource reference | Wrap the value in terraform_data |

---

## 10. Interview Questions on This Topic

Lifecycle questions are a favourite way to check whether someone has run Terraform on live systems.

| Question | What a strong answer includes |
|---|---|
| What settings does the lifecycle block support? | The six settings and one real use for each |
| How do you stop Terraform fighting an autoscaler? | ignore_changes on desired_capacity, with the reason |
| Is prevent_destroy enough to protect a database? | No, removing the block removes the rule; add deletion_protection |
| Can lifecycle values come from variables? | No, they are read before evaluation and must be literals |
| How do you replace an instance when a config value changes? | replace_triggered_by pointing at terraform_data |

#### A weak answer and a strong one

> The lifecycle block is used to control the lifecycle of resources, like preventing them from being destroyed.

> lifecycle changes how Terraform plans one resource. I use prevent_destroy with deletion_protection on databases, ignore_changes on fields another system owns like an ASG's desired_capacity, create_before_destroy for things such as certificates, replace_triggered_by through terraform_data, and preconditions to fail early. The values must be literals. Once, a tag change reset a scaled group from 9 to 2 and ignore_changes fixed it.

The strong answer names each setting with a reason, knows the literal value rule and ends with a real incident.

---

## 11. Try This Today

This uses only the built in `terraform_data` resource, so it needs no cloud account and costs nothing.

```hcl
variable "release" {
  type    = string
  default = "v1"
}

resource "terraform_data" "release" {
  input = var.release
}

resource "terraform_data" "database" {
  input = "orders-db"

  lifecycle {
    prevent_destroy = true
  }
}

resource "terraform_data" "server" {
  input = "web-${var.release}"

  lifecycle {
    ignore_changes       = [input]
    replace_triggered_by = [terraform_data.release]
  }
}
```

*Save as main.tf in an empty folder.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`.
- **Step 2:** run `terraform plan -var release=v2`. The server is replaced because the release changed, even though its own input change is ignored, and the new one starts with web-v2.
- **Step 3:** run `terraform plan -destroy` and read the prevent_destroy error.
- **Step 4:** set `prevent_destroy = false`, then run `terraform destroy -auto-approve`.

---

## 12. Key Takeaways

- lifecycle is a block inside a resource that shapes the plan, not the cloud.
- prevent_destroy refuses deletes, but only while the block exists, so pair it with provider side protection.
- ignore_changes hands a field to another owner, like an autoscaler.
- replace_triggered_by and create_before_destroy control when and in what order replacement happens.
- precondition and postcondition turn assumptions into clear errors, and every lifecycle value must be a literal.
- Next up is **create_before_destroy**, which shows how to replace live resources without a gap and how to avoid the unique name trap.
