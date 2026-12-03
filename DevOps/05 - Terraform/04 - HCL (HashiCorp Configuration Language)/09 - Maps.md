# Maps

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-maps

Esha was a cloud engineer at a teleconsultation startup in Hyderabad. Doctors and patients met on video calls, lab reports were stored in S3, and the AWS bill had grown to about ₹14 lakh a month. Before a funding round, the finance head asked a simple question: how much of that goes to production, how much to staging, and which team owns what?

Esha opened AWS Cost Explorer and grouped spend by the `Environment` tag. About ₹5.3 lakh, close to 38% of the bill, showed up as untagged. The rest was split across eleven spellings: `Env`, `env`, `Environment`, with values like `prod`, `production` and `Prod`. Worse, a staging API server had been running as an `m6i.2xlarge` for four months because someone copied the production file and forgot to change one line. That mistake alone cost close to ₹1 lakh.

Every Terraform file in the company typed its tags and instance sizes by hand. Esha's fix was to put those values in a few well designed **maps**, and this lesson follows that fix.

![Map of this topic. A black header node, Maps, points to six parts in a dashed box. What a map is, values stored under keys. Tags done properly, merge and default_tags. Reading values, brackets, lookup and defaults. for_each over maps, each.key and each.value. Functions and for, keys, values and zipmap. Interview questions, what they really ask.](../images/terraform-maps/1796030726965-649199308.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Map Is in Terraform

> 💡 **In one line**
> 
> A Terraform map is a collection of key and value pairs where every key is a string, every value has the same type, and you read a value by its key instead of by its position.

You write a map with curly braces: `{ dev = "t3.micro", prod = "m6i.large" }`. If a list answers "what is at position 2?", a map answers "what is the value for prod?". That makes maps the natural shape for anything that varies by a name: instance size per environment, retention days per bucket, CIDR per region and, above all, tags.

Three rules matter. Keys are always strings and must be unique. Values must all share one type, so a `map(string)` cannot hold a number and a bool together. And Terraform keeps map keys in sorted order, not in the order you typed them, which matters when you print or loop over a map.

---

## 2. Declaring and Reading a Map

This is the variable Esha created to stop size mix ups between environments.

```hcl
variable "environment" {
  type = string
}

variable "instance_types" {
  type = map(string)
  default = {
    dev     = "t3.micro"
    staging = "t3.medium"
    prod    = "m6i.large"
  }

  validation {
    condition     = contains(keys(var.instance_types), var.environment)
    error_message = "instance_types needs a key for the chosen environment."
  }
}
```

*The validation refers to another variable, which Terraform allows from version 1.9. On older versions, move the check into a precondition.*

- **type = map(string):** every value must be a string. `map(number)` and `map(list(string))` are also common.
- **Keys:** `dev`, `staging` and `prod`. Quotes around keys are optional when the key is a simple name; you need them for keys with dots or slashes, like `"kubernetes.io/role"`.
- **validation:** fails the run early if someone sets `environment = "qa"` and nobody added a `qa` size.

#### Three ways to read a value

```bash
echo 'var.instance_types["prod"]' | terraform console
echo 'var.instance_types.prod' | terraform console
echo 'lookup(var.instance_types, "qa", "t3.micro")' | terraform console
echo 'var.instance_types["qa"]' | terraform console
```

*Square brackets, dot notation, lookup with a default, and a missing key. Outputs below are from terraform console on Terraform 1.x.*

```plaintext
"m6i.large"
"m6i.large"
"t3.micro"

Error: Invalid index

  on <console-input> line 1:
  (source code not available)

The given key does not identify an element in this collection value.
```

Brackets work for any key, including one held in a variable like `var.instance_types[var.environment]`. Dot notation only works for fixed keys that look like names. `lookup()` returns your default instead of failing, which is useful for optional settings and dangerous for required ones, because a typo quietly falls back to the default.

![How a map lookup works. A black node, var.environment with the value staging, points to a white node, var.instance_types with keys dev, staging and prod. That leads to a yellow decision, key exists? On yes, a black node shows the value returned, t3.medium. On no, a grey node shows an Invalid index error, unless lookup has a default.](../images/terraform-maps/1796030729487-866842392.png)

*A lookup either finds the key or fails, unless you give it a fallback.*

---

## 3. Using the Map in a Resource

With the map in place, the size comes from one expression and the staging copy mistake becomes impossible to repeat by editing one line.

```hcl
resource "aws_instance" "api" {
  ami           = var.ami_id
  instance_type = var.instance_types[var.environment]

  tags = {
    Name = "consult-api-${var.environment}"
    Team = "video"
  }
}
```

*`var.ami_id` is a plain string variable. Each environment's `.tfvars` file sets only `environment = "staging"` or `"prod"`.*

Compare that with the nested condition Esha found in an older file: `var.env == "prod" ? "m6i.large" : var.env == "staging" ? "t3.medium" : "t3.micro"`. It works, but adding a fourth environment means editing logic, and a typo like `"prd"` silently falls through to the last option. A map plus validation fails loudly instead.

---

## 4. Tags Done Properly: merge and default_tags

Tags are maps. The AWS provider accepts a `default_tags` block on the provider itself, and every resource that supports tags receives them automatically. Resource level tags are merged on top, and when the same key appears in both, the resource's value wins.

```hcl
locals {
  common_tags = {
    Environment = var.environment
    Team        = "consult-platform"
    CostCenter  = "CC-104"
    ManagedBy   = "terraform"
  }
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = local.common_tags
  }
}
```

*One map, defined once, tags everything this configuration creates in the Mumbai region.*

![How tags are merged. A white node, local.common_tags with Environment, Team and CostCenter, feeds a white node, default_tags set once on the provider. Beside it, a white node, resource tags with Name and Team = video. Both point to a yellow node, tags_all, merged, where resource keys win. That leads to a black node, Cost Explorer, with spend grouped by tag.](../images/terraform-maps/1796030730581-834422907.png)

*Default tags and resource tags meet in tags_all, which is what AWS actually stores.*

When you need the same merge outside the provider, for example to pass tags into a module that does not use the AWS provider defaults, use `merge()`. Later maps win on duplicate keys.

```bash
echo 'merge(local.common_tags, { Name = "consult-api", Team = "video" })' | terraform console
```

```plaintext
{
  "CostCenter" = "CC-104"
  "Environment" = "staging"
  "ManagedBy" = "terraform"
  "Name" = "consult-api"
  "Team" = "video"
}
```

Notice two things. `Team` became `video` because the second map won. And the keys are printed in sorted order, not the order they were written.

> **Note**
> 
> Tags only appear in Cost Explorer after you activate them as **cost allocation tags** in the AWS Billing console, and they apply to spend from that point on. Esha activated `Environment`, `Team` and `CostCenter` on the first day.

---

## 5. Map Functions You Will Use Often

All results below come from `terraform console` with `var.instance_types` as declared earlier.

| Function | Example | Result |
|---|---|---|
| keys | keys(var.instance_types) | ["dev", "prod", "staging"], sorted |
| values | values(var.instance_types) | values in the same sorted key order |
| lookup | lookup(var.instance_types, "qa", "t3.micro") | "t3.micro", the default |
| merge | merge(map_a, map_b) | one map, map_b wins on clashes |
| zipmap | zipmap(["api", "worker"], [2, 4]) | { api = 2, worker = 4 } |
| contains + keys | contains(keys(var.instance_types), "qa") | false |
| length | length(var.instance_types) | 3 |
| try | try(var.instance_types["qa"], "t3.micro") | "t3.micro" instead of an error |

#### for expressions that build maps

Curly braces around a `for` expression produce a map. You write `key => value`, and you can filter with `if`.

```hcl
locals {
  upper_types  = { for env, type in var.instance_types : env => upper(type) }
  non_dev      = { for env, type in var.instance_types : env => type if env != "dev" }
  servers      = { api = "prod", worker = "prod", admin = "staging" }
  by_env_group = { for name, env in local.servers : env => name... }
}
```

*The three dots in the last line group values that share a key into a list, instead of failing on the duplicate key.*

```plaintext
non_dev      = { prod = "m6i.large", staging = "t3.medium" }
by_env_group = { prod = ["api", "worker"], staging = ["admin"] }
```

---

## 6. Creating Resources with for_each over a Map

A map is the most common input for `for_each`. Terraform creates one instance per key and gives you `each.key` and `each.value`. Esha used a `map(number)` to manage the three S3 buckets and their expiry rules together.

```hcl
variable "retention_days" {
  type = map(number)
  default = {
    call-recordings = 90
    lab-reports     = 365
    csv-exports     = 7
  }
}

resource "aws_s3_bucket" "data" {
  for_each = var.retention_days
  bucket   = "${var.name_prefix}-${var.environment}-${each.key}"
}

resource "aws_s3_bucket_lifecycle_configuration" "data" {
  for_each = aws_s3_bucket.data
  bucket   = each.value.id

  rule {
    id     = "expire-after-${var.retention_days[each.key]}-days"
    status = "Enabled"

    filter {}

    expiration {
      days = var.retention_days[each.key]
    }
  }
}
```

*The second resource loops over the first. A for_each resource is itself a map of objects, so each.value is a whole bucket.*

The addresses now carry names, like `aws_s3_bucket.data["lab-reports"]`. Adding a `prescriptions` bucket later adds exactly one bucket and one rule, and removing `csv-exports` touches only that key. This is the stable identity that lists with `count` do not give you.

A plan for staging shows the keys clearly. This is trimmed; on your machine it lists every attribute.

```plaintext
  # aws_s3_bucket.data["call-recordings"] will be created
  + resource "aws_s3_bucket" "data" {
      + bucket   = "hyd-consult-staging-call-recordings"
      + tags_all = {
          + "CostCenter"  = "CC-104"
          + "Environment" = "staging"
          + "ManagedBy"   = "terraform"
          + "Team"        = "consult-platform"
        }
    }

Plan: 7 to add, 0 to change, 0 to destroy.
```

Seven resources: one EC2 instance, three buckets and three lifecycle rules. Every one of them carries the same four tags without a single tag line in the bucket code.

---

## 7. How Esha Rolled It Out

1. **Agree on keys first:** the finance and engineering leads signed off on exactly four tag keys and their allowed values.
2. **Write one common_tags map:** in a shared locals file, built from variables, never typed per resource.
3. **Add default_tags to every provider block:** including aliased providers for other regions, which do not inherit the defaults.
4. **Replace conditionals with maps:** instance sizes, retention days and desired counts moved into maps keyed by environment or name.
5. **Validate keys:** validation blocks reject an environment that has no entry, so typos fail in CI instead of in the bill.
6. **Activate cost allocation tags:** in the Billing console, then wait for new spend to show up grouped by tag.

Six weeks later, Cost Explorer showed 97% of spend tagged, split cleanly by `Environment` and `Team`. The finance head got the breakdown as a single filtered report, and the staging API ran on the `t3.medium` the map said it should.

> 💡 **What changed**
> 
> The values themselves were never hard to know. The problem was that they lived in fifty places as typed strings. Once each value lived in one map with one owner, every resource read the same answer.

---

## 8. Map vs List vs Object

|  | list(type) | map(type) | object({...}) |
|---|---|---|---|
| Access by | Position, var.x[0] | Key, var.x["prod"] | Attribute name, var.x.port |
| Value types | All the same | All the same | Each attribute has its own type |
| Keys known in advance | Not applicable | No, any string key | Yes, fixed by the type |
| Order | As written | Sorted by key | Fixed by the type |
| Works with for_each | Only after toset() | Yes, directly | Inside map(object) yes |
| Typical use | AZs, CIDRs | Tags, sizes per env | One structured config |

**✅ Pros**

- Reality: Terraform sorts map keys, so never rely on the order you typed.
- Reality: lookup() with a default can hide typos in required settings.
- Reality: default_tags covers most AWS resources, and tags_all shows the merged result.
- Reality: a map with for_each gives each resource a stable name in state.

**❌ Cons**

- Myth: a map keeps keys in the order you wrote them.
- Myth: lookup() is always safer than square brackets.
- Myth: you must repeat a tags block on every single resource.
- Myth: maps and lists are interchangeable inputs for for_each.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Typing tags by hand on each resource | Eleven spellings of one tag, untagged spend | One common_tags map plus default_tags |
| Using lookup() for required values | A typo silently picks the default | Use brackets with validation so it fails |
| Mixing value types in one map | Terraform converts or rejects the values | Use an object when types differ |
| Expecting insertion order | Outputs and loops come out sorted | Treat maps as unordered and sort keys yourself |
| Forgetting aliased providers | Resources in a second region miss default tags | Add default_tags to every provider block |
| Using merge() in the wrong order | Common tags overwrite specific ones | Put the most specific map last |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a map in Terraform? | String keys, one value type, lookup by key, keys kept sorted |
| Brackets vs lookup()? | Brackets fail on missing keys; lookup returns a default and can hide typos |
| How do you tag everything consistently on AWS? | default_tags on the provider, merge for extras, tags_all, cost allocation tags |
| Map vs object? | Map has unknown keys and one value type; object has fixed attributes with their own types |
| How does for_each use a map? | One instance per key, each.key and each.value, stable addresses |

#### A weak answer and a strong one

> A map is like a dictionary. You use it for tags.

> A map stores values under string keys, all of one type, and Terraform keeps the keys sorted. I use maps for anything that varies by name, like instance sizes per environment, with a validation so a missing key fails in CI. For tags I set default_tags on the AWS provider and merge resource specific tags on top, where the later map wins. We took untagged spend from 38% to under 3% that way.

The strong answer covers the type rules, a real use, a safety habit and a measurable result.

---

## 11. Try This Today

No AWS account needed. This runs entirely in `terraform console` and takes about 15 minutes.

- **Create:** a folder with a `map(string)` variable of instance sizes for `dev`, `staging` and `prod`, and a `locals` block with four common tags.
- **Read:** values with brackets, dot notation and `lookup()`, then ask for a missing key and read the error.
- **Merge:** `local.common_tags` with a map that overrides one key, then swap the order and compare.
- **Transform:** write a `for` expression that drops `dev`, and one that groups names by environment using `...`.
- **Loop:** add `resource "terraform_data" "b"` with `for_each` over a `map(number)`, run `terraform plan` and read the addresses.

---

## 12. Key Takeaways

- A map stores values under unique string keys, all of one type, and Terraform keeps the keys sorted.
- Brackets fail on a missing key; lookup() and try() return a default, which can hide typos.
- Put shared tags in one map, use default_tags on every AWS provider, and merge specific tags last.
- for_each over a map gives each resource a stable, named address with each.key and each.value.
- Curly brace for expressions build maps, and the ... suffix groups values under a shared key.
- Next up is **Objects**, which lets one value hold named attributes of different types, like a port number, a size and a flag together.
