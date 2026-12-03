# Child Module

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-child-module

Kartik worked on the platform team of a logistics company in Chennai that moved about 18,000 shipments a day. Orders, invoices and tracking events flowed through 14 SQS queues in the Mumbai region, and each queue had a dead letter queue for messages that kept failing. Kartik had written a small child module for this, and inside it, to make testing easy, a `provider "aws"` block with the region set to `ap-south-1`.

Months later the company ran its first disaster recovery drill. A separate DR folder called the same module with its provider set to the Hyderabad region, `ap-south-2`. At failover time the team found zero queues in Hyderabad. All 14 DR queues had been created in Mumbai, right next to the originals, because the module's own provider block had quietly won. The drill stalled for 40 minutes. Worse, when Kartik tried to clean up with `for_each`, Terraform refused to plan at all. The module was doing too much, and it needed to behave like a proper child.

![Map of this topic. At the top is Child Module, in a black box. Below it are six parts in two rows. Called by a module, inputs in and outputs out, highlighted. for_each copies, one block and many queues. A real child, an SQS queue with a DLQ. Kartik's DR fix across Mumbai and Hyderabad. Providers, inherited or passed in, highlighted. Interview questions, what they really ask.](../images/terraform-child-module/1796031010740-451519417.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Child Module Actually Is

> 💡 **In one line**
> 
> A child module is any module that another module calls with a module block; it receives values only through its input variables, uses the provider configurations its caller gives it, and returns values only through its outputs.

"Child" describes a relationship, not a kind of folder. `modules/queue` is a child when the root calls it. If you ran `terraform plan` inside it, the same folder would be acting as a root. Most child modules are written to be called, often many times, by different roots.

A child module is sealed. It cannot read the caller's variables, locals or resources. If a child needs a value, the caller must pass it in as an argument. If the caller needs a value from the child, the child must expose it as an output. This boundary is what makes children reusable and safe to share.

> A good child module knows what it builds, but not where, for whom, or with which account.

---

## 2. The Contract: Variables In, Outputs Out

The variables and outputs of a child module are its public contract. Callers depend on them, so design them with the same care as a function signature.

| Part of the contract | Where it lives | Example in the queue module |
|---|---|---|
| Required input | variable with no default | name |
| Optional input | variable with a default | visibility_timeout_seconds = 30 |
| Input check | validation block in the variable | name must be lowercase letters, digits or hyphens |
| Return value | output block | queue_url, queue_arn, dlq_arn |
| Provider needs | required_providers in versions.tf | hashicorp/aws >= 5.0 |

```hcl
variable "name" {
  type        = string
  description = "Queue name without any suffix"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,60}$", var.name))
    error_message = "name must be 3 to 60 lowercase letters, digits or hyphens."
  }
}

variable "visibility_timeout_seconds" {
  type    = number
  default = 30
}

variable "max_receive_count" {
  type    = number
  default = 5
}
```

*modules/queue/variables.tf. The validation block rejects a bad name at plan time, before AWS sees it.*

---

## 3. Writing the Child: A Queue With a Dead Letter Queue

Here is the corrected module. It builds the dead letter queue first, then the main queue with a redrive policy that points to it. Notice what is missing: no provider block and no region.

```hcl
resource "aws_sqs_queue" "dlq" {
  name                      = "${var.name}-dlq"
  message_retention_seconds = 1209600
}

resource "aws_sqs_queue" "this" {
  name                       = var.name
  visibility_timeout_seconds = var.visibility_timeout_seconds

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })
}
```

*modules/queue/main.tf. 1209600 seconds is 14 days, the longest retention SQS allows, so failed messages stay around for investigation.*

```hcl
output "queue_url" {
  value = aws_sqs_queue.this.url
}

output "queue_arn" {
  value = aws_sqs_queue.this.arn
}

output "dlq_arn" {
  value = aws_sqs_queue.dlq.arn
}
```

*modules/queue/outputs.tf. Apps need the URL to send messages; IAM policies need the ARNs.*

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}
```

*modules/queue/versions.tf. The child says which provider it needs. It does not configure it.*

---

## 4. Calling the Child and Using Its Outputs

The caller sets each input as an argument and reads outputs as `module.NAME.OUTPUT`. Outputs of one child can feed inputs of another, and Terraform works out the order from those references.

```hcl
module "orders_queue" {
  source                     = "./modules/queue"
  name                       = "orders-prod"
  visibility_timeout_seconds = 60
}

module "orders_worker" {
  source    = "./modules/worker"
  queue_arn = module.orders_queue.queue_arn
}
```

*Because orders_worker reads queue_arn, Terraform creates the queue before the worker's IAM policy.*

If you try to reach inside the child, Terraform stops you. Writing `module.orders_queue.aws_sqs_queue.this.arn` in the root fails, because only outputs cross the boundary. Writing `var.environment` inside the child fails too, unless the child declares that variable and the caller passes it.

---

## 5. How Providers Reach a Child Module

A child module that has no provider block of its own uses the provider configurations of its caller. By default it inherits the caller's default, unaliased `aws` provider. To give it a different one, such as a second region, the caller passes it with the `providers` argument.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"
}
```

*Two configurations of the same provider in the root. The second one is reached as aws.hyderabad.*

![How providers reach child modules, top to bottom. The root module configures both providers, in black. It has provider aws for ap-south-1, the default, and provider aws.hyderabad for ap-south-2, an alias. The default flows into module.queue, which inherits it. The alias flows into module.queue_dr through providers = aws.hyderabad. Both modules are highlighted. module.queue leads to queues in Mumbai such as orders-prod, and module.queue_dr leads to queues in Hyderabad such as orders-dr, both in black.](../images/terraform-child-module/1796031012165-451817585.png)

*The same child module lands in two regions because the caller, not the child, decides the provider.*

| Situation | What you write | Where it goes |
|---|---|---|
| Child uses the default provider | Nothing extra | Inherited from the caller |
| Child should use another region | providers = { aws = aws.hyderabad } | In the module block |
| Child needs two AWS configurations | configuration_aliases = [aws.replica] | In the child's required_providers |
| Then pass both | providers = { aws = aws, aws.replica = aws.hyderabad } | In the module block |

> **Note**
> 
> A provider block inside a child module still works for a plain call, which is why Kartik's mistake survived for months. But it overrides whatever the caller wanted, it blocks `count`, `for_each` and `depends_on` on that module, and it makes removing the module block hard later. Keep provider configuration in the root.

---

## 6. Many Copies With for_each, and Their Addresses

Since Terraform 0.13, a module block accepts `count` and `for_each`, just like a resource. One block can then create many copies of the child, each with its own inputs.

```hcl
locals {
  queues = {
    orders   = { timeout = 60 }
    invoices = { timeout = 30 }
    tracking = { timeout = 20 }
  }
}

module "queue" {
  source   = "./modules/queue"
  for_each = local.queues

  name                       = "${each.key}-prod"
  visibility_timeout_seconds = each.value.timeout
}

module "queue_dr" {
  source   = "./modules/queue"
  for_each = local.queues
  providers = {
    aws = aws.hyderabad
  }

  name                       = "${each.key}-dr"
  visibility_timeout_seconds = each.value.timeout
}

output "orders_queue_url" {
  value = module.queue["orders"].queue_url
}
```

*Three queues shown for space. Kartik's real map had 14 entries.*

![How for_each expands a child module, top to bottom. local.queues holds orders, invoices and tracking. It feeds module queue with for_each = local.queues, highlighted. That creates three instances side by side: module.queue orders with timeout 60, module.queue invoices with timeout 30, and module.queue tracking with timeout 20. All three lead to a black box: each instance is a queue plus its DLQ.](../images/terraform-child-module/1796031013328-289054904.png)

*One module block, one instance per map key, each with its own queue and dead letter queue.*

Each copy gets an address with its key in square brackets. After apply, the state looks like this for the three queue example; the DR copies appear the same way under `module.queue_dr`.

```bash
terraform state list
```

```plaintext
module.queue["invoices"].aws_sqs_queue.dlq
module.queue["invoices"].aws_sqs_queue.this
module.queue["orders"].aws_sqs_queue.dlq
module.queue["orders"].aws_sqs_queue.this
module.queue["tracking"].aws_sqs_queue.dlq
module.queue["tracking"].aws_sqs_queue.this
module.queue_dr["invoices"].aws_sqs_queue.dlq
module.queue_dr["invoices"].aws_sqs_queue.this
...
```

Children can call children of their own. A queue module called from a `platform` module would appear as `module.platform.module.queue["orders"].aws_sqs_queue.this`. Every level adds a segment, so keep nesting to one or two levels; deep addresses are painful to read during an incident.

---

## 7. Kartik's DR Fix, Step by Step

This is what Terraform printed when Kartik first added `for_each` while the module still had its own provider block. The output is from Terraform 1.x on a laptop, trimmed to the important part.

```plaintext
Error: Module is incompatible with count, for_each, and depends_on

  on main.tf line 37, in module "queue_dr":
  37:   for_each = local.queues

The module at module.queue_dr is a legacy module which contains its own local
provider configurations, and so calls to it may not use the count, for_each,
or depends_on arguments.
```

1. **Remove the provider block** from `modules/queue` and keep only `required_providers` in `versions.tf`.
2. **Add the alias** `aws.hyderabad` in the root and pass it with `providers` to the DR call.
3. **Replace 14 module blocks with one** using `for_each` over a map of queue settings.
4. **Add moved blocks** so the existing Mumbai queues keep their place in state under the new keys.
5. **Plan and check regions:** the prod queues must show moves only, and the DR queues must show creates with Hyderabad URLs.
6. **Remove the stray copies:** the 14 misplaced "-dr" queues in Mumbai were deleted after the new ones were confirmed.

```hcl
moved {
  from = module.orders_queue
  to   = module.queue["orders"]
}
```

*A moved block can move a whole module instance. One per old module block.*

The next drill went differently. The plan listed 28 new resources, 14 queues and 14 dead letter queues, each with an `sqs.ap-south-2.amazonaws.com` URL. Failover took under five minutes, and the module had become shorter, not longer.

> 💡 **The principle behind the fix**
> 
> A child module should describe what to build. The caller decides where, with which account and how many times. Once Kartik moved the provider decision up to the root, the same child module served Mumbai and Hyderabad without a single change.

---

## 8. Common Myths

**✅ Pros**

- Reality: a child can only see values passed in as arguments.
- Reality: children should declare required_providers and leave configuration to the caller.
- Reality: a child's resources live in the root's state with a module. prefix.
- Reality: module blocks support count and for_each when the child has no provider blocks.

**❌ Cons**

- Myth: a child module can read the caller's variables and locals directly.
- Myth: every child module should configure its own provider and region.
- Myth: each child module keeps its own state file.
- Myth: you need one module block per copy of a module.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Provider block inside the child | Caller's region is ignored and for_each is refused | Declare required_providers only; configure in the root |
| Referencing a child's resource from the root | Plan fails with an unsupported attribute error | Expose an output and read module.NAME.OUTPUT |
| Too many inputs with no defaults | Every caller must pass 20 values | Give safe defaults and keep required inputs few |
| Using count with a list of names | Removing one name shifts and recreates the rest | Use for_each with a map so keys stay stable |
| Nesting modules four levels deep | Addresses and outputs become hard to trace | Keep nesting to one or two levels |

---

## 10. Interview Questions on This Topic

Child module questions test whether you understand boundaries, providers and scaling a module out.

| Question | What a strong answer includes |
|---|---|
| What is a child module? | Any module called by another through a module block |
| How does data move in and out? | Arguments set its variables; the caller reads its outputs |
| How does a child get its provider? | Inherits the default, or receives one through providers |
| Why avoid provider blocks in a child? | Override the caller and block count, for_each and depends_on |
| How do you create many copies? | for_each on the module block, addressed as module.NAME[key] |

#### A weak answer and a strong one

> A child module is a module inside another module. You use it to reuse code.

> A child module is any module another module calls with a module block. It is sealed: it gets values only through variables, returns them only through outputs and lives in the caller's state under a module. prefix. It should declare required_providers but not configure providers, so the caller can pass aws.hyderabad for a DR region and use for_each. I fixed exactly that once, when a provider block inside our queue module put all DR queues in the wrong region.

The strong answer covers the boundary, state, providers and for_each, then proves it with a real failure. That shows the candidate has run modules in production, not just read about them.

---

## 11. Try This Today

Practise with the free `local` and `random` providers, so nothing touches a cloud account. It takes about 20 minutes.

- **Write the child:** create `modules/badge` with a required variable `team`, a `random_pet` resource and a `local_file` that writes the team name and pet name, plus an output `file_path`.
- **Call it with for_each:** in the root, call it once with `for_each = toset(["payments", "search", "mobile"])` and `team = each.key`.
- **Read the addresses:** run `terraform init`, `terraform apply` and `terraform state list`, and find `module.badge["search"]`.
- **Test the boundary:** try reading `module.badge["search"].random_pet.this` in a root output and read the error, then switch to the output.
- **Break providers on purpose:** add a block `provider "aws" { region = "ap-south-1" }` inside the child, then run `terraform init` and `terraform validate`. No AWS account is needed to see the for_each error for yourself.

---

## 12. Key Takeaways

- A child module is any module called by another module through a module block.
- Values go in only through variables and come out only through outputs; the child cannot see the caller.
- Children declare required_providers and get provider configuration from the caller, by inheritance or the providers argument.
- for_each on a module block creates one instance per key, addressed as module.NAME["key"].
- A provider block inside a child overrides the caller and blocks count, for_each and depends_on.
- Next up is **Module Structure**, which shows how to lay out the files and folders of a module so other people can use it with confidence.
