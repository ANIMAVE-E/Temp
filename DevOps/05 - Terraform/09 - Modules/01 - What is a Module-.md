# What is a Module?

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-a-module

Samar worked as the only DevOps engineer at a digital agency in Pune that hosted marketing websites for nine clients. Every site used the same setup on AWS: an S3 bucket for the files, versioning, a public access block and a few tags. Two years earlier someone had written about 140 lines of Terraform for the first client. For every new client after that, the folder was simply copied, renamed and edited by hand.

Then a client deleted a folder of 3,400 product images by mistake and asked for it back. Samar opened the bucket and found versioning switched off. A security review six months earlier had asked for versioning on every bucket, and Samar had patched the nine copies over two tiring days. Two folders had been missed. Restoring the images from a designer's laptop took a full day and an awkward call with the client. Samar realised the real problem was not one missed line. The real problem was having nine copies of the same idea.

![Map of this topic. At the top is What is a Module, in a black box. Below it are six parts in two rows. A folder of .tf files with inputs, resources and outputs, highlighted. Module sources: local paths, the Registry and Git. Why copy paste fails, with nine client folders. Samar's fix, one module and nine calls. Calling a module with the module block, highlighted. Interview questions, what they really ask.](../images/terraform-what-is-a-module/1796030564625-256987667.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Module Actually Is

> 💡 **In one line**
> 
> A Terraform module is a folder of .tf files that is used as one unit: it takes input variables, creates a set of resources and hands back output values, so the same infrastructure can be built many times from one tested definition.

You have already been writing modules without knowing it. Terraform treats **every folder of .tf files as a module**. The folder where you run `terraform plan` is called the **root module**. When that folder uses a `module` block to pull in another folder, the folder being pulled in is a **child module**. Both get their own lessons right after this one.

The easiest way to think about a module is as a function in code. Variables are the parameters, resources are the body, and outputs are the return values. The caller does not care how many resources live inside. It passes a few values in and reads a few values out.

> If you have copied a Terraform folder more than twice, you have found a module waiting to be written.

---

## 2. Why Copy Paste Breaks Down

Copying a working folder feels fast on day one. The cost shows up later, every time something has to change.

| Question | Nine copied folders | One module, nine calls |
|---|---|---|
| Where does a security fix go? | Into nine files, by hand | Into one file in the module |
| How do you review a change? | Nine diffs that should match | One diff, reviewed once |
| What does a new client cost? | Copy 140 lines and edit names | Add a module block of about 5 lines |
| Can copies drift apart? | Yes, silently | Only if someone changes the inputs |
| How do you find all sites? | Search folders and hope | Search for the module source |

Modules also hide detail. A new teammate reading the root folder sees `module "site_chaiwala"` and understands the intent at once, without reading three resource blocks and their arguments.

---

## 3. The Three Parts Inside Every Module

A well shaped module keeps its inputs, its resources and its outputs in separate files. The file names are a convention, not a rule, because Terraform reads every .tf file in the folder together. Here is the module Samar wrote.

```plaintext
modules/static-site/
  versions.tf
  variables.tf
  main.tf
  outputs.tf
```

*The folder name is the module's identity on disk. Nothing else marks it as a module.*

#### Inputs: variables.tf

```hcl
variable "name" {
  type        = string
  description = "Short client name used in the bucket name"
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "tags" {
  type    = map(string)
  default = {}
}
```

*A variable without a default is required. Callers must pass `name`; `environment` and `tags` are optional.*

#### Resources: main.tf

```hcl
resource "aws_s3_bucket" "this" {
  bucket = "${var.name}-${var.environment}-site"
  tags   = var.tags
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

*Versioning and the public access block are no longer optional. Every caller gets them.*

The resources are named `this`, a common habit for a module that creates one main thing of each type. Inside the module, names stay short because the module name already gives context.

#### Outputs: outputs.tf and versions.tf

```hcl
output "bucket_name" {
  value = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.this.arn
}
```

*Outputs are the only values a caller can read from the module.*

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}
```

*A module states the minimum provider version it needs. The caller decides the exact version.*

![Flow through a module from top to bottom. The caller, a module block with values, in black. Then variables.tf with name, environment and tags. Then main.tf with the bucket, versioning and public access block, highlighted in yellow. Then outputs.tf with bucket_name and bucket_arn. At the bottom, the caller reads module.site_chaiwala.bucket_name, in black.](../images/terraform-what-is-a-module/1796030566695-819014928.png)

*Values go in through variables and come out through outputs. Nothing else crosses the boundary.*

---

## 4. Calling a Module

A caller uses a `module` block. The label after `module` is the local name of this copy. `source` says where the code lives, and every other argument sets one of the module's input variables.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

module "site_chaiwala" {
  source = "./modules/static-site"
  name   = "chaiwala"
  tags   = { client = "chaiwala" }
}

module "site_pinkcity" {
  source      = "./modules/static-site"
  name        = "pinkcity"
  environment = "staging"
}

output "chaiwala_bucket" {
  value = module.site_chaiwala.bucket_name
}
```

*Two calls to the same folder create two independent sets of resources.*

After you add or change a module block, run `terraform init` so Terraform can register the module. On a Mac with Terraform 1.x the module part of the output looks like this; provider versions will differ on your machine.

```bash
terraform init
```

```plaintext
Initializing the backend...
Initializing modules...
- site_chaiwala in modules/static-site
- site_pinkcity in modules/static-site
Initializing provider plugins...
- Finding hashicorp/aws versions matching ">= 5.0.0, ~> 6.0"...

Terraform has been successfully initialized!
```

Notice the version line. Terraform combined the module's `>= 5.0` with the root's `~> 6.0` and picks a version that satisfies both. In the plan, every resource created by a module gets an address that starts with the module name.

```bash
terraform plan
```

```plaintext
  # module.site_chaiwala.aws_s3_bucket.this will be created
  + resource "aws_s3_bucket" "this" {
      + bucket = "chaiwala-prod-site"
      ...
  # module.site_pinkcity.aws_s3_bucket.this will be created
  + resource "aws_s3_bucket" "this" {
      + bucket = "pinkcity-staging-site"
      ...
Plan: 6 to add, 0 to change, 0 to destroy.
```

*Shortened plan. Two calls times three resources gives six resources to add.*

---

## 5. Where Modules Come From

The `source` argument can point to many places. These are the ones you will see in real teams.

| Source type | Example source value | Version pinning |
|---|---|---|
| Local path | ./modules/static-site | None, it is whatever is on disk |
| Terraform Registry | terraform-aws-modules/vpc/aws | version = "~> 6.0" argument |
| Git over HTTPS | git::https://github.com/example-org/tf-modules.git//static-site?ref=v1.4.0 | ref= a tag or commit |
| GitHub shorthand | github.com/example-org/tf-modules//static-site?ref=v1.4.0 | ref= a tag or commit |
| S3 bucket | s3::https://s3.ap-south-1.amazonaws.com/example-tf-modules/static-site.zip | Version is in the file name |

A Registry module looks the same as a local one, with one extra argument. The `version` argument only works for registry sources; Git sources pin with `?ref=` instead.

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "agency-vpc"
  cidr = "10.20.0.0/16"
  azs  = ["ap-south-1a", "ap-south-1b"]
}
```

*The double slash in Git sources, as in `.git//static-site`, means a sub folder inside the repository.*

> **Note**
> 
> Terraform downloads remote modules into `.terraform/modules` during `terraform init`. If you change a module's source or version, run `terraform init` again, or use `terraform init -upgrade` to pick newer versions allowed by your constraint.

---

## 6. Samar's Fix, Step by Step

Samar did not want to destroy and recreate nine live buckets full of client images. Terraform's `moved` block solved that. It tells Terraform that an existing resource now lives at a new address, so the state is updated instead of the bucket being replaced.

![One module feeding many calls. At the top, modules/static-site, written and reviewed once, highlighted. Below it three calls side by side: site_chaiwala with name chaiwala, site_pinkcity with name pinkcity, and seven more calls, one per client. All three lead to a black box at the bottom: one fix in the module reaches all nine sites.](../images/terraform-what-is-a-module/1796030568057-884620600.png)

*One module, nine calls. A change in the module reaches every client on the next apply.*

1. **Write the module:** create `modules/static-site` with the three resources, inputs and outputs shown above.
2. **Replace one client first:** in the chaiwala folder, delete the old resource blocks and add the `module` block.
3. **Add moved blocks:** one per resource, from the old address to the new module address.
4. **Plan and read carefully:** the plan must say *has moved to* and show nothing to destroy.
5. **Apply, then repeat:** roll out to the other eight folders one at a time.
6. **Catch the gaps:** for the two folders that had missed the fix, the plan now shows versioning being added.

```hcl
moved {
  from = aws_s3_bucket.site
  to   = module.site_chaiwala.aws_s3_bucket.this
}
```

*One moved block per resource. Terraform 1.1 and later understand moved blocks.*

```plaintext
  # aws_s3_bucket.site has moved to module.site_chaiwala.aws_s3_bucket.this
    resource "aws_s3_bucket" "this" {
        bucket = "chaiwala-prod-site"
        id     = "chaiwala-prod-site"
        # (9 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

*What a clean move looks like in the plan. The bucket stays exactly as it is.*

In the two folders that had been missed months earlier, the plan showed `Plan: 1 to add, 0 to change, 0 to destroy.` That one new resource was the versioning setting. Samar applied it in both places within ten minutes. When the next security request arrived a month later, asking for a new tag on every bucket, it was a one line change in the module and one reviewed pull request.

> 💡 **Why this works**
> 
> The module did not add a new AWS feature. It changed where the decision lives. Versioning is now part of what a static site means at this agency, so no future client folder can forget it.

---

## 7. Common Myths

**✅ Pros**

- Reality: any folder of .tf files is a module, including the one you run plan in.
- Reality: a small local module of three resources is often the most useful kind.
- Reality: modules do not create resources by themselves; only a module block that is applied does.
- Reality: moved blocks let you refactor existing resources into a module without recreating them.

**❌ Cons**

- Myth: modules are special packages you must publish to the Registry.
- Myth: a module is only worth writing for big things like a whole VPC.
- Myth: putting code in a modules folder means Terraform will build it.
- Myth: moving resources into a module always destroys and recreates them.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting terraform init after adding a module | Plan fails with a module not installed error | Run terraform init whenever a module block or source changes |
| Hard coding names inside the module | Two calls try to create the same bucket name | Build names from input variables |
| Exposing every attribute as an output | Callers depend on internals you cannot change later | Output only what callers really need |
| Using a remote module without a version | A new release changes your infrastructure on the next init | Pin version for Registry sources and ref for Git |
| Moving resources into a module with no moved block | Plan shows destroy and create for live resources | Add moved blocks and confirm the plan shows has moved to |

---

## 9. Interview Questions on This Topic

Module questions come up in almost every Terraform interview, often as a lead in to how you organise a real project.

| Question | What a strong answer includes |
|---|---|
| What is a Terraform module? | A folder of .tf files used as a unit, with variables in and outputs out |
| Root module vs child module? | Root is where you run commands; a child is called with a module block |
| How does a caller get data out? | Only through output values, read as module.NAME.OUTPUT |
| How do you version a shared module? | Registry version constraints or Git tags with ?ref= |
| How do you refactor into a module safely? | moved blocks, then a plan that shows moves and no destroys |

#### A weak answer and a strong one

> A module is a reusable piece of Terraform code that you can use again.

> A module is any folder of .tf files used as one unit. It takes input variables, creates resources and exposes outputs, like a function. The folder I run plan in is the root module, and anything it calls with a module block is a child. I wrote a static site module for nine client buckets, used moved blocks to adopt the live buckets without recreating them, and that fixed two buckets that had drifted without versioning.

The strong answer defines the term, uses the function idea, names root and child correctly and finishes with a real refactor. An interviewer can now ask about moved blocks or versioning, and the candidate has answers ready.

---

## 10. Try This Today

You can practise modules with no cloud account at all by using the `local` provider, which writes files on your own machine. It takes about 15 minutes.

- **Create the module:** make `modules/note` with a variable `name`, a `local_file` resource that writes `${path.root}/${var.name}.txt`, and an output `file_path`.
- **Call it twice:** in the parent folder, add two `module` blocks with `source = "./modules/note"` and different names.
- **Run the workflow:** `terraform init`, then `terraform plan`, and read the `module.` addresses in the plan.
- **Apply and inspect:** `terraform apply`, then `terraform state list` to see both module copies in state.
- **Refactor:** rename one module block and add a `moved` block, then confirm the plan shows a move instead of a destroy.

---

## 11. Key Takeaways

- A module is a folder of .tf files used as one unit, with variables in, resources inside and outputs out.
- Every Terraform folder is already a module; the one you run commands in is the root module.
- A module block with a source and input values creates one independent copy of the module's resources.
- Pin remote modules with version for the Registry and ?ref= for Git, and run terraform init after changes.
- moved blocks let you pull live resources into a module without destroying them.
- Next up is **Root Module**, which explains the folder you run Terraform from, what belongs only there and why it owns the state.
