# Objects

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-objects

Harsh was a DevOps engineer at a payroll software company in Noida. About 2,300 client companies used it to generate salary slips, and the last working day of every month was its busiest night. The platform ran 11 services on Amazon ECS with Fargate, and their settings lived in five separate Terraform maps: one for CPU, one for memory, one for ports, one for desired counts and one for health check paths, all keyed by service name.

On payroll night at 11 PM, a developer needed to ship a new `payslip-export` service to fix slow PDF downloads. The developer added the service to four of the five maps and missed the health check map. The pipeline failed with *Invalid index* on `var.health_check_paths[each.key]`. It took 70 minutes, two people and a video call to find the missing line, while support tickets about stuck payslips kept climbing.

The data was never complicated. One service has a CPU size, a memory size, a port and a health check path. The problem was that one service was spread across five places. Terraform **objects** solve exactly that, and Harsh rebuilt the configuration around them the following week.

![Map of this topic. A black header node, Objects, points to six parts in a dashed box. What an object is, named and typed attributes. map(object), one entry per service. Declaring the type, object type and dot access. Harsh's payroll night, five maps become one. optional() defaults, fewer lines and safe values. Interview questions, what they really ask.](../images/terraform-objects/1796031103703-456009720.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Object Is in Terraform

> 💡 **In one line**
> 
> A Terraform object is a structured value with a fixed set of named attributes, where each attribute has its own type, like a number for CPU, a string for a path and a bool for a flag, all held together as one value.

Lists and maps hold many values of *one* type. Real things are not like that. A database has an engine name (string), a storage size (number) and a Multi AZ flag (bool). An object lets you describe that thing as one unit, with a type that says exactly which attributes must be there.

You meet objects even if you never declare one. Every resource is an object: `aws_instance.api` has attributes like `id`, `private_ip` and `instance_type`, and you read them with a dot. Declaring your own object types brings the same structure to your inputs.

---

## 2. Declaring an Object Type

You describe the shape with `object({ ... })`, listing each attribute and its type.

```hcl
variable "db" {
  type = object({
    engine         = string
    instance_class = string
    storage_gb     = number
    multi_az       = bool
  })
  default = {
    engine         = "postgres"
    instance_class = "db.t4g.medium"
    storage_gb     = 100
    multi_az       = true
  }
}
```

*Four attributes, three different types, one variable.*

- **The type:** is the contract. Anyone calling this module can read it and know exactly what to pass.
- **Dot access:** `var.db.instance_class` returns `"db.t4g.medium"`. Brackets also work: `var.db["storage_gb"]`.
- **Unknown attributes:** fail. `var.db.port` gives *Unsupported attribute*, because the type has no `port`.

```bash
echo 'var.db.instance_class' | terraform console
echo 'var.db.port' | terraform console
```

*Outputs from terraform console on Terraform 1.x with the default value above.*

```plaintext
"db.t4g.medium"

Error: Unsupported attribute

  on <console-input> line 1:
  (source code not available)

This object does not have an attribute named "port".
```

---

## 3. How Terraform Checks an Object Value

When a value arrives from a `.tfvars` file, a `-var` flag or a module call, Terraform converts it to the declared type before anything else runs. Four things can happen, and one of them surprises almost everyone.

![How Terraform checks an object value. A black node, value from .tfvars, the payroll-api entry, leads to a dashed box with two checks: required attribute missing, plan stops with an error, in grey; and wrong type, converted or rejected, in white. That box leads to a second dashed box: optional attribute missing, default filled in, in yellow; and extra attribute, silently dropped, in white. Everything ends at a black node, typed object, the same shape every time.](../images/terraform-objects/1796031105183-40426998.png)

*Type conversion happens before the plan. Missing required attributes stop the run; extra ones vanish quietly.*

| Input problem | What Terraform does | Message you see |
|---|---|---|
| Required attribute missing | Stops before planning | attribute "multi_az" is required |
| Wrong type, convertible | Converts it, "100" becomes 100 | Nothing, it just works |
| Wrong type, not convertible | Stops before planning | a number is required |
| Optional attribute missing | Fills in the default or null | Nothing |
| Extra attribute nobody declared | Drops it from the value | Nothing at all |

That last row matters. If someone passes `backup_days = 7` to the `db` variable above, Terraform accepts the value and throws `backup_days` away. A typo like `multiaz` next to a correct `multi_az` is also dropped silently. Read the type when a setting seems to be ignored.

---

## 4. optional() Attributes and Defaults

Since Terraform 1.3, an attribute can be marked `optional`, with an optional default value. This is what makes objects practical: callers write only what is different.

```hcl
variable "services" {
  description = "One entry per ECS service"
  type = map(object({
    cpu               = number
    memory            = number
    port              = number
    image_tag         = string
    desired_count     = optional(number, 2)
    health_check_path = optional(string, "/health")
    public            = optional(bool, false)
  }))

  validation {
    condition     = alltrue([for s in values(var.services) : contains([256, 512, 1024, 2048, 4096], s.cpu)])
    error_message = "cpu must be one of the Fargate sizes this team allows: 256, 512, 1024, 2048 or 4096."
  }
}
```

*Four required attributes and three optional ones with sensible defaults. The validation checks every service's CPU in one line.*

- **optional(number, 2):** if a service does not set `desired_count`, it gets 2.
- **optional(string):** with no default, a missing attribute becomes `null`, which most resource arguments treat as "not set".
- **alltrue with for:** turns the map into a list of true or false values, one per service, and passes only if all are true.

Here is the production input file. `payroll-api` sets five attributes and inherits two defaults; `payslip-export` overrides them.

```hcl
services = {
  payroll-api = {
    cpu       = 512
    memory    = 1024
    port      = 8080
    image_tag = "v4.12.0"
    public    = true
  }
  payslip-export = {
    cpu               = 1024
    memory            = 2048
    port              = 9000
    image_tag         = "v1.0.3"
    desired_count     = 3
    health_check_path = "/ready"
  }
}
```

*prod.tfvars, trimmed to two of the twelve services.*

```bash
echo 'var.services["payroll-api"]' | terraform console -var-file=prod.tfvars
```

```plaintext
{
  "cpu" = 512
  "desired_count" = 2
  "health_check_path" = "/health"
  "image_tag" = "v4.12.0"
  "memory" = 1024
  "port" = 8080
  "public" = true
}
```

The defaults are filled in, so every object has all seven attributes. Code that reads `each.value.health_check_path` never has to worry about a missing key.

---

## 5. map(object): One Entry per Service

The pattern Harsh landed on, `map(object({ ... }))`, is the most common object shape in real Terraform. The map key is the name, and the object holds everything about that thing. It plugs straight into `for_each`.

![How a map of objects drives resources. A black node, var.services, a map of objects with 12 entries, points to a white node, key payslip-export, the service name. That leads to a yellow node, its object, with cpu, memory, port and defaults. The object feeds two white nodes: a target group using each.value.port and the health path, and a task definition using each.value.cpu and memory.](../images/terraform-objects/1796031106589-693444110.png)

*One key, one object, and every resource for that service reads from it.*

```hcl
resource "aws_lb_target_group" "svc" {
  for_each    = var.services
  name        = "tg-${each.key}"
  port        = each.value.port
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path    = each.value.health_check_path
    matcher = "200"
  }
}

resource "aws_ecs_task_definition" "svc" {
  for_each                 = var.services
  family                   = each.key
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = each.value.cpu
  memory                   = each.value.memory

  container_definitions = jsonencode([
    {
      name         = each.key
      image        = "${var.ecr_registry}/${each.key}:${each.value.image_tag}"
      essential    = true
      portMappings = [{ containerPort = each.value.port }]
    }
  ])
}
```

*Fargate needs `target_type = "ip"` on the target group and `awsvpc` networking on the task. Every value comes from `each.value`.*

With `for_each` over a map of objects, `each.key` is the service name and `each.value` is the whole object, so you reach attributes with one more dot. Adding a service is now one block in one file.

---

## 6. Reading and Reshaping Objects

Objects work with the same `for` expressions and functions you already know. These results come from `terraform console` with the two services above.

| Goal | Expression | Result |
|---|---|---|
| Port per service | { for name, s in var.services : name => s.port } | { payroll-api = 8080, payslip-export = 9000 } |
| Public services only | [for name, s in var.services : name if s.public] | ["payroll-api"] |
| Change one attribute | merge(var.db, { storage_gb = 200 }) | same object, storage_gb now 200 |
| List attribute names | keys(var.db) | ["engine", "instance_class", "multi_az", "storage_gb"] |
| Safe read of a maybe null | coalesce(var.db_override, "db.t4g.medium") | the first value that is not null |

Objects can nest. An attribute can be another object, such as `autoscaling = optional(object({ min = number, max = number }))`, or a list, such as `allowed_cidrs = list(string)`. Keep nesting to two levels where you can; deeper shapes are hard for callers to fill in correctly.

> **Note**
> 
> `merge()` on an object returns a new object with the combined attributes. If you then pass that result to a variable with a fixed object type, any attribute the type does not declare is dropped again.

---

## 7. Harsh's Fix, Step by Step

1. **Write the type first:** list every setting a service needs, then decide which are required and which get a default.
2. **Move the data:** fold the five old maps into one `services` map of objects in each environment's `.tfvars`.
3. **Keep the keys:** the map keys stay the same service names, so `for_each` addresses like `aws_ecs_task_definition.svc["payroll-api"]` do not change.
4. **Plan with no changes:** the first plan after the refactor must say *No changes*; anything else means a value moved wrongly.
5. **Add validation:** CPU sizes and port ranges are checked before the plan, not discovered during apply.
6. **Document by type:** the variable's type and description became the only reference developers need.

The next month, on payroll night again, another developer added a `tax-forms` service. They forgot the port. This time Terraform stopped in two seconds with a message that named the exact service and attribute.

```plaintext
Error: Invalid value for input variable

  on prod.tfvars line 1:
   1: services = {

The given value is not suitable for var.services declared at
variables.tf:1,1-20: element "tax-forms": attribute "port" is required.
```

The developer added one line, the plan showed *Plan: 2 to add, 0 to change, 0 to destroy* for the new target group and task definition, and the service was live in eleven minutes.

> 💡 **What changed**
> 
> Before, the shape of a service existed only in people's heads, and Terraform could only notice a missing piece when a lookup failed. With an object type, the shape is written down, checked on every run and explained in the error message.

---

## 8. Object vs Map vs Tuple

|  | object({...}) | map(type) | tuple([...]) |
|---|---|---|---|
| Keys or positions | Fixed attribute names | Any string keys | Fixed positions |
| Value types | Each attribute its own type | All the same type | Each position its own type |
| Missing entry | Error, unless optional() | Fine, the key is just absent | Error, length is fixed |
| Access | var.db.engine | var.tags["Team"] | var.t[0] |
| Best for | One structured thing | Many values of one kind | Rare, mostly literals |

**✅ Pros**

- Reality: map(object) with for_each is the standard way to describe many similar things.
- Reality: extra attributes are dropped silently, so a typo can hide in plain sight.
- Reality: optional() with defaults keeps inputs short and every object complete.
- Reality: the type is the cheapest documentation a module can have.

**❌ Cons**

- Myth: objects are only for advanced module authors.
- Myth: Terraform rejects any attribute the type does not mention.
- Myth: every attribute must be passed every time.
- Myth: a README is enough to explain a module's inputs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One map per setting | A new item misses one map and lookups fail | One map(object) holding every setting |
| Using type = any for inputs | No checks, errors appear deep inside resources | Declare the exact object type |
| Misspelling an attribute in tfvars | It is dropped silently and the default is used | Compare against the type when a value seems ignored |
| optional() without a default | Code breaks on null in string templates | Give a default or handle null with coalesce() |
| Nesting objects four levels deep | Callers cannot fill it in correctly | Keep it flat, two levels at most |
| Using a map when values differ in type | Values are forced to one type | Use an object for mixed types |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an object type? | Fixed named attributes, each with its own type, accessed with a dot |
| Object vs map? | Map: any keys, one value type. Object: fixed attributes, mixed types |
| How do optional attributes work? | optional(type, default) since 1.3; missing means default or null |
| What happens to extra attributes? | They are silently dropped during type conversion |
| How would you model 12 microservices? | map(object) keyed by name, for_each, validation on values |

#### A weak answer and a strong one

> An object is like a map but it can have different types.

> An object has a fixed set of named attributes, each with its own type, while a map has any string keys and one value type. For many similar things I use map(object) with for_each, mark rarely changed settings as optional with defaults, and add validation for values like Fargate CPU sizes. One gotcha I watch for is that extra attributes are dropped silently, so a typo in tfvars can look like an ignored setting.

The strong answer gives the difference, a real pattern, a safety check and a gotcha only someone who has used it would know.

---

## 11. Try This Today

This needs only Terraform on your laptop and takes about 20 minutes. No cloud account is touched.

- **Declare:** a `services` variable of type `map(object(...))` with `cpu`, `port` and an `optional(string, "/health")` path.
- **Fill:** a `terraform.tfvars` with two services, setting the path on only one of them.
- **Inspect:** run `terraform console` and print each service to see the default filled in.
- **Break it:** remove `port` from one service and read the error, then add a misspelled `prot` and notice there is no error at all.
- **Loop:** add `resource "terraform_data" "svc"` with `for_each = var.services` and `input = each.value.port`, then run `terraform plan`.

---

## 12. Key Takeaways

- An object holds fixed, named attributes, and each attribute has its own type.
- Missing required attributes stop the run; extra attributes are dropped silently.
- optional(type, default) keeps inputs short and makes every object complete.
- map(object) with for_each describes many similar things, one key and one object each.
- Objects keep everything about one thing in one place, so adding an item means editing one block.
- Next up is **Dynamic Blocks**, which uses lists and objects like these to generate repeated nested blocks such as ingress rules inside a resource.
