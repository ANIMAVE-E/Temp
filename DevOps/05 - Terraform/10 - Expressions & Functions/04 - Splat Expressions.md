# Splat Expressions

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-splat-expressions

Kartik was one of two SREs at a fantasy sports startup in Mumbai. On match days the contest API ran on a fleet of EC2 instances created with one `aws_instance` block and `count = 6`. Prometheus found those servers through a JSON file generated from a Terraform output. Someone had written that output by hand a year earlier: six lines, from `aws_instance.api[0].private_ip` to `aws_instance.api[5].private_ip`.

For the India vs Australia final, product expected three times the usual traffic, so Kartik changed the count to 12 the evening before. The apply went through cleanly. At 9:40 PM, during the second innings, about 40,000 users tried to join last minute contests and a slice of them got timeouts. The dashboards looked calm. Six servers at 55% CPU, all green. The other six, the new ones, were at 98% CPU, and nobody could see them because Prometheus had never been told they existed. It took 25 minutes of SSH and `top` to work out why.

The output needed one character pattern instead of six hard coded lines. This lesson is about that pattern, the splat expression, and the places where it quietly stops working.

![Map of this topic. At the top is Splat Expressions, in black. Below it are six parts in a dashed box: what  *  does, one attribute from each item. Single values, optional blocks and one(). Splat on count, IDs, IPs and subnet lists. Where it stops, maps and for_each. Nested attributes, lists of lists and flatten. And interview questions, what they really ask.](../images/terraform-splat-expressions/1796031279635-764784799.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Splat Expression Actually Is

> 💡 **In one line**
> 
> A splat expression, written `[*]`, takes a list, set or tuple and returns a new list holding the same attribute or path from every element, so `aws_instance.api[*].private_ip` means "the private IP of every instance".

Splat is a shortcut. Anything you write with `[*]` can also be written as a `for` expression, which you met in the previous lesson. These two lines produce exactly the same list:

```hcl
aws_instance.api[*].private_ip
[for inst in aws_instance.api : inst.private_ip]
```

Splat wins on readability when all you need is one attribute from every item. As soon as you want to filter, rename or build a map, the `for` expression is the right tool.

---

## 2. Splat, for and Explicit Indexes Compared

| Way of writing it | Example | Grows with count? | Best for |
|---|---|---|---|
| Explicit indexes | [api[0].id, api[1].id] | No, breaks on every resize | Almost never |
| Splat | aws_instance.api[*].id | Yes | One attribute from every item of a list |
| for expression | [for i in aws_instance.api : i.id] | Yes | Filtering, renaming, building maps |
| values() plus splat | values(aws_security_group.svc)[*].id | Yes | Resources created with for_each |
| one() plus splat | one(aws_eip.bastion[*].public_ip) | Handles 0 or 1 | Resources switched on or off with count |

Kartik's original output sat in the first row. It looked harmless because it was correct on the day it was written. It went wrong silently the first time somebody changed the count.

---

## 3. Splat on count Resources

When a resource has `count`, Terraform treats it as a list of instances. Reading an attribute directly from the block name fails, and the error is worth recognising.

```hcl
output "api_ips" {
  value = terraform_data.api.input
}
```

*A counted resource read without an index. Terraform 1.x rejects it during validate.*

```plaintext
Error: Missing resource instance key

  on main.tf line 7, in output "api_ips":
   7:   value = terraform_data.api.input

Because terraform_data.api has "count" set, its attributes must be accessed
on specific instances.

For example, to correlate with indices of a referring resource, use:
    terraform_data.api[count.index]
```

Pick one instance with `[0]`, or every instance with `[*]`. Here is the pattern Kartik ended up with. The file passes `terraform validate` with the AWS provider 6.x.

```hcl
resource "aws_subnet" "private" {
  count      = length(var.private_cidrs)
  vpc_id     = var.vpc_id
  cidr_block = var.private_cidrs[count.index]
}

resource "aws_db_subnet_group" "main" {
  name       = "contest-db"
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_instance" "api" {
  count         = var.api_count
  ami           = var.ami_id
  instance_type = "c6i.xlarge"
  subnet_id     = aws_subnet.private[count.index % length(aws_subnet.private)].id

  tags = {
    Name = "contest-api-${count.index + 1}"
  }
}

output "api_private_ips" {
  value = aws_instance.api[*].private_ip
}

output "prometheus_targets" {
  value = jsonencode([{
    targets = formatlist("%s:9100", aws_instance.api[*].private_ip)
    labels  = { job = "contest-api" }
  }])
}
```

*Subnet IDs flow into the DB subnet group, and private IPs flow into a Prometheus file_sd target list, both through splat.*

- **subnet_ids:** the DB subnet group wants a set of IDs. `aws_subnet.private[*].id` gives all three, and a fourth subnet later is picked up automatically.
- **formatlist():** applies a format string to every element, turning each IP into `IP:9100`, the default port of the Prometheus node exporter.
- **jsonencode():** writes the exact JSON shape that Prometheus `file_sd_configs` reads.

With two instances, the console shows the shape that ends up in the file. These outputs come from `terraform console` on a test variable with the same structure; your IPs will differ.

```plaintext
tolist([
  "10.0.1.11:9100",
  "10.0.2.12:9100",
])
"[{\"labels\":{\"job\":\"contest-api\"},\"targets\":[\"10.0.1.11:9100\",\"10.0.2.12:9100\"]}]"
```

![Kartik's pipeline in two rows. First row, left to right: count = 12 on one aws_instance block. That gives api 0  to api 11 , 12 instances in state. Then api * .private_ip, shown in yellow, collects all 12 addresses. Second row, left to right: formatlist() adds :9100 to each address. The output prometheus_targets holds the JSON. Finally Prometheus, shown in black, scrapes all 12 servers.](../images/terraform-splat-expressions/1796031281915-890190999.png)

*One splat keeps monitoring in step with the fleet, whatever the count is.*

---

## 4. Nested Attributes and flatten

Splat can go more than one level deep. Each `[*]` produces one level of list, so two of them give a list of lists. Take a variable of servers where each has a list of network interfaces:

```hcl
variable "servers" {
  type = list(object({
    name       = string
    private_ip = string
    interfaces = list(object({
      name = string
    }))
  }))
}
```

```bash
terraform console
> var.servers[*].interfaces[0].name
> var.servers[*].interfaces[*].name
> flatten(var.servers[*].interfaces[*].name)
```

```plaintext
tolist([
  "eth0",
  "ens5",
])
tolist([
  tolist([
    "eth0",
    "eth1",
  ]),
  tolist([
    "ens5",
  ]),
])
[
  "eth0",
  "eth1",
  "ens5",
]
```

The first line takes the first interface of every server. The second keeps the nesting. Wrapping it in `flatten()` gives one simple list, which is usually what an argument like `security_groups` or `subnet_ids` wants.

---

## 5. The Single Value Trick: Optional Blocks and one()

Splat has a lesser known rule. If the value before `[*]` is not a list, set or tuple, Terraform wraps it in a one element list. If the value is `null`, the result is an empty list. That rule makes two everyday patterns possible.

![How Terraform evaluates a splat, from top to bottom. The value before  * , for example aws_instance.api, shown in black. Terraform checks what kind of value it is during the plan, shown in yellow. For a list, set or tuple, every element gets .private_ip applied. For null, the result is an empty list with zero elements, shown in grey. For any single value, it is wrapped in a list and then the attribute is applied. The list and single value paths end in a result list in the same order as the input, shown in black.](../images/terraform-splat-expressions/1796031280874-461973782.png)

*Lists are walked, single values are wrapped and null becomes an empty list.*

#### Optional nested blocks

```hcl
variable "root_volume" {
  type = object({
    size = number
  })
  default = null
}

resource "aws_instance" "api" {
  count         = var.api_count
  ami           = var.ami_id
  instance_type = "c6i.xlarge"

  dynamic "root_block_device" {
    for_each = var.root_volume[*]
    content {
      volume_size = root_block_device.value.size
      volume_type = "gp3"
    }
  }
}
```

*When root_volume is null, the splat gives an empty list and no block is written. When it is set, exactly one block appears.*

#### Resources switched on or off

```hcl
resource "aws_eip" "bastion" {
  count  = var.enable_bastion ? 1 : 0
  domain = "vpc"
}

output "bastion_ip" {
  value = one(aws_eip.bastion[*].public_ip)
}
```

*one() returns the single element, or null when the list is empty, so the output never fails on index [0].*

> **Note**
> 
> Writing `aws_eip.bastion[0].public_ip` here works only while the bastion exists. The day someone sets `enable_bastion = false`, the plan fails with an invalid index error. `one()` with splat handles both cases.

---

## 6. Where Splat Stops: Maps and for_each

Splat only walks lists, sets and tuples. A map or object counts as a single value, so it gets wrapped instead of walked. A resource created with `for_each` is a map of instances, which makes this the most common splat mistake in real code.

```bash
terraform console
> local.by_name[*].private_ip
```

```plaintext
Error: Unsupported attribute

  on <console-input> line 1:
  (source code not available)

This object does not have an attribute named "private_ip".
```

Terraform wrapped the whole map in a list and then looked for `private_ip` on the map itself. The fix is to turn the map into a list first with `values()`, or to use a `for` expression.

```hcl
resource "aws_security_group" "svc" {
  for_each = toset(["api", "worker"])
  name     = "contest-${each.key}"
  vpc_id   = var.vpc_id
}

output "sg_ids" {
  value = values(aws_security_group.svc)[*].id
}
```

---

## 7. The Legacy .* Splat

Older code and many blog posts use `aws_instance.api.*.id` with a dot instead of square brackets. This is the legacy attribute only splat from the Terraform 0.11 days. It still parses, but it behaves differently when an index follows it: the legacy form applies only the attributes to each element and applies the index to the whole result.

```bash
terraform console
> var.servers[*].interfaces[0].name
> var.servers.*.interfaces[0].name
```

```plaintext
tolist([
  "eth0",
  "ens5",
])

Error: Unsupported attribute

  on <console-input> line 1:
  (source code not available)

Can't access attributes on a list of objects. Did you mean to access
attribute "name" for a specific element of the list, or across all elements
of the list?
```

The full splat took the first interface of every server. The legacy splat built a list of interface lists, took item `[0]` of that, and then failed. Use `[*]` in all new code, and convert `.*` when you touch an old file.

---

## 8. Kartik's Fix, Done Properly

1. **Find every hard coded index:** `grep -rnE '\[[0-9]+\]\.' *.tf` listed nine places that read a counted resource by position.
2. **Replace lists with splat:** the six line output became `aws_instance.api[*].private_ip`.
3. **Generate the Prometheus file:** `formatlist()` and `jsonencode()` wrote the exact `file_sd` JSON.
4. **Fix the optional pieces:** the bastion output moved to `one()` so turning it off stopped breaking plans.
5. **Check before the next match:** `terraform output -json api_private_ips` showed 12 addresses, and the Prometheus targets page showed 12 healthy targets.

> 💡 **What changed**
> 
> The fleet size and the monitoring list now come from the same place. When the count goes from 12 to 20 for the next final, the output, the target file and the dashboards follow without anyone editing a list.

Three weeks later, for a T20 league opener, Kartik scaled to 16 servers. Every new instance appeared on the Grafana dashboard within one scrape interval, and the match night ran without a single page.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: splat is exactly equal to a for expression that picks one attribute.
- Reality: splat on a for_each resource fails; use values() first.
- Reality: null before [*] gives an empty list, which is perfect for optional blocks.
- Reality: .* is legacy and treats a following index differently.

**❌ Cons**

- Myth: splat is a special feature that only works on resources.
- Myth: [*] works the same on count and for_each resources.
- Myth: splat on a null value always crashes the plan.
- Myth: .* and [*] are just two spellings of the same thing.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hard coding [0] to [5] in outputs | New instances are missed after a resize | Use resource[*].attribute |
| Splat on a for_each resource | This object does not have an attribute error | values(resource)[*].attribute |
| Using [0] on a resource with count 0 or 1 | Invalid index when it is switched off | one(resource[*].attribute) |
| Forgetting the extra level with [*][*] | An argument gets a list of lists | Wrap it in flatten() |
| Keeping legacy .* in new code | Indexes after it apply to the wrong level | Use [*] everywhere |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does [*] do? | Returns a list of one attribute or path from every element of a list, set or tuple |
| Splat vs for expression? | Same result for one attribute; for is needed to filter, rename or build maps |
| Why does splat fail on for_each resources? | They are maps; splat wraps a map as one value; use values() |
| What happens with null before [*]? | Empty list, used for optional dynamic blocks |
| How do you read an optional resource? | one(resource[*].attr) returns the value or null |
| [*] vs .*? | .* is the legacy attribute only splat; an index after it applies to the whole result |

#### A weak answer and a strong one

> Splat gives you all the values of a resource. You write star and Terraform returns everything.

> A splat like aws_instance.api[*].private_ip returns a list of that attribute from every instance, the same as a one line for expression. It works on lists, sets and tuples, so for a for_each resource I use values() first. A null value becomes an empty list, which I use for optional dynamic blocks, and one() with splat handles resources that are switched off. I once fixed a monitoring gap where an output listed six instances by index after we scaled to twelve.

The strong answer explains the mechanism, names the limit with `for_each`, shows two practical tricks and ends with a real incident.

---

## 11. Try This Today

This needs no cloud account. It uses the built in `terraform_data` resource and takes about 15 minutes.

- **Set up:** create a `terraform_data` resource with `count = 3` and `input = "10.0.1.${count.index + 11}"`, then run `terraform init`.
- **Break it:** add an output that reads `terraform_data.api.input` and run `terraform validate` to see the Missing resource instance key error.
- **Fix it:** change the output to `terraform_data.api[*].input`, then wrap it in `formatlist("%s:9100", ...)`.
- **Explore:** in `terraform console`, try splat on a null variable, on a string and on a map, and explain each result.

---

## 12. Key Takeaways

- `[*]` returns one attribute or path from every element of a list, set or tuple, in the same order.
- It is a shortcut for a simple for expression; use for when you need to filter or build a map.
- A single value gets wrapped in a list and null becomes an empty list, which powers optional blocks and one().
- Resources created with for_each are maps, so use values() before the splat.
- Prefer [*] over the legacy .* form, and never hard code instance indexes in outputs.
- Next up is **Loops**, which puts count, for_each, for expressions and dynamic blocks side by side so you know which one to reach for.
