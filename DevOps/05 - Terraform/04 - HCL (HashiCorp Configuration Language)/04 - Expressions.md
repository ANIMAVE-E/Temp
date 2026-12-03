# Expressions

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-expressions

Aarav was an SRE at a fashion ecommerce company in Jaipur that shipped about three lakh orders a month. Its AWS setup lived in three Terraform folders, `dev`, `staging` and `prod`, each around 900 lines and each a copy of the others with values edited by hand. Every change had to be made three times, and people often forgot one.

On the first morning of the Diwali sale, traffic jumped to eight times normal. The checkout Auto Scaling group in production refused to grow past two servers. Someone had copied a block from the staging folder a week earlier, and `max_size = 2` came with it. For 35 minutes checkout pages took nine seconds to load, and the analytics team later counted about 1,800 abandoned carts.

The fix that day was a one line change. The real fix took Aarav a week: one set of files for all three environments, where every value that differs is *calculated* from the environment name. The tool for that is the Terraform **expression**.

![Map of this topic. A black header node, Expressions, points to six parts. References such as var, local and data. Strings, templates and heredocs. Operators, maths and conditionals. Functions such as merge, lookup and cidrsubnet. for and splat, which reshape lists and maps. And interview questions, what they really ask.](../images/terraform-expressions/1796030846325-283946572.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Expression Is

> 💡 **In one line**
> 
> An expression is anything on the right side of an argument's equals sign that Terraform evaluates to a value, from a plain "t3.small" to local.sizing[var.env].max * 2.

In the last lesson you learned that every argument is `name = value`. That value is always an expression. The simplest ones are literals like `30` or `true`. The useful ones combine references, operators and functions, so a value can depend on other values.

Terraform evaluates expressions during `plan`. If a value depends on something that only exists after apply, such as the ID of a server not yet created, the plan shows `(known after apply)` and Terraform fills it in later.

The best way to learn expressions is `terraform console`. It opens a prompt inside your configuration folder where you type an expression and see the result. It reads your variables and locals and does not change any infrastructure. Every output in this lesson comes from Terraform 1.17's console.

---

## 2. Literals and References

A literal is a value written directly: `"ap-south-1"`, `8080`, `false`, `["cart", "checkout"]`, `{ Env = "prod" }`. A reference points at a value defined somewhere else.

| Reference | Points at | Example |
|---|---|---|
| `var.NAME` | An input variable | `var.env` |
| `local.NAME` | A value from a locals block | `local.name_prefix` |
| `TYPE.NAME.ATTR` | An attribute of a managed resource | `aws_launch_template.app.id` |
| `data.TYPE.NAME.ATTR` | An attribute of a data source | `data.aws_availability_zones.available.names` |
| `module.NAME.OUTPUT` | An output of a child module | `module.vpc.vpc_id` |
| `count.index`, `each.key`, `each.value` | The current copy inside count or for_each | `local.subnet_cidrs[count.index]` |
| `path.module`, `terraform.workspace` | Folder of the module, current workspace name | `"${path.module}/files/app.conf"` |

References do a second job. When an argument refers to another resource, Terraform adds an edge to its dependency graph, so the referenced resource is created first. You get correct ordering for free.

Use square brackets to index a list or a map: `var.services[0]` or `local.sizing["prod"]`. Dots work for map keys and object attributes too, so `local.sizing.prod.max` is the same as `local.sizing["prod"]["max"]`. Ask for a key that does not exist and you get an error:

```plaintext
> local.sizing["qa"]
Error: Invalid index

The given key does not identify an element in this collection value.
```

---

## 3. Strings and Templates

Inside double quotes, `${ ... }` inserts the result of any expression. This is called **interpolation**.

```plaintext
> "${local.name_prefix}-api"
"shop-prod-api"
```

Templates can also hold **directives** with `%{ ... }` for simple if and for logic inside a string:

```plaintext
> "Hello, %{ if local.is_prod }production%{ else }test%{ endif }"
"Hello, production"
```

For multi line text, such as a startup script, use a **heredoc**. The `<<-EOT` form strips the common leading spaces so you can indent it with the rest of the code.

```hcl
resource "aws_launch_template" "app" {
  name_prefix   = "${local.name_prefix}-app-"
  image_id      = var.ami_id
  instance_type = local.size.instance_type

  user_data = base64encode(<<-EOT
    #!/bin/bash
    echo "ENV=${var.env}" >> /etc/environment
    echo "PORTS=${join(",", values(local.service_ports))}" >> /etc/environment
  EOT
  )
}
```

*A heredoc template inside base64encode, with interpolation in two places.*

> **Note**
> 
> A plain string that is only a reference does not need quotes. Write image_id = var.ami_id, not image_id = "${var.ami_id}". The extra wrapping is a leftover from Terraform 0.11, and current versions of terraform fmt remove it for you.

---

## 4. Operators and Conditionals

| Kind | Operators | Example and result |
|---|---|---|
| Arithmetic | `+ - * / %` | `local.size.max * 2` gives 24 |
| Comparison | `== != < <= > >=` | `var.env == "prod"` gives true |
| Logical | `&& \|\| !` | `local.is_prod && var.enable_alarms` |
| Conditional | `condition ? a : b` | `local.is_prod ? 3 : 1` gives 3 |

Two details trip people up. Division always returns a number with a fraction where needed, so `5 / 2` is `2.5`; wrap it in `floor()` for whole numbers. And both sides of a conditional should be the same type. `local.is_prod ? 3 : "one"` forces Terraform to convert, which hides mistakes.

The most common use of a conditional in real code is to switch a resource on or off with `count`:

```hcl
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  count = local.is_prod ? 1 : 0

  alarm_name          = "${local.name_prefix}-cpu-high"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  threshold           = 75
  comparison_operator = "GreaterThanThreshold"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app.name
  }
}
```

*The alarm exists only in prod. In dev and staging count is 0, so nothing is created.*

---

## 5. Function Calls

Terraform ships with over a hundred built in functions. You cannot write your own in HCL, but the built in ones cover almost everything. A function call looks like `name(arg1, arg2)`.

| Function | What it does | Console result |
|---|---|---|
| `length(var.services)` | Number of items | `3` |
| `join(",", var.services)` | List to one string | `"cart,checkout,payments"` |
| `lookup(local.service_ports, "search", 80)` | Map value with a fallback | `80` |
| `merge(map1, map2)` | Combine maps; later keys win | Used for tags below |
| `cidrsubnet("10.30.0.0/16", 8, 2)` | Carve a subnet from a range | `"10.30.2.0/24"` |
| `format("%s-%03d", "web", 7)` | printf style formatting | `"web-007"` |
| `try(local.sizing["qa"].max, 2)` | First expression that does not error | `2` |
| `coalesce("", "default")` | First value that is not null or empty | `"default"` |

Aarav used `merge` with a conditional to add a cost tag only in production:

```hcl
common_tags = merge(
  { Env = var.env, Team = "platform" },
  local.is_prod ? { CostCentre = "revenue" } : {}
)
```

*Inside the locals block. In dev the second map is empty, so only two tags apply.*

```plaintext
> local.common_tags
{
  "CostCentre" = "revenue"
  "Env" = "prod"
  "Team" = "platform"
}
```

---

## 6. for Expressions and Splat

A `for` expression builds a new list or map from an existing collection. It can transform each item and optionally filter some out.

![How a for expression works, in two rows. First row, left to right: the input collection, var.services. Each element, bound to the name s. An optional if filter, highlighted in yellow, which drops items that fail. That leads to the second row: the result expression, upper of s for each one, and finally in black, a new list or map such as CART and CHECKOUT.](../images/terraform-expressions/1796030854603-36589450.png)

*Square brackets around a for expression give a list. Curly braces give a map.*

```plaintext
> [for s in var.services : upper(s)]
[
  "CART",
  "CHECKOUT",
  "PAYMENTS",
]
> [for s in var.services : s if s != "payments"]
[
  "cart",
  "checkout",
]
```

With curly braces and `=>` you get a map. Here Aarav kept every service port except the internal payments port:

```hcl
public_services = {
  for name, port in local.service_ports : name => port if port != 8443
}
```

*Inside the locals block. Iterating a map gives the key and the value.*

```plaintext
> local.public_services
{
  "cart" = 8080
  "checkout" = 8081
}
```

The **splat** operator `[*]` is a short form for the most common for expression: take one attribute from every item. `aws_subnet.app[*].id` means the same as `[for s in aws_subnet.app : s.id]`.

---

## 7. One Configuration for Every Environment

Here is the heart of Aarav's rewrite. One locals block holds every value that differs between environments, and expressions pick the right row.

```hcl
variable "env" {
  type        = string
  description = "dev, staging or prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be dev, staging or prod."
  }
}

locals {
  sizing = {
    dev     = { instance_type = "t3.small", min = 1, max = 2 }
    staging = { instance_type = "t3.medium", min = 2, max = 4 }
    prod    = { instance_type = "c6i.xlarge", min = 4, max = 12 }
  }

  size        = local.sizing[var.env]
  is_prod     = var.env == "prod"
  name_prefix = "shop-${var.env}"

  subnet_cidrs = [for i in range(3) : cidrsubnet("10.30.0.0/16", 8, i)]
}

resource "aws_autoscaling_group" "app" {
  name                = "${local.name_prefix}-app"
  min_size            = local.size.min
  max_size            = local.size.max
  vpc_zone_identifier = aws_subnet.app[*].id

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }
}
```

*The size row is chosen by var.env, and the subnets come from a for expression. The aws_subnet.app resource uses count with local.subnet_cidrs[count.index].*

![How one value flows through expressions, from top to bottom. prod.tfvars sets env to prod. var.env is checked by the validation rule. local.sizing indexed by var.env, highlighted in yellow, picks the prod row. local.size.max evaluates to 12. At the bottom, in black, the max_size argument on the Auto Scaling group receives that value.](../images/terraform-expressions/1796030847619-797587374.png)

*The environment name is the only input. Every other difference is calculated.*

With `env = "prod"` in `prod.tfvars`, the console shows exactly what production will get:

```bash
terraform console -var-file=prod.tfvars
```

*Then type local.size at the prompt. vpc_id and ami_id also need values, from the same file or with -var.*

```plaintext
> local.size
{
  "instance_type" = "c6i.xlarge"
  "max" = 12
  "min" = 4
}
```

A typo in the environment name is now caught before any plan runs:

```plaintext
Error: Invalid value for variable

  on main.tf line 1:
   1: variable "env" {
    ├────────────────
    │ var.env is "qa"

env must be dev, staging or prod.

This was checked by the validation rule at main.tf:5,3-13.
```

1. **Diff the three folders** to list every value that really differs: sizes, counts, tags and alarms.
2. **Move those values into one locals map** keyed by environment name.
3. **Replace literals with expressions** such as `local.size.max` and `local.is_prod ? 1 : 0`.
4. **Check every environment in the console** with each tfvars file before running a plan.
5. **Plan each environment** and confirm no unexpected changes, using `moved` blocks where addresses changed.
6. **Delete the old folders** once all three plans are clean.

> 💡 **Why this stops the Diwali bug**
> 
> Before, prod's max_size was a literal anyone could paste over. Now it is local.sizing[var.env].max, and the only line that differs between environments is env in a tfvars file. A copied block cannot carry staging's number into production any more.

At the next big sale, the checkout group scaled from 4 to 12 servers within 20 minutes and checkout stayed under one second. The folders went from about 2,700 lines to roughly 950.

---

## 8. Common Myths

**✅ Pros**

- Reality: HCL has conditionals, for expressions and over a hundred functions; it is far more than static config.
- Reality: terraform console evaluates expressions locally and creates nothing.
- Reality: a reference is enough; "${var.x}" around a lone reference is old 0.11 style.
- Reality: a conditional on count or for_each is the normal way to make a resource optional.

**❌ Cons**

- Myth: Terraform files are just static values, so logic needs a script around them.
- Myth: you have to run apply to see what an expression gives.
- Myth: every reference must be wrapped in quotes and ${ }.
- Myth: you need separate folders to have a resource in prod only.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Indexing a map with a key that may be missing | Invalid index error at plan time | Validate the input or use `lookup` or `try` with a default |
| Different types on both sides of `? :` | Silent conversion or a confusing error | Return the same type from both branches |
| Expecting whole numbers from `/` | 2.5 lands in an argument that needs 2 | Wrap with `floor()` or `ceil()` |
| Giant nested expressions inline | Nobody can review the plan logic | Name the parts in `locals` |
| Copying values between environment folders | Prod runs with staging settings | One configuration plus a map keyed by environment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you create a resource only in prod? | `count = var.env == "prod" ? 1 : 0`, or for_each over an empty map |
| Difference between a for expression and splat? | Splat takes one attribute from every item; for can transform, filter and build maps |
| Can you write custom functions in HCL? | No; use built in functions, locals, or provider defined functions |
| How do you debug an expression? | `terraform console` with the same tfvars, before plan |
| How do you handle a missing map key? | `lookup` with a default, `try`, or validation on the input |

#### A weak answer and a strong one

> Expressions are how we use variables in Terraform, like var.region.

> An expression is any value on the right of an argument: literals, references to var, local, resources and data sources, string templates, operators, conditionals, function calls and for expressions. References also build the dependency graph. I used a sizing map indexed by var.env plus conditionals on count to merge three copied environment folders into one, and I test changes in terraform console before planning.

The strong answer lists the kinds, connects references to ordering and shows a real refactor.

---

## 11. Try This Today

No cloud account is needed. Make an empty folder with one `main.tf` that holds the `env` variable and the locals block from section 7, give `env` a default of `"dev"`, then:

- **Step 1:** run `terraform init`, then `terraform console`.
- **Step 2:** type `local.size`, `local.subnet_cidrs` and `local.is_prod ? 3 : 1`, and predict each answer first.
- **Step 3:** exit with `exit`, rerun with `terraform console -var env=prod` and compare.
- **Step 4:** write a for expression that builds `{ cart = "CART" }` style pairs from a list of names.
- **Step 5:** try `-var env=qa` and read the validation error.

With the default dev value, step 2 gives this:

```plaintext
> local.size
{
  "instance_type" = "t3.small"
  "max" = 2
  "min" = 1
}
> local.subnet_cidrs
[
  "10.30.0.0/24",
  "10.30.1.0/24",
  "10.30.2.0/24",
]
> local.is_prod ? 3 : 1
1
```

---

## 12. Key Takeaways

- Every argument value is an expression, from a literal to a chain of references and functions.
- References like var.env and aws_subnet.app[*].id also create dependency ordering.
- Templates, conditionals, functions and for expressions let one configuration serve every environment.
- terraform console is the safe place to test any expression before a plan.
- Keep expressions readable by naming the parts in locals.
- Next up is **Comments**, which shows the three comment styles HCL supports and how to write comments that help the next engineer reading your plan.
