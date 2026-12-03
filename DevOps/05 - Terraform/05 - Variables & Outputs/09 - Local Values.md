# Local Values

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-local-values

Harsh was an SRE at a cloud kitchen and delivery company in Bengaluru. The whole AWS setup lived in one Terraform module of about 1,400 lines, used for dev, staging and prod through a variable called `environment`. It worked, but the same expressions were typed again and again. The naming pattern `"${var.project}-${var.environment}"` appeared 34 times. A nested conditional that picked the EC2 instance size for each environment appeared 9 times.

In October the team decided prod should move from `t3.medium` to `m6i.large`. A teammate searched the code and changed 8 of the 9 conditionals. The ninth was in the launch template for the order worker fleet, the servers that pick orders off the queue and send them to kitchens. The plan looked fine because it only showed what had changed, not what had been missed.

On Diwali eve, orders jumped from about 900 to 4,200 per minute. The worker fleet was still on the small machines, CPU sat at 100%, and the order queue backed up by 38 minutes. Around 6,500 orders reached kitchens late, and the company gave out about ₹3.2 lakh in coupons to apologise. In the postmortem Harsh wrote one line under root cause: the same logic lived in nine places. The fix was Terraform's local values.

![Map of this topic. A black header node, Local Values, points to six parts. The core idea, name an expression once. The locals block, syntax and rules. How they evaluate, as part of the graph. Real patterns, sizes, tags and for_each maps. Locals vs variables, who can change what. And interview questions, what they really ask.](../images/terraform-local-values/1796030841929-334871201.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Local Values Are

> 💡 **In one line**
> 
> A local value assigns a name to an expression inside a module, so you can compute something once, such as a name prefix, a tag map or an instance size, and reuse it everywhere in that module as `local.<name>`.

If input variables are a function's parameters and outputs are its return values, locals are the temporary variables inside the function body. Nobody outside the module can see or set them. They exist only to keep your own code short, consistent and readable.

You declare them in a block called `locals`, plural, and you read them as `local.name`, singular. That small spelling difference catches almost everyone once.

---

## 2. Writing a locals Block

This is the block Harsh wrote at the top of the module. Most teams keep it in `main.tf` or in a small file called `locals.tf`.

```hcl
locals {
  name_prefix = "${var.project}-${var.environment}"
  is_prod     = var.environment == "prod"

  instance_sizes = {
    dev     = "t3.small"
    staging = "t3.medium"
    prod    = "m6i.large"
  }
  instance_type = local.instance_sizes[var.environment]
  worker_count  = local.is_prod ? 6 : 1

  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
    CostCentre  = "delivery-platform"
  }
}
```

*One place for the naming rule, the size per environment and the shared tags.*

The rules are short.

- **Any expression works:** strings, numbers, booleans, lists, maps, conditionals, `for` expressions and function calls.
- **Locals can use other locals:** `instance_type` reads `local.instance_sizes`. Order inside the file does not matter.
- **Names are unique per module:** you can have several `locals` blocks, but each name can be declared only once in the module.
- **No per instance values:** a local belongs to the whole module, so `count.index`, `each.key` and `self` are not available inside it.
- **No cycles:** if `a` uses `b` and `b` uses `a`, validation fails.

```plaintext
Error: Cycle:
  local.a (expand)
  local.b (expand)
```

*What terraform validate printed in Terraform 1.x for two locals that refer to each other.*

Now the launch template and worker group read the locals instead of repeating logic.

```hcl
resource "aws_launch_template" "worker" {
  name_prefix   = "${local.name_prefix}-worker-"
  image_id      = var.ami_id
  instance_type = local.instance_type
}

resource "aws_autoscaling_group" "worker" {
  name                = "${local.name_prefix}-worker"
  min_size            = local.worker_count
  max_size            = local.worker_count * 3
  desired_capacity    = local.worker_count
  vpc_zone_identifier = var.private_subnet_ids

  launch_template {
    id      = aws_launch_template.worker.id
    version = "$Latest"
  }
}
```

---

## 3. How Terraform Evaluates Locals

Locals are part of the dependency graph, just like resources. Terraform works out what each local depends on and evaluates it when its inputs are ready.

![Flow of local values from top to bottom. Input variables such as var.project and var.environment, and resource attributes such as aws_sqs_queue.this, both feed the locals block holding name_prefix and instance_type, highlighted in yellow. The locals block feeds three things: resources such as the launch template and auto scaling group, the provider config through default_tags, and outputs such as queue_arns. Resources lead to the real infrastructure, shown in black, with the same names and the right sizes everywhere.](../images/terraform-local-values/1796030843405-785777716.png)

*Locals sit between inputs and everything that uses them.*

- **Built from inputs:** a local that uses only variables is known at plan time, so `terraform plan` shows real values.
- **Built from resources:** a local can read resource attributes, like a list of queue ARNs. Its value then shows as *known after apply* until the resource exists.
- **Not stored as locals:** the state file keeps resources and root outputs, not locals. Each run computes them fresh from the code.
- **Cannot be overridden:** there is no `-var` or tfvars for locals. To change one, you change the code, and that change goes through review.

```hcl
locals {
  queue_arns = [for q in aws_sqs_queue.this : q.arn]
}

output "queue_arns" {
  value = local.queue_arns
}
```

*A local built from resource attributes. It is known only after the queues exist.*

---

## 4. Real Patterns Teams Use

#### Shared tags without copy and paste

The AWS provider can add tags to every resource it creates through `default_tags`. Feeding it a local keeps one source of truth, and `merge()` adds extra tags where one resource needs more.

```hcl
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = local.common_tags
  }
}
```

#### Turning a list into a map for for_each

`for_each` needs a map or a set of strings. A local with a `for` expression shapes the data once, and the resource stays simple.

```hcl
locals {
  queues    = ["orders", "payments", "notifications"]
  queue_map = { for q in local.queues : q => "${local.name_prefix}-${q}" }
}

resource "aws_sqs_queue" "this" {
  for_each = local.queue_map
  name     = each.value
  tags     = { Queue = each.key }
}
```

#### Guarding the lookup

`local.instance_sizes[var.environment]` fails if someone passes an environment that is not in the map. A validation rule on the variable gives a clear message before any local is evaluated.

```hcl
variable "environment" {
  type    = string
  default = "prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}
```

---

## 5. Testing Locals With terraform console

You do not need to run a plan to see what a local holds. `terraform console` evaluates expressions against your code and variable defaults. These outputs are from Harsh's module on Terraform 1.x; run each line separately.

```bash
echo 'local.name_prefix' | terraform console
echo 'local.instance_type' | terraform console
echo 'local.queue_map' | terraform console
echo 'local.instance_type' | terraform console -var environment=staging
```

```plaintext
"dabba-prod"
"m6i.large"
{
  "notifications" = "dabba-prod-notifications"
  "orders" = "dabba-prod-orders"
  "payments" = "dabba-prod-payments"
}
"t3.medium"
```

A typo gets a helpful error, which is far better than a silently wrong string.

```plaintext
Error: Reference to undeclared local value

A local value with the name "nme_prefix" has not been declared. Did you
mean "name_prefix"?
```

---

## 6. Locals vs Variables vs Outputs

|  | Input variable | Local value | Output value |
|---|---|---|---|
| Declared with | variable "name" {} | locals { name = ... } | output "name" {} |
| Referenced as | var.name | local.name | module.x.name from the caller |
| Who sets it | Caller, tfvars, -var, TF_VAR_ env vars | Only the module's own code | The module, for others to read |
| Can use resources | No, only constant defaults | Yes | Yes |
| Saved in state | No | No | Root outputs, yes |
| Typical use | Region, environment, sizes per team | Prefixes, tag maps, derived lists | IDs, endpoints, ARNs |

The decision is usually quick. Ask who should be able to change the value.

![Decision flow from top to bottom. A black start node, a value in your config such as a name, size, tag or list. First question: should callers change it, per environment or team? If yes, use an input variable set in tfvars or with -var. If no, the second question: is it reused or complex, used twice or hard to read? If yes, use a local value read as local.name, highlighted in yellow. If no, write it inline, shown in grey, since no extra name is needed.](../images/terraform-local-values/1796030850444-852301153.png)

*Variable if callers change it, local if you reuse it, inline if neither.*

> 💡 **Do not hide inputs in locals**
> 
> If a value genuinely differs between teams or environments, make it a variable with a sensible default. Locals are for logic the module owns. Turning every variable into a local makes the module rigid, and turning every local into a variable makes it confusing to call.

---

## 7. Harsh's Module, Fixed Properly

1. **Search for repeats:** `grep -rn 'var.environment ==' *.tf` found all 9 size conditionals and the 34 name patterns.
2. **Add one locals block** with `name_prefix`, `instance_sizes`, `instance_type`, `worker_count` and `common_tags`.
3. **Replace every repeat** with `local.name_prefix` and `local.instance_type`.
4. **Run terraform plan in all three environments.** The only change in prod was the worker launch template moving to `m6i.large`, which exposed the old bug.
5. **Add the validation rule** on `environment` so a typo like `prd` fails early.
6. **Move tags to default_tags** fed by `local.common_tags`, removing 60 lines of repeated tag maps.

The module shrank from about 1,400 lines to 1,180. In January the team moved prod again, this time to `m7i.large`. It was a one line change in `instance_sizes`, the plan showed every launch template updating together, and the next sale weekend ran with an order backlog under 2 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: locals cannot be set from outside; that is their purpose.
- Reality: locals can read resource attributes and become known after apply.
- Reality: several locals blocks in one module are fine, as long as names are unique.
- Reality: a local is computed on every run and never stored on its own in state.

**❌ Cons**

- Myth: locals are just variables with a different keyword.
- Myth: locals can only hold constant strings.
- Myth: a module can have only one locals block.
- Myth: changing a local requires a state migration.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing local { } or locals.name | Syntax error or undeclared reference | Block is locals, reference is local.name |
| Using count.index inside a local | Error, locals have no per instance context | Build a list or map in the local, index it in the resource |
| Moving team specific values into locals | Other teams must edit module code to change them | Keep them as variables with defaults |
| One giant local with nested conditionals | Hard to read and review | Use a map lookup and small named steps |
| Map lookup with no validation | Unclear errors for an unknown key | Add a validation rule on the input variable |

---

## 10. Interview Questions on This Topic

Interviewers use locals to check whether you write Terraform that other people can maintain.

| Question | What a strong answer includes |
|---|---|
| What is a local value? | A named expression inside a module, read as local.name, not settable from outside |
| Local vs variable? | Variables are inputs from callers; locals are computed by the module's own code |
| Can a local use a resource attribute? | Yes; the value is known after apply and the dependency is in the graph |
| How do you keep tags consistent? | A common_tags local, merge() for extras, provider default_tags |
| How do you debug a local? | terraform console with expressions, and -var to try other inputs |

#### A weak answer and a strong one

> Locals are like variables that you use inside Terraform so you do not repeat values.

> A local names an expression inside one module, like a name prefix or a tag map, and you read it as local.name. Unlike a variable, a caller cannot override it, so it suits logic the module owns. Locals can use variables, other locals and resource attributes, and Terraform evaluates them in dependency order. We once had an instance size rule copied in nine places; moving it to a map in a local made the next resize a one line change.

---

## 11. Try This Today

This exercise runs on your laptop with only the Terraform CLI. No cloud account and no cost.

- **Step 1:** create a folder with a `main.tf` that has `project` and `environment` variables and the locals block from section 2.
- **Step 2:** run `terraform init`, then check `local.name_prefix`, `local.instance_type` and `local.common_tags` in `terraform console`.
- **Step 3:** repeat with `-var environment=dev` and then `-var environment=qa`. Add the validation rule and see the clearer error.
- **Step 4:** add a `queues` list and turn it into a map with a `for` expression, then print it in the console.

---

## 12. Key Takeaways

- Local values name an expression once inside a module; the block is locals and the reference is local.name.
- Locals can use variables, other locals and resource attributes, but not count.index, each or self.
- Callers cannot override locals; use variables for anything that differs per team or environment.
- Map lookups, shared tag maps and for expressions for for_each are the most common patterns.
- terraform console is the fastest way to check what a local really holds.
- Next up is **Resource Block**, which takes a close look at the block that actually creates infrastructure: its type, name, arguments and meta arguments.
