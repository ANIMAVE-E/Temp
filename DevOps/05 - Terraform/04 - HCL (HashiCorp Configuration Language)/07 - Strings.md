# Strings

*Terraform › HCL (HashiCorp Configuration Language)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-strings

Aadhya was the only DevOps engineer at a payroll SaaS company in Hyderabad that served about 900 client companies. Every Monday at 9:30 AM, HR teams across India logged in at the same time, and an Auto Scaling group grew from 4 to 10 EC2 instances to handle it. Each new instance installed nginx and the app through a user data script stored in a Terraform launch template.

One Friday Aadhya tidied up the Terraform code. The user data script moved inside the resource block and got indented neatly, still using a plain `<<EOF` heredoc. The plan showed a new launch template version, nothing alarming. On Monday the group launched six new instances, and all six came up empty. No nginx, no app, health checks failing. The group kept terminating and replacing them, and for 40 minutes the 4 old instances carried all the traffic, with page loads crossing 6 seconds.

The cause was four spaces. The plain heredoc kept the indentation, so the script no longer started with `#!` at the very beginning, and cloud-init did not run it as a script. This lesson covers how strings really work in Terraform: quotes, escapes, interpolation, heredocs and the functions that shape text, so that small details like those four spaces never take down a Monday morning.

![Map of this topic. A black header node labelled Strings points to six parts. Quotes and escapes, the backslash sequences. Escaping for scripts, with double dollar and double percent. Interpolation, with dollar brace and percent brace directives. Aadhya's empty servers, 40 minutes at peak. Heredocs, plain EOF versus dash EOF. And interview questions, what they really ask.](../images/terraform-strings/1796030323693-545429234.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a String Is in Terraform

> 💡 **In one line**
> 
> A string in Terraform is a sequence of text characters, written either in double quotes or as a heredoc, and it can contain interpolations and directives that Terraform fills in before it plans any change.

Strings are the most common type in any Terraform project. Regions, AMI ids, instance types, bucket names, tags, IAM policy documents and startup scripts are all strings. Terraform calls a string with `${ }` or `%{ }` inside it a **string template**, because Terraform evaluates it and produces the final text.

There are two ways to write a string: a **quoted string** on one line, and a **heredoc** for many lines. Both support templates. Single quotes are not valid in HCL at all.

---

## 2. Quoted Strings and Escape Sequences

A quoted string starts and ends with a double quote. To put special characters inside, you use a backslash escape.

```hcl
locals {
  windows = "C:\\logs\\app"
  quoted  = "Lead said \"deploy\""
}
```

*A double backslash gives one backslash, and backslash quote gives a quote character.*

| Escape | Produces | Example use |
|---|---|---|
| `\n` | Newline | Joining lines in a quoted string |
| `\t` | Tab | Tab separated config values |
| `\"` | A double quote | JSON fragments inside a string |
| `\\` | A single backslash | Windows paths, regex patterns |
| `\uNNNN` | A Unicode character | `\u20B9` gives the rupee sign |
| `$${` | A literal ${ | Shell variables inside scripts |
| `%%{` | A literal %{ | Text that must contain %{ as is |

Any other letter after a backslash is an error. Writing a Windows path as `"C:\logs"` fails, because `\l` is not a known escape.

```plaintext
Error: Invalid escape sequence

The symbol "l" is not a valid escape sequence selector.
```

---

## 3. Interpolation and Directives

Inside a string, `${ ... }` evaluates any expression and inserts the result as text. This is called **interpolation**.

```hcl
variable "team" {
  type    = string
  default = "Payroll_Core"
}

variable "env" {
  type    = string
  default = "prod"
}

locals {
  log_bucket = "${replace(lower(var.team), "_", "-")}-${var.env}-logs"
}

resource "aws_s3_bucket" "logs" {
  bucket = local.log_bucket
}
```

*S3 bucket names allow only lowercase letters, numbers, dots and hyphens, so the team name is cleaned before use.*

Run `terraform console` in that folder and ask for the value.

```plaintext
> local.log_bucket
"payroll-core-prod-logs"
```

The `%{ ... }` syntax is a **directive**. It adds simple logic inside a string: `%{ if }` with `%{ else }` and `%{ endif }`, and `%{ for }` with `%{ endfor }`.

```hcl
variable "app_name" {
  type    = string
  default = ""
}

locals {
  greeting = "Hello, %{if var.app_name != ""}${var.app_name}%{else}unnamed app%{endif}!"
}
```

```plaintext
> local.greeting
"Hello, unnamed app!"
```

Directives are handy for short pieces of text. For anything bigger, such as a whole config file, move the text into a template file and use `templatefile()`, shown later.

---

## 4. Heredoc Strings for Many Lines

A heredoc holds many lines of text. It starts with `<<` and a marker word of your choice, usually `EOF` or `EOT`, and ends with that same word alone on a line.

- **Plain heredoc, <<EOF:** keeps every character exactly as written, including the indentation at the start of each line.
- **Indented heredoc, <<-EOT:** finds the smallest indentation across the lines and removes it from all of them, so you can indent the text to match your code.

![Two rows. Top row from left to right: a plain heredoc with the EOF marker and an indented body. The spaces are kept, so there are 4 spaces before the shebang, shown in yellow. cloud-init skips it because it is not seen as a script. Bottom row: a dash heredoc with the same body. The indent is stripped so the shebang sits in column one, shown in black as the working result.](../images/terraform-strings/1796030325367-234720090.png)

*The only difference is one dash, and it decides whether the script runs at all.*

Here is what each form produces from the same indented body. On Terraform 1.x, printing each value with `terraform output -raw` gives this, with a bar added to show where each line starts.

```plaintext
plain heredoc (<<EOF):
|    #!/bin/bash
|    echo "port 8080"

indented heredoc (<<-EOT):
|#!/bin/bash
|APP_PORT=8080
```

For a Terraform file, this matters mostly for scripts and config formats where leading spaces change meaning: shell scripts with a shebang line, YAML, and some INI style files.

---

## 5. Escaping for Shell Scripts

User data scripts are full of `${VAR}` shell syntax, and Terraform sees `${` as the start of its own interpolation. Aadhya's first attempt at a fix had exactly this problem.

```plaintext
Error: Invalid reference

  on main.tf line 4, in locals:
   4:     echo "starting on ${APP_PORT}"

A reference to a resource type must be followed by at least one attribute
access, specifying the resource name.
```

Terraform tried to read `APP_PORT` as a resource type. To pass a literal `${` through to bash, write `$${`. Plain `$APP_PORT` without braces is also left alone, because only the dollar followed by a brace starts interpolation.

![Two rows. Top row from left to right: a template in a .tf file with var.app_port in normal interpolation and APP_PORT escaped with a double dollar. Terraform renders it at plan time, shown in yellow. The rendered text holds 8080 and a plain dollar brace APP_PORT. Bottom row: the text is sent as user data, base64 encoded in the launch template, and finally bash runs it on boot and reads APP_PORT itself, shown in black.](../images/terraform-strings/1796030330721-992298041.png)

*Terraform fills its own values first. Escaped shell variables reach the server untouched.*

```hcl
resource "aws_launch_template" "app" {
  name_prefix   = "hr-app-"
  image_id      = var.ami_id
  instance_type = "t3.medium"

  user_data = base64encode(<<-EOT
    #!/bin/bash
    set -euo pipefail
    APP_PORT=${var.app_port}
    dnf install -y nginx
    systemctl enable --now nginx
    echo "bootstrap done, app port $${APP_PORT}" >> /var/log/bootstrap.log
  EOT
  )
}
```

*A launch template needs base64 encoded user data, so the heredoc is wrapped in `base64encode()`.*

The rendered script the instance receives looks like this. It passes `shellcheck` cleanly.

```bash
#!/bin/bash
set -euo pipefail
APP_PORT=8080
dnf install -y nginx
systemctl enable --now nginx
echo "bootstrap done, app port ${APP_PORT}" >> /var/log/bootstrap.log
```

---

## 6. String Functions You Will Use Daily

Terraform has no user defined functions, but its built in string functions cover most needs. These results come from `terraform console` on Terraform 1.x.

| Function | Example | Result |
|---|---|---|
| lower / upper | `lower("Payments_API")` | `"payments_api"` |
| replace | `replace("a_b", "_", "-")` | `"a-b"` |
| format | `format("%s-%03d", "web", 7)` | `"web-007"` |
| join | `join(",", ["10.0.1.0/24", "10.0.2.0/24"])` | `"10.0.1.0/24,10.0.2.0/24"` |
| split | `split(",", "api,jobs")` | `["api", "jobs"]` |
| substr | `substr("ap-south-1a", 0, 10)` | `"ap-south-1"` |
| trimspace | `trimspace("  prod  ")` | `"prod"` |
| startswith | `startswith("ami-0abc", "ami-")` | `true` |

`replace()` also takes a regular expression when the search string is wrapped in slashes. `replace(lower("Payments_API Prod"), "/[^a-z0-9-]/", "-")` returns `"payments-api-prod"`.

For long scripts, keep the text in its own file and render it with `templatefile()`. Inside the template, variables are referenced by name without the `var.` prefix, and `$${` still escapes shell syntax.

```hcl
resource "aws_launch_template" "app_v2" {
  name_prefix   = "hr-app-v2-"
  image_id      = var.ami_id
  instance_type = "t3.medium"
  user_data     = base64encode(templatefile("${path.module}/user_data.sh.tftpl", { app_port = var.app_port }))
}
```

*The template file starts with `#!/bin/bash` in column one and uses `${app_port}` for the Terraform value.*

---

## 7. Aadhya's Launch Template, Fixed Properly

After the Monday incident, Aadhya traced the problem on one of the broken instances before it was replaced, then changed the code and the process.

```bash
sudo head -2 /var/lib/cloud/instance/user-data.txt
sudo grep -i unhandled /var/log/cloud-init.log
```

*The first command shows the raw user data the instance received. The second looks for user data cloud-init could not handle.*

```plaintext
    #!/bin/bash
    set -euo pipefail
... __init__.py[WARNING]: Unhandled non-multipart (text/x-not-multipart) userdata: ...
```

1. **Roll forward:** switch the heredoc to `<<-EOT` and apply, creating a new launch template version.
2. **Escape shell variables:** change every `${VAR}` meant for bash to `$${VAR}`.
3. **Move the script out:** put it in `user_data.sh.tftpl` and load it with `templatefile()`, so the file is easy to read and lint.
4. **Lint the rendered script:** render it with `terraform console` in CI and run `shellcheck` on the result.
5. **Refresh the group:** start an instance refresh so every instance uses the fixed version before the next Monday peak.

> 💡 **What changed**
> 
> The script itself did not change. The same commands ran on every new instance. What changed was the text Terraform produced: the shebang now sits in column one and shell variables reach bash untouched. The next Monday the group scaled from 4 to 10 instances in about 6 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: HCL strings use double quotes only; single quotes are a syntax error.
- Reality: plain <<EOF keeps indentation; only <<-EOF strips it.
- Reality: Terraform reads ${ in every string, so shell variables need $${ to survive.
- Reality: string functions run at plan time and cost nothing in the cloud.

**❌ Cons**

- Myth: single quotes work for simple strings like in bash.
- Myth: every heredoc removes indentation automatically.
- Myth: Terraform ignores ${ } inside user data because it is just a script.
- Myth: building names with functions is slower than hard coding them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Indented script in a plain <<EOF heredoc | Shebang is not in column one, so the script does not run | Use <<-EOT, or templatefile() with a file |
| Writing ${VAR} for a shell variable | Invalid reference error, or a wrong value is inserted | Write $${VAR} for anything bash should read |
| Single backslash in a Windows path | Invalid escape sequence error | Use \\ for each backslash, or forward slashes |
| Using the raw team name in a bucket name | Uppercase or underscores are rejected by S3 | Clean it with lower() and replace() |
| Huge scripts inline in a resource | Hard to read, review and lint | Move them to a .tftpl file |

---

## 10. Interview Questions on This Topic

String questions often hide inside user data, IAM policy or naming discussions.

| Question | What a strong answer includes |
|---|---|
| What is a string template? | A string with ${ } interpolation or %{ } directives that Terraform evaluates |
| Difference between <<EOF and <<-EOF? | The dash form strips common leading indentation; the plain form keeps it |
| How do you write a literal ${ for bash? | Use $${, and %%{ for a literal %{ |
| When would you use templatefile()? | Long scripts or config files kept in their own file with typed inputs |
| How do you build a valid S3 bucket name from input? | lower(), replace() with a regex, and interpolation with the environment |

#### A weak answer and a strong one

> Strings are text in quotes. You can use heredoc for multi line strings and ${} to add variables.

> Terraform strings are templates: ${ } interpolates expressions and %{ } adds if and for directives. For multi line text I use <<-EOT so indentation is stripped, because a plain heredoc keeps it and a user data script without #! in column one will not run. Shell variables need $${ so Terraform passes them through. For anything long I use templatefile() with a .tftpl file and lint the rendered output with shellcheck in CI.

The strong answer connects syntax to a real failure mode and to a working practice, which is what interviewers are listening for.

---

## 11. Try This Today

All of this runs locally with only the Terraform CLI, no cloud account and no cost.

- **Escapes:** in an empty folder run `terraform init` and `terraform console`, then try `format("%s-%03d", "web", 7)` and `"cost: $${amount}"`.
- **Heredocs:** create two outputs with the same indented script, one using `<<EOF` and one using `<<-EOT`. Run `terraform apply` and compare `terraform output -raw` for each.
- **Break it:** write `${APP_PORT}` inside a heredoc and run `terraform validate`. Read the error, then fix it with `$${APP_PORT}`.
- **Template file:** move the script into a `.tftpl` file, render it with `templatefile()` in the console, and run `shellcheck` on the result.

---

## 12. Key Takeaways

- Strings use double quotes or heredocs, and both are templates that Terraform evaluates.
- Backslash escapes handle quotes, newlines and backslashes; $${ and %%{ produce literal template markers.
- Plain `<<EOF` keeps indentation, while `<<-EOT` strips it, which decides whether a user data script runs.
- lower(), replace(), format(), join() and split() handle most naming and formatting jobs.
- Long scripts belong in a .tftpl file rendered with templatefile() and checked with shellcheck.
- Next up is **Lists**, which covers creating, indexing, slicing and looping over ordered collections, and when a list should really be a set.
