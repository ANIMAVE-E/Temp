# Default Values

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-default-values

Aarav ran DevOps for an edtech company in Hyderabad with about 3 lakh students. Every feature team got its own short lived dev stack from one Terraform module called `web-service`. Spinning up a stack took a single line in a pipeline, and the developers loved it. By September there were 11 dev stacks, each with 2 app servers, so 22 EC2 instances that nobody really looked at.

Then the finance team sent Aarav a screenshot. The AWS bill had jumped by about ₹5.5 lakh in one month, and the cost report blamed *production*. Aarav opened the module and found two lines that explained everything. The variable `instance_type` had `default = "m5.2xlarge"`, copied from the production setup a year earlier. The variable `environment` had `default = "prod"`. Every dev stack that did not pass those two values got a large production sized server and a production tag, so the cost hid inside the prod line for three months.

Nothing was broken. Terraform did exactly what the defaults told it to. This lesson is about choosing defaults so the easy path is also the safe and cheap one.

![Map of this topic. A black header node reads Default Values and points to six parts. Required or optional: the default argument. optional() attributes: defaults inside objects. null and nullable: empty on purpose. Aarav's cloud bill: one default, 22 servers. Precedence: who wins over a default. Interview questions: what they really ask.](../images/terraform-default-values/1796030303820-86484292.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Default Value Is

> 💡 **In one line**
> 
> A default value is the value written in the `default` argument of a `variable` block, which Terraform uses only when the caller does not set that variable in any other way, and a variable without a default is required.

Defaults make a module easy to use. A caller can pass three values instead of thirty and still get a working stack. But every default is also a decision that someone made on behalf of every future user. If that decision is expensive or dangerous, it will be repeated quietly, exactly like Aarav's 22 servers.

![How Terraform picks a value for a variable, from top to bottom. A black node: Terraform needs var.x during plan or apply. A yellow question: did the caller set it, through tfvars, -var, an environment variable or a module argument. If yes, use the caller's value. If no, a second yellow question: is there a default in the variable block. If yes, use the default. If no, a grey node: it is required, so Terraform prompts on a laptop, or fails in CI with -input=false.](../images/terraform-default-values/1796030305573-875355228.png)

*A default is the last resort, not the first choice.*

---

## 2. Required and Optional Variables

A variable with no `default` is **required**. A variable with a `default` is **optional**. That is the whole rule.

```hcl
variable "environment" {
  type        = string
  description = "dev, staging or prod"
}

variable "instance_type" {
  type        = string
  default     = "t3.small"
  description = "EC2 size for the app servers"
}
```

*`environment` is required. `instance_type` is optional and falls back to a small, cheap size.*

Run `terraform plan` on your laptop without setting `environment`, and Terraform asks for it, showing the description:

```plaintext
var.environment
  dev, staging or prod

  Enter a value:
```

In a pipeline there is nobody to type, so always pass `-input=false`. Terraform then fails fast instead of waiting. This is the real message from Terraform 1.x:

```bash
terraform plan -input=false
```

```plaintext
Error: No value for required variable

  on variables.tf line 1:
   1: variable "environment" {

The root module input variable "environment" is not set, and has no default
value. Use a -var or -var-file command line argument to provide a value for
this variable.
```

> **Note**
> 
> Required is a feature, not a nuisance. Make a variable required when there is no value that is safe for everyone, like the environment name, a CIDR range or a domain.

---

## 3. Defaults for Every Type, and the Rules They Follow

Every type from the previous topic can have a default. Empty collections are common, because they mean "nothing extra".

```hcl
variable "replica_count" {
  type    = number
  default = 1
}

variable "enable_deletion_protection" {
  type    = bool
  default = false
}

variable "allowed_cidrs" {
  type    = list(string)
  default = []
}

variable "tags" {
  type = map(string)
  default = {
    managed_by = "terraform"
  }
}
```

Two rules catch people out.

- **A default must be a literal value:** you cannot use `var.`, `local.` or function calls inside `default`.
- **A default must match the type:** Terraform checks it during `terraform validate`, not later.

```hcl
variable "bucket_name" {
  type    = string
  default = "logs-${var.environment}"
}
```

*This fails. Defaults cannot depend on other variables.*

```plaintext
Error: Variables not allowed

  on variables.tf line 3, in variable "bucket_name":
   3:   default = "logs-${var.environment}"

Variables may not be used here.
```

The fix is a `null` default plus a local value. `coalesce()` returns the first argument that is not null, so the caller's name wins when given and the computed name is used otherwise.

```hcl
variable "bucket_name" {
  type    = string
  default = null
}

locals {
  bucket_name = coalesce(var.bucket_name, "acme-logs-${var.environment}")
}

resource "aws_s3_bucket" "logs" {
  bucket = local.bucket_name
  tags   = var.tags
}
```

---

## 4. null Defaults and nullable

Setting a resource argument to `null` is the same as leaving it out. That makes `default = null` the cleanest way to say "use the provider's own behaviour unless the caller asks for something".

```hcl
variable "kms_key_id" {
  type        = string
  default     = null
  description = "Leave empty to use the AWS managed key"
}

variable "log_retention_days" {
  type     = number
  default  = 14
  nullable = false
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/app/${var.environment}/web"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_id
  tags              = var.tags
}
```

*When `kms_key_id` is null, the log group simply has no customer managed key.*

Now the subtle part. By default a variable is `nullable`, which means a caller can pass `null` on purpose and the variable becomes null, *not* the default. Setting `nullable = false` changes that: an explicit null is replaced by the default. Aarav checked both in `terraform console` with this in a tfvars file:

```hcl
replica_count      = null
log_retention_days = null
```

```plaintext
> var.replica_count
tonumber(null)
> var.log_retention_days
14
```

`replica_count` really became null even though its default is 1. `log_retention_days` fell back to 14 because it is not nullable. Use `nullable = false` whenever null would break a resource, such as a count or a retention period.

---

## 5. optional() Attributes Inside Objects

Since Terraform 1.3, an object type can mark attributes as `optional`, with or without their own default. Callers pass only the settings they care about.

```hcl
variable "autoscaling" {
  type = object({
    min_size     = optional(number, 1)
    max_size     = optional(number, 3)
    cpu_target   = optional(number, 60)
    warm_pool    = optional(bool, false)
    schedule_off = optional(string)
  })
  default = {}
}
```

*`default = {}` means the whole object is optional, and each missing attribute gets its own default. `schedule_off` has no default, so it becomes null.*

```hcl
module "web_dev" {
  source      = "./modules/web"
  environment = "dev"
}

module "web_prod" {
  source        = "./modules/web"
  environment   = "prod"
  instance_type = "m7g.large"
  autoscaling = {
    min_size = 3
    max_size = 12
  }
}
```

Running `terraform plan` with outputs for both modules shows the merge clearly. Prod set two attributes and kept the other defaults:

```plaintext
Changes to Outputs:
  + dev_size     = "t3.small"
  + prod_scaling = {
      + cpu_target   = 60
      + max_size     = 12
      + min_size     = 3
      + schedule_off = null
      + warm_pool    = false
    }
```

---

## 6. Where Defaults Sit in Variable Precedence

A default is the weakest source of a value. Terraform loads the others in a fixed order, and a later source overrides an earlier one.

![Variable precedence from weakest at the top to strongest at the bottom. First the default in the variable block, used only if nothing else sets the value. Then a TF_VAR_ environment variable, for example TF_VAR_instance_type. Then terraform.tfvars, followed by terraform.tfvars.json. Then any *.auto.tfvars files, read in alphabetical order, highlighted in yellow. Last and strongest, in black, the -var and -var-file flags, where the last one on the command line wins.](../images/terraform-default-values/1796030307062-987957244.png)

*Each step down overrides the step above it.*

| Source | Example | Good for |
|---|---|---|
| default | default = "t3.small" | A safe value for every caller |
| Environment variable | export TF_VAR_instance_type=t3.medium | CI secrets and one off runs |
| terraform.tfvars | Loaded automatically from the working folder | Values for this one root module |
| *.auto.tfvars | region.auto.tfvars | Splitting values into small files |
| -var-file | -var-file=prod.tfvars | Choosing an environment per run |
| -var | -var='replica_count=4' | A quick override while testing |

You can see an environment variable win over the default with one command. Only the matching line of the plan is shown here:

```bash
TF_VAR_instance_type=t3.medium terraform plan -input=false -var environment=dev
```

```plaintext
      + instance_type = "t3.medium"
```

---

## 7. Aarav's Fix, Step by Step

Aarav did not just change one number. The goal was that a new dev stack would be cheap and correctly labelled even if a developer passed nothing at all.

1. **Find risky defaults:** run `grep -n -A3 'default' variables.tf` in the module and list every default that costs money or touches production.
2. **Make identity required:** remove `default = "prod"` from `environment`, so every stack must say what it is.
3. **Pick a cheap default:** change `instance_type` to `"t3.small"` and `replica_count` to 1.
4. **Be explicit in production:** put `instance_type = "m7g.large"` and the bigger autoscaling numbers in `prod.tfvars`.
5. **Plan everything:** run `terraform plan -input=false` for prod first and confirm it shows no changes, then for each dev stack.
6. **Apply dev stacks:** each plan showed an in place update of instance_type from m5.2xlarge to t3.small, which stops and starts the server, so Aarav applied them team by team in a quiet hour.

```hcl
environment        = "prod"
instance_type      = "m7g.large"
replica_count      = 4
log_retention_days = 90

autoscaling = {
  min_size = 3
  max_size = 12
}
```

*prod.tfvars after the change. Production no longer depends on any default for its size.*

The next month, the 22 dev servers together cost under ₹40,000, and the cost report finally showed dev spend under dev. Two dev stacks that still had no `environment` value failed their plan with *No value for required variable*, and their teams fixed them in minutes.

> 💡 **What changed**
> 
> Before, the default was the most powerful and most expensive option. After, the default was the smallest safe option, and anything big had to be asked for by name in a file that people review.

---

## 8. Common Myths

**✅ Pros**

- Reality: a variable with no default is a deliberate choice that forces callers to decide.
- Reality: an explicit null overrides the default unless the variable has nullable = false.
- Reality: defaults must be literal values; derived values belong in locals with coalesce().
- Reality: passing a map replaces the default map completely; merge them in a local.

**❌ Cons**

- Myth: every variable should have a default so the module never fails.
- Myth: passing null always gives you the default value.
- Myth: you can build a default from another variable, like logs-${var.environment}.
- Myth: a tags map from the caller is added on top of the default tags.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying production sizes into defaults | Every small stack pays for big servers | Default to the smallest safe size |
| Giving environment a default | Stacks get the wrong name and tags | Keep identity variables required |
| Running plan in CI without -input=false | The job waits for input that never comes | Always pass -input=false in pipelines |
| Using var. inside default | Validate fails with Variables not allowed | Default to null and use coalesce() in locals |
| Expecting map defaults to merge | The caller's map wipes out managed_by | Use merge(local.base_tags, var.tags) |

---

## 10. Interview Questions on This Topic

Defaults show up when interviewers ask how you design reusable modules.

| Question | What a strong answer includes |
|---|---|
| How do you make a variable required? | Leave out default; Terraform prompts or fails with -input=false |
| Can a default use another variable? | No, it must be a literal; use a null default and a local with coalesce() |
| What does nullable = false do? | An explicit null is replaced by the default instead of passing through |
| What is optional() in an object type? | Attributes callers may skip, with their own defaults, since Terraform 1.3 |
| Default versus tfvars, which wins? | Default is weakest; env vars, tfvars, auto.tfvars and -var override it in that order |

#### A weak answer and a strong one

> I give every variable a default so the module always works and nobody gets errors.

> I give a default only when one value is safe for every caller, and I pick the cheapest safe one. Identity values like environment stay required. For derived values I default to null and compute them in locals with coalesce. In one project a default of m5.2xlarge put 22 dev servers on production sizes, and moving to t3.small with explicit prod values cut that spend by over 90 percent.

The strong answer treats defaults as a design decision, shows the null and coalesce pattern, and backs it with a real cost result.

---

## 11. Try This Today

This runs with only the Terraform CLI. No cloud account is needed, because outputs alone can be planned.

- **Set up:** create `modules/web/variables.tf` with the variables from sections 2 to 5 and an output that returns them.
- **Call it twice:** add the `web_dev` and `web_prod` module blocks, run `terraform init` and `terraform plan`, and compare the outputs.
- **Test null:** put `replica_count = null` and `log_retention_days = null` in a tfvars file and check both in `terraform console`.
- **Test precedence:** set `TF_VAR_instance_type`, then also pass `-var`, and see which value wins each time.

---

## 12. Key Takeaways

- A variable with a `default` is optional; without one it is required.
- Use `-input=false` in pipelines so missing required values fail fast.
- Defaults must be literal and must match the type; compute derived values in locals.
- An explicit null wins over the default unless the variable sets `nullable = false`.
- `optional()` lets object attributes have their own defaults, and the default is the weakest value source.
- Next up is **Variable Validation**, which adds rules that reject bad values, like an unknown instance type, before Terraform touches your cloud.
