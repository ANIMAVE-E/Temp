# Secret Management

*Terraform › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-secret-management

Samar was the only DevOps engineer at a healthtech startup in Pune that ran a video consultation app for about three lakh patients. All of the AWS setup lived in one Terraform repository with four environments. To keep things simple in the early days, the folder `envs/prod` had a `terraform.tfvars` file holding three values: the access key of an IAM user called `terraform-admin`, the RDS master password, and the live API key of the payment gateway.

One Saturday a junior developer copied the repository to a personal GitHub account and made it public, to show it in a job interview. At 12:52 AM Samar's phone lit up with a billing alarm. Someone had used the leaked access key to start 46 large GPU instances across three regions. By the time Samar deactivated the key at 1:30 AM, the bill stood at about ₹3.8 lakh. Rotating the database password and the payment key took the app down for another 25 minutes on a Sunday morning, when doctors were mid consultation.

AWS later gave a partial credit, but Samar knew the real problem was not the junior developer. Secrets sat in files anyone with the code could read. This lesson shows how Samar rebuilt the setup so a leaked repository would expose nothing.

![Map of this topic. At the top is Secret Management. Below it are six parts: where secrets leak, through tfvars, logs and state. Out of code, using environment variables and sensitive. Read from a store, such as Secrets Manager and Vault. Ephemeral and write only, values that are never stored. No static cloud keys, using OIDC in CI. And interview questions, what they really ask.](../images/terraform-secret-management/1796031241193-810757251.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Secret Management Means in Terraform

> 💡 **In one line**
> 
> Secret management in Terraform means real passwords, keys and tokens never sit in your code, variable files, logs or state, and are instead read from a dedicated secret store or created by the cloud service itself, using short lived credentials to talk to the cloud.

Terraform needs secrets in two different ways. First, it needs **credentials to call the cloud**, for example AWS keys to create resources. Second, some resources need **secret values as inputs**, like a database master password.

| Leak point | How it happens | Proper fix |
|---|---|---|
| `.tfvars` files in Git | Someone commits `prod.tfvars` once and it stays in history forever | Never put secrets in tfvars; scan history with gitleaks |
| Provider blocks | `access_key` and `secret_key` typed into `provider "aws"` | Use SSO locally and OIDC roles in CI |
| CI logs | A secret is printed by a non sensitive output or by `TF_LOG=DEBUG` | Mark variables and outputs `sensitive`; never enable debug logs in shared CI |
| State file | Data sources and normal arguments store real values in plain JSON | Use ephemeral resources and write only arguments |
| Shell history | `export TF_VAR_db_password=Secret123` lands in `~/.bash_history` | Read the value with `read -rs` or fetch it from a store |

---

## 2. Rule One: No Secrets in Code or tfvars

Start with the boring part. Every Terraform repository should ignore files that can hold secrets or state. This is the `.gitignore` Samar added to every repo:

```plaintext
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfvars.json
!example.tfvars
crash.log
crash.*.log
.terraform.tfstate.lock.info
```

*A `.gitignore` for Terraform. Only `example.tfvars`, which holds fake placeholder values, is allowed into Git.*

Next, declare secret inputs as sensitive variables with no default. Terraform will refuse to run without a value, so nobody is tempted to hardcode one.

```hcl
variable "payment_api_key" {
  description = "Live key for the payment gateway"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.payment_api_key) >= 32
    error_message = "The payment API key looks too short."
  }
}
```

*`sensitive = true` hides the value in plan and apply output. The validation catches empty or truncated values early.*

Terraform reads any environment variable named `TF_VAR_` followed by the variable name. To pass a value without leaving it in shell history, read it silently:

```bash
read -rs TF_VAR_payment_api_key
export TF_VAR_payment_api_key
terraform plan
```

*`-s` hides what you type, `-r` keeps backslashes as they are. The value never appears on screen or in history.*

> **Note**
> 
> A `.gitignore` entry does nothing for a file that was already committed. If a secret ever reached Git history, rotate it first. Rewriting history comes second, because forks and clones already have the old commits.

---

## 3. Reading Secrets From a Store at Apply Time

The next step up is to keep the secret in a proper store and let Terraform look it up by name. On AWS the two common stores are **AWS Secrets Manager** and **SSM Parameter Store** with `SecureString` parameters. Vault users do the same with the Vault provider.

```hcl
data "aws_secretsmanager_secret_version" "payment" {
  secret_id = "prod/payments/gateway-api-key"
}

data "aws_ssm_parameter" "smtp_password" {
  name            = "/prod/notify/smtp-password"
  with_decryption = true
}

data "vault_kv_secret_v2" "maps" {
  mount = "kv"
  name  = "prod/maps-api"
}
```

*Three data sources that read a secret by its path. The value itself never appears in the code.*

There is one catch that many engineers miss. A **data source result is saved in the state file**, in plain text, every time you plan or apply. So is any value you pass into a normal argument like `password`. If your state bucket is readable by 40 developers, all 40 can still read the payment key. That is why the next two sections exist.

---

## 4. Ephemeral Resources and Write Only Arguments

Terraform 1.10 added **ephemeral resources**: blocks that fetch or generate a value during a run and then forget it. Their results are never written to the plan file or the state. Terraform 1.11 added **write only arguments**: resource arguments, usually ending in `_wo`, that accept a value, send it to the cloud API, and never store it.

Together they let Terraform create a database with a strong password that Terraform itself never saves. This is the pattern Samar used for the new RDS instance:

```hcl
terraform {
  required_version = ">= 1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

ephemeral "random_password" "db" {
  length           = 32
  special          = true
  override_special = "!#%^*()-_=+"
}

resource "aws_secretsmanager_secret" "db" {
  name = "prod/consult/db-master"
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id                = aws_secretsmanager_secret.db.id
  secret_string_wo         = ephemeral.random_password.db.result
  secret_string_wo_version = 1
}

resource "aws_db_instance" "consult" {
  identifier          = "consult-prod"
  engine              = "postgres"
  instance_class      = "db.t4g.medium"
  allocated_storage   = 50
  username            = "consult_admin"
  password_wo         = ephemeral.random_password.db.result
  password_wo_version = 1
  deletion_protection = true
}
```

*One generated password goes to RDS and to Secrets Manager. Neither copy lands in state.*

A new random password is generated on every run, but Terraform only sends it when the matching `_wo_version` number changes. To rotate, change both versions from 1 to 2 and apply. The plan shows the write only arguments without any value. On Terraform 1.17 with AWS provider 6.x the relevant part looks like this:

```plaintext
ephemeral.random_password.db: Opening...
ephemeral.random_password.db: Opening complete after 0s
ephemeral.random_password.db: Closing...
ephemeral.random_password.db: Closing complete after 0s

  # aws_db_instance.consult will be created
  + resource "aws_db_instance" "consult" {
      + allocated_storage   = 50
      + deletion_protection = true
      + engine              = "postgres"
      + identifier          = "consult-prod"
      + instance_class      = "db.t4g.medium"
      + password_wo         = (write-only attribute)
      + password_wo_version = 1
      + username            = "consult_admin"
        (other attributes omitted)
    }
```

![Flow of a write only password. In the first row, an ephemeral password, highlighted in yellow, is made during the run. It goes to password_wo, which sends it to RDS once, and to secret_string_wo, which sends it to Secrets Manager. In the second row, the state file keeps only the version number, and the final outcome in black is that the password exists only in RDS and the Secrets Manager secret.](../images/terraform-secret-management/1796031242732-617885137.png)

*The password exists in Terraform's memory for one run and is then gone.*

To read an existing secret without storing it, swap the data source for its ephemeral twin, `ephemeral "aws_secretsmanager_secret_version"`. Ephemeral values can only flow into write only arguments, provider configuration, locals, and other ephemeral blocks. Terraform stops you with an error if you try to put one into a normal argument.

---

## 5. Best of All: Let the Service Own the Secret

Sometimes Terraform does not need to touch the value at all. RDS can create and rotate its own master password inside Secrets Manager:

```hcl
resource "aws_db_instance" "reports" {
  identifier                  = "reports-prod"
  engine                      = "postgres"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 50
  username                    = "reports_admin"
  manage_master_user_password = true
}

output "reports_db_secret_arn" {
  value = aws_db_instance.reports.master_user_secret[0].secret_arn
}
```

*Terraform only learns the ARN of the secret, which is safe to output and safe to store.*

Apps work the same way: an ECS task definition points at a secret ARN with `valueFrom`, and ECS injects the value at start time.

| Approach | Where the value lives | In state? | Needs |
|---|---|---|---|
| Hardcoded or in tfvars | Git, laptops, CI logs | Yes | Nothing, which is the problem |
| `TF_VAR_` plus `sensitive` | Shell or CI secret | Yes | Any Terraform version |
| Data source from a store | Secrets Manager, SSM, Vault | Yes | Read permission on the secret |
| Ephemeral plus write only | Only in the target service | No, only the version | Terraform 1.11 or later, recent provider |
| Service managed secret | Secrets Manager, rotated by AWS | No, only the ARN | A service that supports it, such as RDS |

---

## 6. No Static Cloud Keys in CI

The leaked key in Samar's story was the worst part. A long lived access key works from anywhere until someone notices. Instead, the pipeline proves who it is and receives temporary credentials. GitHub Actions, GitLab CI and Azure DevOps all support this through **OpenID Connect (OIDC)**.

![OIDC login from CI to AWS. In the first row, a GitHub Actions job with id-token write permission gets an OIDC token signed by GitHub, and sends it to AWS STS in an assume role call, AssumeRoleWithWebIdentity, highlighted in yellow. In the second row, AWS checks the trust policy to confirm the repo and branch match, returns short lived keys that expire in one hour, and terraform apply runs with no stored keys.](../images/terraform-secret-management/1796031244763-819686711.png)

*The pipeline never holds a key that outlives the job.*

```yaml
name: terraform-prod

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  apply:
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-prod
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - run: terraform init -input=false
      - run: terraform apply -input=false -auto-approve
```

*A GitHub Actions workflow with no AWS secrets at all. `id-token: write` lets the job request an OIDC token.*

On the AWS side, the IAM role trusts the GitHub OIDC provider, and its trust policy limits the `sub` claim to `repo:your-org/infra:environment:production`. A fork or another repository cannot assume it. Laptops use `aws sso login` with IAM Identity Center, so no key file exists there either.

---

## 7. Samar's Setup, Rebuilt Properly

Samar cleaned up four environments in two working days, in this order.

1. **Rotate everything that leaked:** deactivate and delete the `terraform-admin` key, rotate the RDS password and ask the payment gateway for a new API key.
2. **Scan history:** run gitleaks across every infrastructure repository to find any other secrets in old commits.
3. **Remove static keys:** create OIDC roles for GitHub Actions and switch the team to `aws sso login`.
4. **Move secrets to Secrets Manager:** the payment key is stored there by hand once, and ECS reads it with `valueFrom`.
5. **Switch the database:** new instances use `manage_master_user_password`; older ones move to `password_wo` with a version number.
6. **Block repeats:** add gitleaks as a pre commit hook and as a CI step, so a secret fails the build before it merges.

```bash
gitleaks git --redact -v .
```

*Scans the full Git history of the current repo. `--redact` hides the secret in the report.*

On Samar's laptop, against the old repository, the end of the report looked like this; your output will differ:

```plaintext
Finding:     aws_access_key_id = "REDACTED"
Secret:      REDACTED
RuleID:      aws-access-token
Entropy:     3.684184
File:        envs/prod/terraform.tfvars
Line:        3
Commit:      4be2a91c07d6f1e3a8b25c90d417e6f2c3b8a105
Author:      dev-intern
Date:        2026-03-14T11:20:41Z
Fingerprint: 4be2a91c07d6f1e3a8b25c90d417e6f2c3b8a105:envs/prod/terraform.tfvars:aws-access-token:3

INF 312 commits scanned.
INF scanned ~1482934 bytes (1.48 MB) in 611ms
WRN leaks found: 3
```

> 💡 **What changed**
> 
> Two months later the same repository was accidentally shared again, this time with a vendor. Samar checked it in ten minutes: no keys, no passwords, only secret names and ARNs. Nothing needed rotating, and nobody lost a Sunday.

---

## 8. Common Myths

**✅ Pros**

- Reality: `sensitive = true` only hides values on screen; the real value still goes into state.
- Reality: a data source keeps secrets out of Git but still writes them to state on every run.
- Reality: a private repository is shared with every employee, contractor and CI tool that can clone it.
- Reality: OIDC roles are free and easier to manage than rotating access keys every 90 days.

**❌ Cons**

- Myth: marking a variable sensitive encrypts it.
- Myth: once the secret comes from Secrets Manager, Terraform holds no copy.
- Myth: a private repository is a safe place for secrets.
- Myth: OIDC is only worth it for big enterprises.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keys in the `provider` block | Anyone with the code has full cloud access | Use SSO profiles locally and OIDC in CI |
| Deleting the commit after a leak | Forks and clones still have the secret | Rotate the secret first, then clean history |
| Outputting a secret without `sensitive` | Terraform refuses, so people remove `sensitive` from the variable | Mark the output sensitive, or output an ARN instead |
| Using `TF_LOG=DEBUG` in shared CI | Request bodies with secrets end up in build logs | Debug locally, never in pipelines others can read |
| Forgetting to bump `_wo_version` | Rotation silently does nothing | Change the version number in the same commit |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you pass a DB password to Terraform? | Not in tfvars; ephemeral random or store value into `password_wo`, or `manage_master_user_password` |
| Does `sensitive = true` protect state? | No, it only redacts CLI output; state still has the value |
| How does your pipeline authenticate to AWS? | OIDC with a role whose trust policy checks repo and branch, temporary credentials |
| A key was pushed to GitHub. What now? | Rotate immediately, check CloudTrail for use, then clean history and add scanning |
| Data source vs ephemeral resource? | Both read the secret; only the ephemeral one keeps it out of plan and state |

#### A weak answer and a strong one

> We store the password in Secrets Manager and read it with a data source, so it is secure, and we mark it sensitive.

> We avoid handling it at all where we can: RDS uses manage_master_user_password and our apps read the ARN through ECS valueFrom. Where Terraform must set a value, we generate it with an ephemeral random_password and pass it into password_wo with a version number, so it never lands in state. CI uses OIDC with no stored keys, and gitleaks runs as a pre commit hook and in the pipeline.

The weak answer misses that a data source writes the password into state. The strong one covers both kinds of secrets and prevention.

---

## 11. Try This Today

You can do this exercise for free on your laptop in about 20 minutes, with no cloud account.

- **Set up:** install Terraform 1.11 or later and create a folder with only the `random` provider.
- **Step one:** add a normal `resource "random_password" "a"` with `length = 20`, run `terraform apply`, then run `grep result terraform.tfstate`. The password is right there.
- **Step two:** add `ephemeral "random_password" "b"` and a `locals` block that uses its result. Apply again and search the state for it. It is not there.
- **Step three:** install gitleaks, create a test repo with a fake `terraform.tfvars`, commit it, and run `gitleaks git -v .` to see what a finding looks like.

---

## 12. Key Takeaways

- Secrets leak through tfvars, provider blocks, CI logs, shell history and state, so close every one of those paths.
- `sensitive = true` hides values on screen only; state still holds them in plain text.
- Data sources keep secrets out of Git, while ephemeral resources and write only arguments also keep them out of state.
- The safest secret is one Terraform never sees, such as `manage_master_user_password` or an ECS `valueFrom` ARN.
- Pipelines should use OIDC roles with temporary credentials, never stored access keys.
- Next up is **IAM Best Practices**, which shows how to give Terraform and your team only the permissions they truly need.
