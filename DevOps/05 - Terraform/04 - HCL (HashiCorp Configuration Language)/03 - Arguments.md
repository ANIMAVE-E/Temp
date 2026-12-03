# Arguments

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-arguments

Charvi was the only DevOps engineer at a healthtech startup in Chennai that ran appointment booking for about 120 clinics. The staging environment had four API servers on AWS in Mumbai, written in Terraform by a developer who had copied the resource from a blog post. Nobody had read the arguments closely. One of them said `instance_type = "m5.2xlarge"`, a size meant for heavy production work.

Three months later finance asked why the staging bill had grown from roughly ₹12,000 to about ₹1.1 lakh a month. Charvi opened a pull request that changed the instance type to `t3.medium`, and while there, also pointed `ami` at a newer Ubuntu image. The plan came back with *4 to add, 0 to change, 4 to destroy*. The QA team had three days of test data on those servers. One careless apply would have wiped it.

Both changes looked like one line edits. One was a cheap update, the other would replace every server. The difference lives in how Terraform treats **arguments**, and that is what this lesson is about.

![Map of this topic. A black header node, Arguments, points to six parts. Name equals value, the basic rule. Required and optional, what the schema says. Value types such as string, number, bool and map. Changes that replace, update in place or destroy first. Meta arguments such as count, for_each and depends_on. And interview questions, what they really ask.](../images/terraform-arguments/1796030652941-229439613.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Argument Is

> 💡 **In one line**
> 
> An argument is a single name = value pair inside a block body that sets one setting of that block, such as instance_type = "t3.medium" on a server.

In the last lesson you saw that a block body holds two kinds of things: nested blocks and arguments. Arguments are the ones with an equals sign. The name on the left is fixed by whoever defined the block. For a resource that is the provider, for `variable` or `output` it is Terraform itself. The value on the right is yours to choose.

```hcl
resource "aws_instance" "api" {
  ami           = "ami-0dee22c13ea7a9a67"
  instance_type = "t3.medium"
  monitoring    = true
}
```

*Three arguments: two strings and one bool.*

Three rules hold everywhere. Each argument can appear only once in a body. The name must exist in the schema. The value must be of a type the schema accepts, or one Terraform can convert to it. Break any of them and `terraform validate` stops you before anything reaches AWS.

---

## 2. Required, Optional and Computed

Every resource type has a **schema** published by its provider. It marks each argument as required or optional, and some values as computed.

![How the provider schema shapes arguments. At the top, in black, the provider schema for aws_instance. It splits into three kinds. Required, highlighted in yellow, which you must set. Optional, which takes a default if you skip it. Computed, which AWS fills in. All three feed terraform validate, which checks names and types.](../images/terraform-arguments/1796030654208-458511230.png)

*The schema decides what you must set, what you may set and what AWS fills in for you.*

| Kind | What it means | Example on AWS |
|---|---|---|
| Required | Validation fails if you leave it out | `instance_class` on `aws_db_instance` |
| Optional | You may set it; otherwise a default applies | `monitoring` on `aws_instance`, default false |
| Optional and computed | If you skip it, AWS picks a value and Terraform records it | `availability_zone` on `aws_instance` |
| Computed only (attribute) | Read only, known after apply | `id`, `arn`, `private_ip` |

That last row has a special name. Values you *set* are arguments. Values you can *read* from a resource, like `aws_instance.api.private_ip`, are called **attributes**. Every argument you set is also readable as an attribute, but attributes like `id` and `arn` can never be set by you.

> **Note**
> 
> The Argument Reference section on each Terraform Registry page lists every argument, marks it Required or Optional, and the Attribute Reference section lists what you can read back. Keep that page open while you write.

---

## 3. The Value Types an Argument Accepts

HCL has a small set of types, and the schema says which one each argument expects.

| Type | Looks like | Typical argument |
|---|---|---|
| string | `"t3.medium"` | `instance_type`, `bucket` |
| number | `30` | `volume_size`, `allocated_storage` |
| bool | `true` or `false` | `monitoring`, `encrypted` |
| list or set | `["sg-0a12b34c56d78e901"]` | `vpc_security_group_ids` |
| map | `{ Env = "staging" }` | `tags` |
| null | `null` | Any optional argument, meaning "act as if unset" |

Terraform converts between primitive types when it safely can. `"30"` works where a number is expected, and `"true"` works where a bool is expected. It will not turn `"yes please"` into a bool, and it will not turn a list into a map. Setting an optional argument to `null` is handy when a variable decides whether a setting applies at all.

---

## 4. Arguments in a Real Resource

Here is the staging server resource after Charvi rewrote it. Notice that the value of an argument does not have to be a literal. It can be a variable, a data source attribute or any expression.

```hcl
variable "instance_type" {
  type        = string
  description = "EC2 size for the API servers"
  default     = "t3.medium"

  validation {
    condition     = contains(["t3.small", "t3.medium", "t3.large"], var.instance_type)
    error_message = "Staging may only use t3.small, t3.medium or t3.large."
  }
}

resource "aws_instance" "api" {
  count = 4

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  associate_public_ip_address = false
  monitoring                  = true
  vpc_security_group_ids      = ["sg-0a12b34c56d78e901"]
  subnet_id                   = "subnet-0f1e2d3c4b5a69788"

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "patients-api-${count.index}"
    Env  = "staging"
  }
}
```

*variable and resource for the four staging servers. The validation rule stops anyone from passing m5.2xlarge again.*

- **ami:** comes from a data source, so it is a reference, not a literal string.
- **instance_type:** comes from a variable with a validation rule. This is the guard rail Charvi wanted.
- **vpc_security_group_ids:** is a list, even with one item.
- **tags:** is a map argument with an equals sign, unlike the nested block `root_block_device`.
- **count:** is not a server setting at all. It is a meta argument, covered in section 6.

---

## 5. When Changing an Argument Replaces a Resource

For every argument the provider knows whether AWS can change it on a running resource. If it can, Terraform updates in place. If it cannot, the argument is marked *ForceNew* in the provider, and Terraform has to destroy the old resource and create a new one.

![What happens when you change an argument, from top to bottom. You change an argument in the .tf file. terraform plan compares the code with state. Then a yellow decision: can the API change it, which the provider decides. If yes, update in place, shown with a tilde. If no, in black, forces replacement, which means destroy and then create.](../images/terraform-arguments/1796030655844-777312461.png)

*The same one line edit can be a quick update or a full replacement. The plan always tells you which.*

This was Charvi's first plan, with both edits in one pull request. The plan below is trimmed to one of the four servers; real IDs will differ.

```plaintext
  # aws_instance.api[0] must be replaced
-/+ resource "aws_instance" "api" {
      ~ ami                                  = "ami-0f58b397bc5c1f2e8" -> "ami-0dee22c13ea7a9a67" # forces replacement
      ~ id                                   = "i-0a1b2c3d4e5f67890" -> (known after apply)
      ~ instance_type                        = "m5.2xlarge" -> "t3.medium"
      ~ private_ip                           = "10.20.1.14" -> (known after apply)
        # (31 unchanged attributes hidden)

        # (8 unchanged blocks hidden)
    }

Plan: 4 to add, 0 to change, 4 to destroy.
```

The words `# forces replacement` point at `ami`. An EC2 server cannot swap its boot image, so a new AMI means a new server. After Charvi kept the old AMI and changed only the size, the plan looked very different:

```plaintext
  # aws_instance.api[0] will be updated in-place
  ~ resource "aws_instance" "api" {
        id                                   = "i-0a1b2c3d4e5f67890"
      ~ instance_type                        = "m5.2xlarge" -> "t3.medium"
        # (32 unchanged attributes hidden)

        # (8 unchanged blocks hidden)
    }

Plan: 0 to add, 4 to change, 0 to destroy.
```

In place does not always mean zero downtime. To change an EC2 instance type the AWS provider stops the server, changes it and starts it again, so each server is down for a minute or two. Charvi did it at 7 PM when QA had logged off.

---

## 6. Meta Arguments Every Resource Accepts

Some arguments are not defined by the provider at all. Terraform itself adds them to every resource, and they change *how* Terraform handles the block rather than what AWS builds.

| Meta argument | What it does | Example |
|---|---|---|
| `count` | Creates N copies, addressed by index | `count = 4` gives `api[0]` to `api[3]` |
| `for_each` | Creates one copy per map key or set item | `for_each = toset(["billing", "reports"])` |
| `depends_on` | Adds an ordering the code cannot show by reference | `depends_on = [aws_s3_bucket.reports]` |
| `provider` | Picks a non default provider configuration | `provider = aws.singapore` |
| `lifecycle` | A nested block with rules like `prevent_destroy` | `ignore_changes = [tags["LastPatched"]]` |

```hcl
provider "aws" {
  alias  = "singapore"
  region = "ap-southeast-1"
}

resource "aws_s3_bucket" "reports" {
  bucket = "patients-staging-reports"
}

resource "aws_s3_bucket" "reports_dr" {
  provider = aws.singapore
  bucket   = "patients-staging-reports-dr"
}

resource "aws_instance" "worker" {
  for_each = toset(["billing", "reports"])

  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.small"

  depends_on = [aws_s3_bucket.reports]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["LastPatched"]]
  }

  tags = {
    Name = "patients-${each.key}"
  }
}
```

*Meta arguments in action: a second region through provider, two workers through for_each, an explicit order and lifecycle rules.*

`count` and `for_each` cannot both be used in one block. `count`, `for_each` and `depends_on` also work on `module` blocks. Each has a full lesson later in this course.

---

## 7. The Errors You Will Meet

Argument mistakes are caught by `terraform validate`, which needs no cloud credentials. These are real messages from Terraform 1.17 with AWS provider 6.x.

#### A typo in the name

```plaintext
Error: Unsupported argument

  on main.tf line 3, in resource "aws_instance" "typo":
   3:   instance_typ = "t3.medium"

An argument named "instance_typ" is not expected here. Did you mean
"instance_type"?
```

#### A required argument left out

```plaintext
Error: Missing required argument

  on main.tf line 6, in resource "aws_db_instance" "missing":
   6: resource "aws_db_instance" "missing" {

The argument "instance_class" is required, but no definition was found.
```

#### The wrong type

```plaintext
Error: Incorrect attribute value type

  on main.tf line 14, in resource "aws_instance" "badtype":
  14:   tags       = ["staging"]

Inappropriate value for attribute "tags": map of string required.
```

#### The same argument twice

```plaintext
Error: Attribute redefined

  on main.tf line 5, in resource "aws_instance" "dup":
   5:   instance_type = "t3.large"

The argument "instance_type" was already set at main.tf:3,3-16. Each argument
may be set only once.
```

Here is how Charvi shipped the cost fix safely:

1. **Split the change:** one pull request for `instance_type` only, the AMI upgrade later.
2. **Add a guard rail:** moved the size into a variable with a validation rule allowing only t3 sizes.
3. **Read the plan:** confirmed *0 to add, 4 to change, 0 to destroy* and no `forces replacement` lines.
4. **Pick a quiet time:** applied after QA logged off, since a resize stops each server briefly.
5. **Check the bill:** a week later the staging forecast showed about ₹13,000 a month instead of ₹1.1 lakh.

> 💡 **The habit that saved the data**
> 
> Before approving any plan, search it for forces replacement and for the destroy count in the last line. A tilde is usually safe. A -/+ on a server that holds data needs a second look and often a separate change.

---

## 8. Common Myths

**✅ Pros**

- Reality: changing an argument can update in place or replace the whole resource; the plan tells you which.
- Reality: skipped optional arguments still take a value, from a default or from AWS.
- Reality: count, for_each, depends_on, provider and lifecycle come from Terraform, not the provider.
- Reality: attributes like id and arn are read only; you can only reference them.

**❌ Cons**

- Myth: editing an argument always just edits the existing resource.
- Myth: if you do not write an argument, AWS leaves that setting empty.
- Myth: meta arguments are special AWS settings.
- Myth: you can set any value you see in terraform show.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Bundling an AMI change with other edits | Plan replaces servers and nobody notices | Ship ForceNew changes on their own and read the plan |
| Hard coding sizes copied from blogs | Staging costs as much as production | Use a variable with a validation rule |
| Using a list where a map is required | Incorrect attribute value type error | Check the type on the Registry page |
| Trying to set `id` or `arn` | Validation rejects it | Only reference computed attributes |
| Assuming in place means no downtime | Servers restart during work hours | Check how the provider applies that change |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Argument vs attribute? | Arguments are set in code; attributes are read, including computed ones like id |
| What makes a change force replacement? | The provider marks the argument ForceNew because the API cannot change it in place |
| Name the resource meta arguments | count, for_each, depends_on, provider, lifecycle |
| What happens if you skip an optional argument? | A provider default or a value chosen by the cloud applies |
| How do you stop bad values early? | Typed variables with validation blocks, plus terraform validate in CI |

#### A weak answer and a strong one

> Arguments are the values we pass inside a resource, like instance type and AMI.

> Arguments are name and value pairs whose names and types come from the provider schema, and they can be required, optional or computed. Terraform adds meta arguments like count, for_each and depends_on. Changing some arguments, like ami on aws_instance, forces replacement, so I always check the plan for forces replacement. I once caught a plan that would have destroyed four staging servers that way.

The strong answer covers the schema, meta arguments and replacement, then backs it with a real save.

---

## 11. Try This Today

This needs no cloud account. It uses the built in `terraform_data` resource, whose `triggers_replace` argument forces replacement whenever its value changes.

```hcl
variable "size" {
  type    = string
  default = "t3.medium"
}

resource "terraform_data" "server" {
  input            = var.size
  triggers_replace = "ubuntu-24.04"
}
```

*main.tf for the exercise.*

- **Step 1:** run `terraform init` and `terraform apply -auto-approve`.
- **Step 2:** run `terraform plan -var size=t3.small` and look at the symbol next to the resource.
- **Step 3:** change `triggers_replace` to `"ubuntu-26.04"`, plan again and see the resource marked `must be replaced` with `-/+`.
- **Step 4:** add `inptu = 1` and run `terraform validate` to read the typo error.

With Terraform 1.17 on a laptop, step 3 prints this; the id will differ:

```plaintext
  # terraform_data.server must be replaced
-/+ resource "terraform_data" "server" {
      ~ id               = "eed595cd-8d35-1d39-05ef-8db024c138fc" -> (known after apply)
      ~ output           = "t3.medium" -> (known after apply)
      ~ triggers_replace = "ubuntu-24.04" -> "ubuntu-26.04"
        # (1 unchanged attribute hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

---

## 12. Key Takeaways

- An argument is one name = value pair; each name appears once per body.
- The provider schema marks arguments required or optional and decides their types.
- Attributes such as id and arn are read only values you reference, not set.
- Some argument changes update in place, others force replacement; always read the plan.
- count, for_each, depends_on, provider and lifecycle are meta arguments from Terraform itself.
- Next up is **Expressions**, which covers everything you can write on the right side of an equals sign, from references and string templates to conditionals and for expressions.
