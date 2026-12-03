# Functions

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-functions

Vanya was a cloud engineer at a health insurance startup in Pune with about 3 lakh policy holders. The company ran four AWS environments, dev, qa, staging and prod, each in its own VPC in the Mumbai region with six subnets. All 24 subnet CIDRs had been worked out by hand in a Google Sheet and then typed into Terraform, one string at a time.

When staging needed a third availability zone, Vanya added two subnets. The apply failed halfway with `InvalidSubnet.Conflict`, because one new CIDR was a copy of an existing one with a single digit off in the wrong place. It took 90 minutes and two people to trace it back to the sheet. In the same week the finance team asked why ₹1.8 lakh of monthly spend showed up as untagged in Cost Explorer. Three resources had a tag key spelled `Enviroment`, because every resource carried its own hand written tag map.

Both problems had the same root cause: values that a computer should calculate were being typed by a person. Terraform has a library of **built in functions** for exactly this, and Vanya rebuilt the network code with a handful of them.

![Map of this topic. A black header node, Functions, points to six parts in a dashed box. The core idea, built in with no custom ones. cidrsubnet, subnets without a sheet. terraform console, test before you write. Files and templates, templatefile and jsonencode. Function families, string, map and network. And interview questions, what they really ask.](../images/terraform-functions/1796030384650-295482503.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Functions Are

> 💡 **In one line**
> 
> Terraform functions are built in operations you call inside HCL expressions, written as `name(arg1, arg2)`, that transform and combine values such as strings, numbers, lists, maps, CIDR ranges and files while Terraform evaluates your configuration.

Functions run inside Terraform itself, not on your servers and not in the cloud. They take values in and return a new value, and you can use the result anywhere an expression is allowed: arguments, locals, outputs, variable validation and conditions.

There is one rule that surprises people coming from programming languages: **you cannot write your own functions in HCL**. You compose the built in ones, use `locals` to name intermediate results, and use `for` expressions for loops. Since Terraform 1.8, providers can also ship their own functions, called with a prefix like `provider::aws::arn_parse(...)`, but those still come from the provider, not from you.

> If you are about to type a value that can be derived from another value, there is probably a function for it.

---

## 2. Test Functions First in terraform console

The fastest way to learn a function is `terraform console`. It opens an interactive prompt where you can type any expression and see the result. Run it inside a project folder and it can also read your variables and locals. No cloud credentials are needed for pure functions.

```bash
terraform console
```

*Type an expression after the > prompt. Press Ctrl+D or type exit to leave.*

```plaintext
> upper("payments")
"PAYMENTS"
> max(5, 12, 9)
12
> join(",", ["10.0.1.0/24", "10.0.2.0/24"])
"10.0.1.0/24,10.0.2.0/24"
> cidrsubnet("10.40.0.0/16", 8, 2)
"10.40.2.0/24"
> merge({ Project = "payments" }, { Env = "prod" })
{
  "Env" = "prod"
  "Project" = "payments"
}
```

*Real output from terraform console on Terraform 1.x.*

You can also pipe a single expression in, which is handy in scripts: `echo 'cidrsubnets("10.40.0.0/16", 8, 8, 4)' | terraform console`.

---

## 3. The Function Families

The Terraform documentation groups functions by what they work on. You do not need to memorise all of them, but you should know which family to look in.

| Family | Functions you will actually use | Typical job |
|---|---|---|
| String | format, join, split, lower, upper, replace, trimspace, regex | Build names, clean input |
| Collection | merge, lookup, length, keys, values, flatten, concat, contains, toset | Combine tags, pick per env values |
| Numeric | max, min, ceil, floor, parseint | Sizing and counts |
| Encoding | jsonencode, jsondecode, yamldecode, base64encode | IAM policies, config files |
| Filesystem | file, templatefile, fileexists, filebase64 | User data, scripts, policies |
| IP network | cidrsubnet, cidrsubnets, cidrhost, cidrnetmask | VPC and subnet plans |
| Type conversion and errors | tostring, tonumber, tolist, try, can | Safe defaults and validation |
| Date and hash | timestamp, plantimestamp, formatdate, sha256, md5 | Labels and change detection |

---

## 4. String and Collection Functions in Real Code

This is the shape of the `locals` block Vanya ended up with. It removes every hand typed tag map and every per environment if statement.

```hcl
locals {
  env      = "prod"
  vpc_cidr = "10.40.0.0/16"
  azs      = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]

  common_tags = {
    Project   = "payments"
    ManagedBy = "terraform"
  }

  instance_types = {
    dev     = "t3.micro"
    staging = "t3.small"
    prod    = "m6i.large"
  }

  tags          = merge(local.common_tags, { Env = local.env })
  instance_type = lookup(local.instance_types, local.env, "t3.micro")
  bucket_name   = lower(format("%s-%s-invoices-%s", local.common_tags.Project, local.env, "Ap-South-1"))
}
```

*locals.tf. Every resource now uses tags = local.tags, so a misspelled key can only exist in one place.*

- **merge:** combines maps from left to right. If two maps share a key, the later one wins, which is how an environment overrides a default.
- **lookup:** reads a key from a map and returns the third argument if the key is missing. Without that default, a missing key is an error.
- **format:** builds a string from a pattern, like printf. `%s` is a string and `%d` a number.
- **lower:** S3 bucket names must be lowercase, so wrapping the name in lower() removes a whole class of apply errors.

Running `terraform plan` on a project with outputs for these locals shows the computed values. This is from a test folder with only locals and outputs, so it needs no provider.

```plaintext
Changes to Outputs:
  + bucket_name     = "payments-prod-invoices-ap-south-1"
  + instance_type   = "m6i.large"
  + tags            = {
      + Env       = "prod"
      + ManagedBy = "terraform"
      + Project   = "payments"
    }
```

> **Note**
> 
> `try()` is the modern way to read something that may not exist. `try(local.instance_types["qa"], "t3.micro")` returns "t3.micro" because qa is missing, while `local.instance_types["qa"]` on its own fails with an Invalid index error.

---

## 5. Networking With cidrsubnet and cidrsubnets

`cidrsubnet(prefix, newbits, netnum)` carves a smaller network out of a bigger one. *newbits* is how many bits to add to the prefix length, and *netnum* is which of the resulting subnets you want, counting from zero.

![How cidrsubnet splits a VPC, top to bottom. A black node, VPC CIDR 10.40.0.0/16. It points to a yellow node, newbits equals 8, so 16 plus 8 gives /24 subnets. That splits into two branches. netnum 0, 1 and 2 give 10.40.0.0/24 to 10.40.2.0/24, which become the public subnets, one per AZ. netnum 10, 11 and 12 give 10.40.10.0/24 to 10.40.12.0/24, which become the private subnets, one per AZ.](../images/terraform-functions/1796030386011-486009546.png)

*Leaving a gap between 2 and 10 gives room to add more public subnets later without renumbering.*

```hcl
locals {
  public_subnets  = [for i, az in local.azs : cidrsubnet(local.vpc_cidr, 8, i)]
  private_subnets = [for i, az in local.azs : cidrsubnet(local.vpc_cidr, 8, i + 10)]
}
```

*A for expression calls cidrsubnet once per availability zone. i is the index, 0 to 2.*

```plaintext
  + private_subnets = [
      + "10.40.10.0/24",
      + "10.40.11.0/24",
      + "10.40.12.0/24",
    ]
  + public_subnets  = [
      + "10.40.0.0/24",
      + "10.40.1.0/24",
      + "10.40.2.0/24",
    ]
```

`cidrsubnets` (plural) allocates several consecutive subnets of different sizes in one call, so they never overlap. `cidrsubnets("10.40.0.0/16", 8, 8, 4)` returns `10.40.0.0/24`, `10.40.1.0/24` and `10.40.16.0/20`, skipping forward so the /20 starts on a valid boundary. If you ask for a subnet that does not fit, Terraform refuses during plan instead of AWS failing during apply:

```plaintext
Error: Error in function call

Call to function "cidrsubnet" failed: prefix extension of 8 does not
accommodate a subnet numbered 300.
```

---

## 6. Files, Templates and Encoding

#### templatefile for user data

`templatefile(path, vars)` reads a file and fills in placeholders. The recommended extension is `.tftpl`. Inside it, `${...}` inserts a value and `%{ for }` loops.

```bash
#!/bin/bash
set -euo pipefail
echo "APP_ENV=${env}" >> /etc/environment
%{ for port in ports ~}
ufw allow ${port}/tcp
%{ endfor ~}
systemctl restart payments-api
```

*templates/user_data.sh.tftpl. The ~ trims the newline after each directive so the output has no blank lines.*

```hcl
locals {
  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    env   = local.env
    ports = [8080, 9100]
  })
}
```

*path.module keeps the path correct when this code lives inside a module.*

```plaintext
#!/bin/bash
set -euo pipefail
echo "APP_ENV=prod" >> /etc/environment
ufw allow 8080/tcp
ufw allow 9100/tcp
systemctl restart payments-api
```

*The rendered script, as printed by terraform console for local.user_data.*

#### jsonencode for policies

Hand written JSON inside a heredoc breaks on one missing comma. `jsonencode` turns an HCL object into valid JSON every time, and you can use references inside it.

```hcl
locals {
  bucket_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = ["arn:aws:s3:::${local.bucket_name}", "arn:aws:s3:::${local.bucket_name}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}
```

*A bucket policy that denies plain HTTP. Pass local.bucket_policy to an aws_s3_bucket_policy resource.*

---

## 7. When Functions Are Evaluated

Functions run while Terraform builds the plan. If every input is already known, you see the result in the plan. If an input is something AWS only returns after creation, like a subnet ID, the result shows as `(known after apply)` and is filled in during apply.

![Flow in two rows. Top row, left to right: an expression such as merge or cidrsubnet, then a yellow check, are the inputs known, done at plan time, then yes, the value is shown in the plan. From the check, a second path drops to the bottom row: no, shown in grey, known after apply, then terraform apply in yellow, when resource IDs exist, then a black node, the final value saved in state.](../images/terraform-functions/1796030387139-470614231.png)

*Most functions resolve at plan time. Only values that depend on new resources wait for apply.*

- **file and templatefile:** read files at plan time. They cannot read a file that another resource creates during the same apply.
- **timestamp and uuid:** return a new value on every run, so using them in a resource argument causes a change on every single plan. For a date that is set once and then stays fixed, use the `time_static` resource from the hashicorp/time provider. `plantimestamp()` is known during plan instead of after apply, but it still changes on every run.
- **Sensitive values:** if an input is marked sensitive, the function result stays sensitive and is hidden in plan output.

---

## 8. Vanya's Network, Rebuilt

1. **Write down the rules:** the existing subnets already followed a pattern, one /16 per environment, public subnets at netnum 0 to 9 and private ones at 10 to 19.
2. **Prove the maths in console:** run the cidrsubnet expressions in `terraform console` and compare them with the existing subnets.
3. **Replace the strings:** swap the 24 hard coded CIDRs for the two for expressions, keyed by availability zone.
4. **Check for drift:** run `terraform plan` in each environment. It must show no changes to existing subnets.
5. **Fix tagging once:** replace every tag map with `merge(local.common_tags, ...)` and let the plan show the corrected keys.
6. **Add the third AZ:** append `ap-south-1c` to the azs list and review a plan with exactly two new subnets.

> 💡 **What changed**
> 
> Vanya still made decisions, such as which /16 each environment gets and where the gap between public and private ranges sits. The functions only did the arithmetic and the repetition, which is exactly the part humans get wrong.

The third AZ went in with a one line change and a clean plan. The Google Sheet was archived. At the next month end the untagged spend in Cost Explorer dropped to zero, because there was now only one place where a tag key could be spelled.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: HCL has no user defined functions; you compose built in ones and name results with locals.
- Reality: functions run inside Terraform during plan, not on the servers or in the cloud.
- Reality: lookup without a default fails on a missing key; try gives a safe fallback.
- Reality: cidrsubnet catches impossible subnets at plan time, long before AWS sees them.

**❌ Cons**

- Myth: you can write a custom function in a .tf file.
- Myth: templatefile runs the script on the server.
- Myth: lookup always returns something, so it is safe without a default.
- Myth: CIDR maths is safer in a spreadsheet you can see.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| timestamp() in a tag | Every plan shows a change | Use a time_static resource for a fixed date |
| Hand written JSON in a heredoc | One missing comma breaks the policy | Build it with jsonencode |
| Changing the azs order | Subnet CIDRs shift and get replaced | Key subnets by AZ name, append new AZs at the end |
| Relative paths in templatefile | Breaks when the code moves into a module | Use path.module |
| Guessing function output | Surprise values in plan | Try it in terraform console first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Can you write custom functions in Terraform? | No in HCL; compose built ins, use locals; provider defined functions since 1.8 |
| What does cidrsubnet("10.0.0.0/16", 8, 3) return? | 10.0.3.0/24, and what newbits and netnum mean |
| lookup vs try? | lookup needs a default for missing keys; try catches any error in an expression |
| Why use jsonencode for IAM policies? | Always valid JSON, references allowed, no heredoc escaping |
| Why does timestamp() cause constant diffs? | New value on every run; use time_static for a fixed date |

#### A weak answer and a strong one

> Terraform has functions like merge and lookup that we use for different things.

> Terraform only has built in functions, called inside expressions while the plan is built. I use merge for a single shared tag map, lookup or try for per environment values, cidrsubnet with a for expression to derive every subnet from the VPC CIDR, and templatefile plus jsonencode for user data and policies. I always test new expressions in terraform console first. That approach replaced 24 hand typed CIDRs and removed a tag typo that was hiding about ₹1.8 lakh a month of spend.

---

## 11. Try This Today

This needs no cloud account and costs nothing. Budget about 15 minutes.

- **Set up:** create an empty folder with a `main.tf` that holds only the locals block from section 4, then run `terraform init`.
- **Explore:** open `terraform console` and try `local.tags`, `local.instance_type` and `cidrsubnets("10.40.0.0/16", 8, 8, 4)`.
- **Break it:** try `lookup(local.instance_types, "qa")` without a default, then fix it with a third argument and with `try()`.
- **Template:** add the user data template from section 6 and print `local.user_data` in console.
- **Plan:** add outputs for the subnet lists and run `terraform plan` to see them without creating anything.

---

## 12. Key Takeaways

- Terraform functions are built in; you compose them and name results with locals.
- terraform console is the quickest way to test any expression before using it.
- merge and lookup or try remove copy pasted tag maps and per environment conditionals.
- cidrsubnet and cidrsubnets turn subnet planning into code that cannot overlap by accident.
- templatefile and jsonencode produce scripts and policies that are always well formed.
- Next up is **Input Variables**, which shows how to feed values like env and vpc_cidr into this code from outside instead of hard coding them in locals.
