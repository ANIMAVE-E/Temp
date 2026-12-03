# Built-in Functions

*Terraform › Expressions & Functions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-built-in-functions

Harsh was the only DevOps engineer at an edtech startup in Hyderabad that ran online mock tests for about 1.2 lakh students. Before the exam season, the product team wanted three new environments: a load test copy, a staging copy for the new proctoring feature and a second production region. Harsh started the way the original code was written, by copying folders and editing values by hand.

At 11 PM, an hour before a mock test for 60,000 students was due to open, the apply for the new staging environment failed. One subnet CIDR had been copied twice, so AWS refused it with an `InvalidSubnet.Conflict` error. The fix took 45 minutes. In the same run an S3 bucket called `LearnX-Exam-Uploads` failed because bucket names cannot contain capital letters. And at the end of the month, finance could not split a ₹3.8 lakh AWS bill by team, because 140 resources had tags typed by hand with five different spellings of *Environment*.

None of these were hard problems. They were arithmetic, string cleanup and copy paste, which is exactly what Terraform's built-in functions are for.

![Map of this topic. A black header node, Built-in Functions, points to six parts. The core idea, a function name and its arguments. terraform console, to test before you write. Strings and collections, such as format, merge and lookup. Network math with cidrsubnet and cidrhost. Encoding and files with jsonencode and templatefile. And interview questions, what they really ask.](../images/terraform-built-in-functions/1796030731239-444105852.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Built-in Functions Are

> 💡 **In one line**
> 
> Built-in functions are ready made operations that ship inside the Terraform binary, called as `name(argument, argument)` anywhere an expression is allowed, so you can transform strings, numbers, lists, maps, network ranges and JSON without writing anything outside your configuration.

Terraform has more than a hundred of them. You cannot define your own functions in HCL. Since Terraform 1.8, providers can also ship functions, called with a prefix such as `provider::aws::arn_parse(...)`, but the everyday ones are built in.

| Category | Functions you will use most | Typical job |
|---|---|---|
| String | format, lower, upper, replace, join, split, trimspace, substr | Resource names, prefixes, labels |
| Numeric | min, max, ceil, floor, abs, sum | Sizing, counts, thresholds |
| Collection | length, merge, lookup, contains, flatten, keys, values, toset, zipmap | Tags, per environment settings, loops |
| IP network | cidrsubnet, cidrsubnets, cidrhost | Subnet plans without spreadsheets |
| Encoding | jsonencode, jsondecode, yamldecode, base64encode | IAM policies, user data, config files |
| Filesystem | file, templatefile, fileexists | Scripts and templates kept next to the code |
| Type and safety | try, can, coalesce, tostring, tonumber | Optional values and input validation |
| Date, time and hash | timestamp, formatdate, md5, sha256, uuid | Labels and checksums, used with care |

Every function is evaluated during `plan`, on your machine or CI runner. Functions do not call cloud APIs, so they cost nothing and are fast.

---

## 2. Test Every Function in terraform console First

The fastest way to learn a function is to try it. `terraform console` opens an interactive prompt where you can type any expression. Run it inside a project folder and it can also read your variables and locals.

```bash
terraform console
echo 'cidrsubnet("10.20.0.0/16", 8, 1)' | terraform console
```

*The first form is interactive. The second pipes one expression in, which is handy in scripts.*

These are real results from Terraform 1.17 on a Mac. Typing `exit` or pressing Ctrl+D leaves the console.

```plaintext
> upper("ap-south-1")
"AP-SOUTH-1"
> format("%s-%s-%03d", "learnx", "prod", 7)
"learnx-prod-007"
> cidrsubnet("10.20.0.0/16", 8, 1)
"10.20.1.0/24"
> lenght(["a"])

Error: Call to unknown function

There is no function named "lenght". Did you mean "length"?
```

> **Note**
> 
> The console never creates or changes infrastructure. It only evaluates expressions, so it is safe to use against a production folder to check what a local really contains.

---

## 3. String and Number Functions

Most naming bugs are string bugs. Harsh's capital letter bucket needed only two functions to become a valid name.

```plaintext
> lower(replace("LearnX Exam-prod", " ", "-"))
"learnx-exam-prod"
> join(",", ["a", "b", "c"])
"a,b,c"
> split(",", "10.0.1.0/24,10.0.2.0/24")
tolist([
  "10.0.1.0/24",
  "10.0.2.0/24",
])
> trimspace("  web  ")
"web"
> substr("ap-south-1a", -1, 1)
"a"
> max(3, 9, 4)
9
> ceil(7 / 2)
4
> min([2, 8]...)
2
```

*Console results. A negative offset in substr counts from the end of the string.*

- **format:** works like printf. `%s` is a string, `%d` a number and `%03d` pads to three digits, which keeps names like `web-007` sorted.
- **lower and replace:** turn human friendly names into DNS and S3 friendly names.
- **join and split:** convert between a list and a single string, common for comma separated values in SSM parameters.
- **The ... expansion:** `min([2, 8]...)` spreads a list into separate arguments, because `min` and `max` expect numbers, not a list.

---

## 4. Collection Functions: Tags, Lookups and Lists

Collections are where functions save the most copy paste. The single biggest win for Harsh was `merge`, which combines maps from left to right. When a key appears twice, the later map wins.

```plaintext
> merge({ team = "payments", env = "dev" }, { env = "prod", owner = "harsh" })
{
  "env" = "prod"
  "owner" = "harsh"
  "team" = "payments"
}
> lookup({ dev = "t3.micro", prod = "m7i.large" }, "staging", "t3.small")
"t3.small"
> contains(["dev", "prod"], "qa")
false
> flatten([["10.0.1.0/24"], ["10.0.2.0/24", "10.0.3.0/24"]])
[
  "10.0.1.0/24",
  "10.0.2.0/24",
  "10.0.3.0/24",
]
> toset(["b", "a", "b"])
toset([
  "a",
  "b",
])
> zipmap(["web", "api"], [80, 8080])
{
  "api" = 8080
  "web" = 80
}
> element(["ap-south-1a", "ap-south-1b"], 3)
"ap-south-1b"
```

*Console results for the collection functions used most in real projects.*

- **lookup:** reads a key from a map and falls back to a default when the key is missing.
- **flatten:** turns a list of lists into one list, often after a nested for expression.
- **toset:** removes duplicates and drops ordering, which is what `for_each` needs from a list of strings.
- **element:** wraps around. Index 3 in a two item list returns the second item instead of failing. Use normal indexing like `list[3]` when you want an error for a bad index.

---

## 5. Network Functions: Subnets Without a Spreadsheet

Harsh's 11 PM outage came from typing CIDR blocks by hand. `cidrsubnet(prefix, newbits, netnum)` calculates them instead. It takes the parent range, adds `newbits` to the prefix length, and picks block number `netnum`.

![How cidrsubnet splits a VPC range. A black node holds the VPC range 10.20.0.0/16. It points to a yellow node, newbits equals 8, so 16 plus 8 gives /24 blocks. That node branches to three white nodes: netnum 0 gives 10.20.0.0/24 for public subnet a, netnum 1 gives 10.20.1.0/24 for public subnet b, and netnum 10 gives 10.20.10.0/24 for private subnet a.](../images/terraform-built-in-functions/1796030733372-853178280.png)

*One parent range, one formula, no overlaps.*

```plaintext
> [for i in range(3) : cidrsubnet("10.20.0.0/16", 8, i)]
[
  "10.20.0.0/24",
  "10.20.1.0/24",
  "10.20.2.0/24",
]
> cidrsubnets("10.20.0.0/16", 8, 8, 4)
tolist([
  "10.20.0.0/24",
  "10.20.1.0/24",
  "10.20.16.0/20",
])
> cidrhost("10.20.1.0/24", 10)
"10.20.1.10"
```

*cidrsubnets hands out several blocks of different sizes in one call, aligned so they never overlap.*

Notice the third result of `cidrsubnets`. A /20 must start on a /20 boundary, so Terraform skips ahead to `10.20.16.0` instead of overlapping the two /24 blocks. That is exactly the kind of detail people get wrong by hand.

---

## 6. Encoding and File Functions

IAM policies and EC2 user data are the two places where beginners paste long raw strings. Functions keep them readable and valid.

```hcl
resource "aws_iam_policy" "uploads_write" {
  name = "${local.name_prefix}-uploads-write"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "${aws_s3_bucket.uploads.arn}/*"
    }]
  })
}

resource "aws_launch_template" "web" {
  name_prefix   = "${local.name_prefix}-web-"
  image_id      = var.web_ami_id
  instance_type = lookup(local.instance_types, var.environment, "t3.small")

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tftpl", {
    environment = var.environment
    bucket      = aws_s3_bucket.uploads.bucket
  }))
}
```

*jsonencode writes valid JSON from an HCL object. templatefile fills a template, and base64encode wraps it the way launch templates expect.*

```bash
#!/bin/bash
set -euo pipefail
echo "APP_ENV=${environment}" >> /etc/learnx.env
echo "UPLOAD_BUCKET=${bucket}" >> /etc/learnx.env
systemctl restart learnx-web
```

*user_data.sh.tftpl: the template. Terraform replaces ${environment} and ${bucket} before the script ever reaches the server.*

Rendering it in the console with sample values shows exactly what the instance will receive.

```plaintext
> templatefile("user_data.sh.tftpl", { environment = "prod", bucket = "learnx-exam-prod-uploads-123456789012" })
<<EOT
#!/bin/bash
set -euo pipefail
echo "APP_ENV=prod" >> /etc/learnx.env
echo "UPLOAD_BUCKET=learnx-exam-prod-uploads-123456789012" >> /etc/learnx.env
systemctl restart learnx-web

EOT
```

Prefer `jsonencode` over a heredoc of raw JSON. A missing comma in a heredoc only fails at apply time inside AWS, while a mistake in an HCL object fails at `terraform validate` on your laptop. Use `file()` only for files that need no variables, and `templatefile()` when they do.

---

## 7. Safety Functions: try, can and coalesce

Some functions exist to handle values that might be missing or invalid. They matter most in variable validation, where a clear message beats a confusing AWS error.

```hcl
variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR block such as 10.20.0.0/16."
  }
}
```

*variables.tf: contains checks an allowed list, and can turns any error into false.*

Running `terraform plan -var environment=production` stops before touching any cloud API. This is the real message from Terraform 1.17.

```plaintext
Error: Invalid value for variable

  on variables.tf line 1:
   1: variable "environment" {
    ├────────────────
    │ var.environment is "production"

environment must be dev, staging or prod.

This was checked by the validation rule at variables.tf:4,3-13.
```

| Function | What it returns | Example result |
|---|---|---|
| try(a, b) | The first argument that evaluates without an error | try(tonumber("abc"), 0) gives 0 |
| can(x) | true if x evaluates without an error, else false | can(regex("^[a-z0-9-]+$", "LearnX_Assets")) gives false |
| coalesce(a, b) | The first argument that is not null or an empty string | coalesce("", "default-bucket") gives "default-bucket" |

---

## 8. Harsh's Config, Rebuilt With Functions

Here is the core of what Harsh shipped the next week. Every environment now uses the same files with a different `environment` value.

```hcl
locals {
  name_prefix = lower(replace("${var.project}-${var.environment}", " ", "-"))

  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      CostCentre  = "exam-platform"
      ManagedBy   = "terraform"
    },
    var.extra_tags,
  )

  public_subnets  = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnets = [for i, az in var.azs : cidrsubnet(var.vpc_cidr, 8, i + 10)]

  instance_types = {
    dev     = "t3.micro"
    staging = "t3.small"
    prod    = "m7i.large"
  }
}

resource "aws_subnet" "public" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.main.id
  cidr_block        = local.public_subnets[count.index]
  availability_zone = var.azs[count.index]

  tags = merge(local.common_tags, {
    Name = format("%s-public-%s", local.name_prefix, substr(var.azs[count.index], -1, 1))
  })
}
```

*main.tf: names, tags and subnets all come from functions. This passed terraform validate with the AWS provider 6.x.*

```bash
echo 'local.private_subnets' | terraform console -var environment=prod -var web_ami_id=ami-0abc1234def567890
```

*Check a local with real inputs before running plan.*

```plaintext
[
  "10.20.10.0/24",
  "10.20.11.0/24",
  "10.20.12.0/24",
]
```

![When Terraform evaluates functions, in two rows. First row: config and inputs, meaning variables, locals and data sources, flow into terraform plan, highlighted in yellow, which evaluates every function. When all inputs are known, the plan shows the real value. Second row, reached from terraform plan: when inputs are unknown, shown in grey, the plan shows known after apply, for example a bucket ARN. Then apply creates the resource, and finally the function is evaluated with the real value, shown in black.](../images/terraform-built-in-functions/1796030734391-433777662.png)

*Functions with unknown inputs show (known after apply) in the plan instead of a value.*

> 💡 **Why it worked**
> 
> The functions removed the three things humans kept getting wrong: CIDR arithmetic, name formatting and tag spelling. The next environment took Harsh 12 minutes instead of an evening, and finance got a clean split of the bill by Environment and CostCentre in the first month.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: you cannot write functions in HCL; you combine built-ins, and providers can add a few of their own.
- Reality: functions run locally during plan and never call cloud APIs.
- Reality: try only catches errors while evaluating values, not typos or invalid syntax.
- Reality: timestamp and uuid change on every run, so they cause a diff every plan.

**❌ Cons**

- Myth: you can define a custom function in a .tf file when a built-in is missing.
- Myth: heavy use of functions slows down apply or adds to the AWS bill.
- Myth: wrapping everything in try makes a configuration safe from all errors.
- Myth: timestamp() is a good way to tag when a resource was created.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Typing CIDR blocks by hand | Overlaps and gaps appear when copying | Use cidrsubnet or cidrsubnets from one parent range |
| Inserting a new AZ in the middle of var.azs | netnum shifts, so existing subnets get replaced | Append new AZs at the end, or key subnets by AZ with for_each |
| timestamp() inside tags | Every plan shows a change on every resource | Use a fixed value, or ignore_changes on that tag |
| element() for normal indexing | A bad index silently wraps around | Use list[index] so a mistake fails loudly |
| Raw JSON in a heredoc | A missing comma fails only inside AWS | Build the object in HCL and wrap it in jsonencode |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Can you write custom functions in Terraform? | No in HCL; combine built-ins, locals and for expressions; provider functions since 1.8 |
| How do you calculate subnets? | cidrsubnet with newbits and netnum, cidrsubnets for mixed sizes, checked in console |
| merge with duplicate keys? | The later map wins, which is how defaults plus overrides work |
| try vs can? | try returns the first value that works; can returns true or false, common in validation |
| Why does a plan always show a tag change? | A non deterministic function like timestamp or uuid in the config |

#### A weak answer and a strong one

> Terraform has functions like join and merge that you can use in your code.

> Built-in functions are evaluated at plan time, and I test them in terraform console first. I use merge for default plus override tags, cidrsubnet to derive every subnet from the VPC range, jsonencode for IAM policies and templatefile for user data. I avoid timestamp in tags because it creates a diff on every plan. In my last project, cidrsubnet replaced hand typed CIDRs after an overlap broke an apply.

The strong answer names functions by the problem they solve and shows awareness of side effects. That signals real use, not memorised syntax.

---

## 11. Try This Today

Everything below runs locally with only the Terraform CLI. No cloud account is needed.

1. Create an empty folder and run `terraform console` inside it.
2. Split `10.50.0.0/16` into four /20 blocks with a for expression and `cidrsubnet`.
3. Merge a default tags map with an override map and confirm which value wins for a shared key.
4. Write a `variables.tf` with a `can(regex(...))` validation that only allows lowercase bucket names, then run `terraform plan -var bucket=My_Bucket` to see your error message.
5. Create a small `.tftpl` file and render it with `templatefile` in the console.

---

## 12. Key Takeaways

- Built-in functions ship with Terraform, run during plan and never call cloud APIs.
- terraform console is the quickest way to test any function or local before you use it.
- merge, lookup, format, lower and replace remove most naming and tagging bugs.
- cidrsubnet and cidrsubnets turn subnet planning into a formula that cannot overlap.
- jsonencode and templatefile keep policies and scripts valid; try and can make inputs safe.
- Next up is **Conditional Expressions**, which shows how to choose between two values with `condition ? a : b` and how to turn resources on or off per environment.
