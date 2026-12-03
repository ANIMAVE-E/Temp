# Input Variables

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-input-variables

Kartik was the DevOps engineer at a direct to consumer ethnic wear brand in Jaipur. The Terraform code for the web tier lived in three folders, `dev`, `staging` and `prod`. Each folder had its own copy of `main.tf`, and the only differences were about a dozen hard coded values: instance size, server count, AMI, subnets and names. The files were 95% identical, which is exactly why nobody could tell them apart at a glance.

Two days before the Diwali sale, the plan was to move prod from 2 `t3.small` servers to 6 `m6i.large` servers. A teammate made the change, the pull request was approved, and the apply went through. It went through in the staging folder. Prod stayed at two small servers. At 8 PM, when the sale opened, checkout response times climbed past 7 seconds and stayed there for 35 minutes until Kartik spotted the mistake and scaled prod by hand from the console. The marketing team estimated about ₹4 lakh of abandoned carts.

The fix was not more careful copy pasting. It was to have one copy of the code and feed it different values from outside. In Terraform, those values come in through **input variables**.

![Map of this topic. A black header node, Input Variables, points to six parts in a dashed box. The core idea, one codebase with many values. Precedence, which value wins. The variable block, with type, default and description. Kartik's sale fix, tfvars per environment. Ways to set values, flags, files and TF_VAR_. And interview questions, what they really ask.](../images/terraform-input-variables/1796030703366-407138710.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Input Variables Are

> 💡 **In one line**
> 
> Input variables are the named parameters of a Terraform module, declared with a `variable` block and read as `var.name`, that let the same code create different infrastructure depending on values supplied from outside at plan time.

Think of a Terraform module as a function and input variables as its arguments. The code describes *how* to build a web tier. The variables decide *how big*, *where* and *with which names*. Change the values and the same code builds dev, staging or prod.

Every folder you run Terraform in is a **root module**, and its variables are filled from the command line, files or environment variables. Child modules that you call with a `module` block get their variables from the arguments in that block. Either way, the declaration looks the same.

> If two environments differ only in values, they should share code and differ only in variables.

---

## 2. Declaring a Variable

By convention variables live in a file called `variables.tf`. Terraform reads every `.tf` file in the folder, so the name is for humans, not for Terraform.

```hcl
variable "env" {
  description = "Environment name: dev, staging or prod"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the web tier"
  type        = string
  default     = "t3.small"
}

variable "desired_capacity" {
  description = "How many web servers the autoscaling group keeps running"
  type        = number
  default     = 2
}

variable "ami_id" {
  description = "AMI for the web servers"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the web tier"
  type        = list(string)
}
```

*variables.tf. env, ami_id and subnet_ids have no default, so they are required.*

| Argument | What it does | Covered in depth |
|---|---|---|
| description | Explains the variable in prompts, docs and code review | This topic |
| type | Rejects values of the wrong shape, like text for a number | Variable Types |
| default | Makes the variable optional; without it the value is required | Default Values |
| validation | Custom rules with your own error message | Variable Validation |
| sensitive | Hides the value in plan and apply output | Sensitive Variables |
| nullable | Set to false so null can never be passed in | Default Values |
| ephemeral | Terraform 1.10 and later: value is never written to state or plan files | Sensitive Variables |

---

## 3. Using Variables in Your Code

You read a variable with `var.` followed by its name. It can be used anywhere an expression is allowed, including inside strings.

```hcl
resource "aws_launch_template" "web" {
  name_prefix   = "web-${var.env}-"
  image_id      = var.ami_id
  instance_type = var.instance_type
}

resource "aws_autoscaling_group" "web" {
  name                = "web-${var.env}"
  min_size            = var.desired_capacity
  max_size            = var.desired_capacity * 2
  desired_capacity    = var.desired_capacity
  vpc_zone_identifier = var.subnet_ids

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
}

output "summary" {
  value = "${var.env}: ${var.desired_capacity} x ${var.instance_type}"
}
```

*main.tf. Nothing environment specific is left in this file. The summary output makes the plan say clearly what it is about to build.*

> **Note**
> 
> Variables are read only inside a module. You cannot assign to `var.env` in code. If you need a derived value, compute it in a `locals` block, which is a later topic in this module.

---

## 4. Ways to Set a Value

Terraform accepts values for root module variables from several places. Real teams usually combine two or three of them.

| Source | Example | Typical use |
|---|---|---|
| Default in the block | default = "t3.small" | Safe values most environments share |
| terraform.tfvars | Loaded automatically if present | Values for the one environment a folder serves |
| *.auto.tfvars | sale.auto.tfvars, loaded automatically | Extra values layered on top |
| -var-file flag | -var-file=prod.tfvars | One file per environment, chosen in CI |
| -var flag | -var='desired_capacity=8' | Quick one off override |
| TF_VAR_ environment variable | export TF_VAR_env=prod | CI secrets and machine wide settings |
| Interactive prompt | Terraform asks for missing required values | Only for local experiments |

```hcl
env              = "prod"
instance_type    = "m6i.large"
desired_capacity = 6
ami_id           = "ami-0a1b2c3d4e5f60789"
subnet_ids       = ["subnet-0aa11bb22cc33dd44", "subnet-0ee55ff66aa77bb88"]
```

*prod.tfvars. A tfvars file holds only assignments, no blocks.*

```bash
terraform plan -var-file=prod.tfvars
terraform plan -var-file=prod.tfvars -var='desired_capacity=8'
TF_VAR_instance_type=t3.medium terraform plan
```

*Three common ways to run a plan with values from outside.*

Run against a test folder that only has the variables and the summary output, the first two commands print the lines below. The values come straight from the files and flags; this is real Terraform 1.x output.

```plaintext
Changes to Outputs:
  + summary = "prod: 6 x m6i.large"

Changes to Outputs:
  + summary = "prod: 8 x m6i.large"
```

---

## 5. Precedence: Which Value Wins

When the same variable is set in more than one place, Terraform uses a fixed order. Later sources override earlier ones.

![Variable precedence from lowest at the top to highest at the bottom. The default in the variable block, used only if nothing else sets a value. Then TF_VAR_ environment variables, the lowest of the outside sources. Then terraform.tfvars, then terraform.tfvars.json. Then any *.auto.tfvars files, in name order. Then the -var and -var-file flags in yellow, processed in the order given, so the last one wins. At the bottom, a black node: the final value of var.x that the plan uses.](../images/terraform-input-variables/1796030704705-406963671.png)

*The closer a value is to the command you type, the higher it ranks.*

A test makes this concrete. With `env = "staging"` in `terraform.tfvars`, running `TF_VAR_env=dev terraform plan` still produces `staging`, because the file outranks the environment variable. Adding a `sale.auto.tfvars` with `instance_type = "c6i.large"` overrides the default, and passing `-var-file=prod.tfvars` overrides both.

```plaintext
TF_VAR_env=dev terraform plan
  + summary = "staging: 2 x t3.small"

terraform plan   (with sale.auto.tfvars present)
  + summary = "staging: 2 x c6i.large"
```

*Output lines trimmed from two runs in the test folder.*

> 💡 **Why this order makes sense**
> 
> Defaults are the most general guess, files describe an environment, and flags describe this one run. Each step is more specific than the last, so it is allowed to win. When a value surprises you, walk the list from the bottom up.

---

## 6. When a Value Is Missing or Wrong

Terraform checks every variable before it plans a single resource. That is the cheapest possible place to catch a mistake.

#### A required variable with no value

Locally, Terraform prompts for it. In CI there is no one to answer, so always pass `-input=false` and let it fail fast:

```plaintext
Error: No value for required variable

  on variables.tf line 1:
   1: variable "env" {

The root module input variable "env" is not set, and has no default value.
Use a -var or -var-file command line argument to provide a value for this
variable.
```

#### A value of the wrong type

```plaintext
Error: Invalid value for input variable

  on variables.tf line 12:
  12: variable "desired_capacity" {

Unsuitable value for var.desired_capacity set using
-var="desired_capacity=...": a number is required.
```

*From terraform plan -var='desired_capacity=two'.*

#### A misspelled name in a tfvars file

This one is dangerous. If `prod.tfvars` says `instnace_type`, Terraform only prints a **warning** and quietly uses the default. A `-var` flag with an unknown name is an error, but a file is not.

```plaintext
Warning: Value for undeclared variable

The root module does not declare a variable named "instnace_type" but a value
was found in file "typo.tfvars". If you meant to use this value, add a
"variable" block to the configuration.
```

---

## 7. Input Variables Compared With Locals and Outputs

|  | Input variable | Local value | Output value |
|---|---|---|---|
| Direction | Comes into the module | Stays inside the module | Goes out of the module |
| Who sets it | The caller: CLI, files, env, module block | The module's own code | The module's own code |
| Can use expressions | No, the default must be a literal value | Yes, any expression | Yes, any expression |
| Read as | var.name | local.name | module.x.name from a parent |
| Typical example | env, instance_type, subnet_ids | common tags, computed names | load balancer DNS name |

---

## 8. Kartik's Sale Fix, Done Properly

![Flow in two rows. Top row, left to right: variables.tf declares the inputs, types and defaults. Then prod.tfvars in yellow holds only the values. Then the CI plan runs with -input=false and -var-file. Bottom row: type checks in yellow make a wrong value fail early. Then the plan output says prod: 6 x m6i.large. Then a black node, a reviewed apply, so prod gets what was meant.](../images/terraform-input-variables/1796030706150-106419695.png)

*One codebase, one values file per environment, and a plan that names the environment it is changing.*

1. **Merge the folders:** keep one `main.tf` and one `variables.tf`, and move every value that differed into `dev.tfvars`, `staging.tfvars` and `prod.tfvars`.
2. **Make env required:** no default for `env`, so nobody can accidentally plan without saying which environment.
3. **Keep state separate:** each environment keeps its own state, using a separate backend key per environment.
4. **Print a summary:** the `summary` output makes every plan say what it will build.
5. **Fail on typos:** the CI script below runs with `-input=false` and fails the build on undeclared variable warnings.
6. **Change values, not code:** scaling for a sale becomes a one line pull request to `prod.tfvars`.

```bash
#!/usr/bin/env bash
set -euo pipefail

terraform init -input=false
terraform plan -input=false -var-file="${ENVIRONMENT}.tfvars" -out=tfplan -no-color 2>&1 | tee plan.txt

if grep -q "Value for undeclared variable" plan.txt; then
  echo "Unknown variable name in ${ENVIRONMENT}.tfvars, failing the build"
  exit 1
fi
```

*ci/plan.sh. ENVIRONMENT is set by the pipeline job, for example prod.*

At the January end of season sale, the scale up was a two line change to `prod.tfvars`. The plan in the pull request said `prod: 6 x m6i.large` right at the bottom, the reviewer confirmed it in seconds, and checkout stayed under 600 ms through the first rush. There was no staging folder left to edit by mistake.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: -var and -var-file flags outrank tfvars files, which outrank TF_VAR_ variables.
- Reality: a misspelled name in a tfvars file is only a warning, and the default is used.
- Reality: sensitive hides output, but the value can still land in state unless it is ephemeral.
- Reality: one codebase with per environment tfvars is easier to review than copied folders.

**❌ Cons**

- Myth: environment variables always win because they are set last.
- Myth: Terraform errors on any unknown variable name.
- Myth: sensitive = true keeps a password out of the state file.
- Myth: separate folders per environment are safer because they are isolated.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default on env | A plan runs against the wrong environment silently | Leave env required with no default |
| No description | Prompts and reviews give no context | Describe every variable in one line |
| Passwords in committed tfvars | Secrets end up in Git history | Use TF_VAR_ from the CI secret store |
| Interactive prompts in CI | The job hangs until it times out | Always pass -input=false |
| Ignoring warnings in plan logs | A typo falls back to the default | Fail the build on undeclared variable warnings |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an input variable? | A module parameter declared with variable, read as var.name, set from outside |
| What is the precedence order? | default, TF_VAR_, terraform.tfvars, *.auto.tfvars, then -var and -var-file in order |
| How do you handle many environments? | One codebase, a tfvars file per environment, separate state |
| How do you pass a secret? | TF_VAR_ from a secret store, sensitive or ephemeral, never in Git |
| Variables vs locals? | Variables come from the caller; locals are computed inside the module |

#### A weak answer and a strong one

> Variables are used so we do not hard code values, and we can pass them with a tfvars file.

> Input variables are a module's parameters. I declare each with a type and description, leave env required, and keep one tfvars file per environment so code never differs between environments. Values resolve in a fixed order, defaults, then TF_VAR_, then terraform.tfvars, then auto.tfvars, then -var and -var-file flags. In CI I run plan with -input=false and fail on undeclared variable warnings, because a misspelled key in a tfvars file only warns and falls back to the default.

---

## 11. Try This Today

This runs locally with no cloud account, so it is free. Budget about 15 minutes.

- **Set up:** in an empty folder, copy the env, instance_type and desired_capacity variables from section 2 and the summary output from section 3. Run `terraform init`.
- **Required value:** run `terraform plan -input=false` and read the missing value error. Then run it without the flag and answer the prompt.
- **Precedence:** create `terraform.tfvars` with `env = "staging"`, then try `TF_VAR_env=dev terraform plan` and `terraform plan -var='env=dev'`. Explain each result.
- **Typo:** add `instnace_type = "m6i.large"` to a file called `typo.tfvars`, plan with it and find the warning.

---

## 12. Key Takeaways

- Input variables are a module's parameters, declared with a variable block and read as var.name.
- A variable without a default is required; leave env required so nobody plans the wrong environment.
- Precedence runs default, TF_VAR_, terraform.tfvars, *.auto.tfvars, then -var and -var-file flags.
- Use one codebase and one tfvars file per environment instead of copied folders.
- In CI pass -input=false and treat undeclared variable warnings as failures.
- Next up is **Variable Types**, which covers string, number, bool, list, map, object and how strict types catch bad input before a plan.
