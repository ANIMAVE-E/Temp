# Lists

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-lists

Yuvan was the only platform engineer at a logistics startup in Chennai that handled about 40,000 parcel deliveries a day for online brands. The company ran seven microservices on Amazon EKS, and each one had its own Amazon ECR repository for Docker images. Yuvan had written the Terraform for those repositories in an afternoon: one list of seven service names and one resource with `count`. It worked for eight months without a single complaint.

Then a developer retired the old `invoice-pdf` service. On a Friday at 6:40 PM the developer removed that one name from the list, opened a pull request titled "cleanup" and merged it. The pipeline ran `terraform apply` on merge. The plan said *5 to add, 0 to change, 6 to destroy*, but nobody read it. Five repositories holding about 1,300 images were deleted and recreated empty. At the evening peak the cluster added nodes, new pods hit `ImagePullBackOff`, and the tracking API that 6,000 delivery partners used was down for 52 minutes while CI rebuilt every image.

One line changed in a list, and six resources were destroyed. Yuvan spent the weekend learning exactly how Terraform lists work, and this lesson walks the same path.

![Map of this topic. A black header node, Lists, points to six parts in a dashed box. What a list is, ordered values of one type. The count trap, indexes shift on delete. Declaring and reading, list(string) and var.x 0 . The safe fix, for_each, toset and moved. Functions and for, length, concat and splat. Interview questions, what they really ask.](../images/terraform-lists/1796030262069-18639074.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a List Is in Terraform

> 💡 **In one line**
> 
> A Terraform list is an ordered sequence of values that all share one type, where each value is reached by its position, called the index, starting from zero.

You write a list with square brackets: `["ap-south-1a", "ap-south-1b", "ap-south-1c"]`. Three things define it. It is **ordered**, so the first item is always index 0. It allows **duplicates**, so `[80, 80]` is a valid list of two items. And every element has the **same type**, so a `list(string)` holds only strings.

Lists show up everywhere in real Terraform code: availability zones, subnet CIDR blocks, security group IDs, service names, allowed IP ranges and the outputs of resources created with `count`. Almost every module you will ever call takes at least one list as input.

---

## 2. Declaring and Reading a List

You usually declare a list as an input variable with a type constraint. This is the variable from Yuvan's repository, with a validation rule added later.

```hcl
variable "services" {
  type        = list(string)
  description = "One ECR repository per microservice"
  default     = ["order-api", "invoice-pdf", "tracking-api", "driver-app-api", "payment-api", "notify-worker", "eta-service"]

  validation {
    condition     = length(var.services) == length(distinct(var.services))
    error_message = "Service names must be unique."
  }
}
```

*`list(string)` is the type constraint. The validation rejects duplicate names before any plan runs.*

- **type = list(string):** Terraform converts the input to a list of strings and fails early if it cannot. `list(number)` and `list(bool)` work the same way.
- **default:** the value used when nobody passes `-var`, a `.tfvars` file or a `TF_VAR_services` environment variable.
- **validation:** a condition that must be true. `distinct()` drops repeated values, so if the lengths differ, someone typed a name twice.

#### Reading items by index

Use square brackets with a zero based index. Asking for an index that does not exist is an error, not an empty value. You can try all of these in `terraform console`, which evaluates expressions against your variables without touching any cloud account.

```bash
echo 'var.azs[0]' | terraform console
echo 'var.azs[length(var.azs) - 1]' | terraform console
echo 'var.azs[3]' | terraform console
```

*Here `var.azs` is `["ap-south-1a", "ap-south-1b", "ap-south-1c"]`. The last line asks for a fourth item that does not exist.*

```plaintext
"ap-south-1a"
"ap-south-1c"

Error: Invalid index

  on <console-input> line 1:
  (source code not available)

The given key does not identify an element in this collection value: the
given index is greater than or equal to the length of the collection.
```

That error message is worth remembering. When a pipeline fails with *Invalid index*, a list is shorter than the code expected, usually because a variable file for one environment has fewer items than another.

---

## 3. How Terraform Indexes a List

When a resource uses `count = length(var.services)`, Terraform creates one object per index. The address of each object includes that number, like `aws_ecr_repository.app[1]`, and the state file stores every object under that address. The index is the identity.

![How a list drives resources. A black node, var.services, a list(string) with 7 items, points to a dashed box with three white nodes in a row: Index 0 order-api, Index 1 invoice-pdf and Index 2 tracking-api. The box points to a yellow node, count.index, which runs from 0 to 6. That leads to a white node, resource addresses app 0 , app 1  and app 2 , and finally to a black node, the state file, which tracks each object by index.](../images/terraform-lists/1796030263644-197928598.png)

*With count, the position in the list becomes the name of the resource in state.*

```hcl
provider "aws" {
  region = "ap-south-1"
}

resource "aws_ecr_repository" "app" {
  count        = length(var.services)
  name         = var.services[count.index]
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

output "repository_urls" {
  value = aws_ecr_repository.app[*].repository_url
}
```

*Yuvan's original code. `count.index` picks the matching name, and `force_delete = true` lets Terraform delete a repository even when it still holds images.*

The `[*]` in the output is the **splat expression**. It takes a list of objects and returns a list of one attribute from each, so you get all seven repository URLs in index order.

---

## 4. List Functions You Will Use Every Week

Terraform has no loops in the usual sense, so built in functions do most of the list work. The outputs below come from `terraform console` on Terraform 1.x with `var.azs` as above and `var.ports = [443, 80, 8080, 80]`.

| Function | Example | Result |
|---|---|---|
| length | length(var.azs) | 3 |
| concat | concat(var.azs, ["ap-south-1d"]) | four items, the new one last |
| contains | contains(var.azs, "ap-south-1b") | true |
| index | index(var.azs, "ap-south-1c") | 2 |
| slice | slice(var.azs, 0, 2) | first two items, end index excluded |
| distinct | distinct(var.ports) | [443, 80, 8080] |
| element | element(var.azs, 4) | "ap-south-1b", it wraps around |
| flatten | flatten([["a", "b"], ["c"]]) | ["a", "b", "c"] |
| compact | compact(["a", "", "b"]) | ["a", "b"], empty strings removed |
| join | join(",", var.azs) | one comma separated string |

Two of these surprise people. `element()` never fails on a large index; it wraps around, so index 4 in a three item list returns index 1. That is handy for spreading 10 servers across 3 zones and dangerous when you expected an error. And `sort()` always sorts as strings:

```bash
echo 'sort(var.ports)' | terraform console
```

```plaintext
tolist([
  "443",
  "80",
  "80",
  "8080",
])
```

The numbers became strings and "443" came before "80", because the comparison is character by character. If you need numeric order, keep that in mind before you feed the result to anything that expects numbers.

---

## 5. Transforming Lists with for Expressions

A `for` expression builds a new list from an existing one. Square brackets around it mean the result is a list. An optional `if` clause filters items out.

```hcl
locals {
  upper_azs   = [for az in var.azs : upper(az)]
  non_80      = [for port in var.ports : port if port != 80]
  image_names = [for svc in var.services : "123456789012.dkr.ecr.ap-south-1.amazonaws.com/${svc}:latest"]
}
```

*Three common shapes: change every item, filter items, and build strings from items.*

```plaintext
upper_azs = ["AP-SOUTH-1A", "AP-SOUTH-1B", "AP-SOUTH-1C"]
non_80    = [443, 8080]
```

Use a `for` expression when each item needs real work. Use the splat `[*]` when you only want one attribute from each object. Both keep the original order.

> **Note**
> 
> Functions like `slice`, `distinct` and `sort` show their result as `tolist([...])` in the console. That is only Terraform telling you the exact type. It behaves like any other list.

---

## 6. The count Trap: Removing an Item from the Middle

Here is what actually happened on Yuvan's Friday. Removing `invoice-pdf` at index 1 did not just remove one repository. Every name after it moved up one place. `tracking-api` was at index 2 and became index 1. Terraform compares by address, so it saw `app[1]` change its name from `invoice-pdf` to `tracking-api`. A repository name cannot be edited in place, so the provider marks it as a forced replacement.

![Two outcomes after removing invoice-pdf from the middle of the list, shown by a black top node. First row: with count, index 2 becomes index 1, leading to a yellow node, names change, forces replacement, then a grey node, plan says 5 to add and 6 to destroy. Second row: with for_each, the keys are the names, leading to a yellow node, one key disappears and the others stay untouched, then a black node, plan says 0 to add and 1 to destroy.](../images/terraform-lists/1796030277949-318889308.png)

*With count the identity is the position. With for_each the identity is the value itself.*

This is the plan the pipeline printed, trimmed to the important lines. Your account ID will differ.

```plaintext
  # aws_ecr_repository.app[1] must be replaced
-/+ resource "aws_ecr_repository" "app" {
      ~ arn            = "arn:aws:ecr:ap-south-1:123456789012:repository/invoice-pdf" -> (known after apply)
      ~ name           = "invoice-pdf" -> "tracking-api" # forces replacement
      ~ repository_url = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/invoice-pdf" -> (known after apply)
    }

  # aws_ecr_repository.app[2] must be replaced
-/+ resource "aws_ecr_repository" "app" {
      ~ name           = "tracking-api" -> "driver-app-api" # forces replacement
    }

  # aws_ecr_repository.app[6] will be destroyed
  # (because index [6] is out of range for count)
  - resource "aws_ecr_repository" "app" {
      - name           = "eta-service" -> null
    }

Plan: 5 to add, 0 to change, 6 to destroy.
```

Indexes 1 to 5 are each destroyed and created again, and index 6 is simply destroyed because the list is now one item shorter. With `force_delete = true`, every image inside those repositories went with them. The plan was honest. It just was not read.

---

## 7. Yuvan's Fix: for_each, toset and moved Blocks

The fix is to stop using position as identity. `for_each` needs a map or a set of strings, so `toset()` turns the list into a set. Each resource is then addressed by its name, like `aws_ecr_repository.app["tracking-api"]`.

```hcl
resource "aws_ecr_repository" "app" {
  for_each     = toset(var.services)
  name         = each.key
  force_delete = false

  image_scanning_configuration {
    scan_on_push = true
  }
}

moved {
  from = aws_ecr_repository.app[0]
  to   = aws_ecr_repository.app["order-api"]
}

moved {
  from = aws_ecr_repository.app[1]
  to   = aws_ecr_repository.app["invoice-pdf"]
}

output "repository_urls" {
  value = [for r in aws_ecr_repository.app : r.repository_url]
}
```

*The final version. One `moved` block per old index tells Terraform the object already exists under a new address; two are shown and Yuvan wrote all seven. During the move itself `force_delete` stayed as it was, so the plan showed only moves.*

Notice the output changed too. Splat `[*]` works on lists, but a `for_each` resource is a map of objects, so a `for` expression collects the URLs. The order is now sorted by key, not by the original list.

#### The safe order of work

1. **Switch first, change nothing else:** replace `count` with `for_each = toset(var.services)` and add the seven `moved` blocks, with the list still at seven names.
2. **Plan and read it:** every line should say *has moved to*, and the summary should be *Plan: 0 to add, 0 to change, 0 to destroy*.
3. **Apply the move:** only the state addresses change; no AWS call touches a repository.
4. **Turn off force delete:** with `force_delete = false`, AWS refuses to delete a repository that still has images.
5. **Remove the retired name:** now take `invoice-pdf` out of the list in a separate pull request.
6. **Gate the pipeline:** CI posts the plan on the pull request and fails the job if any line says destroy without a reviewer approval.

```plaintext
  # aws_ecr_repository.app[0] has moved to aws_ecr_repository.app["order-api"]
    resource "aws_ecr_repository" "app" {
        id                   = "order-api"
        name                 = "order-api"
        # (7 unchanged attributes hidden)
        # (2 unchanged blocks hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

A month later the team retired `eta-service`. The plan said *0 to add, 0 to change, 1 to destroy*, the reviewer saw exactly one repository named in it, and the old images had already been cleaned up on purpose. Nothing else moved.

> 💡 **What changed**
> 
> The list still holds the same seven names. What changed is how Terraform identifies each resource. When the items in a list are unique and stable, key them by value with for_each, not by position with count.

---

## 8. List, Set or Tuple: Which One to Use

|  | list(type) | set(type) | tuple([types]) |
|---|---|---|---|
| Order kept | Yes | No, Terraform sorts it | Yes |
| Duplicates allowed | Yes | No, they collapse | Yes |
| Element types | All the same | All the same | Each position has its own type |
| Access by index | var.x[0] | Not allowed | var.x[0] |
| Works with for_each | Only after toset() | Yes, if strings | No |
| Typical use | AZs, CIDRs, ordered inputs | Unique names, IDs | Rare, mostly literals |

A literal like `["a", 1, true]` is actually a tuple, because each position has a different type. Pass it to a `list(string)` variable and Terraform converts every item to a string, giving `["a", "1", "true"]`. That silent conversion is useful, but it also hides typos, so pick the type constraint deliberately.

**✅ Pros**

- Reality: count is fine when items are interchangeable, like 3 identical worker nodes.
- Reality: for_each over toset() is safer whenever each item has its own identity.
- Reality: element() wraps around and never fails on a large index, unlike var.x[i].
- Reality: moved blocks change addresses in state without touching real resources.

**❌ Cons**

- Myth: count should never be used in modern Terraform.
- Myth: a list and a set behave the same in for_each.
- Myth: element() and square bracket indexing are identical.
- Myth: switching from count to for_each always recreates everything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using count for named, unique items | Removing one item shifts and replaces the rest | Use for_each with toset() and moved blocks |
| Passing a list straight to for_each | Error: the value must be a map or set of strings | Wrap it with toset() |
| Indexing without checking length | Invalid index errors in one environment only | Validate length or use try(var.x[i], default) |
| Sorting numbers with sort() | Numbers become strings in text order | Remember sort() compares as strings |
| Using splat on a for_each resource | Splat fails because the resource is a map | Use [for r in res : r.attr] or values(res) |
| Auto applying without reading the plan | Destroys hide inside a one line change | Review plans and block unapproved destroys |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a list in Terraform? | Ordered, zero indexed, one element type, duplicates allowed |
| List vs set vs tuple? | Order, duplicates, mixed types, which one for_each accepts |
| Why can count be dangerous with lists? | Identity is the index, so removing a middle item replaces later resources |
| How do you move from count to for_each safely? | toset or a map, moved blocks per index, plan must show 0 changes |
| How do you get all IDs from a counted resource? | Splat expression res[*].id, or a for expression for for_each |

#### A weak answer and a strong one

> A list is like an array. You use count with length of the list to create many resources.

> A list is an ordered, zero indexed collection of one type. With count, the index becomes the resource's identity in state, so removing a middle item shifts every later index and forces replacements. For named items I use for_each over toset of the list, and when migrating I add moved blocks so the plan shows zero changes. I learned this after a list edit replaced five ECR repositories in one apply.

The strong answer explains the mechanism, not just the syntax, and it shows the candidate has read a real plan.

---

## 11. Try This Today

You can do all of this on your laptop with no cloud account and no cost. It takes about 20 minutes.

- **Set up:** install Terraform, create a folder with a `variable "items"` of type `list(string)` holding five names.
- **Use a local resource:** add `resource "terraform_data" "x"` with `count = length(var.items)` and `triggers_replace = var.items[count.index]`, then run `terraform init` and `terraform apply`.
- **Break it:** remove the second name and run `terraform plan`. Count the replacements and find the line that says *out of range for count*.
- **Fix it:** switch to `for_each = toset(var.items)` with `each.key`, add `moved` blocks, and confirm the plan shows *has moved to* with nothing destroyed.
- **Explore:** open `terraform console` and try `slice`, `element`, `sort` and a `for` expression with `if`.

---

## 12. Key Takeaways

- A list is ordered, zero indexed, allows duplicates and holds one element type.
- Reading past the end of a list is an Invalid index error; element() wraps around instead.
- With count, the list position is the resource identity, so a middle removal replaces everything after it.
- For unique, named items use for_each over toset(), and migrate with moved blocks.
- Splat [*] collects one attribute from a list of objects; for expressions transform and filter.
- Next up is **Maps**, which stores values under named keys so you can look things up by name instead of position.
