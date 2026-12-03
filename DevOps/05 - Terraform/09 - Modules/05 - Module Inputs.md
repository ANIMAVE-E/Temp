# Module Inputs

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-inputs

Aarav ran the platform team at an edtech company in Hyderabad. Nine product teams launched their EC2 servers through one shared Terraform module called `app-server`. The module asked for 19 required inputs, and most callers copied a block from an old repo and changed a few values until plan stopped complaining.

On a Sunday during an online exam, the exam service went down for 47 minutes and nobody was paged. The cause took a day to find. The exam team had passed `environment = "prd"` instead of `"prod"`. The module accepted any string, tagged the servers `Environment=prd`, and the alarm setup that only watched `prod` servers simply skipped them. Two weeks later finance asked why dev was so expensive. The module defaulted to `m6i.xlarge`, so 14 dev servers that needed a `t3.small` were costing about ₹1.5 lakh a month extra.

Both problems came from inputs that were badly designed, not from bad engineers. This lesson shows how module inputs work, from the variable block to validation, and how Aarav redesigned them so a typo fails at plan time instead of during an exam.

![Map of this topic. A black header node, Module Inputs, points to six parts. The variable block, type, default and description. Validation rules, which catch bad values at plan. How values travel, from the root to the module block. Aarav's redesign, 19 inputs down to 4. Types and optional, objects with defaults. And interview questions, what they really ask.](../images/terraform-module-inputs/1796031238713-43782362.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Module Input Is

> 💡 **In one line**
> 
> A module input is a variable block declared inside a module, whose value is set by the caller as an argument in the module block, with a type, an optional default and optional validation rules that decide what values are allowed.

You already know variables from the root module, where values come from `terraform.tfvars`, `-var` flags or `TF_VAR_` environment variables. Inside a child module the same `variable` block becomes an input, but there is one big difference: the **only** way to give it a value is the matching argument in the `module` block that calls it.

Inputs are the public interface of a module. Callers should not need to read `main.tf`. They should look at the inputs, understand what each one means and get a clear error when they pass something wrong.

---

## 2. How a Value Travels Into a Module

![How a value reaches a module, in two rows. First row: tfvars or a -var flag sets environment to dev, which fills the root variable var.environment, which is passed in the module block as environment = var.environment, highlighted in yellow. Second row: the module variable, in yellow, applies its type, default and validation, then the value reaches the resource, aws_instance.this tags, shown in black.](../images/terraform-module-inputs/1796031241033-911484885.png)

*A tfvars file never reaches a child module directly. The module block is the only door.*

Here is the dev root module calling Aarav's redesigned module. Every line inside the module block, apart from `source`, sets one input.

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "api" {
  source = "../../modules/app-server"

  name        = "lms-api"
  environment = "dev"
  ami_id      = "ami-0f58b397bc5c1f2e8"
  subnet_id   = "subnet-0c1a2b3d4e5f60718"

  root_volume = {
    size_gb = 50
  }

  extra_tags = {
    Team = "learning"
  }
}
```

*envs/dev/main.tf. The AMI and subnet IDs are examples; use ones from your own account.*

Meta arguments such as `source`, `version`, `count`, `for_each`, `providers` and `depends_on` share the same block but are not inputs. Terraform reserves those names, so a module cannot declare a variable called `count` or `source`.

---

## 3. The Variable Block, Argument by Argument

| Argument | What it does | When to use it |
|---|---|---|
| type | Constrains and converts the value, such as string, list(string) or object | Always; untyped inputs accept anything |
| default | Value used when the caller passes nothing; makes the input optional | When a safe, cheap value works for most callers |
| description | Shown in docs and tools like terraform-docs | Always |
| validation | Condition plus error_message checked before plan continues | When some values are wrong, such as unknown environments |
| nullable | false means passing null falls back to the default | Maps, lists and objects you merge or loop over |
| sensitive | Hides the value in plan and apply output | Passwords and tokens (still stored in state) |
| ephemeral | Value is never written to state or plan files, Terraform 1.10 and later | Short lived secrets passed to ephemeral friendly arguments |

Here are the first inputs of the redesigned module. Required inputs have no default; optional ones have a safe default.

```hcl
variable "name" {
  description = "Service name, used in the Name tag"
  type        = string
}

variable "environment" {
  description = "One of dev, staging or prod"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of dev, staging or prod."
  }
}

variable "ami_id" {
  description = "AMI to launch"
  type        = string
}

variable "subnet_id" {
  description = "Subnet for the instance"
  type        = string

  validation {
    condition     = startswith(var.subnet_id, "subnet-")
    error_message = "subnet_id must be a subnet ID that starts with subnet-."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}
```

*modules/app-server/variables.tf, part one*

---

## 4. Required, Optional and Typos

Terraform checks module arguments before it plans anything. Each mistake has its own error. These outputs are from `terraform plan` on Terraform 1.x; line numbers depend on your file.

#### A required input is missing

```plaintext
Error: Missing required argument

  on main.tf line 5, in module "api":
   5: module "api" {

The argument "subnet_id" is required, but no definition was found.
```

#### An argument name the module does not declare

```plaintext
Error: Unsupported argument

  on main.tf line 12, in module "api":
  12:   instance_size = "t3.micro"

An argument named "instance_size" is not expected here.
```

This second error is useful. If you misspell an optional input, Terraform refuses it instead of quietly using the default. There is no way to pass extra, unknown values into a module.

> **Note**
> 
> Overrides are simple: a value in the module block always wins over the module's default. The default is used only when the argument is left out, or when it is set to null on an input declared with `nullable = false`.

---

## 5. Types and Optional Object Attributes

Related settings belong together. Instead of three separate inputs for disk size, type and encryption, use one object. Since Terraform 1.3, `optional()` lets each attribute have its own default, so callers set only what they want to change.

```hcl
variable "root_volume" {
  description = "Root disk settings"
  type = object({
    size_gb = optional(number, 20)
    type    = optional(string, "gp3")
  })
  default  = {}
  nullable = false

  validation {
    condition     = var.root_volume.size_gb >= 8 && var.root_volume.size_gb <= 500
    error_message = "root_volume.size_gb must be between 8 and 500."
  }
}

variable "extra_tags" {
  description = "Extra tags merged into every resource"
  type        = map(string)
  default     = {}
  nullable    = false
}
```

*modules/app-server/variables.tf, part two*

And the resource that uses them:

```hcl
resource "aws_instance" "this" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id

  root_block_device {
    volume_size = var.root_volume.size_gb
    volume_type = var.root_volume.type
  }

  tags = merge(var.extra_tags, {
    Name        = "${var.name}-${var.environment}"
    Environment = var.environment
  })
}
```

*modules/app-server/main.tf*

The dev caller passed only `size_gb = 50`. Terraform fills `type` from the optional default. A trimmed plan excerpt shows the result; a real plan lists many more attributes.

```plaintext
  # module.api.aws_instance.this will be created
  + resource "aws_instance" "this" {
      + ami           = "ami-0f58b397bc5c1f2e8"
      + instance_type = "t3.small"
      + subnet_id     = "subnet-0c1a2b3d4e5f60718"
      + tags          = {
          + "Environment" = "dev"
          + "Name"        = "lms-api-dev"
          + "Team"        = "learning"
        }

      + root_block_device {
          + volume_size = 50
          + volume_type = "gp3"
        }
    }
```

Types also convert values where they safely can. The string `"50"` becomes the number 50. A value that cannot convert stops the run:

```plaintext
Error: Invalid value for input variable

  on main.tf line 13, in module "api":
  13:   root_volume = { size_gb = "fifty" }

The given value is not suitable for module.api.var.root_volume declared at
../../modules/app-server/variables.tf:37,1-23: a number is required.
```

---

## 6. Validation Blocks Catch Bad Values Early

![Decision flow for one module input, from top to bottom. First, in yellow: is a value passed in the module block? If no, a second yellow question: is a default declared? If no default, a grey error: Missing required argument. If a value was passed or a default exists, the value is converted to its type, such as string, number or object. Then a yellow question: do the validation rules pass? If no, a grey error: Invalid value for variable. If yes, a black node: var.name is ready and used by resources.](../images/terraform-module-inputs/1796031242396-869620470.png)

*Every input goes through the same checks before a single resource is planned.*

A validation block has a `condition` that must be true and an `error_message` shown when it is false. You can add several blocks to one variable. Since Terraform 1.9, a condition may also refer to other variables in the same module, such as checking that a maximum is not below a minimum.

This is the error the exam team would have seen with `"prd"`:

```plaintext
Error: Invalid value for variable

  on main.tf line 9, in module "api":
   9:   environment = "prd"
    ├────────────────
    │ var.environment is "prd"

environment must be one of dev, staging or prod.

This was checked by the validation rule at ../../modules/app-server/variables.tf:10,3-13.
```

The run stops at plan, in the pull request pipeline, before any server exists. Write error messages as full sentences that say what is allowed, because the caller sees nothing else.

> 💡 **Inputs are a contract**
> 
> Every input you add is something every caller must understand and something you must keep working in future versions. A required input with validation is a promise that bad values never reach AWS. A default is a promise that the cheap, safe choice happens when nobody thinks about it. Design inputs for the person who calls the module at 6 PM on a Friday.

---

## 7. Aarav's Module, Redesigned

1. **List every input and who changes it.** Of the 19, only 4 differed between callers: name, environment, AMI and subnet.
2. **Make those 4 required** and give everything else a default.
3. **Pick cheap defaults:** `t3.small` and a 20 GB gp3 disk. Prod sets bigger values on purpose.
4. **Group related settings** into objects with `optional()`, which removed 6 loose disk and tag inputs.
5. **Add validation** for environment, subnet ID format and disk size.
6. **Release it as a new version** and plan every caller; the exam team's plan failed on "prd" until they fixed it.

The results showed up within a month. The 14 dev servers moved to the `t3.small` default and the extra ₹1.5 lakh a month disappeared from the bill. The exam team's servers are tagged `prod`, the alarms watch them, and a typo in environment now fails in the pull request instead of during an exam.

---

## 8. Common Myths

**✅ Pros**

- Reality: tfvars and TF_VAR values reach only the root; a child module gets values from its module block.
- Reality: a misspelled argument fails with Unsupported argument, it is never silently ignored.
- Reality: sensitive hides values in CLI output, but they are still stored in state.
- Reality: fewer, well grouped inputs make a module easier to call and safer to change.

**❌ Cons**

- Myth: TF_VAR_environment sets the environment input of every module.
- Myth: a typo in an optional argument just falls back to the default.
- Myth: sensitive = true keeps a password out of the state file.
- Myth: exposing every resource argument as an input makes a module more flexible.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Free text inputs for fixed choices | Typos like prd slip through and break tagging or alarms | Add a validation block with contains() |
| Expensive defaults | Every caller who forgets pays for a large instance | Default to the cheapest safe value |
| No type on a variable | Any value is accepted and fails late inside a resource | Always declare a type |
| Many loose related inputs | Callers must set five values to change one disk | Use one object with optional() attributes |
| Merging a map that can be null | merge() fails when a caller passes null | Set nullable = false with a default of {} |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pass values into a module? | Arguments in the module block; tfvars and TF_VAR reach only the root |
| What makes an input required? | No default; missing it gives Missing required argument |
| How do you restrict allowed values? | validation block with condition and error_message, checked at plan |
| What does optional() do? | Lets object attributes be left out, with an optional default, since Terraform 1.3 |
| Does sensitive protect secrets fully? | No, it hides output only; state still holds the value, so protect state or use ephemeral |

#### A weak answer and a strong one

> Module inputs are variables. You give them a default and pass values with tfvars.

> Inputs are variable blocks inside the module, and the caller sets them only through module block arguments. I keep required inputs to the few that truly differ per caller, give the rest cheap defaults, group related settings into objects with optional(), and add validation so bad values fail at plan. At my last job a validation rule on environment stopped a prd typo that had earlier hidden servers from our alarms.

The strong answer gets the tfvars detail right, shows design thinking and links validation to a real outage.

---

## 11. Try This Today

About 30 minutes, free, and no cloud account needed, because `terraform_data` is built into Terraform.

- **Build a module:** in `mod/variables.tf`, copy the `environment` and `root_volume` inputs from this lesson. In `mod/main.tf`, add a `terraform_data` resource with `input = var.root_volume`.
- **Call it:** in `root/main.tf`, add a module block with `source = "../mod"`, run `terraform init` and `terraform plan`.
- **Break it four ways:** leave out environment, pass "prd", misspell an argument name and pass `size_gb = "fifty"`. Read each error.
- **Watch defaults fill in:** pass `root_volume = { size_gb = 50 }` and see type = gp3 appear in the plan.

---

## 12. Key Takeaways

- A module input is a variable block in the module, set only by the caller's module block.
- No default means required; a misspelled argument fails with Unsupported argument.
- Types convert or reject values, and optional() gives object attributes their own defaults.
- Validation blocks stop bad values like prd at plan time with your own error message.
- Keep required inputs few, defaults cheap, and remember sensitive values still live in state.
- Next up is **Module Outputs**, which covers how a module hands values like IDs and addresses back to the code that calls it.
