# Loops

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-loops

Charvi joined a payments fintech in Chennai as its second DevOps engineer. The Terraform repo for the main AWS account had one `main.tf` of about 1,900 lines. Eight ECR repositories, one per microservice, were eight copied blocks. A security group had 22 hand written `ingress` blocks. Three EC2 batch workers were three more copies. The company had a SOC 2 audit in six weeks, and the auditors wanted to see that infrastructure changes were small, reviewed and predictable.

A junior engineer, keen to help, rewrote the ECR repositories with `count` over a list of service names. It looked tidy. Two weeks later the `kyc` service was merged into `accounts`, and the name was removed from the middle of the list. The pull request was a one line change. The plan said `5 to add, 0 to change, 6 to destroy`. Five repositories that had nothing to do with KYC were about to be deleted and recreated, and `force_delete` was on, so roughly 1,400 container images would have gone with them. Charvi caught it in review at 6:30 PM, ten minutes before the junior planned to apply.

Nobody had done anything silly. They had just picked the wrong loop. Terraform has four ways to repeat things, and each one fits a different shape of problem. This lesson puts them side by side.

![Map of this topic. At the top is Loops, in black. Below it are six parts in a dashed box: four loop tools, with no while and no for statement. Picking the right one, a three question check. count and for_each, copies of resources. Plan time rules, values known before apply. for and dynamic, values and nested blocks. And interview questions, what they really ask.](../images/terraform-loops/1796031493874-360095568.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Loops Mean in Terraform

> 💡 **In one line**
> 
> Terraform has no `while` or `for` statement; it repeats things declaratively with four tools: `count` and `for_each` to create many copies of a resource or module, `for` expressions to build lists and maps, and `dynamic` blocks to repeat nested blocks inside one resource.

In Python or Bash, a loop runs steps one after another. Terraform does not run steps. You describe the end result, and Terraform works out the order. So a "loop" in Terraform is really a way to say "there should be N of these" or "this value should be built from that collection". Terraform expands it during the plan, and the result is a fixed set of instances with fixed addresses.

That last part is what makes the choice important. The way a loop tracks each copy decides what happens when the list changes later. Get it right and adding or removing one item touches only that item. Get it wrong and one line can replace half your infrastructure, like Charvi's repositories.

---

## 2. The Four Loop Tools at a Glance

| Tool | Where it goes | What it repeats | Each copy tracked by | Example address |
|---|---|---|---|---|
| count | resource or module block | Whole resources or modules | Position, a number | aws_instance.worker[2] |
| for_each | resource or module block | Whole resources or modules | Key, a string | aws_ecr_repository.svc["kyc"] |
| for expression | Any value: locals, arguments, outputs | Values in a list or map | Not tracked, it is just a value | local.repo_urls |
| dynamic block | Inside a resource, module or provider | Nested blocks like ingress | Part of the parent resource | aws_security_group.api |

Two of these create resources (`count` and `for_each`). The other two shape data or configuration inside a single resource. Keeping that split in mind answers half the questions about which one to use.

---

## 3. count and for_each: Copies of Resources

Both take one block and turn it into many instances. Here they are next to each other in the cleaned up repo. The file passes `terraform validate` with the AWS provider 6.x.

```hcl
variable "services" {
  type    = set(string)
  default = ["accounts", "cards", "kyc", "ledger", "loans", "notifications", "payouts", "reports"]
}

resource "aws_instance" "worker" {
  count         = var.worker_count
  ami           = var.ami_id
  instance_type = "t3.medium"

  tags = {
    Name = "batch-worker-${count.index + 1}"
  }
}

resource "aws_instance" "bastion" {
  count         = var.enable_bastion ? 1 : 0
  ami           = var.ami_id
  instance_type = "t3.micro"
}

resource "aws_ecr_repository" "svc" {
  for_each             = var.services
  name                 = "fin/${each.key}"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}
```

*count for identical workers and an on or off bastion, for_each for repositories that each have their own name.*

- **count:** takes a whole number. Inside the block, `count.index` gives 0, 1, 2 and so on. Perfect when copies are interchangeable, or for `condition ? 1 : 0` switches.
- **for_each:** takes a map or a set of strings. Inside the block, `each.key` and `each.value` describe the current item. Each instance is stored under its key, so removing `kyc` removes only `svc["kyc"]`.

A plan on this file with the defaults lists each instance by its address. Filtered to the header lines, it looks like this; your output will be longer.

```bash
terraform plan -no-color | grep -E '^  # '
```

```plaintext
  # aws_ecr_repository.svc["accounts"] will be created
  # aws_ecr_repository.svc["cards"] will be created
  # aws_ecr_repository.svc["kyc"] will be created
  # aws_ecr_repository.svc["ledger"] will be created
  # aws_ecr_repository.svc["loans"] will be created
  # aws_ecr_repository.svc["notifications"] will be created
  # aws_ecr_repository.svc["payouts"] will be created
  # aws_ecr_repository.svc["reports"] will be created
  # aws_instance.worker[0] will be created
  # aws_instance.worker[1] will be created
  # aws_instance.worker[2] will be created
```

The next two lessons cover `count` and `for_each` in full depth. For now, remember the one line rule: **position for identical things, key for named things**.

---

## 4. for Expressions and dynamic Blocks

The other two tools never add instances to state. A `for` expression builds a value, and a `dynamic` block writes repeated nested blocks inside one resource.

```hcl
variable "ingress_rules" {
  type = list(object({
    port        = number
    cidr_blocks = list(string)
    description = string
  }))
  default = [
    { port = 443, cidr_blocks = ["0.0.0.0/0"], description = "HTTPS from anywhere" },
    { port = 8080, cidr_blocks = ["10.20.0.0/16"], description = "App port from the VPC" },
  ]
}

resource "aws_security_group" "api" {
  name   = "api-sg"
  vpc_id = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = "tcp"
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }
}

output "repository_urls" {
  value = { for name, repo in aws_ecr_repository.svc : name => repo.repository_url }
}
```

*The dynamic block turns a list of rules into ingress blocks. The for expression turns the repositories into a name to URL map for the CI pipeline.*

- **dynamic "ingress":** repeats the `ingress` block once per rule. Inside `content`, the iterator is named after the block, so you write `ingress.value.port`. Charvi's 22 hand written blocks became 22 rows of data.
- **for expression:** walks the `for_each` resource, which is a map, and builds a new map. It adds nothing to state.

> **Note**
> 
> Terraform also has helper functions that feel loop like: `range(3)` gives `[0, 1, 2]`, `setproduct()` pairs every item of two lists, and `flatten()` merges nested lists. They are inputs to the four tools, not loops of their own.

---

## 5. Choosing the Right Loop

Ask three questions in order and the answer falls out.

![Decision flow for choosing a loop, from top to bottom. First question, in black: are you repeating only values, such as lists, maps or outputs? If yes, use a for expression or a splat, shown in yellow. If no, ask: is it a nested block, such as ingress, setting or rule? If yes, use a dynamic block inside the resource, shown in yellow. If no, ask: for whole resources, are the copies identical or just on or off? If yes, use count, tracked by position, shown in yellow. If no, because each one is named, use for_each, tracked by key, shown in yellow.](../images/terraform-loops/1796031495385-262179750.png)

*Three questions pick the loop. Named things almost always end at for_each.*

| Situation | Best loop | Why |
|---|---|---|
| 3 identical batch workers | count | Nobody cares which one is [2]; scaling adds or removes from the end |
| Create a resource only in prod | count = var.is_prod ? 1 : 0 | A clean on or off switch |
| One ECR repo per service | for_each over a set | Removing one service touches only its repo |
| One S3 bucket per team with settings | for_each over a map of objects | each.value carries the settings |
| 22 ingress rules in one security group | dynamic block | Rules are nested blocks, not resources |
| Map of repo names to URLs for CI | for expression | It is only a value |

---

## 6. Rules Every Loop Must Follow

Terraform expands loops during the plan, before anything is created. That gives every loop the same set of rules.

![How Terraform expands a loop, in two rows. First row, left to right: one block in code with count or for_each. Terraform evaluates the argument, which must be known at plan time, shown in yellow. It expands the block into instances such as worker 0  or svc "kyc" . Second row, left to right: Terraform matches the instances with state address by address, shown in yellow. It plans actions: create, update or destroy. Finally apply makes one API call per instance, shown in black.](../images/terraform-loops/1796031497245-722903805.png)

*Addresses are what state remembers, which is why position versus key matters so much.*

- **Known at plan time:** the number for `count` and the keys for `for_each` cannot depend on something that only exists after apply.
- **One or the other:** a block uses `count` or `for_each`, never both. Use a `dynamic` block inside it if you need both levels.
- **Keys must be strings:** `for_each` accepts a map or a set of strings. Wrap a list in `toset()`; a list of numbers needs converting to strings first.

Here is what breaking the first rule looks like. Both arguments depend on `terraform_data.build.output`, which is only known after apply. This is a real plan from Terraform 1.x, trimmed to the errors.

```hcl
resource "terraform_data" "tag" {
  for_each = toset([terraform_data.build.output])
  input    = each.key
}

resource "terraform_data" "copy" {
  count = length(terraform_data.build.output)
  input = count.index
}
```

```plaintext
Error: Invalid for_each argument

  on main.tf line 6, in resource "terraform_data" "tag":
   6:   for_each = toset([terraform_data.build.output])
    ├────────────────
    │ terraform_data.build.output is a string, known only after apply

The "for_each" set includes values derived from resource attributes that
cannot be determined until apply, and so Terraform cannot determine the full
set of keys that will identify the instances of this resource.

Error: Invalid count argument

  on main.tf line 11, in resource "terraform_data" "copy":
  11:   count = length(terraform_data.build.output)

The "count" value depends on resource attributes that cannot be determined
until apply, so Terraform cannot predict how many instances will be created.
```

The fix is to build keys from values you write in code, like service names, and let only the *values* of the map hold apply time results such as IDs or ARNs.

---

## 7. Charvi's Cleanup, Done Properly

Charvi turned the 1,900 line file into about 640 lines over two weeks. The rule was simple: every pull request had to plan with zero destroys.

1. **Sort the copies by shape:** identical workers, named repositories, nested ingress rules and plain values went into four groups.
2. **Pick the loop per group:** `count` for workers, `for_each` for repositories, a `dynamic` block for ingress, `for` expressions for outputs.
3. **Move state, do not recreate:** add `moved` blocks from the junior's `svc[0]` style addresses to `svc["accounts"]` style keys.
4. **Plan and read the summary:** the target was `0 to add, 0 to destroy` for every refactor step.
5. **Then make the real change:** removing `kyc` from the set now planned exactly one destroy.

```hcl
moved {
  from = aws_ecr_repository.svc[0]
  to   = aws_ecr_repository.svc["accounts"]
}

moved {
  from = aws_ecr_repository.svc[1]
  to   = aws_ecr_repository.svc["cards"]
}
```

*One moved block per repository tells Terraform the object is the same; only its address changed.*

```plaintext
  # aws_ecr_repository.svc["kyc"] will be destroyed

Plan: 0 to add, 0 to change, 1 to destroy.
```

> 💡 **Why the plan finally looked right**
> 
> With `for_each`, the KYC repository lives at `svc["kyc"]` and nowhere else. Removing that key cannot shift any other repository, because none of them are tracked by position. The plan shows only the change the team asked for.

The auditors asked for three sample pull requests. Charvi showed the KYC removal: one line of code, one line of plan output, one destroyed resource. It passed without a follow up question.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: Terraform has no imperative loop; it has four declarative tools.
- Reality: count is still the right choice for identical copies and on or off switches.
- Reality: a for expression only builds a value; it never adds resources.
- Reality: moved blocks change addresses without touching real infrastructure.

**❌ Cons**

- Myth: you can write a while loop in HCL if you try hard enough.
- Myth: count is old and should always be replaced by for_each.
- Myth: a for expression creates one resource per element.
- Myth: switching count to for_each always recreates everything.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| count over a list of names | Removing one name replaces every item after it | for_each over a set or map |
| for_each keys from resource IDs | Invalid for_each argument at plan time | Use names you write in code as keys |
| Copy pasted nested blocks | Rules drift and reviews miss changes | A dynamic block over a list of rules |
| Refactoring loops without moved blocks | Plan destroys and recreates live resources | Add moved blocks and aim for 0 destroys |
| Using dynamic blocks for everything | Simple resources become hard to read | Write a static block when there is only one |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you loop in Terraform? | count, for_each, for expressions and dynamic blocks; no imperative loop |
| count vs for_each? | Position vs key; count for identical or on/off, for_each for named items |
| When do you need a dynamic block? | Repeating nested blocks like ingress inside one resource |
| Why can't for_each use an instance ID as a key? | Keys must be known at plan time; IDs are known only after apply |
| How do you switch from count to for_each safely? | moved blocks from index to key, then a plan with zero destroys |

#### A weak answer and a strong one

> In Terraform we loop with count. You give it a number and it makes that many resources.

> Terraform has four declarative tools. count and for_each create many instances of a resource or module, tracked by position or by key. for expressions build lists and maps, and dynamic blocks repeat nested blocks like ingress. I use count for identical copies or on and off switches, and for_each for anything with a name, because removing a middle item from a count list shifts every later index. On one team that difference stopped a plan that would have recreated five ECR repositories.

The strong answer names all four tools, explains the tracking difference and ties it to a real plan the candidate read.

---

## 10. Try This Today

This exercise uses the built in `terraform_data` resource, so it needs no cloud account. It takes about 20 minutes.

- **count:** create `terraform_data` with `count = 3` and run `terraform plan`. Note the `[0]` to `[2]` addresses.
- **for_each:** create another with `for_each = toset(["accounts", "cards", "kyc"])` and compare the addresses.
- **for expression:** in `terraform console`, build `{ for s in ["accounts", "cards"] : s => upper(s) }`.
- **Break the rule:** set `count = length(terraform_data.x.output)` and read the Invalid count argument error in the plan.

---

## 11. Key Takeaways

- Terraform has no imperative loop; it repeats things with count, for_each, for expressions and dynamic blocks.
- count and for_each create instances; for expressions and dynamic blocks shape values and nested blocks.
- Use position for identical things and keys for named things.
- count numbers and for_each keys must be known at plan time.
- Refactor between loop styles with moved blocks and insist on a plan with zero destroys.
- Next up is **Count**, which goes deep on count.index, referencing counted resources and the index shift trap.
