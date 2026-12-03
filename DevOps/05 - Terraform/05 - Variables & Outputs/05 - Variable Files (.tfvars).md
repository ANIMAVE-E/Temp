# Variable Files (.tfvars)

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-variable-files-tfvars

Advik worked on the platform team of an edtech company in Pune that runs board exam result pages for coaching institutes across Maharashtra. The same Terraform code built dev, staging and prod on AWS. The difference between them lived on a wiki page: seven `-var` flags that someone copied into the terminal before every prod apply. Instance type, minimum size, allowed networks, tags, all typed by hand.

On result day, with about 1.4 lakh students refreshing the page, a release engineer pushed a small change to prod and missed one line from the wiki: `-var="min_size=4"`. Terraform quietly used the default of 1. The plan did show the Auto Scaling group going from 4 to 1, but that line sat inside 60 lines of output at 11 PM, and nobody caught it. For 38 minutes the site crawled on a single server. The post mortem had one action item with Advik's name on it: no more typed variables for any environment.

![Map of this topic. At the top is Variable Files (.tfvars). Below it are six parts in two rows. First row: what a tfvars file is, plain name equals value pairs. Auto loaded files, terraform.tfvars and star dot auto dot tfvars. Advik's result day fix, no more typed var flags. Second row: precedence order, who wins a conflict. One file per environment, dev, staging and prod. And interview questions, what they really ask.](../images/terraform-variable-files-tfvars/1796029841112-645361470.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a .tfvars File Is

> 💡 **In one line**
> 
> A `.tfvars` file is a plain text file of `name = value` lines that sets the input variables of your root module, so values for each environment live in a reviewed file instead of in someone's memory or terminal history.

You already know how to declare an input variable with a `variable` block, give it a type and a default, and validate it. A variable block only says what can be set. A **variable definitions file**, the official name for a tfvars file, says what it is set to for this particular run.

The syntax is HCL, the same language as your `.tf` files, but only assignments are allowed. No blocks, no references to other variables and no function calls. That limit is deliberate: a tfvars file should read like a settings sheet that anyone on the team can understand in ten seconds.

> Variable blocks are the form. A tfvars file is one filled in copy of that form.

---

## 2. Writing Your First tfvars File

Here are the variables Advik's module declares. Notice the dangerous default of 1 for `min_size`, the same one that bit the team.

```hcl
variable "environment" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "min_size" {
  type    = number
  default = 1
}

variable "allowed_cidrs" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
```

*`variables.tf`: the declarations. Types are checked when values arrive from any tfvars file.*

Now the prod values. Strings go in quotes, numbers do not, lists use square brackets and maps use braces, exactly as in any HCL expression.

```hcl
environment   = "prod"
instance_type = "m6i.large"
min_size      = 4
allowed_cidrs = ["10.10.0.0/16", "10.11.0.0/16"]

tags = {
  team        = "platform"
  cost_centre = "eng-prod"
  on_call     = "sre-primary"
}
```

*`envs/prod.tfvars`: one value per variable, run through `terraform fmt` so the equals signs line up.*

Before you plan anything, check what Terraform actually reads. `terraform console` accepts the same `-var-file` flag and lets you evaluate expressions. The output below is from Terraform 1.17 on a laptop; no cloud account is needed.

```bash
terraform console -var-file=envs/prod.tfvars
```

*Type expressions at the prompt, then exit with `exit` or Ctrl+D.*

```plaintext
> var.min_size
4
> var.tags["cost_centre"]
"eng-prod"
> var.allowed_cidrs
tolist([
  "10.10.0.0/16",
  "10.11.0.0/16",
])
```

---

## 3. Which Files Terraform Loads on Its Own

Terraform looks for some file names automatically in the root module directory, the folder you run Terraform in or point to with `-chdir`. Every other file name has to be passed with `-var-file`.

| File name | Loaded automatically? | Typical use |
|---|---|---|
| terraform.tfvars | Yes | Shared values for a single environment folder |
| terraform.tfvars.json | Yes | The same, written by a script or another tool |
| anything.auto.tfvars | Yes, in alphabetical order of file name | Values a pipeline drops in, like a build number |
| anything.auto.tfvars.json | Yes, alphabetical with the .auto.tfvars files | Generated JSON values |
| envs/prod.tfvars | No | Pass it with -var-file=envs/prod.tfvars |
| secrets.tfvars in a parent folder | No | Pass the path explicitly, if you must |

The JSON form uses the same variable names as keys. It is handy when a script generates values, because every language can write JSON safely.

```json
{
  "environment": "dev",
  "allowed_cidrs": ["10.20.0.0/16", "10.21.0.0/16"],
  "tags": {
    "team": "platform",
    "build": "4821"
  }
}
```

*`terraform.tfvars.json`: picked up automatically, no flag needed.*

A common surprise: `-chdir` switches folders before anything else happens. If a pipeline runs `terraform -chdir=infra plan -var-file=envs/prod.tfvars` from the repository root, Terraform reads `infra/envs/prod.tfvars`. Writing `-var-file=infra/envs/prod.tfvars` there fails with *Failed to read variables file*, so check relative paths first when a pipeline cannot find a file.

> **Note**
> 
> Auto loading only happens in the root module. A child module never reads tfvars files; it gets its values from the arguments in the `module` block that calls it.

---

## 4. Precedence: Who Wins When Values Clash

The same variable can be set in several places. Terraform reads them in a fixed order, and a later source overrides an earlier one.

![Precedence ladder from lowest to highest, top to bottom: the default in the variable block, used only if nothing else sets a value. Then TF_VAR_ environment variables set in the shell. Then terraform.tfvars, followed by terraform.tfvars.json. Then star dot auto dot tfvars files in alphabetical order, highlighted in yellow. At the bottom, the winner: var and var-file flags, applied in the order they appear on the command line.](../images/terraform-variable-files-tfvars/1796029842170-155424378.png)

*Each step down overrides the step above it. The command line always has the last word.*

Advik proved this on a laptop with four sources for `instance_type`: a default of `t3.micro`, `TF_VAR_instance_type=t3.nano` in the shell, `t3.small` in terraform.tfvars and `t3.medium` in team.auto.tfvars.

```bash
terraform plan
terraform plan -var-file=prod.tfvars
terraform plan -var-file=prod.tfvars -var="instance_type=c6i.xlarge"
terraform plan -var="instance_type=c6i.xlarge" -var-file=prod.tfvars
```

*prod.tfvars sets `m6i.large`. Only the order of flags changes in the last two lines.*

```plaintext
  + instance_type = "t3.medium"
  + instance_type = "m6i.large"
  + instance_type = "c6i.xlarge"
  + instance_type = "m6i.large"
```

*The output value from each of the four plans, in order, on Terraform 1.17.*

Run one: the auto file beats terraform.tfvars and the environment variable. Runs two to four: command line flags beat everything, and between two flags the one written later wins. That last detail surprises people in interviews.

---

## 5. One Codebase, One File per Environment

The most common real layout keeps one set of `.tf` files and one tfvars file per environment. Each environment also needs its own state, through a separate backend key or workspace, which you will meet in the state module.

```plaintext
infra/
  main.tf
  variables.tf
  outputs.tf
  envs/
    dev.tfvars
    staging.tfvars
    prod.tfvars
```

*Same code, three settings sheets. Differences between environments are visible with a simple diff.*

```bash
diff envs/staging.tfvars envs/prod.tfvars
terraform plan -var-file=envs/prod.tfvars -out=prod.tfplan
terraform apply prod.tfplan
```

*Compare environments, save a plan with prod values, then apply exactly that saved plan.*

A saved plan file already carries the variable values it was built with, so the apply step needs no flags at all. That is what makes the flow in the next diagram safe.

![Release flow in two rows. First row: a pull request edits envs/prod.tfvars. CI runs terraform plan with var-file equals envs/prod.tfvars, highlighted in yellow. The result is a saved plan named prod.tfplan. Second row: a teammate reviews both the tfvars diff and the plan, highlighted in yellow. Finally terraform apply prod.tfplan runs, shown as the outcome.](../images/terraform-variable-files-tfvars/1796029843449-971523580.png)

*Values change through Git like code, and the reviewer sees both the new value and its effect.*

---

## 6. Advik's Fix, Replayed Properly

Two weeks after result day, the team moved every environment value into files. This is the exact order Advik followed.

1. **Collect:** copy the seven wiki flags for each environment into `envs/dev.tfvars`, `envs/staging.tfvars` and `envs/prod.tfvars`.
2. **Remove risky defaults:** delete the `default = 1` from `min_size`, so a missing value fails loudly instead of shrinking prod.
3. **Format and check:** run `terraform fmt -check -recursive` and `terraform validate` in CI.
4. **Plan with the file:** CI runs `terraform plan -input=false -var-file=envs/prod.tfvars -out=prod.tfplan` on every pull request.
5. **Review:** the reviewer reads the tfvars diff and the plan side by side.
6. **Apply the saved plan:** `terraform apply prod.tfplan`, never a fresh apply with hand typed values.

With the default gone, a missing value now stops the run instead of hiding in a long plan. With `-input=false`, CI fails at once rather than waiting for someone to type.

```plaintext
Error: No value for required variable

  on variables.tf line 10:
  10: variable "min_size" {

The root module input variable "min_size" is not set, and has no default
value. Use a -var or -var-file command line argument to provide a value for
this variable.
```

> 💡 **What changed**
> 
> Nothing about the servers or the module. The values simply moved from a wiki and human memory into files that Git tracks, CI reads and a teammate reviews. The next result day ran on four servers from the first minute.

---

## 7. Common Myths

**✅ Pros**

- Reality: tfvars files only set values; types and validation still live in the variable blocks.
- Reality: only terraform.tfvars, terraform.tfvars.json and *.auto.tfvars files load by themselves.
- Reality: non secret tfvars files belong in Git so changes get reviewed.
- Reality: a value for an undeclared variable in a file is only a warning, so typos can slip through.

**❌ Cons**

- Myth: a tfvars file can declare new variables.
- Myth: every .tfvars file in the folder is read automatically.
- Myth: tfvars files must always be kept out of Git.
- Myth: Terraform stops with an error if you misspell a name in a tfvars file.

That last myth deserves proof. Here is what happens when `prod.tfvars` says `instance_typ` instead of `instance_type`. The plan still runs, using the default.

```plaintext
Warning: Value for undeclared variable

The root module does not declare a variable named "instance_typ" but a value
was found in file "prod.tfvars". If you meant to use this value, add a
"variable" block to the configuration.
```

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming prod values prod.auto.tfvars | They load in every run, even for dev | Keep env files plain and pass -var-file |
| Ignoring undeclared variable warnings | A typo silently falls back to the default | Treat warnings as failures in CI review |
| Using functions in tfvars | Error: Function calls not allowed | Compute values in locals inside .tf files |
| Putting passwords in a committed tfvars | Secrets live forever in Git history | Use a secrets manager or environment variables |
| Keeping safe looking defaults for size | A missing value quietly shrinks prod | Make critical variables required |
| Two -var-file flags in random order | The later file wins without anyone noticing | Pass files in a fixed order from a script |

> **Note**
> 
> GitHub's popular Terraform .gitignore template ignores `*.tfvars` and `*.tfvars.json` because they might hold secrets. If your team commits environment files, change that rule on purpose and keep secrets out of those files.

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a tfvars file? | Assignments for root module variables, HCL or JSON, no blocks or functions |
| Which files load automatically? | terraform.tfvars, terraform.tfvars.json, *.auto.tfvars and *.auto.tfvars.json |
| Explain variable precedence | Default, TF_VAR_, terraform.tfvars, JSON, auto files, then command line in order |
| How do you manage dev, staging and prod? | One codebase, per env tfvars, separate state, plan with -out |
| Should tfvars files go in Git? | Yes for non secret values, never for secrets |

#### A weak answer and a strong one

> A tfvars file stores variables, and Terraform reads it when you run apply.

> A tfvars file assigns values to root module variables that are declared in variable blocks. terraform.tfvars and any *.auto.tfvars load automatically; other files need -var-file. Command line flags win, in the order given. We keep envs/dev, staging and prod tfvars in Git, plan with -var-file and -out in CI, and apply the saved plan. After a missed flag shrank prod once, we made min_size required.

The strong answer covers loading, precedence and a real workflow, and it ends with a lesson learned from an actual incident.

---

## 10. Try This Today

This exercise needs only the Terraform CLI. It creates no cloud resources, because the configuration has nothing but variables and outputs.

- **Set up:** make a folder with the `variables.tf` from section 2 plus an output that returns `var.min_size`.
- **Two environments:** write `envs/dev.tfvars` with `min_size = 1` and `envs/prod.tfvars` with `min_size = 4`.
- **Plan each:** run `terraform plan -var-file=envs/dev.tfvars`, then the prod one, and compare the outputs.
- **Break it:** add `team.auto.tfvars` with `min_size = 2` and see which runs it changes.
- **Typo test:** misspell a name in prod.tfvars and read the warning Terraform prints.

---

## 11. Key Takeaways

- A tfvars file only assigns values; variable blocks still declare types, defaults and validation.
- terraform.tfvars, terraform.tfvars.json and *.auto.tfvars files load automatically; everything else needs -var-file.
- Command line flags win, and the later flag wins between two of them.
- One codebase with one tfvars file per environment, reviewed in Git and applied from a saved plan, removes hand typed values.
- Make critical variables required so a missing file or typo fails loudly.
- Next up is **Environment Variables**, which shows how TF_VAR_ and the other TF_ settings shape a run from the shell and from CI.
