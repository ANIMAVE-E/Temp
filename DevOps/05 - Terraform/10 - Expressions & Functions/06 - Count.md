# Count

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-count

Aarav was the only DevOps engineer at a logistics startup in Pune that tracked parcels for about 40 small courier companies. Shipment updates landed on a queue, and four EC2 workers picked them up and wrote them to the database. The Terraform for those workers was four copies of the same `aws_instance` block, named `worker_1` to `worker_4`, about 160 lines that differed only in a tag and a subnet.

Two days before Diwali the volume tripled, from 2 lakh to 6 lakh updates an hour, and the queue backlog crossed 90 minutes. The CTO asked for 10 workers by evening. Aarav copy pasted six more blocks, missed one tag and one subnet change, and two new workers landed in the same subnet with the same Name tag. Finding that took another hour while couriers kept calling about stale tracking pages. Then after the festival, someone had to delete six blocks by hand to scale back down.

The real fix was one meta-argument and one variable. This lesson shows how `count` works, where it shines and the one trap that makes experienced engineers switch to something else.

![Map of this topic. At the top is Count. Below it are six parts: what count does, many copies from one block. count.index, naming each copy. Referencing copies, with  0 ,  *  and one(). On or off resources, count set to 1 or 0. The index shift trap, removing from the middle. And interview questions, what they really ask.](../images/terraform-count/1796030555962-143259430.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What count Actually Is

> 💡 **In one line**
> 
> `count` is a Terraform meta-argument that takes a whole number and creates that many copies of a resource or module from a single block, each copy tracked in state by its position: [0], [1], [2] and so on.

A meta-argument is an argument Terraform itself understands, not the provider. You can put `count` inside any `resource` block, and since Terraform 0.13 inside `module` blocks too. The AWS provider never sees it. Terraform reads the number, expands the block into that many instances during the plan, and then talks to AWS once per instance.

Three rules shape everything else in this lesson:

- **It takes a whole number:** 0 or more. Zero is allowed and means "create nothing", which turns out to be very useful.
- **It must be known at plan time:** Terraform has to know how many instances exist before it can draw a plan, so the number cannot depend on something that only exists after apply.
- **It cannot sit with for_each:** a block uses `count` or `for_each`, never both.

---

## 2. Your First count: Identical Workers

Here is Aarav's 160 lines rewritten as one block. The subnet line uses `count.index`, which the next section explains.

```hcl
variable "worker_count" {
  type    = number
  default = 4
}

variable "private_subnet_ids" {
  type = list(string)
}

resource "aws_instance" "worker" {
  count         = var.worker_count
  ami           = var.ami_id
  instance_type = "t3.medium"
  subnet_id     = var.private_subnet_ids[count.index % length(var.private_subnet_ids)]

  tags = {
    Name = "tracking-worker-${count.index + 1}"
  }
}
```

*One block, any number of workers. Changing `worker_count` is the only edit needed to scale.*

Run a plan and filter the lines that name each instance. With two private subnets and the default of 4, the output looks like this; AMI and subnet IDs come from your own account.

```bash
terraform plan -no-color | grep -E '^  #|^Plan'
```

```plaintext
  # aws_instance.worker[0] will be created
  # aws_instance.worker[1] will be created
  # aws_instance.worker[2] will be created
  # aws_instance.worker[3] will be created
Plan: 4 to add, 0 to change, 0 to destroy.
```

Notice the addresses. The block is called `worker`, but Terraform tracks four separate instances, each with an index in square brackets. That index is how state remembers which real EC2 machine belongs to which copy.

![How count expands a block, from top to bottom. One resource block with count set to var.worker_count, shown in black. The plan expands it, and count must be known at that moment, shown in yellow. It becomes three instances side by side: worker 0  with count.index 0, worker 1  with count.index 1 and worker 2  with count.index 2. All three are saved in the state file, one address per position, shown in black.](../images/terraform-count/1796030557515-583638065.png)

*Terraform turns one block into numbered instances during the plan and stores each by position.*

---

## 3. count.index: Making Each Copy Different

Inside a block with `count`, the expression `count.index` gives the position of the current copy, starting at 0. You use it to make copies differ slightly while staying identical in shape.

- **Readable names:** `"tracking-worker-${count.index + 1}"` gives tracking-worker-1 to tracking-worker-4, because humans count from 1.
- **Spreading across subnets:** `count.index % length(var.private_subnet_ids)` cycles 0, 1, 0, 1, so workers alternate between two availability zones.
- **Picking from a list:** `var.queue_names[count.index]` creates one resource per list item.

```hcl
variable "queue_names" {
  type    = list(string)
  default = ["orders", "payments", "invoices", "alerts"]
}

resource "aws_sqs_queue" "this" {
  count = length(var.queue_names)
  name  = "tracking-${var.queue_names[count.index]}"
}
```

*One SQS queue per name. This works today, but it hides the trap covered in section 6.*

`length()` turns the list into a number, which is exactly what `count` wants. Keep this pattern in mind, because it is the most common way people get into trouble with `count`.

---

## 4. Referencing Counted Resources

Once a resource has `count`, it is no longer a single object. It is a list of instances, and every reference has to say which one you mean.

```hcl
resource "aws_lb_target_group_attachment" "worker" {
  count            = var.worker_count
  target_group_arn = aws_lb_target_group.workers.arn
  target_id        = aws_instance.worker[count.index].id
  port             = 8080
}

output "worker_private_ips" {
  value = aws_instance.worker[*].private_ip
}

output "first_worker_id" {
  value = aws_instance.worker[0].id
}
```

*Pair resources by index, collect all values with the splat `[*]`, or pick one with `[0]`.*

- **aws_instance.worker[count.index]:** pairs each attachment with the worker at the same position. Both blocks use the same count, so they line up.
- **aws_instance.worker[*].private_ip:** the splat expression returns a list of that attribute from every instance.
- **aws_instance.worker[0]:** a single instance. Use it only when you are sure index 0 exists.

If you forget the index, Terraform stops you with a clear error during validate or plan:

```plaintext
Error: Missing resource instance key

  on outputs.tf line 2, in output "worker_ip":
   2:   value = aws_instance.worker.private_ip

Because aws_instance.worker has "count" set, its attributes must be accessed on
specific instances.
```

After an apply, `terraform state list` shows the same indexed addresses. In `terraform console` the splat looks like this; your IPs will differ.

```plaintext
> aws_instance.worker[*].private_ip
[
  "10.0.11.24",
  "10.0.12.87",
  "10.0.11.141",
  "10.0.12.9",
]
```

---

## 5. Turning Resources On and Off

The most loved use of `count` has nothing to do with many copies. Setting it to 1 or 0 with a condition gives you a resource that exists in one environment and not in another.

```hcl
variable "enable_bastion" {
  type    = bool
  default = false
}

resource "aws_instance" "bastion" {
  count         = var.enable_bastion ? 1 : 0
  ami           = var.ami_id
  instance_type = "t3.micro"
  subnet_id     = var.public_subnet_id
}

output "bastion_ip" {
  value = one(aws_instance.bastion[*].public_ip)
}

module "dr_replica" {
  source = "./modules/replica"
  count  = var.environment == "prod" ? 1 : 0
}
```

*A bastion only where `enable_bastion` is true, and a disaster recovery module only in prod.*

The output uses `one()`. When the bastion is off, the splat returns an empty list and `one()` returns null instead of crashing. When it is on, `one()` returns the single IP. Writing `aws_instance.bastion[0].public_ip` would fail in every environment where count is 0.

> **Note**
> 
> Aarav found a bastion host running in staging all year that nobody had logged into since March, costing about ₹700 a month. With `enable_bastion = true` only in `prod.tfvars`, staging simply stopped having one.

---

## 6. The Index Shift Trap

Go back to the four SQS queues. Finance stops using the payments queue, so someone deletes "payments" from the list. You might expect one queue to be destroyed. Terraform sees something different.

![The index shift trap in two rows. First row, left to right: four queues from orders to alerts. Remove payments with one word in Git, shown in yellow. Positions shift, so invoices is now at index 1. Second row: index 1 and index 2 are replaced, new names mean new queues. Index 3 is destroyed because it is out of range. The result, in black: 2 to add and 3 to destroy, with messages at risk.](../images/terraform-count/1796030559453-234837240.png)

*count tracks by position, so removing an item from the middle renames everything after it.*

State only knows positions. Index 1 used to be payments and is now invoices, index 2 used to be invoices and is now alerts, and index 3 no longer exists. An SQS queue name cannot change in place, so the plan replaces two queues and destroys a third. Any unread messages in those queues are gone.

You can see the same behaviour safely on your laptop. With a `terraform_data` list of alpha, beta and gamma, removing beta gives this real plan from Terraform 1.x:

```plaintext
  # terraform_data.box[1] will be updated in-place
      ~ input  = "box-1-beta" -> "box-1-gamma"
  # terraform_data.box[2] will be destroyed
  # (because index [2] is out of range for count)
Plan: 0 to add, 1 to change, 1 to destroy.
```

The other limit appears when count depends on something unknown until apply:

```plaintext
Error: Invalid count argument

The "count" value depends on resource attributes that cannot be determined
until apply, so Terraform cannot predict how many instances will be created.
To work around this, use the -target argument to first apply only the
resources that the count depends on.
```

| Situation | Use count | Use for_each |
|---|---|---|
| N identical copies, like workers | Yes, a number is all you need | Possible but extra work |
| Create or skip one resource | Yes, condition ? 1 : 0 | Works with an empty map, but less readable |
| One resource per named item | Risky, positions shift | Yes, tracked by key |
| Items removed from the middle often | No | Yes |
| Instance address in state | worker[2] | queue["alerts"] |

---

## 7. Aarav's Refactor, Done Properly

After Diwali, Aarav replaced the ten copy pasted blocks in one calm afternoon. The key was not destroying the running workers during the change.

1. **Write the counted block:** one `aws_instance.worker` with `count = var.worker_count` and names from `count.index + 1`.
2. **Tell Terraform about the rename:** add one `moved` block per old resource so state moves instead of destroying.
3. **Plan and read every line:** the plan must say 0 to add and 0 to destroy, only moves.
4. **Apply the moves:** state now holds `worker[0]` to `worker[9]`.
5. **Scale down:** set `worker_count = 4`. The plan destroys indexes 4 to 9, exactly the extra workers.
6. **Remove the moved blocks** later, once every environment has applied them.

```hcl
moved {
  from = aws_instance.worker_1
  to   = aws_instance.worker[0]
}

moved {
  from = aws_instance.worker_2
  to   = aws_instance.worker[1]
}
```

*Moved blocks, available since Terraform 1.1, rename state addresses without touching the real machines.*

> 💡 **Why count was the right tool here**
> 
> Workers are truly identical. Nobody cares which one is worker[7], and scaling always adds or removes from the end. That is exactly the shape count handles well. The SQS queues, each with its own name and purpose, are a different shape, and they belong in for_each.

The next festival rush, Aarav changed one number in `prod.tfvars` from 4 to 12, merged the pull request and watched the backlog fall under 5 minutes within half an hour.

---

## 8. Common Myths

**✅ Pros**

- Reality: count is perfect for identical copies and on or off switches.
- Reality: count works on module blocks since Terraform 0.13.
- Reality: reducing count removes the highest indexes first, which is safe for identical copies.
- Reality: count = 0 is valid and simply creates nothing.

**❌ Cons**

- Myth: count is outdated and for_each should always replace it.
- Myth: count only works on resources, not modules.
- Myth: lowering count destroys random instances.
- Myth: count must be at least 1.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| count = length(list) for named items | Removing one item replaces everything after it | Use for_each with a set or map |
| Referencing bastion[0] for an optional resource | Plan fails wherever count is 0 | Use one(aws_instance.bastion[*].attr) |
| Naming with count.index alone | Names start at worker-0, confusing on call staff | Use count.index + 1 in names |
| count based on a value known only after apply | Invalid count argument error | Base count on variables or data you already know |
| Adding count to a live resource without checking the plan | Surprise moves or replacements | Read the plan; Terraform 1.1 and later moves the old object to [0] |

---

## 10. Interview Questions on This Topic

Interviewers like count because it quickly shows whether a candidate has run Terraform in production or only read about it.

| Question | What a strong answer includes |
|---|---|
| What does count do? | Creates N instances from one block, tracked by index starting at 0 |
| How do you create a resource only in prod? | count = condition ? 1 : 0, reference with one() or a splat |
| What happens if you remove an item from the middle of a counted list? | Indexes shift, later items are updated or replaced, the last index is destroyed |
| count vs for_each? | Position vs key; count for identical or optional, for_each for named items |
| Can count use a value from another resource? | Only if known at plan time, otherwise Invalid count argument |

#### A weak answer and a strong one

> count is used to create multiple resources. You give it a number and it makes that many.

> count expands one block into N instances tracked by position, like worker[0] to worker[3], with count.index to vary names or subnets. I use it for identical workers and for on or off resources with condition ? 1 : 0, reading them through one() so environments with zero still plan. I avoid it for named items, because removing one from the middle shifts every index after it, so I use for_each there. When I refactored ten copied EC2 blocks into one, moved blocks kept the plan at zero destroys.

The strong answer explains how state tracks instances, names the trap, and proves real use with the moved block story.

---

## 11. Try This Today

This needs only the Terraform CLI. No cloud account, no cost.

```hcl
variable "names" {
  type    = list(string)
  default = ["alpha", "beta", "gamma"]
}

resource "terraform_data" "box" {
  count = length(var.names)
  input = "box-${count.index}-${var.names[count.index]}"
}

output "boxes" {
  value = terraform_data.box[*].output
}
```

*Save as main.tf in an empty folder. terraform_data is built into Terraform, so no provider download is needed.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`, then `terraform state list` to see box[0] to box[2].
- **Step 2:** run `terraform plan -var='names=["alpha","gamma"]'` and spot the index shift message.
- **Step 3:** run `terraform plan -var='names=["alpha","beta","gamma","delta"]'` and see that adding at the end creates only box[3].
- **Step 4:** clean up with `terraform destroy -auto-approve`.

---

## 12. Key Takeaways

- count takes a whole number and creates that many instances from one block, addressed as name[0], name[1] and so on.
- count.index varies names, subnets or list picks; add 1 when humans read the result.
- condition ? 1 : 0 turns a resource or module on or off, and one() reads it safely.
- Removing an item from the middle of a counted list shifts every later index, so named items belong in for_each.
- The count value must be known at plan time, and moved blocks let you refactor into count without destroying anything.
- Next up is **for_each**, which tracks each instance by a key instead of a position so removing one item never disturbs the others.
