# Environment Variables

*Terraform › Variables & Outputs*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-environment-variables

Aadhya joined a logistics startup in Hyderabad as its second DevOps engineer. The company ran six Terraform stacks on AWS: network, database, queues, two services and monitoring. Every pull request ran a GitHub Actions job that planned all six, and that job took about 9 minutes. Developers waited, switched tabs and forgot what they were reviewing. With around 40 pull requests a day, the team was spending six hours of runner time daily on plans alone.

Aadhya opened the logs and found two problems. Each stack downloaded the same AWS provider from scratch, six times per run, which ate more than half the time. Then one Tuesday the database stack began failing with *Error: Plugin did not respond*, and nobody on the team knew how to make Terraform say more. A senior engineer suggested "turning on debug mode", but there was no flag for it in the docs anyone had read. The answer to both problems turned out to be the same thing: environment variables.

![Map of this topic. At the top is Environment Variables. Below it are six parts in two rows. First row: TF_VAR_ inputs, values from the shell. Terraform's own settings, TF_LOG and TF_INPUT. Aadhya's slow pipeline, 9 minutes per plan. Second row: provider credentials, AWS_ and ARM_ variables. Variables in CI, GitHub Actions. And interview questions, what they really ask.](../images/terraform-environment-variables/1796030084101-343928716.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Do for Terraform

> 💡 **In one line**
> 
> Environment variables are key value settings in the shell that Terraform and its providers read at startup: `TF_VAR_name` sets an input variable, other `TF_` names change how the CLI behaves, and names like `AWS_PROFILE` tell a provider how to log in.

Every process on Linux, macOS and Windows starts with a set of environment variables inherited from its parent: your terminal, a CI runner or a container. Terraform reads three groups from that set. Mixing them up is the source of most confusion, so keep them apart from day one.

![How one Terraform run reads the environment, top to bottom. A shell or CI job exports TF_ and AWS_ variables. The Terraform CLI, highlighted in yellow, reads its own settings such as TF_LOG, TF_INPUT and TF_CLI_ARGS. From there two paths go down side by side: root module variables filled from TF_VAR_name, and the provider plugin, which reads AWS_PROFILE and AWS_REGION. Both paths meet at the plan, which combines the values and the credentials.](../images/terraform-environment-variables/1796030107960-221244719.png)

*One environment, three readers: the CLI, your variables and the provider.*

- **TF_VAR_ names:** values for input variables declared in your root module.
- **Other TF_ names:** settings for the Terraform CLI itself, such as logging and prompts.
- **Provider names:** credentials and defaults read by the provider plugin, such as `AWS_REGION` or `ARM_SUBSCRIPTION_ID`. Terraform core never looks at these.

---

## 2. TF_VAR_: Setting Input Variables From the Shell

Prefix a variable name with `TF_VAR_` and Terraform uses the value for that variable. Here is a small module with a string, a list and a number.

```hcl
variable "environment" {
  type    = string
  default = "dev"
}

variable "alert_emails" {
  type    = list(string)
  default = []
}

variable "min_size" {
  type    = number
  default = 1
}
```

*`variables.tf`: the names after TF_VAR_ must match these exactly.*

```bash
export TF_VAR_environment=staging
export TF_VAR_alert_emails='["oncall@example.com","infra@example.com"]'
terraform plan
```

*Strings are taken as they are. Lists, maps and objects are written in HCL syntax inside single quotes.*

```plaintext
Changes to Outputs:
  + settings = {
      + alert_emails = [
          + "oncall@example.com",
          + "infra@example.com",
        ]
      + environment  = "staging"
      + min_size     = 1
    }
```

*From Terraform 1.17 on a Mac, with an output that echoes the three variables.*

Types are still checked. If someone sets `TF_VAR_min_size=four`, the plan stops and even names the environment variable that caused it.

```plaintext
Error: Invalid value for input variable

  on variables.tf line 11:
  11: variable "min_size" {

Unsuitable value for var.min_size set using the TF_VAR_min_size environment
variable: a number is required.
```

Remember the precedence ladder from the previous topic. `TF_VAR_` is the lowest source after the default. Any tfvars file or `-var` flag that sets the same variable will override it, which makes it a good place for shared defaults and a bad place for a value that must win.

> **Note**
> 
> On Linux and macOS the name is case sensitive. `TF_VAR_ENVIRONMENT=prod` does nothing for a variable called `environment`, and Terraform does not warn you. The plan simply keeps `"dev"`.

---

## 3. Terraform's Own Settings

These variables change how the CLI behaves rather than what it builds. You will use the first five almost every week.

| Variable | What it does | Typical value |
|---|---|---|
| TF_LOG | Turns on detailed logs: TRACE, DEBUG, INFO, WARN or ERROR, or JSON | DEBUG while troubleshooting |
| TF_LOG_PATH | Writes those logs to a file instead of the terminal | ./tf-debug.log |
| TF_INPUT | false or 0 acts like -input=false, so Terraform never waits for typing | false in CI |
| TF_IN_AUTOMATION | Any non empty value trims hints meant for humans from the output | true in CI |
| TF_PLUGIN_CACHE_DIR | Shares downloaded providers between working folders | $HOME/.terraform.d/plugin-cache |
| TF_CLI_ARGS_plan | Adds flags to one command, here plan | -compact-warnings |
| TF_DATA_DIR | Moves the .terraform folder elsewhere | Rarely needed |
| TF_WORKSPACE | Selects a workspace without running workspace select | staging |
| TF_TOKEN_app_terraform_io | API token for HCP Terraform, dots in the host become underscores | From a CI secret |

`TF_LOG_CORE` and `TF_LOG_PROVIDER` also exist when you want detailed logs from only Terraform core or only the providers. They help when the provider logs are thousands of lines long.

---

## 4. Debugging With TF_LOG

This was the answer to Aadhya's Tuesday problem. When an error message is too vague, rerun the same command once with logging on, send the log to a file and search it.

![Debugging flow in two rows. First row: the plan fails with a vague error. Turn on logs with TF_LOG equals DEBUG, highlighted in yellow. Rerun once with the same command. Second row: search the log for ERROR and WARN lines, highlighted in yellow. Finally fix it, then unset TF_LOG.](../images/terraform-environment-variables/1796030109376-144621166.png)

*Logging is a tool you switch on for one run, not a setting you leave behind.*

```bash
#!/usr/bin/env bash
set -euo pipefail

export TF_LOG=DEBUG
export TF_LOG_PATH="$PWD/tf-debug.log"
terraform plan -var-file=envs/staging.tfvars || true
unset TF_LOG TF_LOG_PATH

grep -E '\[(ERROR|WARN)\]' tf-debug.log | tail -20
```

*`debug.sh`: one logged run, then logging is switched off again.*

Every log line starts with a timestamp and a level. Even at INFO you can confirm the exact version and arguments a CI runner used. These lines are from a Mac in IST; your timestamps will differ.

```plaintext
2026-11-30T14:42:26.155+0530 [INFO]  Terraform version: 1.17.2
2026-11-30T14:42:26.155+0530 [INFO]  CLI args: []string{"terraform", "plan", "-no-color"}
2026-11-30T14:42:26.157+0530 [INFO]  backend/local: starting Plan operation
2026-11-30T14:42:26.160+0530 [INFO]  backend/local: plan operation completed
```

In Aadhya's case the error itself ended with *The plugin logs may contain more details*, which is a direct hint to use TF_LOG. The DEBUG log showed the AWS provider plugin crashing with a panic while planning one database resource, on the exact provider version pinned in the lock file. Running `terraform init -upgrade` to move to a newer provider release, and committing the updated lock file, cleared a failure that had blocked the database stack for two days.

> **Note**
> 
> Treat debug logs as sensitive. They can include resource attributes, request details and account IDs, so never paste a full log into a public issue or a team chat without reading it first.

---

## 5. Provider Credentials Live in the Environment Too

Providers read their own variables. Putting keys in the `provider` block means they land in Git; reading them from the environment keeps the code clean and lets each person or runner bring their own identity.

| Provider | Common variables | Notes |
|---|---|---|
| AWS | AWS_PROFILE, AWS_REGION, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_SESSION_TOKEN | Prefer short lived roles over static keys |
| Azure (azurerm) | ARM_SUBSCRIPTION_ID, ARM_TENANT_ID, ARM_CLIENT_ID, ARM_USE_OIDC | OIDC avoids storing a client secret |
| Google Cloud | GOOGLE_PROJECT, GOOGLE_REGION, GOOGLE_APPLICATION_CREDENTIALS | Workload identity federation in CI |

```bash
export AWS_PROFILE=staging-admin
export AWS_REGION=ap-south-1
env | grep -E '^(TF_|AWS_)'
```

*Set the profile and region, then list exactly what Terraform and the provider will see.*

```plaintext
AWS_PROFILE=staging-admin
AWS_REGION=ap-south-1
TF_PLUGIN_CACHE_DIR=/Users/aadhya/.terraform.d/plugin-cache
TF_VAR_environment=staging
```

*On a laptop where Aadhya had also exported a plugin cache and one variable.*

---

## 6. Environment Variables in CI

CI is where environment variables shine, because the runner starts clean every time. This GitHub Actions workflow is close to what Aadhya shipped. It passes the actionlint checker.

```yaml
name: terraform-plan

on:
  pull_request:
    paths:
      - "stacks/**"

permissions:
  contents: read
  id-token: write

env:
  TF_IN_AUTOMATION: "true"
  TF_INPUT: "false"
  TF_PLUGIN_CACHE_DIR: ${{ github.workspace }}/.terraform.d/plugin-cache
  TF_VAR_environment: staging

jobs:
  plan:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4

      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.AWS_PLAN_ROLE_ARN }}
          aws-region: ap-south-1

      - run: mkdir -p "$TF_PLUGIN_CACHE_DIR"

      - uses: actions/cache@v4
        with:
          path: ${{ env.TF_PLUGIN_CACHE_DIR }}
          key: tf-plugins-${{ runner.os }}-${{ hashFiles('stacks/**/.terraform.lock.hcl') }}

      - name: Plan every stack
        env:
          TF_VAR_alert_email: ${{ vars.ALERT_EMAIL }}
        run: |
          for dir in stacks/*/; do
            terraform -chdir="$dir" init
            terraform -chdir="$dir" plan -var-file=envs/staging.tfvars
          done
```

*`.github/workflows/terraform-plan.yml`*

- **Workflow level env:** applies to every step: no prompts, quieter output, a shared provider cache and one shared variable.
- **mkdir and cache steps:** Terraform does not create the plugin cache folder, so the workflow creates it, and actions/cache keeps it between runs, keyed on the lock files.
- **configure-aws-credentials:** uses OIDC to assume a role and exports short lived `AWS_` variables for the provider. No access keys are stored in GitHub.
- **Step level env:** the alert email comes from a repository variable and exists only for that step.

---

## 7. Aadhya's Pipeline, Fixed

1. **Measure:** time each step and confirm that provider downloads take more than half the job.
2. **Cache providers:** set `TF_PLUGIN_CACHE_DIR`, create the folder and restore it with actions/cache.
3. **Stop prompts:** set `TF_INPUT=false` so a missing variable fails in seconds.
4. **Quiet the output:** set `TF_IN_AUTOMATION=true` so reviewers see the plan, not hints about commands to run next.
5. **Fix the crash:** read the DEBUG log, upgrade the provider with `terraform init -upgrade` and review the lock file change.
6. **Document debugging:** add `debug.sh` to the repo so anyone can produce a DEBUG log in one command.

> 💡 **What changed**
> 
> No Terraform code changed at all. The same six stacks now plan in under 4 minutes because providers come from a cache, failures stop instantly instead of waiting for input, and a vague error is one logged run away from a clear one.

---

## 8. Common Myths

**✅ Pros**

- Reality: TF_VAR_ sits just above the default, so any tfvars file or flag overrides it.
- Reality: a misspelt or wrongly cased TF_VAR_ name is ignored silently.
- Reality: provider variables like AWS_REGION are read by the provider, not by Terraform core.
- Reality: TF_LOG is meant for one troubleshooting run and should be unset afterwards.

**❌ Cons**

- Myth: an environment variable always beats a tfvars file.
- Myth: Terraform warns you about every TF_VAR_ it does not recognise.
- Myth: TF_VAR_region sets the AWS provider region by itself.
- Myth: leaving TF_LOG=TRACE on in CI is a harmless safety net.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wrong case, like TF_VAR_ENVIRONMENT | The value is ignored without any warning | Copy the exact name from the variable block |
| Exporting values in ~/.zshrc | Old values follow you into every project | Set them per project or per command |
| TF_CLI_ARGS with -input=false | Commands that lack that flag, like fmt, fail | Use TF_CLI_ARGS_plan or TF_INPUT instead |
| Plugin cache folder not created | Providers keep downloading every time | Create the folder before init |
| Committing a .env file with keys | Secrets end up in Git history | Use CI secrets or OIDC roles |
| Leaving TF_LOG on | Huge logs that may hold sensitive details | Unset it after the debugging run |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you set a variable through the environment? | TF_VAR_ plus the exact name, HCL syntax for lists and maps |
| Does TF_VAR_ beat a tfvars file? | No, it is lowest after the default |
| How do you debug a vague Terraform error? | TF_LOG=DEBUG or TRACE, TF_LOG_PATH, read ERROR and WARN lines |
| Which variables matter in CI? | TF_INPUT, TF_IN_AUTOMATION, plugin cache, short lived provider credentials |
| Where should provider credentials come from? | Environment or OIDC roles, never the provider block in Git |

#### A weak answer and a strong one

> You can use environment variables to pass variables to Terraform, and they are more secure than tfvars files.

> Terraform reads three kinds: TF_VAR_name for input variables, lowest in precedence after defaults and case sensitive; TF_ settings like TF_LOG, TF_INPUT and TF_PLUGIN_CACHE_DIR for the CLI; and provider variables like AWS_PROFILE. In our pipeline TF_INPUT=false and TF_IN_AUTOMATION keep CI clean, a plugin cache cut our plan time by more than half, and OIDC gives the AWS provider short lived keys.

The strong answer separates the three groups, gets precedence right and backs it with a measurable result from real work.

---

## 11. Try This Today

All of this runs locally with the free Terraform CLI. The configuration has only variables and an output, so nothing is created in any cloud.

- **Set up:** save the `variables.tf` from section 2 and add an output that returns all three values.
- **Shell values:** export `TF_VAR_environment=staging` and a list for `TF_VAR_alert_emails`, then run `terraform plan`.
- **Silent typo:** export `TF_VAR_ENVIRONMENT=prod` and notice that nothing changes.
- **Type check:** export `TF_VAR_min_size=four` and read the error.
- **Logging:** run `TF_LOG=INFO terraform plan` and find the Terraform version line, then unset it.

---

## 12. Key Takeaways

- TF_VAR_name sets an input variable; the name is case sensitive and lists or maps use HCL syntax.
- TF_VAR_ has the lowest precedence after defaults, so tfvars files and flags override it.
- TF_LOG with TF_LOG_PATH turns a vague error into a searchable log; switch it off afterwards.
- In CI, TF_INPUT=false, TF_IN_AUTOMATION and TF_PLUGIN_CACHE_DIR give fast, predictable runs.
- Provider credentials belong in the environment or an OIDC role, never in code.
- Next up is **Sensitive Variables**, which shows how to keep passwords and tokens out of plan output and what Terraform still stores in state.
