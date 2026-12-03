# Conditional Expressions

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-conditional-expressions

Samar was a cloud engineer at a food delivery startup in Gurugram that handled about 3 lakh orders a day. The Terraform code had three folders, `dev`, `staging` and `prod`, and each began as a copy of prod. So dev, used by eight developers during office hours, ran three NAT gateways and a Multi-AZ `db.r7g.large` PostgreSQL database, exactly like production.

In the quarterly review, the finance head pointed at the AWS bill: ₹6.2 lakh a month, and about ₹1.7 lakh of it was dev and staging. Samar shrank dev by editing its folder by hand. Two weeks later a teammate copied a fix from the dev folder into prod, and with it came `backup_retention_period = 1`. Nobody noticed for 11 days, until a bad migration made everyone look for an older backup that did not exist.

Three folders meant three chances to be wrong. Samar wanted one codebase where the environment name decides the size, the count and the safety settings. In HCL, that decision is a conditional expression.

![Map of this topic. A black header node, Conditional Expressions, points to six parts. The core idea, condition question mark a colon b. Operators, equals, not equals, and, or, not. Values per environment, sizes, flags and null. Optional resources with count and for_each. Type and unknown traps, the errors you will meet. And interview questions, what they really ask.](../images/terraform-conditional-expressions/1796030936335-300569167.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Conditional Expression Is

> 💡 **In one line**
> 
> A conditional expression, written `condition ? true_value : false_value`, evaluates a boolean and returns the first value when it is true and the second when it is false, which is how HCL picks between two values without an if statement.

HCL is a declarative language, so it has no `if` blocks. Instead it has this one expression, borrowed from the ternary operator in C, Java and JavaScript. You can use it anywhere a value is expected: an argument, a local, an output, a `count`, a `for_each` or inside a string template.

```plaintext
<condition> ? <value_if_true> : <value_if_false>
```

Three rules cover almost everything. The condition must be a boolean. Both results must be convertible to the same type. And when the condition is used for `count` or `for_each`, Terraform must know its value during plan.

---

## 2. Operators You Build Conditions With

| Operator | Meaning | Example |
|---|---|---|
| ==  and  != | Equal and not equal, exact and case sensitive | var.environment == "prod" |
|   = | Numeric comparison | var.replicas >= 2 |
| && | Both sides true | local.is_prod && var.enable_alarms |
| \|\| | At least one side true | var.environment == "prod" \|\| var.force_ha |
| ! | Negates a boolean | !local.is_prod |
| contains(list, x) | A function that returns a boolean | contains(["staging", "prod"], var.environment) |

Try them in `terraform console` before writing them into code. These are real results from Terraform 1.17.

```plaintext
> "prod" == "prod" ? "m7i.large" : "t3.micro"
"m7i.large"
> "dev" == "prod" ? 3 : 1
1
> "prod" == "Prod" ? "yes" : "no"
"no"
> length([]) > 0 ? [][0] : "none"
"none"
```

The third line catches many people. String comparison is case sensitive, so `Prod` is not `prod`. That is one more reason to validate the environment variable against a fixed list, as you saw in the Built-in Functions topic.

---

## 3. Choosing Values per Environment

The cleanest pattern is to compute the decision once in a local, then reuse it. Samar named it `is_prod`.

```hcl
locals {
  is_prod = var.environment == "prod"

  nat_count = local.is_prod ? length(var.azs) : 1
  db_class  = local.is_prod ? "db.r7g.large" : "db.t4g.micro"
}
```

*main.tf: one boolean, many decisions.*

![How one variable drives the environment. A black node, var.environment, which is dev, staging or prod, flows into a yellow node, local.is_prod, defined as environment equals prod. It branches two ways: the true branch gives 3 NAT gateways and a Multi-AZ database, and the false branch gives 1 NAT gateway and a single AZ database.](../images/terraform-conditional-expressions/1796030937357-558192194.png)

*Every size and safety setting hangs off one boolean.*

```hcl
resource "aws_db_instance" "orders" {
  identifier                  = "orders-${var.environment}"
  engine                      = "postgres"
  instance_class              = local.db_class
  allocated_storage           = local.is_prod ? 200 : 20
  username                    = "orders_admin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.orders.name

  multi_az                  = local.is_prod
  backup_retention_period   = local.is_prod ? 14 : 1
  deletion_protection       = local.is_prod
  skip_final_snapshot       = !local.is_prod
  final_snapshot_identifier = local.is_prod ? "orders-prod-final" : null
}
```

*The database adapts to the environment. Passed terraform validate with the AWS provider 6.x.*

- **Boolean arguments:** `multi_az = local.is_prod` needs no `? true : false`. The local is already a boolean.
- **Negation:** `skip_final_snapshot = !local.is_prod` keeps a final snapshot only in prod.
- **null means "not set":** `final_snapshot_identifier` becomes null outside prod, which is exactly like leaving the argument out. This is the standard way to make an argument optional.

---

## 4. Turning Whole Resources On and Off

A conditional on `count` decides how many copies of a resource exist. Zero means the resource is simply not created.

```hcl
resource "aws_eip" "nat" {
  count  = local.nat_count
  domain = "vpc"
}

resource "aws_nat_gateway" "this" {
  count         = local.nat_count
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = var.public_subnet_ids[count.index]
}

resource "aws_cloudwatch_metric_alarm" "db_cpu" {
  count = local.is_prod && var.enable_alarms ? 1 : 0

  alarm_name          = "orders-${var.environment}-db-cpu"
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.orders.identifier
  }
}
```

*One NAT gateway outside prod, one per AZ in prod, and the CPU alarm only in prod.*

For `for_each`, return an empty map or set when the feature is off. The same trick drives a `dynamic` block, where an empty list means "generate no nested blocks".

```hcl
resource "aws_db_instance" "replica" {
  for_each = local.is_prod ? var.read_replicas : {}

  identifier          = "orders-${var.environment}-${each.key}"
  replicate_source_db = aws_db_instance.orders.identifier
  instance_class      = each.value
  skip_final_snapshot = true
}

resource "aws_security_group" "bastion" {
  name   = "bastion-${var.environment}"
  vpc_id = var.vpc_id

  dynamic "ingress" {
    for_each = var.office_cidr != null ? [var.office_cidr] : []
    content {
      description = "SSH from the office"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }
}
```

*Read replicas exist only in prod, and the SSH rule appears only when an office CIDR is given.*

---

## 5. Referencing a Resource That Might Not Exist

Once a resource uses `count`, it becomes a list. Writing `aws_cloudwatch_metric_alarm.db_cpu[0].arn` works in prod but fails in dev with an invalid index error, because the list is empty. The safe pattern combines the splat operator with `one()`.

```hcl
output "db_cpu_alarm_arn" {
  value = one(aws_cloudwatch_metric_alarm.db_cpu[*].arn)
}
```

*[*] turns zero or one instances into a list, and one() returns its single element or null.*

![Optional resource flow, in two rows. First row: a yellow condition node that must be known at plan, then count equals condition ? 1 : 0 decides how many instances exist, then if count is 0 the resource is skipped, shown in grey. Second row, reached from the count node: if count is 1, resource index 0 exists, then one of resource splat arn gives a safe reference, highlighted in yellow, and the output, in black, is either the ARN or null.](../images/terraform-conditional-expressions/1796030938815-734222945.png)

*count makes the resource a list, so read it with one() and a splat.*

```plaintext
> one([])
null
> one(["arn:aws:cloudwatch:ap-south-1:111122223333:alarm:orders-prod-db-cpu"])
"arn:aws:cloudwatch:ap-south-1:111122223333:alarm:orders-prod-db-cpu"
```

> **Note**
> 
> `one()` fails if the list has more than one element. That is a feature: if someone later changes the count to 2, you get a clear error instead of silently reading the wrong instance.

---

## 6. Samar's Plan: Same Code, Two Environments

With everything in one folder, Samar ran the same code with two different inputs. These plans were produced offline with Terraform 1.17 and AWS provider 6.x, trimmed to the lines that matter, with the environment name added above each plan.

```bash
terraform plan -var environment=dev -var-file=dev.tfvars
terraform plan -var environment=prod -var-file=prod.tfvars
```

*The tfvars files hold only subnet IDs. Every size comes from conditionals.*

```plaintext
=== dev
  # aws_db_instance.orders will be created
      + allocated_storage                     = 20
      + backup_retention_period               = 1
      + deletion_protection                   = false
      + instance_class                        = "db.t4g.micro"
      + multi_az                              = false
      + skip_final_snapshot                   = true
  # aws_db_subnet_group.orders will be created
  # aws_eip.nat[0] will be created
  # aws_nat_gateway.this[0] will be created
Plan: 4 to add, 0 to change, 0 to destroy.

=== prod
  # aws_cloudwatch_metric_alarm.db_cpu[0] will be created
  # aws_db_instance.orders will be created
      + allocated_storage                     = 200
      + backup_retention_period               = 14
      + deletion_protection                   = true
      + final_snapshot_identifier             = "orders-prod-final"
      + instance_class                        = "db.r7g.large"
      + multi_az                              = true
      + skip_final_snapshot                   = false
  # aws_db_subnet_group.orders will be created
  # aws_eip.nat[0] will be created
  # aws_eip.nat[1] will be created
  # aws_eip.nat[2] will be created
  # aws_nat_gateway.this[0] will be created
  # aws_nat_gateway.this[1] will be created
  # aws_nat_gateway.this[2] will be created
Plan: 9 to add, 0 to change, 0 to destroy.
  + db_cpu_alarm_arn = (known after apply)
```

Dev gets 4 resources and prod gets 9 from identical files. The 14 day backup retention is now written once, inside a branch that only prod can reach, so copying code between environments can no longer switch it off.

---

## 7. Type Rules and the Unknown Value Trap

#### Both branches must share a type

Terraform tries to convert both results to one type. When it cannot, plan fails. When it can, the conversion is silent, which can surprise you.

```plaintext
> true ? 5 : "five"
"5"
> true ? ["a"] : {}

Error: Inconsistent conditional result types

The true and false result expressions must have consistent types. The 'true'
value is tuple, but the 'false' value is object.
```

*Real console output. The number 5 quietly became the string "5".*

#### count must be known during plan

If the condition depends on something only AWS can tell you after creation, Terraform cannot decide how many instances to plan. This is the real error Samar hit when trying to create a DNS record only if the database address was not empty.

```plaintext
Error: Invalid count argument

  on extra.tf line 2, in resource "aws_route53_record" "db":
   2:   count   = aws_db_instance.orders.address != "" ? 1 : 0

The "count" value depends on resource attributes that cannot be determined
until apply, so Terraform cannot predict how many instances will be created.
To work around this, use the -target argument to first apply only the
resources that the count depends on.
```

The real fix is not `-target`. Base the condition on something known at plan time, such as a variable or a local like `local.is_prod`. Here the record should simply always exist when the database does.

---

## 8. Conditionals, Maps or Separate Folders?

| Approach | Best for | Watch out for |
|---|---|---|
| Conditional expression | Two outcomes, such as prod vs not prod | Nesting three deep becomes unreadable |
| Map plus lookup | Three or more environments with different values | A missing key needs a sensible default |
| count or for_each with a condition | Turning a whole resource on or off | References must handle zero instances |
| Separate folders per environment | Very different architectures | Copy paste drift, like Samar's backup setting |

```hcl
locals {
  instance_type = lookup({
    prod    = "m7i.large"
    staging = "t3.medium"
  }, var.environment, "t3.micro")
}
```

*Three outcomes read better as a map than as cond ? a : cond ? b : c.*

> 💡 **The rule Samar wrote in the team wiki**
> 
> Use a conditional for two outcomes, a map for three or more, and never write an environment specific value anywhere except inside a branch or a map. Since the change, the non prod part of the bill fell from ₹1.7 lakh to about ₹55,000 a month, and prod backups have stayed at 14 days.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: HCL has no if blocks; the ternary expression plus count, for_each and dynamic covers those needs.
- Reality: null in a branch means "argument not set", so the provider default applies.
- Reality: a condition for count must be known during plan, not after apply.
- Reality: a map lookup reads better than nested conditionals for three or more values.

**❌ Cons**

- Myth: Terraform supports if and else blocks around resources.
- Myth: you need two copies of a resource to make one argument optional.
- Myth: any expression can drive count, including values AWS returns later.
- Myth: nesting conditionals is the normal way to handle many environments.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Indexing [0] on an optional resource | Invalid index error when count is 0 | Use one(resource[*].attr) |
| Comparing "Prod" with "prod" | The condition is silently false | Validate inputs against a fixed lowercase list |
| Mixing types across branches | Errors, or silent conversion like 5 into "5" | Return the same type from both branches |
| count based on an apply time attribute | Invalid count argument at plan | Base it on variables or locals known at plan |
| Writing var.x ? true : false | Extra noise that hides intent | Use the boolean directly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you create a resource only in prod? | count = local.is_prod ? 1 : 0, or for_each over an empty map |
| How do you make an argument optional? | Return null from one branch so it is treated as not set |
| How do you reference a resource that may not exist? | one(resource[*].attr) or try, never a bare [0] |
| Why might you get Invalid count argument? | The condition depends on values known only after apply |
| Conditional vs lookup? | Two outcomes vs many, readability, default values |

#### A weak answer and a strong one

> I use the question mark operator to choose between values, like a size for prod and dev.

> I compute local.is_prod once and drive sizes, Multi-AZ, backup retention and deletion protection from it. Optional resources use count = local.is_prod ? 1 : 0 and outputs read them with one() so dev does not break. I keep conditions on plan time values to avoid Invalid count argument, and switch to a map lookup when there are more than two outcomes. That let us cut dev costs without a separate folder that could drift.

The strong answer shows the pattern, the safe reference, the plan time rule and a business result. That is what separates daily users from people who only read the docs.

---

## 11. Try This Today

This exercise needs only the Terraform CLI. No cloud account, no cost.

1. Create a folder with a `variables.tf` that defines `environment` with validation for dev, staging and prod.
2. Add a local `is_prod` and an output that returns `local.is_prod ? "large" : "small"`.
3. Add `resource "terraform_data" "alarm" { count = local.is_prod ? 1 : 0 }` and an output using `one(terraform_data.alarm[*].id)`.
4. Run `terraform init`, then `terraform plan -var environment=dev` and `-var environment=prod`, and compare the resource counts.
5. In `terraform console`, try `true ? 5 : "five"` and `true ? ["a"] : {}` to see type conversion and the type error yourself.

---

## 12. Key Takeaways

- `condition ? a : b` is HCL's only if, and it works anywhere a value is allowed.
- Compute the decision once in a local like `is_prod` and reuse it everywhere.
- Return null to leave an argument unset, and use count or for_each with an empty value to skip a resource.
- Read optional resources with `one(resource[*].attr)`, and keep conditions for count known at plan time.
- Both branches need compatible types; prefer a map lookup once there are more than two outcomes.
- Next up is **For Expressions**, which shows how to transform and filter lists and maps with `[for x in list : ...]` and `{for k, v in map : ...}`.
