# Sensitive Variables

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-sensitive-variables

Yuvan was a DevOps engineer at a healthtech startup in Chennai that stores lab reports for about 300 clinics. Every pull request to the Terraform repo ran a GitHub Actions job, and a bot posted the plan as a comment so reviewers could read it without opening the logs. It was a popular feature. Nobody looked closely at one line in the plan for the PostgreSQL database: `password = "Lab#Reports2026"`.

The comment sat on the pull request for 11 days. About 140 people in the GitHub organisation could see it, including contractors. A security review before a hospital chain signed its contract found it in minutes. Rotating the master password across nine services took Yuvan's team a three hour maintenance window at midnight. The review report had one clear question for Yuvan: why did Terraform print a password at all, and where else was it stored?

![Map of this topic. At the top is Sensitive Variables. Below it are six parts in two rows. First row: sensitive equals true, hidden in plan output. Sensitive outputs, the error you will hit. Yuvan's leaked password, a PR comment for 11 days. Second row: where secrets still leak, state, JSON and plan files. Ephemeral and write-only, keep secrets out of state. And interview questions, what they really ask.](../images/terraform-sensitive-variables/1796030510311-829228802.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What sensitive = true Actually Does

> 💡 **In one line**
> 
> Setting `sensitive = true` on a variable tells Terraform to hide its value, and every value derived from it, in plan and apply output, but Terraform still stores the real value in plain text in the state file and in saved plan files.

That one line holds both halves of the story. The flag is a **display** control. It stops a password from showing up in a terminal, a CI log or a bot comment, which is exactly what bit Yuvan. It is not encryption, and it does nothing for the state file.

Terraform tracks sensitivity as it flows. If a sensitive variable is used inside a string, a map or a resource argument, the result is sensitive too. Many provider attributes, such as the `password` argument of `aws_db_instance`, are already marked sensitive by the provider, so they are hidden even without the flag on your variable.

---

## 2. Marking a Variable Sensitive

Here is a small configuration you can run on a laptop. It uses the built in `terraform_data` resource, so no cloud account or provider download is needed.

```hcl
variable "db_username" {
  type    = string
  default = "app_admin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

resource "terraform_data" "db" {
  input = {
    username = var.db_username
    password = var.db_password
  }
}
```

*`main.tf`: only `db_password` is marked sensitive.*

```bash
export TF_VAR_db_password='Lab#Reports2026'
terraform init
terraform plan
```

*Single quotes stop the shell from treating # or $ in the password as special characters.*

```plaintext
  # terraform_data.db will be created
  + resource "terraform_data" "db" {
      + id     = (known after apply)
      + input  = {
          + password = (sensitive value)
          + username = "app_admin"
        }
      + output = (known after apply)
    }

Plan: 1 to add, 0 to change, 0 to destroy.
```

*From Terraform 1.17 on a Mac. The username stays visible and the password is redacted.*

Had Yuvan's variable carried this flag, the bot comment would have shown `(sensitive value)` and the incident would not have happened. That is why it is the first fix, even though it is not the last.

---

## 3. Sensitive Outputs and the Error You Will Hit

Try to return a sensitive value from the root module without saying so, and Terraform stops the plan.

```plaintext
Error: Output refers to sensitive values

  on main.tf line 18:
  18: output "db_password" {

To reduce the risk of accidentally exporting sensitive data that was intended
to be only internal, Terraform requires that any root module output
containing sensitive data be explicitly marked as sensitive, to confirm your
intent.
```

```hcl
output "db_password" {
  value     = var.db_password
  sensitive = true
}
```

*The fix: confirm the intent with `sensitive = true` on the output.*

Now see how different commands treat that output after an apply. This matters because people assume "sensitive" means "never printed".

| Command | What it prints | Why it matters |
|---|---|---|
| terraform apply | db_password = <sensitive> | Safe in CI logs |
| terraform output | db_password = <sensitive> | Safe when listing all outputs |
| terraform output db_password | "Lab#Reports2026" | Asking by name shows the value |
| terraform output -raw db_password | Lab#Reports2026 | Meant for scripts, plain text |
| terraform output -json | "value": "Lab#Reports2026" with "sensitive": true | Plain text with a label |

#### Sensitive values cannot drive for_each

Resource instance keys appear everywhere in output, so Terraform refuses to build them from secrets.

```plaintext
Error: Invalid for_each argument

  on main.tf line 11, in resource "terraform_data" "key":
  11:   for_each = var.api_keys

Sensitive values, or values derived from sensitive values, cannot be used as
for_each arguments. If used, the sensitive value could be exposed as a
resource instance key.
```

```hcl
resource "terraform_data" "key" {
  for_each = nonsensitive(toset(keys(var.api_keys)))
  input    = var.api_keys[each.key]
}
```

*Only the map keys, like payments and sms, are made non sensitive. The values stay hidden.*

> **Note**
> 
> Use `nonsensitive()` only on data you have checked is not secret, such as names or keys. Wrapping a real password in it simply removes the protection.

---

## 4. Where Secrets Still Leak

A week after adding the flag, Yuvan ran one command on the state bucket and stopped smiling.

```bash
grep -n 'Lab#Reports2026' terraform.tfstate
```

*On a local copy of the state after the apply above.*

```plaintext
8:      "value": "Lab#Reports2026",
26:                "password": "Lab#Reports2026",
39:                "password": "Lab#Reports2026",
```

![Where a sensitive value goes. The secret value arrives from a tfvars file or TF_VAR_db_password. Terraform core, highlighted in yellow, marks it sensitive. From there three paths go down side by side: plan and apply output shows the words sensitive value; the state file, highlighted in yellow, stores it as plain text; and terraform output dash json prints it as plain text. From the state file an arrow leads to the outcome: anyone who reads state can read the password.](../images/terraform-sensitive-variables/1796030511778-774959055.png)

*The flag protects the screen. It does not protect the state file.*

| Place | Hidden by sensitive = true? | Protect it with |
|---|---|---|
| Plan and apply output, CI logs | Yes | The flag itself |
| State file, local or remote | No, plain text | Encrypted backend, tight IAM, ephemeral values |
| Saved plan file (prod.tfplan) | No | Treat plan files as secrets, delete after apply |
| terraform output -json and -raw | No | Run only where the reader is trusted |
| terraform show -json | No | Same as above |
| Shell history after -var=... | No | Prompt or use TF_VAR_ from a secret store |

Yuvan's team stored state in an S3 bucket that a broad engineering role could read. So the same password had been readable by around 40 people the whole time, with or without the bot comment.

---

## 5. Ephemeral Values and Write-Only Arguments

Terraform 1.10 added **ephemeral** values and Terraform 1.11 added **write-only arguments**. Together they let a secret pass through a run without ever being written to the plan or state.

```hcl
variable "db_password" {
  type      = string
  sensitive = true
  ephemeral = true
}

variable "db_password_version" {
  type    = number
  default = 1
}

resource "aws_db_instance" "orders" {
  identifier                = "orders-prod"
  engine                    = "postgres"
  engine_version            = "16"
  instance_class            = "db.t4g.medium"
  allocated_storage         = 50
  storage_encrypted         = true
  username                  = "app_admin"
  password_wo               = var.db_password
  password_wo_version       = var.db_password_version
  final_snapshot_identifier = "orders-prod-final"
}
```

*Validated with `terraform validate` against AWS provider 6.x. `password_wo` is the write-only twin of `password`.*

- **ephemeral = true:** the variable can only flow into places that are not saved: write-only arguments, provider blocks, locals and other ephemeral values.
- **password_wo:** sent to the AWS API on create or update, never stored in state.
- **password_wo_version:** since Terraform cannot compare a value it never stored, you bump this number to tell it the password changed.

Feed an ephemeral value into a normal argument and Terraform refuses, which is exactly the safety you want.

```plaintext
Error: Invalid use of ephemeral value

  with terraform_data.db,
  on main.tf line 8, in resource "terraform_data" "db":
   8:   input = var.db_password

Ephemeral values are not valid for "input", because it is not a write-only
attribute and must be persisted to state.
```

Better still, read the secret straight from AWS Secrets Manager with an **ephemeral resource**, so nobody types it at all.

```hcl
ephemeral "aws_secretsmanager_secret_version" "db" {
  secret_id = "prod/orders/db-master"
}

resource "aws_db_instance" "orders" {
  identifier                = "orders-prod"
  engine                    = "postgres"
  engine_version            = "16"
  instance_class            = "db.t4g.medium"
  allocated_storage         = 50
  storage_encrypted         = true
  username                  = "app_admin"
  password_wo               = ephemeral.aws_secretsmanager_secret_version.db.secret_string
  password_wo_version       = 1
  final_snapshot_identifier = "orders-prod-final"
}
```

*The secret is fetched during the run and handed to the API. It never touches plan or state.*

![Write-only flow in two rows. First row: AWS Secrets Manager holds prod/orders/db-master. An ephemeral resource, highlighted in yellow, reads it during the run only. The value goes into password_wo and is sent to the RDS API. Second row: plan and state, highlighted in yellow, have no password stored. Finally, rotation happens by bumping password_wo_version.](../images/terraform-sensitive-variables/1796030512951-142179752.png)

*The secret lives in one place, Secrets Manager, and Terraform only carries it in memory.*

> **Note**
> 
> Ephemeral variables are not saved in plan files either. If you plan with `-out`, you must set the same variable again for `terraform apply prod.tfplan`, or Terraform stops with *No value for required variable*.

---

## 6. Protecting State and Letting AWS Own the Password

For RDS there is an even simpler route: let AWS generate and store the master password in Secrets Manager. Terraform only keeps the secret's ARN.

```hcl
resource "aws_db_instance" "orders" {
  identifier                  = "orders-prod"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 50
  storage_encrypted           = true
  username                    = "app_admin"
  manage_master_user_password = true
  final_snapshot_identifier   = "orders-prod-final"
}

output "db_secret_arn" {
  value = aws_db_instance.orders.master_user_secret[0].secret_arn
}
```

*No password variable at all. Applications read the secret from Secrets Manager at runtime.*

Whatever you choose, state still holds other sensitive attributes, so the backend must be locked down.

```hcl
terraform {
  backend "s3" {
    bucket       = "labreports-tfstate-prod"
    key          = "orders/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*Encrypted at rest, with S3 native locking. Pair it with a bucket policy that only the CI role and a few admins can read.*

---

## 7. Yuvan's Fix, Replayed Properly

1. **Rotate first:** treat the leaked password as burned and change it before anything else.
2. **Hide the display:** add `sensitive = true` to every secret variable and output, so plan comments show `(sensitive value)`.
3. **Remove the secret from Terraform:** switch the database to `manage_master_user_password = true`, so AWS keeps the password in Secrets Manager.
4. **Use write-only arguments elsewhere:** for other secrets, read them through ephemeral resources into `_wo` arguments where the provider supports them.
5. **Lock down state:** encrypted S3 backend, read access only for the CI role and two admins, access logging on.
6. **Check the pipeline:** make sure no step prints `terraform output -json` or uploads plan files as public artifacts.

> 💡 **What changed**
> 
> The first fix only changed what Terraform prints. The real fix changed where the password lives. Today it exists in Secrets Manager and in the database, nowhere in Git, CI logs, plan files or state. The next security review checked the state bucket and found nothing to report.

---

## 8. Common Myths

**✅ Pros**

- Reality: sensitive = true only hides values in output; state keeps them in plain text.
- Reality: terraform output with a name, -raw or -json prints the real value.
- Reality: ephemeral values and write-only arguments keep secrets out of plan and state.
- Reality: the safest secret is one Terraform never holds, like an RDS managed password.

**❌ Cons**

- Myth: a sensitive variable is encrypted by Terraform.
- Myth: a sensitive output can never be read by anyone.
- Myth: there is no way to keep a password out of state.
- Myth: marking everything sensitive is a complete secrets strategy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the flag on a password variable | The value appears in plan logs and PR comments | Mark every secret variable sensitive |
| Passing -var="db_password=..." | The password lands in shell history | Read it with read -s into TF_VAR_ or use Secrets Manager |
| Committing secrets.tfvars | The secret lives forever in Git history | Keep secrets out of tfvars files |
| Wide read access to the state bucket | Everyone with access can read every secret | Restrict state to CI and a few admins |
| Wrapping a password in nonsensitive() | The protection is removed on purpose | Only unwrap keys or names |
| Uploading prod.tfplan as a CI artifact | Saved plans contain sensitive values | Keep plan files private and short lived |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does sensitive = true do? | Redacts output, propagates to derived values, does not encrypt state |
| Why does a sensitive output need the flag too? | Terraform forces explicit intent before exporting a secret |
| Is a sensitive value safe in state? | No, plain text; protect the backend with encryption and IAM |
| How do you keep a password out of state? | Ephemeral values with write-only arguments, or a managed secret |
| How do you rotate a write-only password? | Change the secret and bump the _wo_version argument |

#### A weak answer and a strong one

> I mark passwords as sensitive so they are hidden and secure in Terraform.

> sensitive = true redacts values in plan and apply output, but state and saved plans still hold plain text, and terraform output -json shows it. So I mark secrets sensitive, keep state in an encrypted S3 backend with tight access, and keep secrets out of state where possible: RDS with manage_master_user_password, or ephemeral resources feeding write-only arguments like password_wo on Terraform 1.11 and later. After a password leaked through a plan comment, that is what we moved to.

The strong answer knows exactly where the protection stops and names the modern tools that close the gap.

---

## 11. Try This Today

Everything here runs locally with the free Terraform CLI and the built in `terraform_data` resource. No cloud resources are created.

- **Set up:** save the `main.tf` from section 2 with a sensitive output, and export a fake password with `TF_VAR_db_password`.
- **Watch redaction:** run `terraform plan`, then `terraform apply`, and note where you see `(sensitive value)`.
- **Find the leak:** run `terraform output -json` and `grep` the fake password in `terraform.tfstate`.
- **Go ephemeral:** add `ephemeral = true` to the variable and read the error Terraform gives for `input`.
- **Clean up:** delete the folder, including the state file, since it holds the fake secret.

---

## 12. Key Takeaways

- sensitive = true hides a value and everything derived from it in plan and apply output.
- Root module outputs that carry sensitive data must be marked sensitive too.
- State files, saved plans and terraform output -json or -raw still contain the plain value.
- Ephemeral values and write-only arguments keep secrets out of plan and state on Terraform 1.11 and later.
- Where possible, let the cloud own the secret, and always lock down the state backend.
- Next up is **Output Values**, which shows how to return useful data from a configuration and pass it between modules and teams.
