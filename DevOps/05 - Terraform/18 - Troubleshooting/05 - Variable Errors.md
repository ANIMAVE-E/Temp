# Variable Errors

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-variable-errors

Vanya was a DevOps engineer at an insurtech company in Chennai that ran 14 microservices on AWS, all deployed by a Jenkins pipeline that called Terraform. On a Thursday at 7 PM the claims team was waiting to ship a fix that 30,000 policy holders needed before the weekend. Vanya pressed Build on the prod job. The plan died in 9 seconds with four red errors: `Invalid value for variable`, then three of `Invalid value for input variable`.

Earlier that week a teammate had tidied up `variables.tf`: `allowed_cidrs` became a list, the database settings became one object, and `environment` got a validation rule. Nobody updated `prod.tfvars`. A quick fix in Jenkins, `TF_VAR_allowed_cidrs=10.20.0.0/16`, made things worse with `Invalid number literal`. The release slipped by 50 minutes. Every one of those errors told Vanya exactly what was wrong. Vanya just did not know how to read them yet.

![Map of this topic. At the top is Variable Errors. Below it are six parts: where values come from, precedence where the last one wins. Type errors for numbers, lists and objects. Missing values, no value for required variable. Validation failures from your own rules. Name errors, undeclared and unsupported. And interview questions, what they really ask.](../images/terraform-variable-errors/1796032013482-412901033.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Variable Error Is

> 💡 **In one line**
> 
> A variable error is Terraform refusing to start a plan because a value given to an input variable is missing, has the wrong type, breaks a validation rule, or uses a variable name that was never declared.

Input variables are the parameters of your configuration. Terraform collects their values from several places, converts each one to the declared `type`, runs any `validation` blocks, and only then builds the plan. A variable error means one of those steps failed.

That is good news. Variable errors happen before any API call, so they never break infrastructure. And Terraform tells you the file, the line, the value it saw and the rule it applied. Most of the skill is reading that output slowly.

---

## 2. Where Values Come From

Half of all variable confusion is a value coming from somewhere you forgot. Terraform reads sources in a fixed order, and a later source replaces an earlier one.

![Variable precedence in two rows, lowest to highest. First row: the default in the variable block, then TF_VAR_ environment variables which override the default, then terraform.tfvars followed by terraform.tfvars.json. Second row: any *.auto.tfvars files in alphabetical order, then -var and -var-file options in command line order, highlighted in yellow. The last node is the final value, after which Terraform checks the type and runs validation.](../images/terraform-variable-errors/1796032015225-779389174.png)

*Later sources win. A -var on the command line beats everything else.*

| Source | Loaded automatically? | Good for | Watch out for |
|---|---|---|---|
| default in the block | Yes | Safe values most environments share | A default hides a forgotten prod value |
| TF_VAR_name env var | Yes | Secrets and CI settings | Lists and maps need HCL syntax |
| terraform.tfvars | Yes | Local work | Easy to commit a laptop value |
| *.auto.tfvars | Yes, alphabetical | Shared settings files | Two files setting the same name |
| -var-file=prod.tfvars | No, you pass it | One file per environment | Forgetting it in one pipeline stage |
| -var 'name=value' | No, you pass it | Quick overrides | Shell quoting of lists |

When you are not sure which value won, ask Terraform. `terraform console` evaluates expressions with the same inputs a plan would use.

```bash
echo 'var.allowed_cidrs' | terraform console -var-file=prod.tfvars
```

```plaintext
tolist([
  "10.20.0.0/16",
  "10.30.0.0/16",
])
```

---

## 3. Missing Values

A variable with no `default` is required. On a laptop Terraform asks for it interactively. In CI you should always pass `-input=false`, so it fails fast instead of hanging until the job times out. With Terraform 1.17 the output looks like this:

```plaintext
Error: No value for required variable

  on variables.tf line 29:
  29: variable "db_password" {

The root module input variable "db_password" is not set, and has no default
value. Use a -var or -var-file command line argument to provide a value for
this variable.
```

The usual causes are a missing `-var-file` in one pipeline stage, a typo in a `TF_VAR_` name (they are case sensitive), or a secret that the CI tool did not inject. Secrets like this password belong in an environment variable from your vault, never in a tfvars file in Git.

#### A sensitive value in an output

Mark the password `sensitive = true` and then try to output it, and Terraform stops with `Output refers to sensitive values`. The fix is to add `sensitive = true` to the output too, which confirms you meant to export it. The plan will then show `(sensitive value)` instead of the password.

---

## 4. Type Errors

Terraform converts values when it safely can, so `"3"` becomes the number 3. When it cannot, you get `Invalid value for input variable`. Here is Vanya's old `prod.tfvars` against the new declarations; this is the real output, trimmed to the type errors:

```plaintext
Error: Invalid value for input variable

  on prod.tfvars line 2:
   2: instance_count = "three"

The given value is not suitable for var.instance_count declared at
variables.tf:11,1-26: a number is required.

Error: Invalid value for input variable

  on prod.tfvars line 3:
   3: allowed_cidrs  = "10.20.0.0/16"

The given value is not suitable for var.allowed_cidrs declared at
variables.tf:16,1-25: list of string required, but have string.

Error: Invalid value for input variable

  on prod.tfvars line 4:
   4: db = {
   5:   instance_class = "db.t4g.medium"
   6:   storage     = 100
   7: }

The given value is not suitable for var.db declared at variables.tf:21,1-14:
attribute "storage_gb" is required.
```

Each message names the file and line that supplied the value, and the declaration it failed against. Read the last clause: *a number is required*, *list of string required*, *attribute "storage_gb" is required*. That clause is the fix.

```hcl
environment    = "prod"
instance_count = 3
allowed_cidrs  = ["10.20.0.0/16", "10.30.0.0/16"]

db = {
  instance_class = "db.t4g.medium"
  storage_gb     = 100
  multi_az       = true
}
```

*prod.tfvars after the fix. The list uses square brackets and the object uses the exact attribute names.*

#### Lists in environment variables

A `TF_VAR_` value for a string is taken as is. For a list, map or object, Terraform parses it as HCL. So `TF_VAR_allowed_cidrs=10.20.0.0/16` fails with `Invalid number literal`, because `10.20` looks like the start of a number. Quote it as an HCL list instead.

```bash
export TF_VAR_allowed_cidrs='["10.20.0.0/16","10.30.0.0/16"]'
export TF_VAR_db_password="$DB_PASSWORD_FROM_VAULT"
terraform plan -input=false -var-file=prod.tfvars -out=prod.tfplan
```

*Single quotes keep the shell from touching the brackets and double quotes.*

---

## 5. Validation Failures

A `validation` block is a rule you write yourself. When it fails, Terraform prints your `error_message`, so write messages a tired engineer can act on at 7 PM.

```hcl
variable "environment" {
  type        = string
  description = "Deployment environment"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of dev, staging or prod."
  }
}

variable "allowed_cidrs" {
  type    = list(string)
  default = []

  validation {
    condition     = alltrue([for c in var.allowed_cidrs : can(cidrhost(c, 0))])
    error_message = "Every entry in allowed_cidrs must be a valid CIDR block, like 10.20.0.0/16."
  }
}

variable "db" {
  type = object({
    instance_class = string
    storage_gb     = number
    multi_az       = optional(bool, false)
  })
}
```

*variables.tf: two validation rules and an object whose multi_az attribute is optional with a default of false.*

When Vanya's tfvars said `environment = "production"`, this was the first error in the plan:

```plaintext
Error: Invalid value for variable

  on prod.tfvars line 1:
   1: environment    = "production"
    ├────────────────
    │ var.environment is "production"

environment must be one of dev, staging or prod.

This was checked by the validation rule at variables.tf:5,3-13.
```

Since Terraform 1.9 a rule can also refer to other variables. A module that checks `var.max_size >= var.min_size` reports both values when it fails, which makes the mistake obvious:

```plaintext
Error: Invalid value for variable

  on main.tf line 5, in module "app":
   5:   max_size    = 2
    ├────────────────
    │ var.max_size is 2
    │ var.min_size is 4

max_size must be greater than or equal to min_size.
```

> **Note**
> 
> Notice the wording. A type failure says `Invalid value for input variable`. A validation rule failure says `Invalid value for variable` and ends with `This was checked by the validation rule at`. The first means fix the value's shape, the second means the value breaks your own rule.

---

## 6. Name Errors

These come from a name that does not match a declaration. All of the outputs below are from `terraform validate` or `terraform plan`.

| Error | Real cause | Fix |
|---|---|---|
| Reference to undeclared input variable | A typo like var.enviroment; Terraform often adds Did you mean | Correct the name in the .tf file |
| Value for undeclared variable (error) | -var region=ap-south-1 for a variable that is not declared | Declare it or stop passing it |
| Value for undeclared variable (warning) | A tfvars file sets a name the config does not declare | Remove it; a typo here silently does nothing |
| Unsupported argument in a module block | Passing env when the module declares environment | Use the module's exact variable name |
| Variables not allowed | var.x inside a variable default or a backend block | Use a literal, or move the logic to a local |

The warning case is the sneaky one. If `prod.tfvars` says `instance_cout = 6`, Terraform warns and uses the default of 2. Treat that warning as an error in code review.

---

## 7. Vanya's Thursday, Replayed Properly

Here is the same 7 PM release once Vanya knows how to read the errors. The fix took 8 minutes.

![Decision flow for a variable error. It starts with a variable error where the plan stops. Next, in yellow, read the on line: which file set it? Three branches follow. If it points to a .tfvars file, fix the tfvars to match the type and rules. If it points to variables.tf, the value came from the command line or environment, so check -var and TF_VAR_. If it points to a .tf file, fix the reference, the variable name or module argument. All three lead to the final step: check with terraform console, then plan again.](../images/terraform-variable-errors/1796032016785-474651913.png)

*The on line tells you where the bad value came from, and that is where the fix goes.*

1. **Read every error before fixing any:** four errors, all pointing at `prod.tfvars`, so one file to fix.
2. **Validation first:** changed `production` to `prod` as the rule asked.
3. **Types next:** wrapped the CIDR in a list, renamed `storage` to `storage_gb`, and set `instance_count = 3`.
4. **Clean up Jenkins:** removed the bad `TF_VAR_allowed_cidrs` override so one source owned the value.
5. **Check the values:** ran `terraform console -var-file=prod.tfvars` and printed each variable.
6. **Plan and read it:** the plan showed only the claims service change, so it was safe to apply.
7. **Prevent a repeat:** added a CI step that runs `terraform plan -input=false` for dev, staging and prod tfvars on every pull request that touches `variables.tf`.

> 💡 **Why the last step matters**
> 
> The errors were never the real problem. The real problem was that a change to variable declarations was merged without testing it against every tfvars file that feeds them. A plan per environment on each pull request turns a 7 PM surprise into a red check on Tuesday morning.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: variable errors stop Terraform before any API call, so they cannot damage infrastructure.
- Reality: Terraform converts simple types, but lists and objects must have the right shape.
- Reality: a tfvars typo only warns, so a wrong name can silently fall back to the default.
- Reality: validation blocks catch bad values earlier and with clearer messages than the cloud API.

**❌ Cons**

- Myth: a red variable error means something in production broke.
- Myth: Terraform accepts any value and sorts it out at apply time.
- Myth: every mistake in a tfvars file stops the plan.
- Myth: validation rules just slow teams down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Changing a variable type without updating every tfvars | Prod plan fails at release time | Plan all environments in CI on that change |
| Passing a list in TF_VAR_ without brackets | Invalid number literal or wrong type | Use HCL syntax inside single quotes |
| Leaving -input=false out of CI | The job waits for input until it times out | Always use -input=false in pipelines |
| Ignoring Value for undeclared variable warnings | A typo silently uses the default | Fix or remove the name in the tfvars |
| Putting secrets in committed tfvars | Passwords end up in Git history | Inject them as TF_VAR_ from a vault |

---

## 10. Interview Questions on This Topic

Interviewers use variable errors to check whether you have run Terraform across more than one environment.

| Question | What a strong answer includes |
|---|---|
| What is the variable precedence order? | default, TF_VAR_, terraform.tfvars, .tfvars.json, *.auto.tfvars, then -var and -var-file in order |
| Type error vs validation error? | Type is the shape Terraform expects; validation is your own rule with your own message |
| How do you pass a list through an env var? | HCL syntax in TF_VAR_, quoted so the shell leaves it alone |
| How do you see the value Terraform will use? | terraform console with the same var files and env |
| How do you stop variable changes breaking prod? | Plan every environment's tfvars in CI with -input=false |

#### A weak answer and a strong one

> I read the error, change the variable until it works, and run apply again.

> I read the on line first, because it tells me which file supplied the bad value. Input variable errors are type problems, so I fix the shape; variable errors with a validation rule reference break our own rules. I confirm values with terraform console, then plan. After one release slipped because a type change missed prod.tfvars, we added a CI job that plans every environment when variables.tf changes.

---

## 11. Try This Today

Everything here runs locally with the built in `terraform_data` resource. No cloud account and no cost, about 20 minutes.

- **Set up:** copy the `variables.tf` from section 5, add a `terraform_data` resource whose `input` uses each variable, and run `terraform init`.
- **Break it:** write a `bad.tfvars` with `environment = "production"`, a string for `allowed_cidrs` and a misspelt `storage`, then run `terraform plan -input=false -var-file=bad.tfvars`.
- **Read it:** for each error, write down the file, the line and the last clause.
- **Env vars:** try `TF_VAR_allowed_cidrs=10.20.0.0/16`, then the quoted HCL list, and compare.
- **Confirm:** print each value with `terraform console` before the final plan.

---

## 12. Key Takeaways

- Variable errors happen before any API call, so they are safe to fix calmly.
- Values come from defaults, TF_VAR_, tfvars files and the command line, and later sources win.
- Input variable errors are type problems; read the last clause for the fix.
- Validation errors come from your own rules, so write error messages people can act on.
- Use HCL syntax for lists in TF_VAR_, -input=false in CI, and terraform console to check values.
- Next up is **Backend Errors**, which covers init failures, changed backend config, state access errors and how to recover safely.
