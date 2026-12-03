# Variables

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-variables

Aarav joined a logistics startup in Gurugram as its second DevOps engineer. The company ran its tracking API on AWS, and the Terraform code lived in three folders: `dev`, `staging` and `prod`. Each folder was a full copy of about 1,800 lines, with the region, instance type and server count typed straight into the resources.

In Aarav's second month, the finance team asked why the AWS bill had jumped. The answer took a whole afternoon to find. Months earlier, someone had created the dev folder by copying prod and never changed the numbers. Dev was quietly running six `m6i.xlarge` servers, close to ₹70,000 a month, for an environment that three developers used for testing. Worse, a security fix applied to prod had never reached staging, because nobody remembered to edit the second copy. Aarav decided there would be one codebase, and every difference would be an input.

![Map of this topic. At the top is a black header node, Variables, pointing to six parts. The core idea, inputs to your code. Setting values, tfvars, -var and TF_VAR_. The variable block, type, default and description. Validation and secrets, rules, sensitive and ephemeral. Types, string, list, map and object. And interview questions, what they really ask.](../images/terraform-variables/1796030132192-909341923.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Input Variable Is

> 💡 **In one line**
> 
> An input variable is a named parameter declared with a `variable` block, whose value is supplied from outside the code at plan time and read inside the code as `var.name`, so the same Terraform configuration can build dev, staging and prod with different settings.

Think of a Terraform configuration as a function. Resources are the body of the function, and variables are its parameters. Instead of writing `instance_type = "m6i.xlarge"` inside a resource, you write `instance_type = var.instance_type` and decide the value per environment.

Variables are also how modules receive inputs. When you later call a module, every argument you pass to it lands in one of that module's variable blocks. Learning variables well now pays off for the rest of the course.

> If two environments differ only in values, they should share code and differ only in inputs.

---

## 2. Anatomy of a Variable Block

Aarav started with a `variables.tf` file. By convention, all variable declarations live there, so a reader sees every input in one place.

```hcl
variable "environment" {
  description = "Deployment environment name"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the API servers"
  type        = string
  default     = "t3.small"

  validation {
    condition     = var.environment == "prod" || startswith(var.instance_type, "t3.")
    error_message = "Only t3 instance types are allowed outside prod."
  }
}

variable "instance_count" {
  description = "Number of API servers"
  type        = number
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 10
    error_message = "instance_count must be between 1 and 10."
  }
}

variable "ami_id" {
  description = "AMI for the API servers"
  type        = string
}
```

*variables.tf: four inputs, three of them with rules.*

- **description:** shows up in prompts, docs generators and code review. Always write one.
- **type:** Terraform converts and checks values against it, so a typo like `"six"` for a number fails early.
- **default:** makes the variable optional. A variable without a default is required.
- **validation:** a condition that must be true, plus the error message to show when it is not.
- **sensitive and nullable:** hide the value in output, and control whether `null` is accepted. Both are covered below.

The resources then read the inputs with the `var.` prefix:

```hcl
resource "aws_instance" "api" {
  count         = var.instance_count
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = merge(var.tags, {
    Name = "api-${var.environment}-${count.index + 1}"
  })
}
```

*main.tf: no hard coded sizes or names left.*

---

## 3. Types You Will Actually Use

| Type | Example value | Typical use |
|---|---|---|
| string | "ap-south-1" | Region, environment, instance type |
| number | 3 | Server count, disk size in GB, port |
| bool | true | Feature flags such as enable_monitoring |
| list(string) | ["10.0.0.0/8", "192.168.0.0/16"] | CIDR ranges, subnet IDs, in order |
| map(string) | { team = "logistics" } | Tags, key value settings |
| set(string) | toset(["a", "b"]) | Unique items for for_each |
| object({...}) | { engine = "postgres", storage_gb = 20 } | A group of related settings with fixed keys |

Objects are where variables get really useful. Optional attributes with defaults let callers pass only what differs.

```hcl
variable "tags" {
  type = map(string)
  default = {
    team = "logistics"
  }
}

variable "allowed_cidrs" {
  type    = list(string)
  default = ["10.0.0.0/8"]
}

variable "db" {
  type = object({
    engine         = string
    instance_class = string
    storage_gb     = optional(number, 20)
    multi_az       = optional(bool, false)
  })
}
```

*optional(number, 20) means the key can be left out, and Terraform fills in 20.*

> **Note**
> 
> Avoid the type any unless you truly need it. A precise type catches mistakes at plan time and documents the input for the next engineer.

---

## 4. Ways to Set a Value and Which One Wins

A variable can get its value from several places. When more than one is set, Terraform loads them in a fixed order and the later source wins.

![Variable precedence from lowest to highest, top to bottom. 1, the default inside the variable block. 2, a TF_VAR_ environment variable such as export TF_VAR_region. 3, terraform.tfvars, then terraform.tfvars.json. 4, any *.auto.tfvars files in alphabetical order. 5, highlighted in yellow, -var and -var-file options in the order you type them. At the bottom in black, the final value: the last source wins.](../images/terraform-variables/1796030135035-985663158.png)

*Terraform loads sources in this order. Anything loaded later overrides what came before.*

```bash
export TF_VAR_instance_count=2
terraform plan -var-file=dev.tfvars
terraform plan -var-file=dev.tfvars -var="instance_count=3"
```

*In the first plan, dev.tfvars sets instance_count = 1, which beats the environment variable. In the second, -var comes last, so 3 wins.*

If a required variable has no value from any source, Terraform asks for it interactively. On a laptop the prompt looks like this:

```plaintext
var.environment
  Deployment environment name

  Enter a value:
```

In a CI pipeline there is nobody to type, so always run with `-input=false`. Then a missing value fails fast with `No value for required variable` instead of hanging the job.

---

## 5. One Codebase, Many Environments

Aarav deleted the three copied folders and kept one set of `.tf` files plus one small values file per environment.

```hcl
environment    = "dev"
instance_type  = "t3.small"
instance_count = 1
ami_id         = "ami-0e35ddab05955cf57"

db = {
  engine         = "postgres"
  instance_class = "db.t4g.micro"
}
```

*dev.tfvars*

```hcl
environment    = "prod"
instance_type  = "m6i.xlarge"
instance_count = 6
ami_id         = "ami-0e35ddab05955cf57"

db = {
  engine         = "postgres"
  instance_class = "db.r6g.large"
  storage_gb     = 200
  multi_az       = true
}
```

*prod.tfvars: only the values differ, never the code.*

![One codebase, in black at the top, made of main.tf and variables.tf. It feeds three values files in a row: dev.tfvars, small and cheap; staging.tfvars, close to prod; and prod.tfvars, full size, highlighted in yellow. Each file produces its own environment in the row below: dev with 1 x t3.small, staging with 2 x t3.medium, and prod with 6 x m6i.xlarge.](../images/terraform-variables/1796030136265-814337822.png)

*The same code builds every environment. Only the values file changes.*

Running a dev plan now shows exactly the small setup. This excerpt is from a plan against `ap-south-1`; your IDs will differ.

```plaintext
  # aws_instance.api[0] will be created
  + resource "aws_instance" "api" {
      + ami           = "ami-0e35ddab05955cf57"
      + instance_type = "t3.small"
      + tags          = {
          + "Name" = "api-dev-1"
          + "team" = "logistics"
        }
      ...
    }

Plan: 2 to add, 0 to change, 0 to destroy.
```

Each environment still needs its own state, through a separate backend key or a workspace. Variables decide what gets built, while state decides where Terraform remembers it. You will meet both in later modules.

---

## 6. Validation, Sensitive and Ephemeral Values

#### Validation stops bad values before any API call

If someone puts `instance_type = "m6i.xlarge"` in dev.tfvars, the rule from section 2 stops the plan. Since Terraform 1.9, a validation condition may refer to other variables, which is how the rule checks `var.environment`. The plan stops with this error:

```plaintext
╷
│ Error: Invalid value for variable
│
│   on dev.tfvars line 2:
│    2: instance_type  = "m6i.xlarge"
│     ├────────────────
│     │ var.environment is "dev"
│     │ var.instance_type is "m6i.xlarge"
│
│ Only t3 instance types are allowed outside prod.
│
│ This was checked by the validation rule at variables.tf:16,3-13.
╵
```

#### Secrets

Marking a variable `sensitive = true` hides it in plan and apply output, but the value is still written to the state file in plain text. Terraform 1.10 added `ephemeral = true`: an ephemeral variable is never saved in the plan or state, and can only be used in places that accept ephemeral values, such as write only arguments like `password_wo`.

```hcl
variable "db_password" {
  type      = string
  sensitive = true
  ephemeral = true
}

resource "aws_db_instance" "main" {
  identifier          = "orders-${var.environment}"
  engine              = var.db.engine
  instance_class      = var.db.instance_class
  allocated_storage   = var.db.storage_gb
  multi_az            = var.db.multi_az
  username            = "appadmin"
  password_wo         = var.db_password
  password_wo_version = 1
  skip_final_snapshot = var.environment != "prod"
}
```

*password_wo is sent to AWS but never stored in state. Bump password_wo_version to rotate it.*

```bash
read -rs TF_VAR_db_password
export TF_VAR_db_password
terraform apply -var-file=prod.tfvars
```

*read -rs takes the password without echoing it, so it never lands in your shell history or a tfvars file in Git.*

> 💡 **Values are data, not code**
> 
> Aarav's rule for the team became simple. If a number or name differs between environments, it is a variable. If a value is secret, it comes from the environment or a secret store at run time and never sits in a committed tfvars file.

---

## 7. Variables, Locals and Outputs

Beginners often mix up the three ways Terraform names values. This table keeps them apart.

|  | Input variable | Local value | Output value |
|---|---|---|---|
| Block | variable | locals | output |
| Reference | var.name | local.name | module.x.name from a parent |
| Who sets it | The caller, from outside | The code itself, computed | The code, for the caller |
| Changes per environment? | Yes, that is its job | Only through inputs | Only through inputs |
| Analogy | Function parameter | Temporary variable inside the function | Return value |

---

## 8. Common Myths

**✅ Pros**

- Reality: sensitive only hides output; the value still lands in state unless it is ephemeral.
- Reality: a variable without a default is required, which is often exactly what you want.
- Reality: -var and -var-file are applied last, in the order typed, so they override tfvars files.
- Reality: a variable default must be a literal value; computed values belong in locals.

**❌ Cons**

- Myth: sensitive = true keeps a secret out of the state file.
- Myth: every variable should have a default so plans never fail.
- Myth: terraform.tfvars always beats the command line.
- Myth: a variable default can be calculated from other variables.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying folders per environment | Fixes reach one copy and not the others | One codebase plus one tfvars file per environment |
| Committing passwords in tfvars | Secrets live forever in Git history | TF_VAR_ at run time or a secret store, ephemeral where possible |
| Using type any everywhere | Typos pass plan and fail late in apply | Use precise types and optional() attributes |
| Production defaults | A forgotten value quietly builds large servers | Default to the cheapest safe value or no default |
| Running CI without -input=false | The job hangs waiting for a prompt | Always pass -input=false in pipelines |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pass values to Terraform? | default, TF_VAR_, terraform.tfvars, *.auto.tfvars, -var and -var-file, with the precedence order |
| How do you manage dev and prod? | One codebase, a tfvars file per environment, separate state for each |
| What does sensitive actually do? | Hides output only; state still has the value; ephemeral and write only arguments avoid that |
| How do you stop bad inputs? | Types, validation blocks with clear messages, cross variable rules in 1.9 and later |
| Variable vs local? | Inputs come from outside; locals are computed inside and cannot be overridden |

#### A weak answer and a strong one

> Variables are used to avoid hard coding. We put them in a tfvars file.

> Input variables are the parameters of a configuration or module, read as var.name. I give each one a type, a description and validation, and keep one codebase with a tfvars file per environment and separate state. Values load from defaults, then TF_VAR_ variables, then terraform.tfvars and auto.tfvars, and -var or -var-file win last. Secrets come from TF_VAR_ at run time, and since sensitive only hides output, I use ephemeral variables with write only arguments where the provider supports them.

The strong answer shows the design, the precedence rules and a real security detail most candidates miss.

#### How Aarav fixed it for good

1. **Merge the folders:** keep one set of .tf files and move every differing value into variables.tf.
2. **Write values files:** dev.tfvars, staging.tfvars and prod.tfvars, each under 20 lines.
3. **Add guard rails:** validation that allows only t3 types and at most 10 servers outside prod.
4. **Move secrets out:** the database password comes from `TF_VAR_db_password` in the pipeline's secret store.
5. **Plan every environment:** CI runs `terraform plan -input=false -var-file=ENV.tfvars` for each one on every pull request.

Dev shrank to one `t3.small`, which saved roughly ₹65,000 a month, and the next security fix reached all three environments in a single pull request.

---

## 11. Try This Today

This exercise uses the hashicorp/local provider, so it needs no cloud account and costs nothing.

- **Declare:** in a new folder, add variables `environment` (string with a validation rule) and `replicas` (number, default 1).
- **Use them:** add a `local_file` resource that writes `"${var.environment} runs ${var.replicas} replicas"` to `out.txt`.
- **Play with precedence:** create dev.tfvars, then try `TF_VAR_replicas=3`, a `terraform.tfvars` file and `-var="replicas=5"`, and check out.txt after each `terraform apply`.
- **Break it:** pass `environment=qa` and read the validation error.

---

## 12. Key Takeaways

- Input variables are parameters, declared with variable blocks and read as `var.name`.
- Give every variable a type and a description; add validation for anything risky.
- Precedence runs from default, to TF_VAR_, to tfvars files, to -var and -var-file, and the last source wins.
- Use one codebase with a tfvars file per environment instead of copied folders.
- sensitive hides output only; ephemeral variables with write only arguments keep secrets out of state.
- Next up is **Outputs**, which shows how a configuration hands values back to you, to scripts and to other modules.
