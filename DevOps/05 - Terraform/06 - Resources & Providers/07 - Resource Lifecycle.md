# Resource Lifecycle

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resource-lifecycle

Advik ran the platform for an online grocery company in Bengaluru that delivered to about 3 lakh homes. On the first evening of the Diwali sale, the web tier's Auto Scaling group had grown from 4 instances to 14 to handle the rush. At 7:30 PM a teammate ran a routine `terraform apply` to add a cost centre tag. The plan had one line nobody read carefully: `desired_capacity = 14 -> 4`.

Terraform did exactly what the code said. Ten healthy instances were terminated in the middle of peak traffic, checkout returned errors for about 6 minutes, and roughly 1,800 orders failed. A week later, during a refactor, another plan showed `1 to destroy` next to `aws_db_instance.orders`, the production PostgreSQL database. This time someone noticed. Advik realised the code described what each resource should look like, but said nothing about how each one should be created, changed or protected. That is the job of the resource lifecycle.

![Map of this topic. At the top is a black header node, Resource Lifecycle, pointing to six parts. The core idea, the four paths a resource takes: create, update, replace and destroy. Update or replace, reading plan symbols. Create first, create_before_destroy for a swap without downtime. prevent_destroy, guard the database. ignore_changes, leave autoscaling alone. And triggers and checks, replace rules with replace_triggered_by and conditions.](../images/terraform-resource-lifecycle/1796030916089-269516890.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Resource Lifecycle Is

> 💡 **In one line**
> 
> The resource lifecycle is the path every managed object takes, created, updated in place, replaced or destroyed, and the `lifecycle` block is a nested block that changes how Terraform takes that path for one resource.

By default Terraform follows simple rules. If something is in the code but not in state, it is created. If both exist but differ, it is updated in place when the provider allows it, or replaced when it does not. If it is in state but no longer in the code, it is destroyed.

Those defaults are fine for most resources. For a few they are dangerous: a database that must never be deleted, a security group that must never disappear while instances use it, or a value that another system changes on purpose. The `lifecycle` block is where you tell Terraform about those cases.

```hcl
resource "TYPE" "NAME" {
  lifecycle {
    create_before_destroy = true
    prevent_destroy       = true
    ignore_changes        = [attribute_name]
    replace_triggered_by  = [other_resource.name]
  }
}
```

*The four main settings. Conditions, covered in section 6, also live in this block.*

> Your arguments describe what a resource is. The lifecycle block describes how Terraform is allowed to treat it.

---

## 2. Update or Replace: Reading the Plan

Every plan line starts with a symbol, and the symbol tells you which part of the lifecycle Terraform is about to run. Learn these before anything else.

| Symbol | Meaning | What happens to the real object |
|---|---|---|
| + | create | A new object is made |
| ~ | update in-place | Same object, same ID, changed setting |
| -/+ | destroy and then create replacement | Old object deleted first, new one made after |
| +/- | create replacement and then destroy | New object made first, old one deleted after |
| - | destroy | The object is deleted |
| <= | read | A data source is read during apply |

Whether a change is an update or a replacement is decided by the provider, not by you. Changing an EC2 instance's tags is an in-place update. Changing a security group's `name` forces replacement, because AWS cannot rename a security group. The plan marks that argument with `# forces replacement`.

![Decision flow from top to bottom. Start: config differs from state, an argument changed. Yellow question: forces replacement? If no, update in place, shown with the tilde symbol, same object and new value. If yes, a second yellow question: is create first, meaning create_before_destroy, set? If no, replace with the minus slash plus symbol, destroy first and then create, in grey. If yes, replace with the plus slash minus symbol, create first and then destroy, in black.](../images/terraform-resource-lifecycle/1796030917676-592076056.png)

*The provider decides whether a change needs a new object. create_before_destroy decides the order of the swap.*

You can also ask for a replacement yourself, for example when an instance is unhealthy but its configuration has not changed:

```bash
terraform apply -replace="aws_instance.worker"
```

*The modern replacement for the old terraform taint command.*

---

## 3. create_before_destroy: Swap Without a Gap

The default replacement order is destroy first. For a security group attached to running instances, that is a problem: AWS refuses to delete a group still in use, and even if it could, the instances would be left without their rules for a while. `create_before_destroy` flips the order.

```hcl
resource "aws_security_group" "web" {
  name_prefix = "web-"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_launch_template" "web" {
  name_prefix            = "web-"
  image_id               = var.ami_id
  instance_type          = "t3.medium"
  vpc_security_group_ids = [aws_security_group.web.id]
}
```

*name_prefix lets AWS add a unique suffix, so the old and new groups can exist at the same time.*

![Two rows. First row from left to right: create new group, with a name like web-20261130 and a suffix, highlighted in yellow. Update template, which now points to the new group. Destroy old group, because nothing uses it now. An arrow goes down to the second row: instances keep serving and are never left unprotected. Then zero downtime swap, in black.](../images/terraform-resource-lifecycle/1796030919615-594526206.png)

*With create_before_destroy, the old object is removed only after its replacement exists and has taken over.*

Notice `name_prefix` instead of `name`. Many AWS objects need unique names. If you set a fixed name and ask for create first, the new object clashes with the old one and the apply fails with a duplicate name error. Use `name_prefix` where the resource supports it, or build a unique name yourself.

---

## 4. prevent_destroy: A Guard on What Must Survive

```hcl
resource "aws_db_instance" "orders" {
  identifier                = "orders-prod"
  engine                    = "postgres"
  engine_version            = "16.4"
  instance_class            = "db.r6g.large"
  allocated_storage         = 200
  username                  = "orders_admin"
  password                  = var.db_password
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "orders-prod-final"

  lifecycle {
    prevent_destroy = true
  }
}
```

*Two guards: prevent_destroy inside Terraform, and deletion_protection inside AWS.*

When any plan would destroy or replace this database, Terraform stops before changing anything. This is the real message from Terraform 1.17, shown here with a test resource; your resource address and line numbers will differ:

```plaintext
Error: Instance cannot be destroyed

  on main.tf line 6:
   6: resource "terraform_data" "db" {

Resource terraform_data.db has lifecycle.prevent_destroy set, but the plan
calls for this resource to be destroyed. To avoid this error and continue
with the plan, either disable lifecycle.prevent_destroy or reduce the scope
of the plan using the -target option.
```

- **It only lives in code:** if someone deletes the whole resource block, the setting goes with it and Terraform will plan a destroy.
- **It does not stop the console:** a person in the AWS console is not stopped by Terraform. That is what `deletion_protection` is for.
- **It blocks the whole plan:** the apply fails, so you must fix the cause, not just skip the one resource.

---

## 5. ignore_changes: Let Another System Own a Value

Some values are changed on purpose by something other than Terraform. The Auto Scaling group's desired capacity is moved by scaling policies all day. If Terraform also manages it, every apply drags it back to the number in the code, which is exactly what hit Advik during the sale.

```plaintext
  # aws_autoscaling_group.web will be updated in-place
  ~ resource "aws_autoscaling_group" "web" {
      ~ desired_capacity = 14 -> 4
        id               = "grocery-web"
        name             = "grocery-web"
        # (24 unchanged attributes hidden)
    }
```

The fix tells Terraform to set the value when it creates the group, then leave it alone:

```hcl
resource "aws_autoscaling_group" "web" {
  name                = "grocery-web"
  min_size            = 4
  max_size            = 20
  desired_capacity    = 4
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  lifecycle {
    ignore_changes = [desired_capacity]
  }
}
```

`ignore_changes` takes a list of attribute names, not strings. It only affects updates: the value in the code is still used on create. There is also `ignore_changes = all`, which ignores every attribute after creation, but that hides real drift too and is rarely the right choice.

---

## 6. replace_triggered_by and Conditions

#### Replace when something else changes

`replace_triggered_by` replaces a resource when another resource, or one of its attributes, changes. A neat pattern uses the built in `terraform_data` resource to hold a release version:

```hcl
resource "terraform_data" "release" {
  input = var.release_version
}

resource "aws_instance" "worker" {
  ami           = var.ami_id
  instance_type = "t3.small"
  subnet_id     = var.private_subnet_ids[0]

  lifecycle {
    replace_triggered_by = [terraform_data.release]
  }
}
```

*Changing release_version updates terraform_data.release, which triggers a fresh worker instance.*

The plan says why the replacement happens. This output is from the same pattern run locally with `terraform_data` resources, which need no cloud account; IDs will differ:

```plaintext
  # terraform_data.worker will be replaced due to changes in replace_triggered_by
-/+ resource "terraform_data" "worker" {
      ~ id     = "aa12ea51-f859-b4c8-581c-f7c493bee322" -> (known after apply)
      ~ output = "w" -> (known after apply)
        # (1 unchanged attribute hidden)
    }
```

#### Check assumptions before and after

`precondition` and `postcondition` blocks also go inside `lifecycle`. They stop the run with your own message when an assumption is false:

```hcl
resource "aws_instance" "batch" {
  ami           = data.aws_ami.app.id
  instance_type = "t3.small"
  subnet_id     = var.private_subnet_ids[0]

  lifecycle {
    precondition {
      condition     = data.aws_ami.app.architecture == "x86_64"
      error_message = "t3 instances need an x86_64 AMI."
    }
  }
}
```

---

## 7. Advik's Fixes, One by One

1. **Stop the capacity reset:** added `ignore_changes = [desired_capacity]` to the web Auto Scaling group, and the next plan showed no change while 14 instances were running.
2. **Guard the database:** added `prevent_destroy = true` and turned on `deletion_protection` for `orders-prod`.
3. **Fix the refactor safely:** the plan that wanted to destroy the database was caused by moving the block into a module; Terraform now refused it, and the move was finished properly with a `moved` block instead.
4. **Make security group changes safe:** switched `name` to `name_prefix` and added `create_before_destroy`.
5. **Roll workers on release:** used `replace_triggered_by` with a `terraform_data` release marker.
6. **Read the symbols:** the team agreed that any `-/+` or `-` line on a stateful resource needs a second reviewer.

> 💡 **What changed**
> 
> The resources were the same. What changed was that each one now carried its own rules: what may be replaced, in which order, what must never be destroyed and which values belong to someone else. The next sale ran with the group scaling to 18 instances and every apply leaving it there.

---

## 8. Common Myths

**✅ Pros**

- Reality: prevent_destroy protects only while the block is in the code, so pair it with cloud side protection.
- Reality: ignore_changes still uses your value on create and only skips later updates.
- Reality: create_before_destroy often needs unique names, such as name_prefix.
- Reality: the provider decides whether a change forces replacement; the plan tells you.

**❌ Cons**

- Myth: prevent_destroy makes a resource impossible to delete.
- Myth: ignore_changes means Terraform never sets that value.
- Myth: create_before_destroy works on any resource with no other changes.
- Myth: you choose whether a change is an update or a replace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Managing desired_capacity without ignore_changes | Every apply undoes autoscaling | Ignore desired_capacity after creation |
| create_before_destroy with a fixed name | Duplicate name error during the swap | Use name_prefix or a unique name |
| Trusting prevent_destroy alone | Deleting the block or a console click removes the database | Also enable deletion_protection |
| ignore_changes = all on busy resources | Real drift and mistakes are hidden | List only the attributes another system owns |
| Skimming -/+ lines in a plan | Stateful resources are replaced and data is lost | Stop and review every replace on stateful resources |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does create_before_destroy do? | Flips replacement order to +/-; needs unique names; avoids gaps |
| How is prevent_destroy different from deletion_protection? | One is a Terraform plan guard in code, the other an AWS API setting |
| When would you use ignore_changes? | When another system owns a value, like ASG desired_capacity or tags added by a tool |
| What do -/+ and +/- mean? | Destroy then create, versus create then destroy |
| How do you force a resource to be recreated? | terraform apply -replace=ADDRESS, or replace_triggered_by in code |

#### A weak answer and a strong one

> The lifecycle block has settings like prevent_destroy that stop Terraform from deleting things.

> The lifecycle block changes how Terraform creates, replaces and destroys one resource. I use create_before_destroy with name_prefix for security groups, prevent_destroy plus deletion_protection on databases, and ignore_changes on desired_capacity so applies do not fight autoscaling. We learned that last one the hard way when an apply cut a sale time web tier from 14 instances to 4.

The strong answer names several settings, gives each a real use, mentions the limits and ends with a lesson learned in production.

---

## 11. Try This Today

This exercise runs entirely on your laptop with the built in `terraform_data` resource. No cloud account, no cost, about 20 minutes.

- **Create:** write one `terraform_data` resource with `input = var.v` and `prevent_destroy = true`, then run `terraform init` and `terraform apply`.
- **Try to destroy:** run `terraform plan -destroy` and read the Instance cannot be destroyed error.
- **Flip the order:** add a second resource with `triggers_replace = var.v` and `create_before_destroy = true`, change `v` and look for `+/-` in the plan.
- **Trigger a replace:** add a third resource with `replace_triggered_by` pointing at the first, and read the reason line in the plan.
- **Clean up:** remove prevent_destroy, run `terraform destroy` and delete the folder.

---

## 12. Key Takeaways

- Every resource is created, updated in place, replaced or destroyed; the plan symbols tell you which.
- The provider decides when a change forces replacement; create_before_destroy decides the order.
- prevent_destroy stops plans that would destroy a resource, but pair it with cloud side protection.
- ignore_changes hands a value to another system after creation, such as autoscaling.
- replace_triggered_by and conditions add custom replacement rules and safety checks.
- Next up is **Resource Meta-Arguments**, which brings count, for_each, provider, depends_on and lifecycle together as the arguments every resource understands.
