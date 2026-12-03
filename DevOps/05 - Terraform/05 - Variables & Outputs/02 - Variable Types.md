# Variable Types

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-variable-types

Charvi was the only platform engineer at a logistics startup in Pune that tracked about 40,000 truck shipments a day. Six service teams used one shared Terraform module called `app-stack` to create their servers, load balancers and databases on AWS. The module had 14 input variables, and not one of them had a type. It worked, mostly, because everybody copied the same `terraform.tfvars` file and changed a few values.

Then on a Friday evening a developer on the billing team tried to save money by running a test stack in a single zone. The change looked harmless: `availability_zones = "ap-south-1a"` instead of a list. The pipeline failed with *Invalid index, This value does not have any indices*, pointing at line 5 of the module's `main.tf`, a file the developer had never opened. It took 45 minutes, two Slack threads and Charvi's dinner to find out that the module was fine and the input was the wrong shape. Three other teams waited on the shared pipeline the whole time.

Charvi spent the next Monday adding a type to every variable in the module. This lesson walks through exactly what Charvi added and why it turned a 45 minute mystery into a 2 minute fix.

![Map of this topic. A black header node reads Variable Types and points to six parts. Primitive types: string, number and bool. Automatic conversion: when values change type. Collection types: list, set and map. Charvi's module fix: from 45 minutes to 2. Structural types: object and tuple. Interview questions: what they really ask.](../images/terraform-variable-types/1796029873157-600994979.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Variable Type Is

> 💡 **In one line**
> 
> A variable type is a constraint you write in the `type` argument of a `variable` block, and Terraform checks every incoming value against it before planning, so a wrong shape fails at the input instead of deep inside your resources.

Every input variable in Terraform can declare a type. When someone passes a value through a `.tfvars` file, a `-var` flag, a `TF_VAR_` environment variable or a module call, Terraform compares that value with the type. If it matches or can be converted safely, the value goes in. If not, Terraform stops and tells you which variable got the wrong thing.

Without a type, a variable accepts *anything*. That feels flexible, but it only moves the error somewhere else: into a resource block that tries to index a string or add a number to a list.

```hcl
variable "availability_zones" {}

resource "terraform_data" "app" {
  count = length(var.availability_zones)
  input = var.availability_zones[count.index]
}
```

*No type. `length("ap-south-1a")` happily returns 11, so Terraform even tries to build 11 copies before failing.*

```plaintext
Error: Invalid index

  on main.tf line 5, in resource "terraform_data" "app":
   5:   input = var.availability_zones[count.index]
    ├────────────────
    │ count.index is 2
    │ var.availability_zones is "ap-south-1a"

This value does not have any indices.
```

This is the real error from Terraform 1.x when you run `terraform plan` with that input. Notice that it blames `main.tf`, not the value someone typed.

---

## 2. Primitive Types: string, number and bool

Primitive types hold one single value. They cover most simple settings.

- **string:** text in double quotes, such as `"shipment-tracker"` or `"t3.medium"`.
- **number:** whole or decimal numbers, such as `3` or `0.5`. Terraform uses one number type for both.
- **bool:** `true` or `false`, written without quotes.

```hcl
variable "service_name" {
  type        = string
  description = "Name used in every resource tag"
}

variable "replica_count" {
  type        = number
  description = "How many app servers to run"
}

variable "enable_monitoring" {
  type        = bool
  description = "Turn on detailed CloudWatch monitoring"
}
```

*Write the type and a description for every variable. The description shows up in docs and in interactive prompts.*

Try passing a word where a number belongs. On Terraform 1.x the plan stops immediately and names the variable and the flag that set it.

```bash
terraform plan -var='replica_count=three'
```

```plaintext
Error: Invalid value for input variable

  on variables.tf line 6:
   6: variable "replica_count" {

Unsuitable value for var.replica_count set using -var="replica_count=...": a
number is required.
```

---

## 3. Collection Types: list, set and map

Collection types hold many values, and **every element must be the same type**. You always write the element type inside the brackets.

- **list(string):** an ordered sequence. Duplicates are allowed and you read items by index, `var.availability_zones[0]`.
- **set(string):** an unordered group of unique values. Duplicates are removed and you cannot use an index. Sets work well with `for_each`.
- **map(string):** keys and values, where every value has the same type. Tags are the classic example.

```hcl
variable "availability_zones" {
  type        = list(string)
  description = "Zones to spread servers across, in order"
}

variable "admin_cidrs" {
  type        = set(string)
  description = "Office IP ranges allowed to SSH"
}

variable "tags" {
  type        = map(string)
  description = "Extra tags added to every resource"
}
```

Now the matching values in `terraform.tfvars`. One office range was pasted twice by mistake, which is common when a list grows over months.

```hcl
availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
admin_cidrs        = ["203.0.113.0/24", "198.51.100.10/32", "203.0.113.0/24"]

tags = {
  team        = "platform"
  cost_centre = "logistics-ops"
}
```

Open `terraform console` in the same folder to see what Terraform actually stored. The set has quietly dropped the duplicate.

```plaintext
> type(var.admin_cidrs)
set(string)
> var.admin_cidrs
toset([
  "198.51.100.10/32",
  "203.0.113.0/24",
])
```

> **Note**
> 
> The `type()` function only works inside `terraform console`. It is a learning and debugging tool, so you cannot use it in .tf files.

---

## 4. Structural Types: object and tuple

Sometimes one input needs several values of *different* types. A database needs an engine name (string), a storage size (number) and a Multi AZ switch (bool). A map cannot hold that, because all map values share one type. That is what **object** is for.

```hcl
variable "database" {
  type = object({
    engine         = string
    instance_class = string
    storage_gb     = number
    multi_az       = bool
  })
  description = "Settings for the RDS instance"
}

variable "maintenance_window" {
  type        = tuple([string, number])
  description = "Day of the week and hour in UTC"
}
```

*An object has named attributes, each with its own type. A tuple has a fixed number of positions, each with its own type.*

```hcl
database = {
  engine         = "postgres"
  instance_class = "db.t4g.medium"
  storage_gb     = 100
  multi_az       = true
}

maintenance_window = ["sun", 2]
```

If someone forgets an attribute, Terraform refuses the whole value and names the missing piece. This is the real message when `multi_az` is left out:

```plaintext
Error: Invalid value for input variable

  on terraform.tfvars line 12:
  12: database = {
  13:   engine         = "postgres"
  14:   instance_class = "db.t4g.medium"
  15:   storage_gb     = 100
  16: }

The given value is not suitable for var.database declared at
variables.tf:31,1-20: attribute "multi_az" is required.
```

Tuples are rare in day to day code. Most teams use an object instead, because `var.maintenance_window.day` reads better than `var.maintenance_window[0]`.

![Family tree of Terraform types. A black root node reads Type constraint, the type argument. It splits into three yellow nodes: Primitive, one single value. Collection, many values of the same type. Structural, fixed shape with mixed types. Under Primitive is a white node: string, number, bool, used for a name, a count, on or off. Under Collection: list, set, map, used for zones, CIDRs and tags. Under Structural: object and tuple, used for database settings and pairs.](../images/terraform-variable-types/1796029874652-795550006.png)

*Pick the family first: one value, many of the same kind, or a fixed shape.*

---

## 5. How Terraform Converts Values

Terraform does not demand an exact match. It converts a value when the conversion is safe and obvious. This is why `-var='replica_count=5'` works even though everything on a command line is text.

![Flow of a value through type checking from top to bottom. First the value arrives from tfvars, the -var flag or a TF_VAR_ environment variable. Then type check, compare with the constraint. Then a yellow question node: can it convert, for example 3 written as text. It splits in two. If yes, convert, the text 3 becomes the number 3, and then the black outcome node, code gets a typed value in exactly the declared shape. If no, a grey node: the plan stops and the error points at the input.](../images/terraform-variable-types/1796029881608-815977157.png)

*Conversion happens once, at the door. After that, every expression sees the declared type.*

| Value given | Declared type | What Terraform does |
|---|---|---|
| "4" in a tfvars file | number | Converts it to 4 |
| "false" in a tfvars file | bool | Converts it to false |
| true inside a map | map(string) | Converts it to the string "true" |
| "three" | number | Error: a number is required |
| "ap-south-1a" | list(string) | Error: list of string required, but have string |
| object with an extra key | object({...}) | Drops the extra key without any error |

That last row surprises people. Charvi tested it with an extra `backup_days = 7` attribute in the database value. The plan passed, and `var.database` in the console simply did not contain `backup_days`. A typo like `mutli_az` on an attribute that has a default can therefore vanish quietly, so read your attribute names carefully.

---

## 6. The any Type and When to Avoid It

`any` is a placeholder that says "work the type out from the value". It is not a real type of its own. `list(any)` means "a list of one type, which Terraform will decide". The bare `type = any` accepts a string, a list or an object, which brings back Charvi's original problem.

| Type | Good use | Avoid when |
|---|---|---|
| string | Names, regions, instance types | The value is really a list of names |
| number | Counts, sizes in GB, ports | You need leading zeros, like a PIN |
| bool | Feature switches | There are more than two options |
| list(string) | Ordered zones or subnets | Order does not matter and items are unique |
| set(string) | Unique CIDRs, user names for for_each | You need to read items by index |
| map(string) | Tags and labels | Values have different types |
| object({...}) | A group of related settings | Keys are not known in advance |
| any | Generic wrapper modules | You know the shape, which is almost always |

---

## 7. Charvi's Module, Typed Properly

Here is how Charvi rolled out types to the shared module without breaking six teams.

1. **List the inputs:** run `grep -n 'variable "' variables.tf` to see all 14 variables in one place.
2. **Read real values:** open each team's `terraform.tfvars` and write down the shape every variable really receives.
3. **Add the narrowest type:** `list(string)` for zones, `map(string)` for tags, an `object` for the database block.
4. **Format and check:** run `terraform fmt` and `terraform validate` in the module folder.
5. **Plan every stack:** run `terraform plan` for all six services and confirm each one shows no unexpected changes.
6. **Release a new version:** tag the module as a new minor version so teams upgrade on purpose, not by surprise.

The following Friday, a different developer made the same single zone mistake. This time the plan failed at the input file itself:

```plaintext
Error: Invalid value for input variable

  on terraform.tfvars line 1:
   1: availability_zones = "ap-south-1a"

The given value is not suitable for var.availability_zones declared at
variables.tf:1,1-30: list of string required, but have string.
```

The developer read it, wrapped the value in square brackets, `["ap-south-1a"]`, and the pipeline went green in about 2 minutes. Nobody pinged Charvi.

> 💡 **What changed**
> 
> The module's resources stayed exactly the same. Only the inputs gained types, and that moved every shape error from deep inside main.tf to the exact line a person typed.

---

## 8. Common Myths

**✅ Pros**

- Reality: types catch wrong shapes at the input line, where the person who made the mistake can fix it.
- Reality: Terraform converts safe values like "4" to 4, so types rarely get in the way.
- Reality: object lets one variable hold strings, numbers and bools together with names.
- Reality: any accepts every shape, which is exactly the problem types are meant to solve.

**❌ Cons**

- Myth: types are only documentation and change nothing at runtime.
- Myth: typed variables make Terraform strict and annoying for small projects.
- Myth: when values have different types you must use a map of any.
- Myth: type = any is the safest choice because it never fails.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out the type | Errors appear far away inside resources | Give every variable the narrowest type |
| Using map for mixed settings | Numbers and bools get turned into strings | Use object with a type per attribute |
| Using list where order does not matter | for_each refuses a list of strings | Use set(string), or toset() at the call site |
| Quoting bools in -var, like "false" with quotes | The quotes become part of the value and fail | Write -var='enable_monitoring=false' |
| Misspelling an object attribute | The extra key is dropped without warning | Copy attribute names from the variable block |

---

## 10. Interview Questions on This Topic

Variable types come up in almost every Terraform round, usually right after "what is a module".

| Question | What a strong answer includes |
|---|---|
| Which variable types does Terraform support? | Primitive (string, number, bool), collection (list, set, map), structural (object, tuple), and any |
| list versus set? | List is ordered and allows duplicates; set is unordered, unique, no index, works with for_each |
| map versus object? | Map values share one type and keys are free; object has fixed named attributes with their own types |
| What does any do? | Lets Terraform infer the type from the value, so it gives up the safety of a constraint |
| Why add types at all? | Errors point at the input, safe conversion happens once, modules document themselves |

#### A weak answer and a strong one

> Terraform has string, number and bool, and you can also use lists and maps.

> Terraform has primitive types, collection types like list, set and map where all elements share one type, and structural types like object and tuple with mixed types. I always pick the narrowest one. At my last company an untyped zones variable got a plain string, and the plan failed inside the module with an invalid index error. After we typed it as list(string), the same mistake failed at the tfvars line and anyone could fix it.

The strong answer shows the three families, explains the one rule that separates collections from structural types, and ends with a real failure the candidate understands end to end.

---

## 11. Try This Today

This needs only the Terraform CLI and no cloud account. It takes about 15 minutes.

- **Set up:** create an empty folder and add the `variables.tf` blocks from sections 2, 3 and 4.
- **Add values:** write a `terraform.tfvars` with the values shown above, then run `terraform init` and `terraform plan`.
- **Explore:** run `terraform console` and try `type(var.database)`, `var.admin_cidrs` and `length("ap-south-1a")`.
- **Break it:** change `availability_zones` to a plain string, remove `multi_az`, and pass `-var='replica_count=three'`. Read each error and note which line it points to.

---

## 12. Key Takeaways

- The `type` argument checks every incoming value before Terraform plans anything.
- string, number and bool hold one value; list, set and map hold many values of the same type.
- object and tuple hold a fixed shape with mixed types; object is the one you will use most.
- Terraform converts safe values like "4" to 4, but drops unknown object attributes silently.
- Avoid bare `any`; the narrowest type gives the clearest error at the exact input line.
- Next up is **Default Values**, which shows how to make a variable optional, what `null` and `nullable` do, and how `optional()` fills in object attributes.
