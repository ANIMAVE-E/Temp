# Dynamic Blocks

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-dynamic-blocks

Samar was the only platform engineer at a quick commerce startup in Hyderabad that handled about 60,000 orders a day. The orders service had three Terraform folders, one each for dev, staging and prod, and each folder had an `aws_security_group` with nine `ingress` blocks written out by hand. That was 27 nearly identical blocks across three files, about 190 lines of HCL that nobody enjoyed reading.

One Friday the team added Prometheus monitoring, so port 9100 had to be opened in all three environments. Samar copied an existing block, pasted it three times and changed the port. In prod the block that got copied was the HTTPS one, so the new rule went in with `0.0.0.0/0` as its source. The pull request diff was 40 lines, the reviewer skimmed it in two minutes, and the node exporter sat open to the whole internet for four days until the weekly security scan flagged it.

Nothing was stolen, but the post incident review asked a fair question: why does adding one port mean editing three resource bodies by hand? The answer Samar found was a Terraform feature called a **dynamic block**, and this lesson walks through it the way it is used in real teams.

![Map of this topic. A black header node, Dynamic Blocks, points to six parts in a dashed box. The core idea, blocks made from data. Iterators and maps, key, value and optional blocks. Copy paste problem, 27 hand written rules. When not to use, rule resources instead. Anatomy, label, for_each and content. And interview questions, what they really ask.](../images/terraform-dynamic-blocks/1796030198889-753821784.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Dynamic Block Is

> 💡 **In one line**
> 
> A dynamic block is an HCL construct that generates repeated nested blocks inside a resource, data source, provider or provisioner by looping over a list, set or map, so the number and contents of those blocks come from data instead of being typed out by hand.

Many Terraform resources have **nested blocks**: `ingress` and `egress` in a security group, `tag` in an autoscaling group, `setting` in an Elastic Beanstalk environment, `vpc_config` in a Lambda function. A nested block is not an argument, so you cannot write `ingress = var.rules`. You have to write the block once per item.

A dynamic block solves exactly that. You write the block shape once, point it at a collection, and Terraform produces one real nested block per element when it builds the plan. 

> A resource level for_each makes many resources. A dynamic block makes many blocks inside one resource.

---

## 2. The Copy Paste Problem

Here is a trimmed version of what Samar's prod file looked like. Three of the nine blocks are enough to see the pattern.

```hcl
resource "aws_security_group" "app" {
  name   = "orders-app-prod"
  vpc_id = "vpc-0f3a9c21d4e5b6a78"

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "App from ALB subnets"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["10.20.0.0/22"]
  }

  ingress {
    description = "Node exporter"
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

*Every block has the same five lines. Only the description, port and source change, which is why a wrong copy is so easy to miss.*

The real issue is not the line count. It is that the *data* (which ports, from where) is mixed into the *structure* (how a rule is written). When data and structure live together, every change touches structure, reviewers read structure, and the one value that matters hides in the noise.

---

## 3. Anatomy of a dynamic Block

![How a dynamic block is built, from top to bottom. A black node, dynamic ingress, where the label is the nested block type. It points to for_each, the list, set or map to loop over, in yellow. Then the iterator, which exposes ingress.key and ingress.value. Then the content block in yellow, the body of one generated block. At the bottom is the result, one ingress block per element.](../images/terraform-dynamic-blocks/1796030201622-799693240.png)

*Four parts, always in the same order: label, for_each, iterator and content.*

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules
  content {
    description = ingress.value.description
    from_port   = ingress.value.port
    to_port     = ingress.value.port
    protocol    = "tcp"
    cidr_blocks = ingress.value.cidr_blocks
  }
}
```

*The general shape. This replaces every hand written ingress block in the resource.*

- **The label:** `"ingress"` must be the exact name of a nested block type the resource supports. A typo here is an error, not a silent no op.
- **for_each:** any list, set, map or object collection. Each element produces one block. An empty collection produces zero blocks.
- **The iterator:** a temporary variable named after the label by default, so `ingress.key` and `ingress.value`. For a list the key is the index (0, 1, 2); for a map it is the map key.
- **content:** the body of each generated block. Only arguments and nested blocks of that block type go here. You can even put another `dynamic` block inside it.

> **Note**
> 
> The word `content` is fixed. A beginner often writes `ingress { ... }` inside the dynamic block and gets an "Unsupported block type" error, because Terraform expects exactly one `content` block.

---

## 4. A Real Security Group, Step by Step

#### Step 1: Move the data into a typed variable

```hcl
variable "ingress_rules" {
  description = "Inbound rules for the orders app security group"
  type = list(object({
    description = string
    port        = number
    cidr_blocks = list(string)
  }))

  validation {
    condition = alltrue([
      for r in var.ingress_rules : r.port == 443 || !contains(r.cidr_blocks, "0.0.0.0/0")
    ])
    error_message = "Only port 443 may be open to 0.0.0.0/0."
  }
}
```

*variables.tf. The object type rejects a missing or misspelled field, and the validation rule encodes the lesson from Samar's incident.*

#### Step 2: Write the resource once

```hcl
resource "aws_security_group" "app" {
  name        = "orders-app-${var.env}"
  description = "Orders app servers"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp"
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Env = var.env
  }
}
```

*main.tf, shared by all three environments. The egress block stays static because there is only one of it.*

#### Step 3: Keep only data in each environment file

```hcl
env    = "prod"
vpc_id = "vpc-0f3a9c21d4e5b6a78"

ingress_rules = [
  { description = "HTTPS from internet", port = 443, cidr_blocks = ["0.0.0.0/0"] },
  { description = "App from ALB subnets", port = 8080, cidr_blocks = ["10.20.0.0/22"] },
  { description = "Redis from app subnets", port = 6379, cidr_blocks = ["10.20.8.0/22"] },
  { description = "Node exporter", port = 9100, cidr_blocks = ["10.20.0.0/16"] },
]
```

*prod.tfvars. Adding a port is now one line, and a reviewer sees the port and the source side by side.*

#### Step 4: Plan and read the diff

```bash
terraform plan -var-file=prod.tfvars
```

*Run from the stack folder after terraform init.*

Suppose the group already had the first three rules and you just added the node exporter line. The plan shows one in place update with exactly one new element. Output trimmed from a plan against an existing prod group; your IDs will differ.

```plaintext
  # aws_security_group.app will be updated in-place
  ~ resource "aws_security_group" "app" {
        id                     = "sg-0a1b2c3d4e5f67890"
      ~ ingress                = [
          + {
              + cidr_blocks      = [
                  + "10.20.0.0/16",
                ]
              + description      = "Node exporter"
              + from_port        = 9100
              + ipv6_cidr_blocks = []
              + prefix_list_ids  = []
              + protocol         = "tcp"
              + security_groups  = []
              + self             = false
              + to_port          = 9100
            },
            # (3 unchanged elements hidden)
        ]
        name                   = "orders-app-prod"
        tags                   = {
            "Env" = "prod"
        }
        # (9 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

And if someone repeats Samar's Friday mistake by setting the node exporter source to `0.0.0.0/0`, the plan stops before any API call. This is the real output from Terraform 1.x for that tfvars file.

```plaintext
Error: Invalid value for variable

  on prod.tfvars line 1:
   1: ingress_rules = [
    ├────────────────
    │ var.ingress_rules is list of object with 4 elements

Only port 443 may be open to 0.0.0.0/0.

This was checked by the validation rule at variables.tf:9,3-13.
```

---

## 5. Iterators, Maps and Optional Blocks

#### Renaming the iterator and looping over a map

Autoscaling groups take tags as repeated `tag` blocks, each with a `propagate_at_launch` flag. A map of tags is a natural source. The `iterator` argument renames the loop variable, which helps when the label is long or when you nest dynamic blocks.

```hcl
variable "extra_tags" {
  type = map(string)
  default = {
    Team       = "orders"
    CostCentre = "cc-114"
  }
}

resource "aws_autoscaling_group" "orders" {
  name                = "orders-${var.env}"
  min_size            = 2
  max_size            = 6
  vpc_zone_identifier = ["subnet-0aa11bb22cc33dd44"]

  launch_template {
    id      = "lt-0123456789abcdef0"
    version = "$Latest"
  }

  dynamic "tag" {
    for_each = var.extra_tags
    iterator = t
    content {
      key                 = t.key
      value               = t.value
      propagate_at_launch = true
    }
  }
}
```

*With a map, t.key is the tag name and t.value is the tag value.*

#### Making a block optional

Sometimes you want zero or one copy of a block. A Lambda function should get a `vpc_config` block only when subnets are given. The trick is a conditional that returns a one element list or an empty list.

```hcl
variable "subnet_ids" {
  type    = list(string)
  default = []
}

resource "aws_lambda_function" "invoice" {
  function_name = "invoice-${var.env}"
  role          = "arn:aws:iam::111122223333:role/invoice-lambda"
  runtime       = "python3.13"
  handler       = "app.handler"
  filename      = "invoice.zip"

  dynamic "vpc_config" {
    for_each = length(var.subnet_ids) > 0 ? [1] : []
    content {
      subnet_ids         = var.subnet_ids
      security_group_ids = [aws_security_group.app.id]
    }
  }
}
```

*The value 1 is never used. Only the length of the list matters: one element means one block, an empty list means none.*

> 💡 **Why the [1] trick works**
> 
> for_each only cares how many elements it gets. A list with one element produces one block and an empty list produces none, so a simple condition turns any nested block on or off per environment without duplicating the resource.

---

## 6. How Terraform Expands It, and Where It Stops

Dynamic blocks are expanded when Terraform evaluates your configuration for a plan. By the time the provider sees the resource, there is no such thing as a dynamic block, just ordinary nested blocks.

![Flow in two rows. Top row, left to right: prod.tfvars holds 4 rule objects, then validation in yellow blocks risky rules, then expansion in yellow turns the dynamic block into 4 real blocks. Bottom row: terraform plan shows one new rule, then terraform apply makes the AWS API call, then a black node, the security group matches the data.](../images/terraform-dynamic-blocks/1796030202979-953522559.png)

*The data file is the only thing a person edits. Everything after it is mechanical.*

A few hard limits are worth knowing:

- Dynamic blocks only generate **nested blocks**. They cannot generate top level resources, and they cannot generate meta argument blocks such as `lifecycle` or `provisioner`.
- Inside `content` you refer to the iterator, not to `each`. `each.key` belongs to resource level for_each, and mixing them up is a common error.
- Nested blocks backed by a set, like security group ingress, have no stable order. Reordering your list does not cause a diff, but changing one field replaces that element in the plan.
- Overusing dynamic blocks makes a module hard to read. HashiCorp's own guidance is to write nested blocks literally where you can and use dynamic blocks mainly inside reusable modules.

---

## 7. Dynamic Blocks Compared With Other Options

| Approach | What it creates | Good for | Watch out for |
|---|---|---|---|
| Static nested blocks | Fixed blocks typed by hand | One or two blocks that never change | Copy paste errors as the count grows |
| Dynamic block | Many nested blocks in one resource | Variable counts inside reusable modules | Readability when nested two levels deep |
| Resource for_each | Many separate resources | Buckets, users, DNS records | Needs keys known at plan time |
| Separate rule resources | aws_vpc_security_group_ingress_rule per rule | Rules owned by different teams or stacks | Never mix with inline ingress on the same group |
| Conditional [1] or [] | Zero or one nested block | Optional settings like vpc_config | Forgetting the empty list case |

For AWS security groups specifically, the AWS provider documentation now recommends the standalone `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule` resources, driven by resource level for_each, because each rule gets its own ID and tags. Inline dynamic blocks remain common in existing code, and the pattern applies to many resources that have no standalone rule resource. Pick one style per security group and never mix inline rules with standalone rule resources, or the two will fight on every apply.

---

## 8. Samar's Rollout, Done Properly

1. **Freeze the current state:** run `terraform plan` in each environment and confirm it shows no changes before touching anything.
2. **Extract the data:** copy every ingress rule into an `ingress_rules` list in that environment's tfvars file.
3. **Replace the blocks:** swap the nine static ingress blocks for one dynamic block in a shared module.
4. **Prove nothing moved:** run plan again. It must say *No changes. Your infrastructure matches the configuration.* If it shows changes, a value was copied wrongly.
5. **Add guard rails:** add the validation rule so only 443 can face the internet.
6. **Make the real change:** add the node exporter line with the VPC CIDR and review a plan that shows exactly one new element.

```plaintext
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

The refactor took one afternoon. The three environment folders shrank from about 190 lines of security group code to one 30 line module and three short tfvars files. A month later, when the team needed port 9090 for a Grafana Agent, the pull request was a single line per environment and took the reviewer less than a minute, with the validation rule standing guard.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: dynamic blocks generate nested blocks only; whole resources come from resource level for_each or count.
- Reality: an empty collection quietly produces zero blocks, so a bad variable can remove every rule.
- Reality: dynamic blocks are best inside reusable modules, and literal blocks are clearer for fixed settings.
- Reality: the provider only ever sees ordinary nested blocks after expansion.

**❌ Cons**

- Myth: a dynamic block can create many resources.
- Myth: if the list is wrong, Terraform will throw an error.
- Myth: every nested block should be dynamic to keep code DRY.
- Myth: providers need special support for dynamic blocks.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing ingress { } inside the dynamic block | Unsupported block type error | Use exactly one content { } block |
| Using each.value inside content | Plan fails, or reads the resource level each by mistake | Use the iterator: ingress.value or your iterator name |
| Loose type like list(any) | Typos in field names pass until plan or apply | Use list(object({ ... })) with clear fields |
| Empty list from a wrong tfvars file | Plan removes every existing rule | Read the plan, add a length validation if rules are required |
| Mixing inline rules with standalone rule resources | Rules flip on every apply | Choose one style per security group |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a dynamic block? | Generates repeated nested blocks from a collection; label, for_each, iterator, content |
| Dynamic block vs resource for_each? | Blocks inside one resource versus many separate resources |
| How do you make a nested block optional? | for_each = condition ? [1] : [] and why only the length matters |
| What does the iterator argument do? | Renames the loop variable; key is index for lists and map key for maps |
| When would you avoid dynamic blocks? | Fixed blocks, readability, standalone rule resources for security groups |

#### A weak answer and a strong one

> A dynamic block is used to loop in Terraform so we do not repeat code.

> A dynamic block generates repeated nested blocks, like ingress rules, inside one resource. You give it the block type as a label, a for_each collection, and a content body that reads ingress.value. It is different from resource for_each, which creates whole resources. I used one to move 27 hand written rules into tfvars files with a validation rule that blocks 0.0.0.0/0 except on 443, and for new security groups I prefer the standalone rule resources.

The second answer names every part, draws the line against resource for_each and shows judgement about when not to use the feature.

---

## 11. Try This Today

Security groups are free on AWS, so this costs nothing on a free tier account. Budget about 20 minutes.

- **Set up:** create a folder with the variables.tf and main.tf from section 4, set `region = "ap-south-1"` in the provider block, and use your default VPC ID for `vpc_id`.
- **Write data:** create `dev.tfvars` with two rules, ports 443 and 8080, then run `terraform init` and `terraform apply -var-file=dev.tfvars`.
- **Change data:** add a third rule for port 9100 from `10.0.0.0/16` and run plan. Confirm it shows one new element and 1 to change.
- **Break it:** set the 9100 source to `0.0.0.0/0` and watch the validation error stop the plan.
- **Clean up:** run `terraform destroy -var-file=dev.tfvars` when you are done.

---

## 12. Key Takeaways

- A dynamic block generates repeated nested blocks inside one resource from a list, set or map.
- Every dynamic block has a label, a for_each, an iterator and exactly one content block.
- Use `condition ? [1] : []` to make a nested block optional.
- Keep data in typed variables with validation, so reviewers read values, not structure.
- Do not overuse them, and for AWS security groups prefer standalone rule resources in new code.
- Next up is **Functions**, which covers the built in functions like lookup, merge, cidrsubnet and templatefile that make expressions like these powerful.
