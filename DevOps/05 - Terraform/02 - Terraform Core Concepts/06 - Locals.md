# Locals

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-locals

Advik was a platform engineer at a logistics startup in Hyderabad that moved about 40,000 parcels a day. The whole AWS setup was in Terraform: three folders for dev, staging and prod, with 46 resources in total. On paper it was Infrastructure as Code. In practice, every resource had its tags and name typed by hand, and over a year people had written `prod`, `Prod` and `production` for the same environment.

At the end of the quarter the finance team opened AWS Cost Explorer and grouped the bill by the `Environment` tag. Out of a monthly bill of about ₹6.4 lakh, nearly ₹1.9 lakh showed up as untagged or under three different spellings of production. The CFO asked a simple question: how much does production actually cost? Nobody could answer it in the meeting.

Advik also had a second headache. The product was being renamed, and the project prefix appeared in 38 different places across the code. A teammate changed 37 of them. The 38th was an S3 bucket name, and the next apply tried to replace a bucket full of delivery photos. The plan caught it, but only because someone read it carefully. Both problems had the same fix, and it is a small Terraform feature called locals.

![Map of this topic. A black header node, Locals, points to six parts. The core idea, name a value once. Real patterns, tags, prefixes and size maps. Locals versus variables, who can set what. Testing locals with terraform console. How Terraform evaluates locals as part of the graph. And interview questions, what they really ask.](../images/terraform-locals/1796029860288-86285623.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Locals Actually Are

> 💡 **In one line**
> 
> A local value is a name you give to an expression inside a module, so you can compute something once, such as a name prefix or a set of tags, and reuse it everywhere in that module as `local.name`.

You declare locals inside a `locals` block (plural) and read them as `local.something` (singular). That plural versus singular difference trips up almost everyone once. A local can hold any Terraform type: a string, a number, a bool, a list, a map or a full object.

Think of locals as the helper variables you would write inside a function in any programming language. Input variables are the function's parameters, set by the caller. Outputs are the return values. Locals are the private working values in between, and nobody outside the module can see or change them.

---

## 2. Your First locals Block

Here is the pattern Advik used for the production folder. It builds a name prefix and a common tag map once, and every resource reads from them.

```hcl
variable "project" {
  type    = string
  default = "shipfast"
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "ami_id" {
  type = string
}

data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project}-${var.environment}"
  is_prod     = var.environment == "prod"

  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
    CostCenter  = "logistics-core"
  }

  instance_type   = local.is_prod ? "t3.large" : "t3.micro"
  log_bucket_name = "${local.name_prefix}-logs-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket" "logs" {
  bucket = local.log_bucket_name

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-logs"
  })
}

resource "aws_instance" "api" {
  ami           = var.ami_id
  instance_type = local.instance_type

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-api"
    Role = "api"
  })
}
```

*main.tf (the terraform and provider blocks for AWS in ap-south-1 are left out to keep it short).*

- **name_prefix:** joins two variables into `shipfast-prod`. Rename the project once and every name follows.
- **is_prod:** a bool that other locals can use, so the environment check lives in one place.
- **common_tags:** a map of the four tags finance needs on every resource.
- **instance_type:** a local that reads another local. Locals can refer to each other, as long as there is no loop.
- **log_bucket_name:** mixes a local with a data source. S3 bucket names are global, so adding the account ID keeps the name unique.
- **merge():** combines maps. When the same key appears twice, the map on the right wins, which is how each resource adds its own `Name` tag.

Running `terraform plan` against this code shows the locals already turned into real values. This is a trimmed plan from the AWS provider 6.x; your AMI and account ID will differ.

```plaintext
  # aws_instance.api will be created
  + resource "aws_instance" "api" {
      + ami           = "ami-0f58b397bc5c1f2e8"
      + instance_type = "t3.large"
      + tags          = {
          + "CostCenter"  = "logistics-core"
          + "Environment" = "prod"
          + "ManagedBy"   = "terraform"
          + "Name"        = "shipfast-prod-api"
          + "Project"     = "shipfast"
          + "Role"        = "api"
        }
    }

  # aws_s3_bucket.logs will be created
  + resource "aws_s3_bucket" "logs" {
      + bucket = "shipfast-prod-logs-123456789012"
    }

Plan: 2 to add, 0 to change, 0 to destroy.
```

---

## 3. Locals vs Variables vs Outputs

Beginners often ask why they cannot just use variables for everything. The answer is about who is allowed to set the value.

|  | Input variable | Local value | Output |
|---|---|---|---|
| Declared with | variable "name" { } | locals { name = ... } | output "name" { } |
| Read as | var.name | local.name | module.child.name or terraform output |
| Who sets the value | The caller: tfvars, -var, TF_VAR_ env, module arguments | Only the module's own code | The module, for others to read |
| Can be an expression | Only the default is fixed; the caller passes a value | Yes, any expression | Yes, any expression |
| Visible outside the module | Only as an argument you pass in | No, private to the module | Yes, that is its whole purpose |
| Saved in state | No | No | Yes, root module outputs are stored |
| Good for | Things that change per environment or per caller | Derived values and repeated expressions | Values other code or people need |

A simple rule: if a human should be able to change it from outside, make it a variable. If it is computed from other values, or repeated in many places, make it a local.

---

## 4. How Terraform Evaluates Locals

Locals sit in the middle of the flow. They take inputs from variables, data sources, resource attributes and other locals, and feed resources and outputs.

![Where locals sit. Input variables, var.project and var.environment, and data sources such as the AWS account ID both flow into the locals block, highlighted in yellow, which defines name_prefix and common_tags. The locals block feeds resources, which read local.common_tags, and outputs, which read local.name_prefix. The resources become the real infrastructure, shown in black, with the same names and tags everywhere.](../images/terraform-locals/1796029861860-365217959.png)

*Inputs come in, locals shape them once, and every resource reads the same result.*

Terraform does not run your files top to bottom. During `plan` it builds a dependency graph, and each local becomes a node in that graph. So the order of locals in a file does not matter, and you can split them across several `locals` blocks or files. Names must still be unique within the module.

![How a local is evaluated, in two rows. First row: terraform plan loads every .tf file, then builds the dependency graph of who depends on whom, then resolves inputs, the variables and data sources. Second row: evaluate locals in dependency order, highlighted in yellow, then fill in resources where local.x becomes a value, then the plan output, shown in black, with no locals stored in state.](../images/terraform-locals/1796029863021-157602952.png)

*Locals are graph nodes. Terraform evaluates them when their inputs are ready.*

- **No loops:** if `local.a` uses `local.b` and `local.b` uses `local.a`, Terraform stops with a `Cycle` error.
- **Known after apply:** a local built from a resource attribute that only exists after creation, such as an instance's private IP, shows as `(known after apply)` in the plan.
- **Not stored:** locals are recalculated on every run. They never appear in the state file, so there is nothing to migrate when you rename one.
- **Module scoped:** a child module cannot read the parent's locals. Pass values in as module arguments instead.

---

## 5. Real Patterns You Will Use Every Week

#### A size map instead of many conditionals

Rather than writing `var.environment == "prod" ? ... : ...` in ten places, keep one map and pick the right entry.

```hcl
variable "environment" {
  type    = string
  default = "staging"
}

variable "subnet_cidrs" {
  type    = list(string)
  default = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]
}

locals {
  name_prefix = "shipfast-${var.environment}"

  sizes = {
    dev     = { instance_type = "t3.micro", replicas = 1 }
    staging = { instance_type = "t3.small", replicas = 2 }
    prod    = { instance_type = "t3.large", replicas = 3 }
  }

  size = local.sizes[var.environment]

  subnet_names = [for i, cidr in var.subnet_cidrs : "${local.name_prefix}-private-${i + 1}"]

  common_tags = {
    Project     = "shipfast"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
```

*sizes.tf: one lookup map, one for expression and one tag map.*

Now a resource writes `instance_type = local.size.instance_type`, and adding a new environment means adding one line to the map. The `for` expression builds a list of subnet names from the CIDR list, one name per subnet.

#### Tags in one place with provider default_tags

For AWS there is a second option. The provider block accepts `default_tags`, and many teams feed it from a local so every taggable resource gets the tags automatically.

```hcl
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = local.common_tags
  }
}
```

*default_tags apply to every taggable AWS resource created by this provider block.*

> **Note**
> 
> Some resources, such as instances launched by an Auto Scaling group, do not inherit default_tags in every case. Check the provider documentation for the resource, and keep merge(local.common_tags, ...) where you need to be certain.

---

## 6. Testing Locals With terraform console

You do not need to run a plan to check a local. `terraform console` loads your configuration and lets you type expressions. The outputs below come from the sizes.tf file above on Terraform 1.x; no cloud account is needed because it has no provider.

```bash
terraform console
terraform console -var environment=prod
```

*The first uses the default staging value. The second overrides the variable for the session.*

```plaintext
> local.size
{
  "instance_type" = "t3.small"
  "replicas" = 2
}
> local.subnet_names
[
  "shipfast-staging-private-1",
  "shipfast-staging-private-2",
  "shipfast-staging-private-3",
]
> merge(local.common_tags, { Environment = "dr" })
{
  "Environment" = "dr"
  "ManagedBy" = "terraform"
  "Project" = "shipfast"
}
```

Try an environment that is not in the map and you see exactly why the lookup is strict. This is what `-var environment=qa` prints:

```plaintext
Error: Invalid index

  on main.tf line 20, in locals:
  20:   size = local.sizes[var.environment]
    ├────────────────
    │ local.sizes is object with 3 attributes
    │ var.environment is "qa"

The given key does not identify an element in this collection value.
```

Failing loudly here is good. A silent default would have quietly given QA production sized servers. If you want a fallback, use `lookup(local.sizes, var.environment, local.sizes.dev)` on purpose, or add a validation block to the variable.

---

## 7. Advik's Fix, Step by Step

This is how Advik cleaned up the three folders in one afternoon, without replacing a single resource.

1. **Agree on the tags:** finance and engineering settled on four keys: Project, Environment, ManagedBy and CostCenter, with lowercase values.
2. **Add a locals.tf file** in each environment folder with `name_prefix` and `common_tags`.
3. **Replace hand typed tags** with `merge(local.common_tags, { Name = ... })` and hand typed names with `"${local.name_prefix}-..."`.
4. **Run terraform plan** and read it line by line. Tag changes show as `~ update in-place`. Any `-/+ must be replaced` line means a name changed, so stop and fix it.
5. **Apply in dev, then staging, then prod**, one folder at a time.
6. **Activate the tags in Billing** as cost allocation tags, so Cost Explorer can group by them from then on.

```plaintext
Plan: 0 to add, 31 to change, 0 to destroy.
```

Thirty one in place tag updates and zero replacements. The next month, Cost Explorer showed production at ₹4.1 lakh with no untagged spend. When the rename finally happened, it was one line in `locals.tf` for new resources, and the bucket name stayed pinned with its own literal value so nothing was replaced.

> 💡 **What changed**
> 
> Advik did not add any new AWS service. The values were already there. Locals just gave each repeated idea one name and one home, so a change happens once instead of 38 times.

---

## 8. Common Myths

**✅ Pros**

- Reality: locals are fixed by the module's code and cannot be overridden from the command line or tfvars.
- Reality: locals are evaluated on every run and are never written to the state file.
- Reality: order does not matter; Terraform sorts locals by their dependencies.
- Reality: a few well named locals make code clearer; dozens of one use locals make it harder to read.

**❌ Cons**

- Myth: a local is just a variable with a different keyword.
- Myth: renaming a local changes something in state.
- Myth: a local must be defined above the resource that uses it.
- Myth: the more locals you add, the cleaner the code gets.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing locals.name_prefix | Error: Reference to undeclared resource, because Terraform reads it as a resource type | Declare with locals { }, read with local.name |
| Two locals that use each other | Error: Cycle: local.a, local.b | Pull the shared part into a third local |
| Trying -var to change a local | Error: Value for undeclared variable | Make it a variable if outsiders must set it |
| Putting a local in the backend block | Backend settings do not accept references to variables or locals | Use literal values or -backend-config files |
| merge with the override first | merge({ Name = "x" }, local.common_tags) lets common tags win | Put the specific map last, it wins |
| A local for every single value | Readers jump around the file to understand one resource | Use locals for repeated or computed values only |

---

## 10. Interview Questions on This Topic

Locals come up in almost every Terraform round, usually together with variables.

| Question | What a strong answer includes |
|---|---|
| What is the difference between a local and a variable? | Variables are set by the caller; locals are computed inside the module and cannot be overridden |
| Are locals stored in state? | No, they are recalculated every run; root module outputs and resources are in state |
| Can a child module read the parent's locals? | No, locals are module scoped; pass values as module arguments |
| How do you apply common tags to every resource? | A common_tags local with merge, or AWS provider default_tags fed from that local |
| Why might a local show known after apply? | It depends on a resource attribute that does not exist until apply |

#### A weak answer and a strong one

> Locals are like variables. We use them to store values.

> Locals are named expressions private to a module. Variables are the inputs a caller sets; locals derive values from them, such as a name prefix or a common tags map, and nobody can override them with -var. They are evaluated in the dependency graph on every run and never stored in state. On my last project a common_tags local with merge took our untagged AWS spend to zero.

The strong answer explains who sets what, mentions the graph and state behaviour, and ends with a real result that invites a follow up.

---

## 11. Try This Today

You need only the Terraform CLI. No cloud account and no money.

- **Set up:** make an empty folder and copy the sizes.tf example from section 5 into `main.tf`.
- **Explore:** run `terraform console` and print `local.size`, `local.subnet_names` and `local.common_tags`.
- **Change inputs:** exit, then run `terraform console -var environment=prod` and check that the size and names changed.
- **Break it:** write `locals.name_prefix` in an output and run `terraform validate` to see the error, then fix it.
- **Extend it:** add a `qa` entry to the sizes map and a `CostCenter` tag, and confirm both in the console.

---

## 12. Key Takeaways

- Declare locals in a `locals` block and read them as `local.name`.
- Variables are set from outside; locals are computed inside the module and cannot be overridden.
- Locals can use variables, data sources, resources and other locals, but never in a loop.
- Locals are evaluated on every run and are not saved in state.
- `merge(local.common_tags, {...})` and a lookup map are the two patterns you will use most.
- Next up is **Modules**, which shows how to package resources, variables, locals and outputs into a reusable unit you can call for every environment.
