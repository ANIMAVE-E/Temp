# Blocks

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-blocks

Kartik joined a quick commerce startup in Hyderabad as its second platform engineer. The company delivered groceries in 20 minutes across 40 dark stores, and all of its AWS setup lived in one Terraform file called `main.tf`. It was 1,400 lines long. Providers, variables, servers, buckets and outputs were mixed together in whatever order people had pasted them over two years.

On the Thursday before a big weekend sale, a developer opened a pull request to add a log bucket. The CI pipeline failed with three errors: *Unsupported block type*, *Duplicate resource configuration* and *Extraneous label for variable*. Nobody on the team could say what a "block" or a "label" meant. The pull request sat blocked for three hours while the developer kept trying random fixes, and the release slipped to Friday night.

Kartik realised the team had been copying Terraform without understanding its basic shape. Every one of those errors came from one idea, the block. This lesson is about that idea.

![Map of this topic. A black header node, Blocks, points to six parts. Block anatomy, type, labels and body. The block types, from terraform to check. Reading blocks, addresses and the graph. Nested blocks such as ingress, lifecycle and filter. Organising files, from versions.tf to outputs.tf. And interview questions, what they really ask.](../images/terraform-blocks/1796030243845-364943554.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Block Actually Is

> 💡 **In one line**
> 
> A block is the basic container in HCL: a type keyword, zero or more quoted labels, and a body inside curly braces that holds arguments and other blocks.

Everything you write in a `.tf` file is either a **block** or an **argument** inside a block. A provider is a block. A server is a block. A variable, an output and even the settings for Terraform itself are blocks.

The general shape is always the same:

```hcl
block_type "label_one" "label_two" {
  argument_name = "value"

  nested_block {
    another_argument = 10
  }
}
```

*The shape every block follows. Only the type and the number of labels change.*

---

## 2. Anatomy: Type, Labels and Body

![Anatomy of one block from top to bottom. The block type, resource, in black. Then the labels, aws_instance and api. Then the body in braces, highlighted in yellow, which holds everything the block contains. The body splits into two kinds of content: arguments such as instance_type equals t3.small, and nested blocks such as root_block_device and lifecycle.](../images/terraform-blocks/1796030245235-363389684.png)

*Every block has a type, then labels, then a body. The body holds arguments and nested blocks.*

- **Block type:** the keyword at the start, such as `resource`, `variable` or `provider`. It is never quoted. Terraform decides which types are allowed at each level.
- **Labels:** quoted strings after the type. Their number is fixed per block type. A `resource` needs exactly two, a `variable` exactly one, and a `terraform` block none.
- **Body:** everything between `{` and `}`. It can hold arguments, written as `name = value`, and nested blocks, written as `name { ... }` with no equals sign.

For a resource, the first label is the **resource type** that the provider understands, like `aws_instance`. The second is a **local name** you choose, like `api`. The local name only exists inside your Terraform code. AWS never sees it unless you also put it in a tag.

The opening brace must sit on the same line as the type and labels, and the closing brace goes on its own line.

---

## 3. The Top Level Block Types

At the top level of a file, Terraform accepts a fixed set of block types. You cannot invent new ones. Here is the full working list as of Terraform 1.x today.

| Block type | Labels | What it is for | Example |
|---|---|---|---|
| `terraform` | 0 | Terraform version, required providers, backend | `terraform { ... }` |
| `provider` | 1 | Configure a provider such as AWS or Azure | `provider "aws"` |
| `resource` | 2 | Something Terraform creates and manages | `resource "aws_instance" "api"` |
| `data` | 2 | Read something that already exists | `data "aws_ami" "ubuntu"` |
| `variable` | 1 | An input value for the configuration | `variable "env"` |
| `output` | 1 | A value to print or pass to callers | `output "api_private_ip"` |
| `locals` | 0 | Named values computed inside the module | `locals { ... }` |
| `module` | 1 | Call a reusable module | `module "vpc"` |
| `import` | 0 | Bring an existing cloud object under Terraform | `import { ... }` |
| `moved` | 0 | Rename or move a resource without destroying it | `moved { ... }` |
| `removed` | 0 | Stop managing a resource without destroying it | `removed { ... }` |
| `check` | 1 | Assertions that run on every plan and apply | `check "health"` |
| `ephemeral` | 2 | Short lived values such as secrets, never saved in state | `ephemeral "aws_secretsmanager_secret_version" "db"` |

You will write the first eight almost every day. `import`, `moved` and `removed` show up during refactors, `check` during health checks, and `ephemeral` when you handle passwords and tokens.

---

## 4. A Real Configuration, Block by Block

Here is a small slice of the kind of setup Kartik's team ran: a VPC from a public module and one API server in Mumbai. It is split into the files a tidy repository would use.

```hcl
terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Team      = "platform"
      ManagedBy = "terraform"
    }
  }
}
```

*versions.tf: a terraform block with zero labels and a provider block with one label. default_tags is a nested block.*

```hcl
variable "env" {
  type        = string
  description = "Environment name"
  default     = "staging"

  validation {
    condition     = contains(["staging", "prod"], var.env)
    error_message = "env must be staging or prod."
  }
}
```

*variables.tf: one label, the variable name. validation is a nested block that rejects bad input.*

```hcl
locals {
  name = "orders-${var.env}"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name           = local.name
  cidr           = "10.20.0.0/16"
  azs            = ["ap-south-1a", "ap-south-1b"]
  public_subnets = ["10.20.1.0/24", "10.20.2.0/24"]
}

resource "aws_instance" "api" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.small"
  subnet_id     = module.vpc.public_subnets[0]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = "${local.name}-api"
  }
}
```

*main.tf: locals, a data source, a module call and a resource with two nested blocks.*

```hcl
output "api_private_ip" {
  value = aws_instance.api.private_ip
}
```

*outputs.tf: one label, the output name.*

Run `terraform init` and then `terraform validate` in that folder. Validate only checks the blocks and their arguments against the provider schema. It does not call AWS, so it is safe to run anywhere. With Terraform 1.17 the result looks like this:

```plaintext
Success! The configuration is valid.
```

---

## 5. Nested Blocks and the Equals Sign

Inside a body you meet two things that look alike. The difference is one character, the equals sign, and it caused the first of Kartik's three errors.

| Written as | What it is | Example | Can repeat? |
|---|---|---|---|
| `name = value` | Argument, a single value of some type | `tags = { Name = "api" }` | No, once per body |
| `name { ... }` | Nested block, defined by the provider schema | `root_block_device { ... }` | Some can, such as `ingress` or `filter` |

`tags` on an AWS resource is an *argument* whose value is a map. So it needs `=`. The developer at Kartik's company wrote it as a block, and `terraform validate` said so clearly:

```hcl
resource "aws_s3_bucket" "logs" {
  bucket = "orders-staging-logs"

  tags {
    Name = "logs"
  }
}
```

*Wrong: tags written as a nested block.*

```plaintext
Error: Unsupported block type

  on main.tf line 47, in resource "aws_s3_bucket" "logs":
  47:   tags {

Blocks of type "tags" are not expected here. Did you mean to define argument
"tags"? If so, use the equals sign to assign it a value.
```

A few nested blocks you will see all the time:

- **lifecycle:** allowed in every resource. Holds `create_before_destroy`, `prevent_destroy`, `ignore_changes` and `replace_triggered_by`.
- **filter:** repeats inside data sources like `aws_ami` to narrow the search.
- **ingress and egress:** repeat inside `aws_security_group`, one block per rule.
- **dynamic:** generates repeated nested blocks from a list. You will meet it in a later lesson.

> **Note**
> 
> Whether something is a block or an argument is decided by the provider, not by you. When unsure, open the resource page on the Terraform Registry. Argument Reference lists both, and nested blocks usually have their own sub section.

---

## 6. How Terraform Reads Your Blocks

Terraform does not care which file a block is in, or in what order blocks appear. It loads every `.tf` file in the current folder, treats them as one module, and gives each block an **address**.

![How Terraform reads blocks, in two rows. First row, left to right: all .tf files in one folder, then parse, which splits them into blocks, then address each block, highlighted in yellow, such as aws_instance.api. That leads to the second row: the dependency graph, highlighted in yellow, built from references, then in black, the plan, with changes in the right order.](../images/terraform-blocks/1796030246294-839271526.png)

*File order does not matter. References between blocks decide the order of work.*

| Block | Address you use to refer to it |
|---|---|
| `resource "aws_instance" "api"` | `aws_instance.api` |
| `data "aws_ami" "ubuntu"` | `data.aws_ami.ubuntu` |
| `variable "env"` | `var.env` |
| `locals { name = ... }` | `local.name` |
| `module "vpc"` | `module.vpc` |

Because addresses must be unique, two resource blocks with the same type and local name cannot exist in one module. That was Kartik's second error, the developer had pasted a second `aws_s3_bucket` called `logs` 400 lines below the first:

```plaintext
Error: Duplicate resource "aws_s3_bucket" configuration

  on main.tf line 52:
  52: resource "aws_s3_bucket" "logs" {

A aws_s3_bucket resource named "logs" was already declared at
main.tf:44,1-32. Resource names must be unique per type in each module.
```

The third error came from a `variable` block with two labels. A variable takes exactly one:

```plaintext
Error: Extraneous label for variable

  on main.tf line 56, in variable "region" "mumbai":
  56: variable "region" "mumbai" {

Only 1 labels (name) are expected for variable blocks.
```

Notice that all three are caught by `terraform validate` in under a second, long before anything touches AWS.

---

## 7. Organising Blocks Across Files

Since Terraform merges every file in a folder, you are free to split blocks the way humans like to read them. The layout most teams use looks like this:

```plaintext
orders-infra/
  versions.tf     terraform and provider blocks
  variables.tf    variable blocks
  locals.tf       locals blocks
  main.tf         resource, data and module blocks
  outputs.tf      output blocks
  terraform.tfvars
```

Here is how Kartik turned the 1,400 line file into something reviewable on Friday morning:

1. **Freeze changes:** asked the team to hold merges for one hour.
2. **Fix the three errors:** added the equals sign to `tags`, renamed the second bucket to `logs_archive`, and removed the extra variable label.
3. **Split by block type:** moved blocks into `versions.tf`, `variables.tf`, `main.tf` and `outputs.tf` without changing a single label.
4. **Format:** ran `terraform fmt` so every file used the same indentation and aligned equals signs.
5. **Prove nothing changed:** ran `terraform plan` and checked it reported no changes for the existing resources.
6. **Guard the future:** added `terraform fmt -check` and `terraform validate` as the first two steps in CI.

```bash
terraform fmt -recursive
terraform validate
terraform plan -var-file=staging.tfvars
```

*fmt prints the files it rewrote. validate checks the blocks. plan confirms nothing real changes.*

On that repository, with only the new bucket pending, the plan summary looked like this; your resource counts will differ:

```plaintext
main.tf
variables.tf
Success! The configuration is valid.

Plan: 1 to add, 0 to change, 0 to destroy.
```

> 💡 **Why the split was safe**
> 
> Moving a block to another file never changes its address. aws_instance.api is aws_instance.api in main.tf or in servers.tf, so the state still matches and the plan shows nothing to destroy. Renaming a label is different: that changes the address, and you need a moved block to avoid a destroy and recreate.

The sale went live on Friday evening with the log bucket in place. The next pull request took 10 minutes to review instead of an hour, because reviewers could jump straight to `main.tf` and ignore the rest.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform merges every .tf file in a folder, so file names are for humans only.
- Reality: the order of blocks does not matter; references decide what is created first.
- Reality: the provider schema decides whether a name is a block or an argument.
- Reality: the local name is only a Terraform address; AWS sees it only if you tag it.

**❌ Cons**

- Myth: Terraform needs everything in main.tf to work.
- Myth: you must declare a security group above the server that uses it.
- Myth: you can write tags as a block or an argument, whichever looks nicer.
- Myth: the second label of a resource becomes the name of the server in AWS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing `tags { }` without an equals sign | Unsupported block type error | Use `tags = { ... }`; check the Registry docs |
| Copying a resource and keeping its local name | Duplicate resource error | Give every resource of a type a unique local name |
| Renaming a resource label in a hurry | Plan shows destroy and create of a live server | Add a `moved` block with the old and new address |
| Wrong number of labels | Missing or extraneous label error | resource and data take two, variable and output take one |
| One giant main.tf | Slow reviews and hidden duplicates | Split by block type and run `terraform fmt` |

---

## 10. Interview Questions on This Topic

Blocks come up early in any Terraform round, often as a warm up before harder state and module questions.

| Question | What a strong answer includes |
|---|---|
| What is a block in HCL? | Type, labels, body; body holds arguments and nested blocks |
| Block vs argument? | Argument uses equals and holds a value; nested blocks come from the schema and can repeat |
| What do the two labels of a resource mean? | Provider resource type, then a local name that forms the address |
| Does file order or block order matter? | No; all files merge and references build the dependency graph |
| How do you rename a resource safely? | A moved block, or terraform state mv on older versions |

#### A weak answer and a strong one

> A block is a section of code in curly brackets where you write your resources.

> A block is the basic HCL unit: a type like resource, a fixed number of labels, and a body. For aws_instance.api the labels give the resource type and a local name, which together form the address in state. Inside the body, arguments use equals, and nested blocks like lifecycle or root_block_device come from the provider schema. I once fixed a CI failure where someone wrote tags as a block, and validate caught it in a second.

The strong answer links labels to addresses and state, and ends with a real fix.

---

## 11. Try This Today

You can practise blocks with no cloud account at all, using the built in `terraform_data` resource. It takes about 15 minutes.

```hcl
variable "city" {
  type    = string
  default = "Hyderabad"
}

locals {
  greeting = "Hello from ${var.city}"
}

resource "terraform_data" "demo" {
  input = local.greeting
}

output "message" {
  value = terraform_data.demo.output
}
```

*main.tf for the exercise. terraform_data ships inside Terraform, so no provider download is needed.*

- **Step 1:** save the file in an empty folder and run `terraform init`, then `terraform apply -auto-approve`. Only a local state file is written.
- **Step 2:** write the variable block with two labels and run `terraform validate`. Read the error.
- **Step 3:** add a second `terraform_data` called `demo` and see the duplicate error.
- **Step 4:** move the variable into `variables.tf` and confirm `terraform plan` says no changes.

```plaintext
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

message = "Hello from Hyderabad"
```

---

## 12. Key Takeaways

- A block is a type, a fixed number of quoted labels, and a body in braces.
- Arguments use an equals sign; nested blocks do not, and the provider schema decides which is which.
- resource and data blocks take two labels, which form addresses like aws_instance.api.
- Terraform merges every .tf file in a folder, so split blocks by type for humans.
- terraform validate catches block shape errors in seconds without calling the cloud.
- Next up is **Arguments**, which looks closely at the name and value pairs inside a block body, their types and the meta arguments every resource accepts.
