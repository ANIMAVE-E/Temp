# Types

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-types

Advik worked on the platform team of an edtech company in Bengaluru that ran live classes for about 4 lakh students. The team had a small Terraform module that created one EC2 worker per name in a variable called `worker_names`. Production passed `["api", "jobs"]` and got two workers, exactly as planned.

On a Friday evening a new teammate set up a staging copy and wrote `worker_names = "api,jobs"` in the tfvars file. It looked reasonable. The variable had no type, so Terraform accepted the string happily. The module used `count = length(var.worker_names)`, and `length()` on a string counts characters. The CI pipeline auto applied staging, and eight `c6i.xlarge` instances ran all weekend. Nobody looked until Monday, when the AWS bill alert for staging had already crossed ₹6,000.

One line, `type = set(string)`, would have stopped the apply with a clear error in under a second. This lesson explains every type Terraform has, how it checks and converts values, and why declaring types is the cheapest safety net in your code.

![Map of this topic. A black header node labelled Types points to six parts. Primitive types: string, number and bool. Checks and conversion, what passes and what fails. Collection types: list, map and set. Advik's 8 workers, caused by an untyped variable. Structural types: object and tuple. And interview questions, what they really ask.](../images/terraform-types/1796030089553-112469362.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Type Is

> 💡 **In one line**
> 
> A type describes what kind of value something is, such as text, a number, true or false, or a group of values, and Terraform uses types to reject wrong values before it plans any change.

Every value in Terraform has a type, whether you write it down or not. `"ap-south-1"` is a string, `3` is a number and `true` is a bool. When you declare a **type constraint** on a variable, you tell Terraform what shape of value is allowed. Anything else fails at the very start of `plan`, long before a provider calls AWS.

Terraform types fall into three families, and each gets its own section below.

| Family | Types | Quick example |
|---|---|---|
| Primitive | string, number, bool | `"t3.micro"`, `3`, `true` |
| Collection | list(...), map(...), set(...) | `["ap-south-1a", "ap-south-1b"]` |
| Structural | object({...}), tuple([...]) | `{ name = "checkout", port = 8080 }` |
| Special | any, null | `type = any`, `default = null` |

---

## 2. Primitive Types: string, number and bool

Primitive types hold a single value. They cover most arguments you will ever set.

```hcl
variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "replicas" {
  type    = number
  default = 2
}

variable "enable_backup" {
  type    = bool
  default = true
}
```

*A string is text in double quotes. A number can be whole or decimal. A bool is true or false, written without quotes.*

You can ask Terraform for the type of any expression inside `terraform console`. The `type()` function works only there, not in your `.tf` files. On Terraform 1.x the session looks like this.

```bash
terraform console
```

```plaintext
> type("ap-south-1")
string
> type(3)
number
> type(true)
bool
> type(null)
dynamic
```

`null` is a special value meaning "not set". Setting an argument to `null` is the same as leaving it out, so the provider uses its own default. That is handy inside modules where an input is optional.

---

## 3. Collection Types: list, map and set

A collection holds many values of the **same** element type. You always write the element type in brackets.

```hcl
variable "availability_zones" {
  type    = list(string)
  default = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}

variable "common_tags" {
  type = map(string)
  default = {
    team        = "learning-platform"
    cost_centre = "cc-104"
  }
}

variable "admin_cidrs" {
  type    = set(string)
  default = ["10.20.0.0/16", "10.30.0.0/16"]
}
```

| Type | Ordered? | Duplicates? | Access | Typical use |
|---|---|---|---|---|
| list(T) | Yes | Allowed | By index, `var.azs[0]` | Availability zones, subnet ids in order |
| map(T) | No, keys are sorted | Keys are unique | By key, `var.tags["team"]` | Tags, per environment sizes |
| set(T) | No | Removed automatically | Only by looping | CIDR blocks, names for for_each |

A set quietly removes duplicates and stores values in its own order. In the console, `toset(["b", "a", "b"])` prints this.

```plaintext
toset([
  "a",
  "b",
])
```

That is exactly why `for_each` accepts a set of strings: every element is unique, so it can be a stable key for each resource.

---

## 4. Structural Types: object and tuple

Collections need every element to share one type. Real inputs are often mixed, like a service with a name, a port and a public flag. Structural types handle that.

```hcl
variable "service" {
  type = object({
    name     = string
    port     = number
    public   = bool
    disk_gb  = optional(number, 20)
    env_vars = optional(map(string), {})
  })
}

variable "primary_endpoint" {
  type    = tuple([string, number])
  default = ["db.internal", 5432]
}
```

*An object has named attributes, each with its own type. A tuple has fixed positions, each with its own type.*

- **object({...}):** named attributes with their own types. Missing a required attribute is an error such as `attribute "port" is required.`
- **optional(type, default):** marks an attribute as optional and can give it a default. Available since Terraform 1.3.
- **tuple([...]):** a fixed length sequence where each position has its own type. Rare in variables, common as the type of a literal.

Here is a sneaky detail. In the console, `type(["a", "b"])` is not `list(string)`, it is a tuple.

```plaintext
> type(["a", "b"])
tuple([
    string,
    string,
])
> type({ env = "prod" })
object({
    env: string,
})
```

Square brackets build a tuple and curly braces build an object. They turn into a list or a map only when they meet a type constraint or a function like `tolist()`. This is why declaring the type on a variable matters so much.

---

## 5. How Terraform Checks and Converts Values

When a value arrives from a tfvars file, a `-var` flag, an environment variable or a default, Terraform compares it with the declared type. If the types match, it is accepted. If not, Terraform tries a safe conversion before giving up.

![Flow from top to bottom. A value arrives from tfvars, a -var flag or a default. It meets the type constraint declared on the variable, shown in yellow. A decision asks: same type? If yes, the value is accepted and plan continues, shown in black. If no, Terraform tries a safe conversion, such as the string 3 to the number 3 or the string true to the bool true. If it converts, the value is accepted. If it cannot convert, the result is an error before plan, such as a number is required, shown in yellow.](../images/terraform-types/1796030092118-991653409.png)

*Terraform converts when it safely can and stops with a clear error when it cannot.*

| Declared type | Value given | Result |
|---|---|---|
| number | `"3"` | Converted to 3 |
| bool | `"true"` | Converted to true |
| number | `"three"` | Error: a number is required |
| bool | `"yes"` | Error: a bool is required |
| list(string) | `["a", 5, true]` | Converted to ["a", "5", "true"] |
| set(string) | `"api,jobs"` | Error: set of string required, but have string |

Running `terraform plan -var='replicas=three'` against the `replicas` variable above gives this on Terraform 1.x.

```plaintext
Error: Invalid value for input variable

  on main.tf line 6:
   6: variable "replicas" {

Unsuitable value for var.replicas set using -var="replicas=...": a number is
required.
```

> **Note**
> 
> Conversion also happens in expressions. `1 + "2"` gives 3 because the string becomes a number. But `"5" == 5` is false, because equality compares both value and type. Convert explicitly with `tonumber()` or `tostring()` before comparing.

---

## 6. Untyped Variables and the any Constraint

A variable with no `type` line accepts anything. Its type is whatever the caller passes. That is what bit Advik's team.

![Two rows. Top row from left to right: an untyped variable called worker_names. The tfvars file passes a string, api comma jobs. The length function counts letters and returns 8, not 2, shown in yellow. Bottom row: count equals 8, so plan shows 8 to add, shown in yellow, leading to the fix in black: type equals set of string, which raises an error before plan.](../images/terraform-types/1796030093394-353679148.png)

*Without a type, the wrong shape of value travels deep into the module and turns into real resources.*

```hcl
variable "worker_names" {}

resource "aws_instance" "worker" {
  count         = length(var.worker_names)
  ami           = var.ami_id
  instance_type = "c6i.xlarge"
}
```

*The buggy version. `length()` works on strings too, so no error ever appears.*

```plaintext
  # aws_instance.worker[0] will be created
  ...
  # aws_instance.worker[7] will be created

Plan: 8 to add, 0 to change, 0 to destroy.
```

`type = any` is a little different from no type at all. It still accepts any value, but documents that you meant it. Use it only when a module truly passes values through untouched. For everything else, write the exact type.

---

## 7. Advik's Module, Fixed Properly

On Monday, Advik destroyed all eight staging workers and then fixed the module so the same mistake could never reach AWS again.

```hcl
variable "worker_names" {
  type        = set(string)
  description = "One EC2 worker per name, for example api and jobs"

  validation {
    condition     = length(var.worker_names) > 0 && length(var.worker_names) <= 4
    error_message = "Give between 1 and 4 worker names."
  }
}

resource "aws_instance" "worker" {
  for_each      = var.worker_names
  ami           = var.ami_id
  instance_type = "c6i.xlarge"

  tags = merge(var.common_tags, {
    Name = "worker-${each.key}"
  })
}
```

*A set of strings plus a validation rule. for_each gives each worker a stable name based key.*

Now the staging tfvars with `"api,jobs"` fails immediately.

```plaintext
Error: Invalid value for input variable

  on staging.tfvars line 1:
   1: worker_names = "api,jobs"

The given value is not suitable for var.worker_names declared at
main.tf:1,1-24: set of string required, but have string.
```

1. **Clean up:** destroy the eight staging workers, then confirm the new plan for staging shows only two.
2. **Type every variable:** add an exact `type` to all 23 variables in the module.
3. **Prefer sets for names:** switch `count` to `for_each` over a `set(string)`.
4. **Add a range check:** a `validation` block caps workers at 4 for staging budgets.
5. **Gate CI:** run `terraform validate` and `terraform plan` on every pull request before any auto apply.

> 💡 **What changed**
> 
> The module creates the same two workers as before. What changed is where mistakes are caught. A wrong value now fails at the start of plan with a message that names the variable and the expected type, instead of surfacing as a bill three days later.

---

## 8. Common Myths

**✅ Pros**

- Reality: types catch wrong shapes at the start of plan, before any cloud API call.
- Reality: Terraform converts "3" to 3 and "true" to true when the type allows it.
- Reality: ["a", "b"] is a tuple until a type constraint turns it into a list.
- Reality: a correct type cannot catch a wrong value like a bad region; add validation for that.

**❌ Cons**

- Myth: types are optional decoration that only slow you down.
- Myth: any quoted value fails a number or bool variable.
- Myth: square brackets always make a list.
- Myth: once a variable has a type, its values are always correct.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving variables untyped | Wrong shapes slip deep into the module | Declare an exact type on every variable |
| Using list where order does not matter | Reordering items recreates resources with count | Use set(string) with for_each |
| Using map when attributes differ in type | Mixed values get converted or rejected | Use object({...}) with typed attributes |
| Comparing "5" == 5 | Always false, so conditions silently fail | Convert with tonumber() or tostring() first |
| Using type = any everywhere | No checking at all, same as untyped | Keep any for pure pass through inputs |

---

## 10. Interview Questions on This Topic

Types come up in module design questions and in debugging scenarios where a plan does something strange.

| Question | What a strong answer includes |
|---|---|
| What types does Terraform have? | Primitives string, number, bool; collections list, map, set; structural object, tuple; plus any and null |
| List vs set? | Lists keep order and duplicates; sets are unique and unordered, which suits for_each |
| Map vs object? | Maps share one value type with any keys; objects have fixed named attributes with their own types |
| What happens when a value has the wrong type? | Safe conversion is tried, otherwise an Invalid value for input variable error before plan |
| How do you make an object attribute optional? | optional(type, default), available since Terraform 1.3 |

#### A weak answer and a strong one

> Terraform has string, number and bool types. You can add a type to variables if you want.

> Terraform has primitive types string, number and bool, collections list, map and set where every element shares a type, and structural types object and tuple for mixed shapes. I declare an exact type on every variable because Terraform then converts safe cases like "3" to 3 and rejects the rest before plan. I once saw an untyped list get a comma separated string, and length() returned 8 instead of 2. A set(string) type with for_each stops that.

The strong answer covers all three families, explains conversion, and backs it with a real failure and its fix.

---

## 11. Try This Today

Everything here runs with only the Terraform CLI, with no cloud account and no cost.

- **Explore:** in an empty folder run `terraform init` and then `terraform console`. Try `type(["a", 1])`, `toset(["b", "a", "b"])` and `"5" == 5`.
- **Reproduce the bug:** write an untyped `worker_names` variable and a `terraform_data` resource with `count = length(var.worker_names)`. Plan with `-var='worker_names=api,jobs'` and count the resources.
- **Fix it:** add `type = set(string)`, switch to `for_each`, and plan again with the same value. Read the error.
- **Go further:** build an `object` variable with one `optional` attribute and print it as an output to see the default filled in.

---

## 12. Key Takeaways

- Every Terraform value has a type: primitive, collection or structural.
- Collections need one element type; objects and tuples allow mixed types.
- Terraform converts safe cases like "3" to 3 and stops everything else before plan.
- Square brackets build a tuple and curly braces build an object until a type constraint converts them.
- Untyped variables let wrong shapes become real resources, so declare exact types everywhere.
- Next up is **Strings**, which covers quoting, escapes, interpolation, heredocs and the string functions you will use in almost every file.
