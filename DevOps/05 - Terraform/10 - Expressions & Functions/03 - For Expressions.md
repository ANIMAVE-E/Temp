# For Expressions

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-for-expressions

Vanya ran the platform team of three at a health tech startup in Hyderabad. The company had five microservices on Amazon ECS: appointments, billing, lab reports, payments and video consult. The Terraform that supported them had grown the lazy way. One hand written list for CloudWatch log groups, another for ECR repositories, a map of ports for the load balancer, and a fourth list of names for alarms. Each list said the same thing in a slightly different shape.

On a Monday morning the lab reports service was split out of appointments. A developer added `lab-reports` to the ECR list and the port map, but not to the log group list. The deploy went out at 10:15 AM and the new ECS tasks refused to start, because the awslogs driver could not find the log group `/ecs/lab-reports`. For 50 minutes about 3,000 patients waited for test results that were sitting in a database the app could not reach. The fix was one line, but finding it meant reading ECS events while the support queue filled up.

That afternoon Vanya asked a simple question: why are there four lists at all? The answer was a Terraform feature most engineers learn late. One source of truth, and every other shape built from it with a `for` expression.

![Map of this topic. At the top is For Expressions, in black. Below it are six parts in a dashed box: the syntax, where brackets decide the type. Filtering with if, keep only what you need. Lists and maps, reshape any collection. Nested data, flatten plus two loops. Grouping by key, the ellipsis trick. And interview questions, what they really ask.](../images/terraform-for-expressions/1796030907813-802475777.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a for Expression Actually Is

> 💡 **In one line**
> 
> A `for` expression reads one collection (a list, set, tuple, map or object), transforms and optionally filters each element, and returns a brand new list or map, without creating any infrastructure by itself.

If you know Python, think of a list or dict comprehension. If you know JavaScript, think of `map` and `filter` together. Terraform is declarative, so there is no loop that runs statements one after another. A `for` expression is just a value. You can put it anywhere a value is allowed: in `locals`, in a resource argument, in an output or as the input to `for_each`.

This is the key difference from `count` and `for_each`. Those two decide how many resources exist. A `for` expression only reshapes data. Very often it prepares the data that `for_each` then turns into resources.

---

## 2. The Syntax, Piece by Piece

Every `for` expression has the same parts. The outer brackets decide what comes out.

```hcl
[for ITEM in COLLECTION : RESULT]
[for ITEM in COLLECTION : RESULT if CONDITION]
{for ITEM in COLLECTION : KEY => VALUE}
{for KEY, VALUE in MAP : NEW_KEY => NEW_VALUE if CONDITION}
```

*Square brackets build a tuple, which behaves like a list. Curly braces build an object, which behaves like a map and needs the `=>` arrow.*

| Form | Input | Output | Typical use |
|---|---|---|---|
| [for v in list : ...] | List, set or tuple | Tuple (list) | Turn names into ARNs, paths or tags |
| [for i, v in list : ...] | List or tuple | Tuple (list) | Use the position number as well |
| [for k, v in map : ...] | Map or object | Tuple (list) | Collect values from a map into a list |
| {for v in list : v => ...} | List or set | Object (map) | Build a lookup table keyed by name |
| {for k, v in map : k => ... if ...} | Map or object | Object (map) | Filter a map before for_each |
| {for ... : k => v...} | Anything | Map of lists | Group items that share a key |

With one symbol before `in`, you get the value. With two symbols, the first is the index (for lists) or the key (for maps), and the second is the value. Over a set, both symbols get the same element, because a set has no keys or positions.

---

## 3. Lists In, Lists Out

Here is the single source of truth Vanya wrote. Every other shape in this lesson comes from it.

```hcl
variable "services" {
  type = map(object({
    port   = number
    team   = string
    public = bool
  }))
  default = {
    appointments  = { port = 8080, team = "care", public = true }
    billing       = { port = 8081, team = "payments", public = false }
    lab-reports   = { port = 8082, team = "care", public = true }
    payments      = { port = 8083, team = "payments", public = false }
    video-consult = { port = 8084, team = "care", public = true }
  }
}

locals {
  log_groups = [for name, svc in var.services : "/ecs/${name}"]
}
```

*One map describes every service. The local builds the log group names from its keys.*

The fastest way to learn `for` expressions is `terraform console`. It reads your configuration and lets you type expressions without creating anything. Run it in the folder after `terraform init`.

```bash
terraform console
> local.log_groups
> [for name, svc in var.services : name if svc.port > 8082]
```

```plaintext
[
  "/ecs/appointments",
  "/ecs/billing",
  "/ecs/lab-reports",
  "/ecs/payments",
  "/ecs/video-consult",
]
[
  "payments",
  "video-consult",
]
```

These outputs come from Terraform 1.x console on the variable above. Notice the order: Terraform always walks a map in sorted key order, so the list is alphabetical no matter how you typed the map. Over a list, the order is the list order. Over a set of strings, the result comes out sorted too, so do not rely on insertion order there.

#### Using the index

```hcl
[for i, n in ["appointments", "billing", "lab-reports"] : "${i}:${n}"]
```

```plaintext
[
  "0:appointments",
  "1:billing",
  "2:lab-reports",
]
```

---

## 4. Building Maps, and the Duplicate Key Error

Switch to curly braces and you get a map. This builds the port lookup the load balancer module needed.

```hcl
locals {
  ports = { for name, svc in var.services : name => svc.port }
}
```

```plaintext
{
  "appointments" = 8080
  "billing" = 8081
  "lab-reports" = 8082
  "payments" = 8083
  "video-consult" = 8084
}
```

Keys in a map must be unique. If your key expression produces the same key twice, the plan fails. Vanya hit this while trying to list services per team. Interestingly, `terraform validate` passes, because it does not evaluate variable values. The error only shows up at plan time.

```hcl
locals {
  by_team = { for name, svc in var.services : svc.team => name }
}
```

```plaintext
Error: Duplicate object key

  on main.tf line 14, in locals:
  14:   by_team = { for name, svc in var.services : svc.team => name }
    ├────────────────
    │ svc.team is "care"

Two different items produced the key "care" in this 'for' expression. If
duplicates are expected, use the ellipsis (...) after the value expression to
enable grouping by key.
```

The fix is in the message itself. Add three dots after the value and Terraform groups every value with the same key into a list.

```hcl
locals {
  by_team = { for name, svc in var.services : svc.team => name... }
}
```

```plaintext
{
  "care" = [
    "appointments",
    "lab-reports",
    "video-consult",
  ]
  "payments" = [
    "billing",
    "payments",
  ]
}
```

---

## 5. Filtering with if

Only three services sit behind the public load balancer. Adding `if` at the end keeps the elements where the condition is true and drops the rest.

```hcl
locals {
  public_services = { for name, svc in var.services : name => svc if svc.public }
}
```

![How one for expression with a filter runs, from top to bottom. The input collection, var.services with 5 entries, shown in black. Each element is bound to name and svc. The if clause, shown in yellow, checks whether svc.public is true. If true, the result expression builds name => svc.port. If false, the element is skipped and never reaches the result, shown in grey. The output is a new map holding 3 of the 5 services, shown in black.](../images/terraform-for-expressions/1796030909544-252524350.png)

*Each element is bound, tested and then either transformed or dropped.*

The condition must return `true` or `false`. Anything that works in a conditional expression works here: comparisons, `&&`, `||`, `contains()`, `startswith()` and so on. Keep it readable. If the condition needs three lines, move it into a separate local first.

---

## 6. Nested Data: flatten and Two for Expressions

Real projects often need one resource per pair of things, such as every service in every environment. A single `for` expression cannot do that, but two of them inside `flatten()` can.

```hcl
variable "environments" {
  type    = list(string)
  default = ["staging", "prod"]
}

locals {
  pairs = flatten([
    for name, svc in var.services : [
      for env in var.environments : {
        key  = "${name}-${env}"
        name = name
        env  = env
        port = svc.port
      }
    ]
  ])

  pairs_by_key = { for p in local.pairs : p.key => p }
}
```

*The inner loop builds one object per environment. flatten() merges the five small lists into one list of ten. The last line turns it into a map with stable keys.*

![Flow of a nested for expression in two rows. First row, left to right: 5 services, a map of objects. Then the inner for, shown in yellow, builds one object per environment. That gives a list of lists, 5 lists of 2 objects each. Second row, left to right: flatten(), shown in yellow, makes one list of 10. Then a for expression builds a map by key, such as billing-prod. Finally for_each creates 10 resources with stable addresses, shown in black.](../images/terraform-for-expressions/1796030912862-135144911.png)

*flatten plus a keyed map is the standard way to feed nested data into for_each.*

```bash
terraform console
> length(local.pairs)
> local.pairs_by_key["billing-prod"]
```

```plaintext
10
{
  "env" = "prod"
  "key" = "billing-prod"
  "name" = "billing"
  "port" = 8081
}
```

---

## 7. for Expressions Feeding Real Resources

Here is how the pieces land in actual AWS resources. This file passes `terraform validate` with the AWS provider 6.x.

```hcl
variable "common_env" {
  type = map(string)
  default = {
    APP_ENV   = "prod"
    LOG_LEVEL = "info"
    TZ        = "Asia/Kolkata"
  }
}

locals {
  public_services = { for name, svc in var.services : name => svc if svc.public }
  env_list        = [for k, v in var.common_env : { name = k, value = v }]
}

resource "aws_cloudwatch_log_group" "svc" {
  for_each          = var.services
  name              = "/ecs/${each.key}"
  retention_in_days = 30
}

resource "aws_lb_target_group" "svc" {
  for_each    = local.public_services
  name        = "tg-${each.key}"
  port        = each.value.port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    path = "/health"
  }
}

output "log_group_names" {
  value = [for lg in aws_cloudwatch_log_group.svc : lg.name]
}

output "target_group_arns" {
  value = { for name, tg in aws_lb_target_group.svc : name => tg.arn }
}
```

*Log groups come from every service, target groups only from public ones, and the outputs reshape the created resources back into a list and a map.*

- **env_list:** turns a simple map into the list of `{ name, value }` objects that an ECS container definition expects for its `environment` field.
- **for_each = local.public_services:** the filtered map decides which target groups exist. Making billing public later is a one word change.
- **Outputs:** a resource with `for_each` is a map of objects, so a `for` expression is the clean way to pull out one attribute from each.

A plan on this file, filtered to the target group lines, shows keys taken straight from the map:

```plaintext
  # aws_lb_target_group.svc["appointments"] will be created
  # aws_lb_target_group.svc["lab-reports"] will be created
  # aws_lb_target_group.svc["video-consult"] will be created
```

> 💡 **Why this matters**
> 
> A `for` expression never creates anything, so it can never break production on its own. What it does is remove the chance of two lists drifting apart. When every shape comes from one map, adding a service is a single edit, and Terraform builds the log group, the target group and the outputs together.

---

## 8. Vanya's Fix, Done Properly

Here is how Vanya cleaned up the repo over two days, without recreating a single live resource.

1. **Write the source of truth:** one `services` map with port, team and public flag for all five services.
2. **Derive, do not repeat:** replace the four hand written lists with `for` expressions in `locals`.
3. **Check in the console:** compare each new local with the old list in `terraform console` until they match exactly.
4. **Keep addresses stable:** the log groups already used `for_each` with service names as keys, so the plan showed no changes.
5. **Add a guard:** a validation rule on the variable so a service without a port fails at plan time.
6. **Test the real case:** adding a sixth service, `pharmacy`, produced a plan with a log group, an ECR repository and a target group in one go.

Three weeks later the pharmacy service shipped. One entry in the map, one pull request, and the ECS tasks started on the first deploy. Nobody had to remember the log group list, because it no longer existed.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a for expression only builds a value; for_each and count create resources.
- Reality: map iteration is always sorted by key, so the output order is predictable.
- Reality: grouping with ... and flatten handle most nested data cleanly.
- Reality: terraform console lets you test every expression before a plan.

**❌ Cons**

- Myth: a for expression is a loop that creates resources.
- Myth: map results come out in the order you typed them.
- Myth: nested data needs a module or an external script.
- Myth: you can only debug for expressions by running apply.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using [ ] when you need a map | for_each rejects a tuple of objects | Use { } with key => value |
| Keying a map by a non unique field | Plan fails with Duplicate object key | Pick a unique key or add ... to group |
| Feeding for_each a list from a for expression | Error: for_each needs a map or set of strings | Build a map, or wrap strings in toset() |
| Relying on validate to catch key clashes | The error appears only at plan time | Run a plan or test in terraform console |
| Huge one line expressions | Nobody can review the pull request | Split into named locals step by step |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a for expression? | Transforms a collection into a new list or map; creates nothing by itself |
| How do [ ] and { } differ? | Square brackets give a tuple, curly braces give an object with key => value |
| How do you filter? | An if clause at the end, which must return a bool |
| What does ... do? | Groups values that share a key into a list instead of failing |
| for expression vs for_each? | One reshapes data, the other creates resources; they often work together |
| How do you handle service x environment pairs? | Nested for inside flatten, then a map with a unique key for for_each |

#### A weak answer and a strong one

> A for expression is a loop in Terraform. You use it to create many resources.

> A for expression transforms a collection into a new list or map, and it can filter with if and group with three dots. It never creates resources itself. In my last project I kept one services map as the source of truth and built log group names, a filtered map for target groups and the ECS environment list from it with for expressions. That removed four copies of the same list that kept drifting.

The strong answer corrects the common confusion with `for_each`, names the syntax features and ends with a real problem it solved.

---

## 11. Try This Today

This exercise needs no cloud account and creates nothing. It takes about 15 minutes.

- **Set up:** make an empty folder with a `main.tf` that holds the `services` variable from section 3, then run `terraform init`.
- **Explore:** open `terraform console` and build a list of log group paths, a map of ports and a map of only public services.
- **Break it:** key a map by `svc.team` without the dots, run `terraform plan` and read the Duplicate object key error. Then add `...` and try again.
- **Go nested:** add an `environments` list and build the ten `service-env` pairs with `flatten()`.

---

## 12. Key Takeaways

- A for expression reshapes a list, set or map into a new list or map, and creates nothing by itself.
- Square brackets return a list shaped tuple; curly braces return a map shaped object with key => value.
- An if clause filters elements, and ... groups values that share a key.
- Maps are always walked in sorted key order, which keeps output predictable.
- flatten() with two nested for expressions handles pairs like service and environment.
- Next up is **Splat Expressions**, which shows the short [*] syntax for pulling one attribute out of every item in a list.
