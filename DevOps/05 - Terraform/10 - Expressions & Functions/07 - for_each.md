# for_each

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-for-each

Saanvi was a platform engineer at a food delivery startup in Bengaluru with 14 microservices, each with its own Amazon ECR repository for Docker images. The Terraform was short and looked clever: a list of 14 service names and one `aws_ecr_repository` block with `count = length(var.services)`. Together the repositories held about 380 GB of images, pulled by 60 Kubernetes deployments every time a pod started.

One Monday the product team shut down the coupons service. Saanvi removed "coupons", the third name in the list, opened a pull request and ran `terraform plan` out of habit. The plan said **11 to add, 0 to change, 12 to destroy**. Every repository after coupons had shifted one position, and since an ECR repository name cannot change in place, Terraform wanted to replace eleven live repositories. One careless approve and every new pod in production would have failed with `ImagePullBackOff`.

Saanvi closed the pull request without merging. By the end of the week the same change produced a plan of exactly one destroy. The tool that made the difference was `for_each`.

![Map of this topic. At the top is for_each. Below it are six parts: what for_each does, one copy per key. Sets and maps, simple or rich input. Moving from count, moved blocks with zero destroys. each.key and each.value, the data for each copy. Referencing by key, this key  and for loops. And interview questions, what they really ask.](../images/terraform-for-each/1796030732544-966315979.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What for_each Actually Is

> 💡 **In one line**
> 
> `for_each` is a Terraform meta-argument that takes a map or a set of strings and creates one instance of a resource or module per element, tracking each instance in state by its key, like `this["orders"]`, instead of by position.

Like `count`, it is understood by Terraform itself and works on resource blocks and, since Terraform 0.13, on module blocks. The big difference is identity. With `count`, an instance is "the third one". With `for_each`, an instance is "the one called payments". Add or remove other items and payments stays exactly where it was.

- **Input:** a map, or a set of strings. A plain list is rejected; wrap it in `toset()`.
- **Inside the block:** `each.key` is the map key or set element, and `each.value` is the map value. For a set, both are the same string.
- **Rule:** a block uses either `for_each` or `count`, never both, and the keys must be known at plan time.

---

## 2. for_each With a Set of Strings

The simplest form takes a set of names. This is Saanvi's repository block rewritten.

```hcl
variable "services" {
  type    = set(string)
  default = ["orders", "payments", "coupons", "delivery"]
}

resource "aws_ecr_repository" "this" {
  for_each             = var.services
  name                 = "platform/${each.key}"
  image_tag_mutability = "IMMUTABLE"

  tags = {
    Service = each.value
  }
}
```

*One ECR repository per service name. The type set(string) means duplicates are impossible and order does not matter.*

A plan now names every instance by its key. Terraform sorts the keys alphabetically, so the order you typed does not matter. With a fresh state the output looks like this:

```bash
terraform plan -no-color | grep -E '^  #|^Plan'
```

```plaintext
  # aws_ecr_repository.this["coupons"] will be created
  # aws_ecr_repository.this["delivery"] will be created
  # aws_ecr_repository.this["orders"] will be created
  # aws_ecr_repository.this["payments"] will be created
Plan: 4 to add, 0 to change, 0 to destroy.
```

If your variable is declared as `list(string)` and you pass it straight in, Terraform refuses. This is the real error from Terraform 1.x:

```plaintext
Error: Invalid for_each argument

The given "for_each" argument value is unsuitable: the "for_each" argument
must be a map, or set of strings, and you have provided a value of type list
of string.
```

The fix is either `for_each = toset(var.services)` or declaring the variable as `set(string)` in the first place.

---

## 3. for_each With a Map: Different Settings per Item

Real services are rarely identical. Payments needs image scanning and a longer history, while delivery is fine with ten images. A map of objects lets each key carry its own settings.

```hcl
variable "repo_settings" {
  type = map(object({
    scan_on_push = bool
    keep_images  = number
  }))
  default = {
    orders   = { scan_on_push = true, keep_images = 30 }
    payments = { scan_on_push = true, keep_images = 50 }
    delivery = { scan_on_push = false, keep_images = 10 }
  }
}

resource "aws_ecr_repository" "svc" {
  for_each             = var.repo_settings
  name                 = "app/${each.key}"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = each.value.scan_on_push
  }
}
```

*each.key is the service name and each.value is its object, so each.value.scan_on_push reads that service's own setting.*

Often the data arrives as a list of objects, for example from a YAML file. A `for` expression turns it into a map keyed by something stable, usually a name:

```hcl
locals {
  services_by_name = { for s in var.service_list : s.name => s }
}
```

*Pick a key that never changes for the life of the resource. Names and IDs are good; list positions are not.*

---

## 4. Referencing and Chaining for_each Resources

A resource with `for_each` becomes a map of instances. You pick one by key, or loop over all of them.

```hcl
resource "aws_ecr_lifecycle_policy" "svc" {
  for_each   = aws_ecr_repository.svc
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep only recent images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = var.repo_settings[each.key].keep_images
      }
      action = {
        type = "expire"
      }
    }]
  })
}

output "repo_urls" {
  value = { for name, repo in aws_ecr_repository.svc : name => repo.repository_url }
}

output "payments_arn" {
  value = aws_ecr_repository.svc["payments"].arn
}
```

*Chaining: the lifecycle policy uses the repositories themselves as its for_each, so the keys always match.*

- **for_each = aws_ecr_repository.svc:** resource chaining. Each policy gets the same key as its repository, and `each.value` is the whole repository object.
- **aws_ecr_repository.svc["payments"]:** one instance by key. Quotes are required because keys are strings.
- **{ for name, repo in ... }:** builds a clean map for outputs. `values(aws_ecr_repository.svc)[*].arn` gives a plain list if you need one.

After an apply, the output looks like this; the account ID is a placeholder for your own.

```plaintext
repo_urls = {
  "delivery" = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/app/delivery"
  "orders" = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/app/orders"
  "payments" = "123456789012.dkr.ecr.ap-south-1.amazonaws.com/app/payments"
}
```

---

## 5. How Keys Protect You, and Their Limits

When you remove an item, Terraform compares the keys in state with the keys in your configuration. Only the missing key is touched.

![What happens when coupons is removed, from top to bottom. Remove coupons from the services set, shown in black. The plan compares keys in state against the configuration, shown in yellow. Three outcomes side by side: this orders , key still there. this payments , key still there. this coupons , key gone, so destroy, shown in grey. All lead to the result in black: plan shows 1 to destroy and nothing else is touched.](../images/terraform-for-each/1796030733919-564072792.png)

*for_each tracks instances by key, so removing one item never disturbs the others.*

On Terraform 1.x the plan even tells you why:

```plaintext
  # aws_ecr_repository.this["coupons"] will be destroyed
  # (because key ["coupons"] is not in for_each map)
Plan: 0 to add, 0 to change, 1 to destroy.
```

Keys come with two firm rules. First, they must be known during the plan. If a key comes from something created in the same apply, like a generated ID, Terraform stops:

```plaintext
Error: Invalid for_each argument

The "for_each" set includes values derived from resource attributes that
cannot be determined until apply, and so Terraform cannot determine the full
set of keys that will identify the instances of this resource.
```

The fix is a map whose keys you write yourself, while the values may hold apply time results. Second, keys cannot be sensitive. A variable marked `sensitive = true` cannot be used in `for_each`, because keys appear in plain text in plans, state and logs.

---

## 6. count vs for_each

|  | count | for_each |
|---|---|---|
| Input | A whole number | A map or a set of strings |
| State address | this[2] | this["payments"] |
| Removing a middle item | Later items shift and may be replaced | Only that key is destroyed |
| Per item settings | Awkward, index into parallel lists | Natural, each.value holds an object |
| Best fit | Identical copies, on or off switches | Named things: repos, users, buckets, subnets |
| Value inside block | count.index | each.key and each.value |

A good habit: if you would ever say the name of an instance out loud, such as "the payments repo", use `for_each`.

---

## 7. Saanvi's Migration, Done Properly

The repositories already existed under count addresses, so Saanvi had to switch to keys without replacing anything.

![Migration from count to for_each in two rows. First row, left to right: count today, addresses this 0  to this 13 . Switch to for_each with a set of names, shown in yellow. Add moved blocks, one per old index. Second row: plan shows moves only, 0 to add and 0 to destroy. Remove coupons, one word in Git, shown in yellow. Final result in black: 1 to destroy, only coupons goes.](../images/terraform-for-each/1796030735354-420834904.png)

*Keys first, removal second. Two small pull requests instead of one risky one.*

1. **Change the block:** replace `count` with `for_each = var.services` and `var.services[count.index]` with `each.key`, keeping all 14 names for now.
2. **Add moved blocks:** one per old index, from `this[0]` to `this["orders"]` and so on. Moved blocks cannot use loops, so write them out.
3. **Plan:** every line must say *has moved to*, and the summary must be 0 to add, 0 to change, 0 to destroy.
4. **Apply and merge** the first pull request.
5. **Empty the coupons repository:** ECR refuses to delete a repository that still holds images unless `force_delete` is set.
6. **Remove coupons** from the set in a second pull request and confirm the plan shows exactly 1 to destroy.

```hcl
moved {
  from = aws_ecr_repository.this[0]
  to   = aws_ecr_repository.this["orders"]
}

moved {
  from = aws_ecr_repository.this[1]
  to   = aws_ecr_repository.this["payments"]
}
```

*Two of the fourteen moved blocks. The resource name stays the same; only the instance key changes.*

```plaintext
  # aws_ecr_repository.this[0] has moved to aws_ecr_repository.this["orders"]
  # aws_ecr_repository.this[1] has moved to aws_ecr_repository.this["payments"]
Plan: 0 to add, 0 to change, 0 to destroy.
```

> 💡 **The real lesson**
> 
> Saanvi did not avoid the incident by being careful on Monday. The plan caught it. Reading every plan before approving is the habit that saves you, and for_each is what makes the plan short enough to read in ten seconds.

---

## 8. Common Myths

**✅ Pros**

- Reality: for_each accepts lists only through toset(), because order must not matter.
- Reality: count is still the right tool for identical copies and on or off switches.
- Reality: moved blocks switch count to for_each with zero replacements.
- Reality: for_each works on module blocks since Terraform 0.13.

**❌ Cons**

- Myth: you can pass any list straight into for_each.
- Myth: for_each makes count useless.
- Myth: switching from count to for_each always recreates resources.
- Myth: for_each only works on resources.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Passing a list(string) directly | Invalid for_each argument error | Use toset() or declare set(string) |
| Keys built from apply time values | Plan fails, keys unknown | Use static keys; put apply time data in values |
| Using a changing field as the key | Renaming it replaces the resource | Key on a stable name or ID |
| Changing count to for_each without moved blocks | Plan replaces every instance | Add one moved block per old index |
| Using a sensitive variable as for_each | Terraform rejects it | Keep keys non secret; secrets go in values |

---

## 10. Interview Questions on This Topic

for_each questions usually follow count questions, and they quickly reveal whether a candidate has ever refactored real infrastructure.

| Question | What a strong answer includes |
|---|---|
| What types does for_each accept? | A map or a set of strings; lists need toset() |
| What are each.key and each.value? | The map key and value; for a set, both are the element |
| Why prefer for_each over count? | Key based identity, so removing one item does not shift others |
| How do you migrate count to for_each safely? | moved blocks per index, plan must show only moves |
| Why can keys not come from apply time values? | Terraform needs every instance address during the plan |

#### A weak answer and a strong one

> for_each is like count but for maps. It loops over things and creates resources.

> for_each takes a map or a set of strings and creates one instance per key, stored in state as name["key"]. Because identity is the key and not a position, removing one service destroys only that instance. I use a map of objects when items need their own settings and chain related resources with for_each = the parent resource. Keys must be known at plan time and cannot be sensitive. When I moved 14 ECR repositories off count, I wrote moved blocks so the first plan showed zero destroys.

The strong answer covers inputs, state identity, the plan time rule and a real migration, which is exactly what the follow up questions will probe.

---

## 11. Try This Today

You only need the Terraform CLI. `terraform_data` is built in, so there is no provider download and no cloud bill.

```hcl
variable "services" {
  type    = set(string)
  default = ["orders", "payments", "coupons", "delivery"]
}

resource "terraform_data" "repo" {
  for_each = var.services
  input    = "repo-${each.key}"
}

output "repos" {
  value = { for k, r in terraform_data.repo : k => r.output }
}
```

*Save as main.tf in an empty folder.*

- **Step 1:** run `terraform init`, `terraform apply -auto-approve` and `terraform state list`. Note the keys in square brackets.
- **Step 2:** run `terraform plan -var='services=["orders","payments","delivery"]'` and read the reason line under coupons.
- **Step 3:** for extra practice, build the same thing with count first, then switch to for_each with moved blocks until the plan shows only moves.
- **Step 4:** clean up with `terraform destroy -auto-approve`.

---

## 12. Key Takeaways

- for_each takes a map or a set of strings and creates one instance per key, addressed as name["key"].
- each.key and each.value give each instance its own data; maps of objects carry per item settings.
- Removing a key destroys only that instance, which is why named things belong in for_each.
- Keys must be known at plan time and cannot be sensitive; chain resources with for_each = another resource.
- moved blocks migrate count to for_each with zero replacements, so always check the plan shows only moves.
- Next up is **depends_on**, which explains how Terraform orders resources and when you need to tell it about a dependency it cannot see.
