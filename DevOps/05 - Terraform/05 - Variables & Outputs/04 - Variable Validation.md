# Variable Validation

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-variable-validation

Saanvi was the SRE for a payments startup in Chennai that processed about 9 lakh UPI transactions a day. Staging was rebuilt from Terraform every Friday so that testers started each week on a clean copy. One Friday a new teammate updated `staging.tfvars` by hand and typed `environment = "Staging"` with a capital S and `instance_type = "t3.mircro"` with two letters swapped.

`terraform plan` looked fine, because both values were valid strings. `terraform apply` ran for 11 minutes. It created the VPC, three subnets, a NAT gateway and a PostgreSQL RDS instance. Then two calls failed: S3 rejected the bucket name `Staging-payments-logs` because bucket names must be lowercase, and EC2 rejected the unknown instance type. Saanvi spent the next 40 minutes working out what was half built, while the NAT gateway and the database kept billing and the test team waited.

Both mistakes were obvious to a human. Terraform simply had no rule that said so. This lesson shows how Saanvi added those rules, so the same typos now fail in about 3 seconds, before anything is created.

![Map of this topic. A black header node reads Variable Validation and points to six parts. The validation block: condition and message. Other checks: precondition and check blocks. contains and regex: allowed values and patterns. Saanvi's rebuild: from 11 minutes to 3 seconds. Lists and CIDRs, and rules across variables. Interview questions: what they really ask.](../images/terraform-variable-validation/1796030522976-932971650.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Variable Validation Is

> 💡 **In one line**
> 
> Variable validation is a `validation` block inside a `variable` block, with a `condition` that must be true and an `error_message` to show when it is false, so Terraform rejects a bad value before it plans or touches any cloud resource.

Types from the earlier lesson check the *shape* of a value: is it a string, a number, a list. Validation checks the *meaning*: is this string one of our environments, is this number a retention period CloudWatch accepts, is this CIDR big enough. A value can have a perfect type and still be wrong, like `"t3.mircro"`.

```hcl
variable "environment" {
  type        = string
  description = "dev, staging or prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of dev, staging or prod, in lowercase."
  }
}
```

*`contains()` returns true only if the value is in the list, and the check is case sensitive, so "Staging" fails.*

---

## 2. How a Validation Block Works

- **condition:** any expression that returns `true` or `false`. It must refer to the variable itself.
- **error_message:** the text people see when the condition is false. Write a full sentence that says what a good value looks like. You can use interpolation such as `${var.instance_type}`.
- **Several blocks:** a variable can have more than one `validation` block. Terraform runs all of them and reports every one that fails.
- **Other references:** since Terraform 1.9, a condition can also refer to other variables, locals and data sources. Before that, it could only use its own variable.

![How Terraform validates one input, from top to bottom. A value arrives from tfvars, a -var flag or a module call. Then the type check asks whether it is the right shape. Then a yellow node: run every validation block, where each condition gives true or false. If all are true, a black node: the plan carries on. If any is false, a grey node: Terraform shows the error_message and stops.](../images/terraform-variable-validation/1796030524246-190281592.png)

*Types check the shape first. Validation then checks the meaning.*

The rules run against real values at the start of `terraform plan` and `terraform apply`. Nothing is sent to AWS, Azure or GCP until every rule passes. `terraform validate` only checks that the rules are written correctly. In Saanvi's tests on Terraform 1.17 it even passed with a bad default of `"t3.mircro"`, because it does not evaluate input values.

---

## 3. Allowed Values With contains()

The simplest and most common rule is a fixed list of allowed values. It suits environments, regions, tiers and any number that only has a few valid choices.

```hcl
variable "log_retention_days" {
  type    = number
  default = 30

  validation {
    condition     = contains([7, 14, 30, 60, 90, 365], var.log_retention_days)
    error_message = "log_retention_days must be one of 7, 14, 30, 60, 90 or 365."
  }
}
```

*CloudWatch Logs accepts only fixed retention periods. This team also chose to allow just six of them.*

On Terraform 1.17, passing 45 gives this error at plan time. Notice that it shows the bad value and the exact rule that rejected it:

```plaintext
Error: Invalid value for variable

  on staging.tfvars line 4:
   4: log_retention_days = 45
    ├────────────────
    │ var.log_retention_days is 45

log_retention_days must be one of 7, 14, 30, 60, 90 or 365.

This was checked by the validation rule at variables.tf:40,3-13.
```

---

## 4. Patterns With regex() and can()

When the list of good values is long or follows a pattern, use a regular expression. `regex()` throws an error when there is no match, so wrap it in `can()`, which turns "no error" into `true` and "error" into `false`.

```hcl
variable "instance_type" {
  type    = string
  default = "t3.small"

  validation {
    condition     = can(regex("^(t3|t4g|m7g)\\.(micro|small|medium|large|xlarge)$", var.instance_type))
    error_message = "instance_type must be a t3, t4g or m7g size from micro to xlarge, got \"${var.instance_type}\"."
  }
}

variable "ami_id" {
  type = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]{8,17}$", var.ami_id))
    error_message = "ami_id must look like ami-0abc12345def67890."
  }
}
```

*Inside an HCL string, a backslash is doubled, so `\\.` means a literal dot in the pattern.*

```plaintext
Error: Invalid value for variable

  on staging.tfvars line 2:
   2: instance_type      = "t3.mircro"
    ├────────────────
    │ var.instance_type is "t3.mircro"

instance_type must be a t3, t4g or m7g size from micro to xlarge, got
"t3.mircro".

This was checked by the validation rule at variables.tf:15,3-13.
```

> **Note**
> 
> An allow list of instance families doubles as a cost guardrail. Nobody can start a large GPU or memory heavy server in staging by accident, because the rule refuses it before AWS ever sees the request.

---

## 5. Lists, CIDRs and Rules Across Variables

#### Every item in a list

Combine a `for` expression with `alltrue()` to check every element. An empty list passes, which is usually what you want.

```hcl
variable "alert_emails" {
  type    = list(string)
  default = []

  validation {
    condition     = alltrue([for e in var.alert_emails : can(regex("^[^@\\s]+@[^@\\s]+\\.[a-z]{2,}$", e))])
    error_message = "Every entry in alert_emails must look like name@example.com."
  }
}
```

#### CIDR blocks with two rules

`cidrhost()` fails on anything that is not a valid CIDR, so `can(cidrhost(...))` is a neat validity test. A second block then enforces a team rule about size.

```hcl
variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block such as 10.20.0.0/16."
  }

  validation {
    condition     = try(tonumber(split("/", var.vpc_cidr)[1]) <= 20, false)
    error_message = "vpc_cidr must be /20 or larger so every subnet has room to grow."
  }
}
```

#### Optional values that may be null

```hcl
variable "kms_key_arn" {
  type    = string
  default = null

  validation {
    condition     = var.kms_key_arn == null || can(regex("^arn:aws:kms:", var.kms_key_arn))
    error_message = "kms_key_arn must be null or a KMS key ARN."
  }
}
```

*Allow null first. `can()` keeps the second half safe even when the value is null.*

#### Comparing two variables

```hcl
variable "min_size" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 6

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size (${var.max_size}) must be greater than or equal to min_size (${var.min_size})."
  }
}
```

*This needs Terraform 1.9 or later. On older versions the condition may only refer to its own variable.*

```plaintext
Error: Invalid value for variable

  on staging.tfvars line 7:
   7: max_size           = 2
    ├────────────────
    │ var.max_size is 2
    │ var.min_size is 4

max_size (2) must be greater than or equal to min_size (4).

This was checked by the validation rule at variables.tf:65,3-13.
```

---

## 6. Validation, Preconditions and check Blocks

Some rules cannot be checked from the input alone. Whether an AMI is built for ARM or x86 needs a lookup in AWS. Terraform has three other tools for those cases, and each runs at a different moment.

![Where each kind of check runs, from earliest at the top to latest at the bottom. First, in yellow, variable validation, which checks inputs before any planning. Then a precondition, which runs before a resource is planned. Then a postcondition, which runs after a resource's values are known. Last, in black, a check block, which only warns and never blocks.](../images/terraform-variable-validation/1796030525466-145237562.png)

*Catch a problem at the earliest step that has enough information to see it.*

| Tool | Where you write it | What it can see | If it fails |
|---|---|---|---|
| validation | Inside a variable block | The variable, and since 1.9 other values | Plan stops with an error |
| precondition | lifecycle block of a resource, data source or output | Inputs, data sources, other resources | That object fails with an error |
| postcondition | lifecycle block of a resource or data source | The object's own results, through self | That object fails with an error |
| check block | Top level check block with assert | Anything in the configuration | Warning only, the run continues |

```hcl
locals {
  wants_arm = can(regex("^(t4g|m7g)\\.", var.instance_type))
}

data "aws_ami" "app" {
  filter {
    name   = "image-id"
    values = [var.ami_id]
  }
}

resource "aws_instance" "app" {
  ami           = data.aws_ami.app.id
  instance_type = var.instance_type

  lifecycle {
    precondition {
      condition     = data.aws_ami.app.architecture == (local.wants_arm ? "arm64" : "x86_64")
      error_message = "AMI ${var.ami_id} is ${data.aws_ami.app.architecture}, which does not fit ${var.instance_type}."
    }
  }
}

check "app_running" {
  assert {
    condition     = aws_instance.app.instance_state == "running"
    error_message = "The app server is not in the running state."
  }
}
```

*Validation checks that ami_id looks right. The precondition checks that the real image matches the instance type. The check block keeps watching after apply.*

---

## 7. Saanvi's Staging Rebuild, Replayed

Saanvi added rules to the staging module over one afternoon, in this order.

1. **Collect past failures:** go through the last few failed applies and list which input caused each one.
2. **Write one rule per failure:** lowercase environment, allowed instance families, retention periods, CIDR size and email format.
3. **Write helpful messages:** every `error_message` names the variable and shows an example of a good value.
4. **Run terraform validate:** it catches syntax mistakes in the rules themselves.
5. **Plan with the real tfvars:** make sure today's good values for dev, staging and prod still pass every rule.
6. **Plan with a bad file:** keep a `bad.tfvars` full of known mistakes and confirm that every rule fires.

```bash
terraform validate
terraform plan -input=false -var-file=staging.tfvars
terraform plan -input=false -var-file=bad.tfvars 2>&1 | grep -c 'Error: Invalid value'
```

*The last line counts how many rules rejected the bad file.*

```plaintext
Success! The configuration is valid.

Changes to Outputs:
  + checked = {
      + environment   = "staging"
      + instance_type = "t3.medium"
      + vpc_cidr      = "10.30.0.0/16"
    }

6
```

This output is trimmed from Saanvi's test folder on Terraform 1.17. The good file plans cleanly, and the bad file, which has six deliberate mistakes, produces exactly six validation errors.

Three weeks later, another teammate typed `environment = "Staging"` again. This time the plan failed in about 3 seconds with *environment must be one of dev, staging or prod, in lowercase*. Nothing was created, nothing needed cleaning up, and the rebuild finished on time.

> 💡 **What changed**
> 
> The typos did not stop happening. People will always make them. What changed is where they were caught: at the input, in seconds, with a message that said exactly what to type, instead of halfway through an 11 minute apply.

---

## 8. Common Myths

**✅ Pros**

- Reality: the type only checks shape; "t3.mircro" is a perfectly valid string.
- Reality: validation runs before any API call, so a bad input creates nothing at all.
- Reality: since Terraform 1.9, a condition can compare two variables, like max_size and min_size.
- Reality: a check block only warns; use validation or a precondition to really stop a run.

**❌ Cons**

- Myth: if a variable has a type, it does not need validation.
- Myth: the cloud API will reject bad values anyway, so validation is extra work.
- Myth: a validation condition can never look at any other variable.
- Myth: a failing check block stops terraform apply.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using regex() without can() | A non match throws a confusing function error | Wrap it: can(regex(pattern, value)) |
| Vague messages like "invalid value" | People still have to read the module code | Name the variable and show a good example |
| Forgetting null on optional variables | The rule rejects the default of null | Start with var.x == null \|\| ... |
| Validating things only AWS knows | The rule cannot see real AMIs or subnets | Use a precondition with a data source |
| Never testing the rules | A typo in a rule lets bad values through | Keep a bad.tfvars and plan it in CI |

---

## 10. Interview Questions on This Topic

Validation questions usually come up when the interviewer asks how you make modules safe for other teams.

| Question | What a strong answer includes |
|---|---|
| How do you restrict a variable to a few values? | A validation block with contains() and a clear error_message |
| Why wrap regex() in can()? | regex() errors on no match; can() turns that into false |
| Type constraint versus validation? | Type checks shape; validation checks meaning, like allowed values or formats |
| Can validation compare two variables? | Yes since Terraform 1.9; earlier only its own variable |
| Validation versus precondition versus check? | Input time, before a resource, warn only; pick the earliest that has the data |

#### A weak answer and a strong one

> Validation is used to validate variables so that wrong values are not allowed.

> A validation block has a condition and an error_message, and Terraform runs it before planning, so a bad input never reaches the cloud API. I use contains() for fixed lists, can(regex()) for patterns, and alltrue with a for expression for lists. Anything that needs real cloud data, like an AMI's architecture, goes in a precondition. After we added rules for environment and instance type, a typo that once left staging half built for 40 minutes started failing at plan in seconds.

The strong answer explains when validation runs, names the functions, separates validation from preconditions, and shows a measurable result.

---

## 11. Try This Today

This needs only the Terraform CLI. Outputs alone are enough to see every rule fire, so no cloud account is used.

- **Set up:** put the variables from sections 1 to 5 in `variables.tf` and add an output that returns a few of them.
- **Good file:** write a `staging.tfvars` with valid values, run `terraform init`, then `terraform plan -input=false -var-file=staging.tfvars`.
- **Bad file:** copy it to `bad.tfvars`, add one mistake per variable, plan again and count the errors.
- **Stretch:** set `max_size` lower than `min_size` and read the message, then check your Terraform version with `terraform version`.

---

## 12. Key Takeaways

- A `validation` block has a `condition` and an `error_message`, and runs before any cloud call.
- Types check shape; validation checks meaning, like allowed values, patterns and sizes.
- Use `contains()` for fixed lists, `can(regex())` for patterns and `alltrue()` with `for` for lists.
- Since Terraform 1.9, conditions can compare variables; for real cloud data, use a precondition.
- Write messages that name the variable and show a good value, and test the rules with a bad tfvars file.
- Next up is **Variable Files (.tfvars)**, which shows how to keep separate values for dev, staging and prod and how Terraform loads each file.
