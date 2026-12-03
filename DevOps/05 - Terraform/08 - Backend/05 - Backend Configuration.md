# Backend Configuration

*Terraform › Backend*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-backend-configuration

Esha was the cloud engineer at a healthtech SaaS company in Hyderabad that ran three AWS accounts: dev, staging and prod. The Terraform repository had three folders, `envs/dev`, `envs/staging` and `envs/prod`, each holding the same 40 files copied by hand. The only real differences were a few sizes and the backend block at the top, where the bucket and key were typed in by hand.

When the sales team needed a load testing environment for a hospital chain demo, a new engineer copied `envs/prod` to `envs/perf`, removed the services the test did not need and ran `terraform plan`. The plan read: *Plan: 0 to add, 3 to change, 61 to destroy*. The copied backend block still pointed at the production state key. Only the odd number made a reviewer stop the merge. Esha's first idea was to put `bucket = var.state_bucket` in the backend block, and Terraform refused with *Variables not allowed*.

The real answer was one folder of code, three tiny backend files and one init script. This lesson walks through every piece of it.

![Map of this topic. At the top is Backend Configuration. Below it are six parts: the backend block, every argument explained. The hard rules, no variables and root module only. Where values come from, the block, files and flags. Partial configuration, one file per environment. Changing a backend, migrate or reconfigure. And interview questions, what they really ask.](../images/terraform-backend-configuration/1796030523384-352859157.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Backend Configuration Means

> 💡 **In one line**
> 
> Backend configuration is the set of values, such as bucket, key, region and locking, that tells `terraform init` where this working directory's state lives, and it can come from the backend block, from separate config files and from command line flags.

The previous lessons set up an S3 bucket and locking. This one is about the wiring: how you write those values, where you are allowed to put them, and what happens when they change. The backend is chosen once per working directory at `terraform init`, and every later `plan` and `apply` uses it without asking again.

> Code decides what to build. Backend configuration decides whose memory Terraform reads before it builds.

---

## 2. Anatomy of an S3 Backend Block

Here is a complete production backend block for the S3 backend, the most common one in Indian companies running on AWS.

```hcl
terraform {
  backend "s3" {
    bucket       = "medisetu-tfstate-prod"
    key          = "platform/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    kms_key_id   = "alias/terraform-state"
    use_lockfile = true

    assume_role {
      role_arn     = "arn:aws:iam::444455556666:role/terraform-state-access"
      session_name = "terraform"
    }
  }
}
```

*backend.tf with every value written inline.*

- **bucket:** the S3 bucket that holds state. Usually one bucket per account or per environment.
- **key:** the object path inside the bucket. Each stack needs its own key, or two stacks overwrite each other.
- **region:** where the bucket lives, here Mumbai.
- **encrypt and kms_key_id:** server side encryption for the state object, using a customer managed KMS key instead of the default S3 key.
- **use_lockfile:** S3 native locking with a `.tflock` object, the recommended lock since Terraform 1.11.
- **assume_role:** a nested block (Terraform 1.6 and later) so the backend uses a dedicated role to reach state, often in a separate account.

With workspaces, the S3 backend stores non default workspace state under `env:/WORKSPACE/key`. The `workspace_key_prefix` argument changes that `env:` prefix if you need to.

---

## 3. The Hard Rules of the Backend Block

The backend is read before Terraform evaluates anything else, even before it knows your variables. That leads to a few rules that surprise everyone once.

| Rule | Why it exists | What you see if you break it |
|---|---|---|
| No variables, locals or data sources | init runs before any expression is evaluated | Error: Variables not allowed |
| Only literal values | Functions and references are not evaluated either | An error pointing at the expression |
| One backend per configuration | A working directory has exactly one state location | Error about a duplicate backend configuration |
| Only the root module counts | Child modules share the caller's state | A backend inside a module is ignored |
| Changes need init again | The chosen backend is cached in .terraform | Plan stops and asks you to run terraform init |

This is the exact error Esha hit. The output is from Terraform 1.x on a Mac; the line number depends on your file.

```plaintext
Initializing the backend...

Error: Variables not allowed

  on backend.tf line 7, in terraform:
   7:     bucket = var.state_bucket

Variables may not be used here.
```

> **Note**
> 
> OpenTofu, the open source fork of Terraform, allows variables and locals in backend blocks since version 1.8. Terraform itself does not, so code written that way will not run on the Terraform CLI.

---

## 4. Where Backend Values Can Come From

Because variables are not allowed, Terraform offers other doors for backend values. All of them meet at `terraform init`.

![Diagram of backend value sources. In a top row are three white boxes: the backend block with values in the code, a backend config file such as prod.s3.tfbackend, and backend config flags with key equals value pairs. Together, inside a dashed group, they point down to terraform init merges them, where later values win, highlighted in yellow. That leads to the final black box: saved in the .terraform folder and inside plan files.](../images/terraform-backend-configuration/1796030524682-884290657.png)

*Three sources, one merge at init time, one saved result.*

| Source | Example | Best for |
|---|---|---|
| backend block | key = "platform/network/terraform.tfstate" | Values that never change between environments |
| -backend-config file | -backend-config=backends/prod.s3.tfbackend | Per environment values kept in Git |
| -backend-config flag | -backend-config="key=platform/dns/terraform.tfstate" | One off overrides in scripts |
| Interactive prompt | Terraform asks for a missing required value | Learning only; CI uses -input=false |
| Environment variables | AWS_PROFILE, AWS_REGION for credentials | Credentials, never written in files |

When the same key appears in more than one place, the values from `-backend-config` are merged over the block, and a later flag wins over an earlier one. Credentials should never be backend values at all. Let the S3 backend pick them up from the normal AWS chain: an SSO profile on a laptop, an OIDC role in CI.

---

## 5. Partial Configuration in Practice

Partial configuration means leaving some values out of the block and supplying them at init. This is how Esha turned three copied folders into one.

```hcl
terraform {
  backend "s3" {
    key          = "platform/network/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
```

*backend.tf: only what is the same in every environment.*

```hcl
bucket = "medisetu-tfstate-prod"
region = "ap-south-1"

assume_role = {
  role_arn = "arn:aws:iam::444455556666:role/terraform-state-access"
}
```

*backends/prod.s3.tfbackend: plain top level attributes. Nested blocks become objects.*

HashiCorp recommends the `NAME.BACKEND.tfbackend` naming, so editors know these are backend files. The dev and staging files look the same with their own bucket and role.

```bash
terraform init -backend-config=backends/staging.s3.tfbackend
jq '.backend.type, .backend.config.bucket, .backend.config.key' .terraform/terraform.tfstate
```

*Init for staging, then confirm which state this folder now points at.*

On a laptop with the AWS provider already in the lock file, the output looks like this; your versions will differ.

```plaintext
Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
Initializing provider plugins...
- Reusing previous version of hashicorp/aws from the dependency lock file
- Using previously-installed hashicorp/aws v6.21.0

Terraform has been successfully initialized!
"s3"
"medisetu-tfstate-staging"
"platform/network/terraform.tfstate"
```

The file `.terraform/terraform.tfstate` is not your infrastructure state. It is a small local cache of the backend settings. Saved plan files also carry the backend settings, which is one more reason to keep secrets out of backend values.

#### One init script for every environment

```bash
#!/usr/bin/env bash
set -euo pipefail

env_name="${1:?usage: tf-init.sh dev|staging|prod}"
config="backends/${env_name}.s3.tfbackend"

if [[ ! -f "$config" ]]; then
  echo "No backend file for ${env_name}" >&2
  exit 1
fi

terraform init -input=false -reconfigure -backend-config="$config"
terraform workspace show
```

*tf-init.sh: CI and humans run the same command, so nobody types a bucket name by hand.*

`-reconfigure` is right here because each environment is a different, already existing state. Switching from staging to prod should never copy one into the other.

---

## 6. Changing a Backend: Migrate or Reconfigure

If you edit backend values and run any command, Terraform stops you. On init you get this message; it comes straight from the Terraform CLI.

```plaintext
╷
│ Error: Backend configuration changed
│
│ A change in the backend configuration has been detected, which may require
│ migrating existing state.
│
│ If you wish to attempt automatic migration of the state, run "terraform init
│ -migrate-state".
│ If you wish to store the current configuration with no changes to the state,
│ run "terraform init -reconfigure".
╵
```

![Decision flow for a changed backend, top to bottom. Backend values changed, such as bucket, key or type. Then a yellow question: should the existing state move to the new place? If yes, run init with migrate state, which copies state across, highlighted in yellow. If no, run init with reconfigure, which switches and copies nothing. Both paths lead to the final black box: terraform plan, where you expect No changes.](../images/terraform-backend-configuration/1796030526057-647548808.png)

*Pick the flag based on one question: should the state travel?*

| Flag | What it does | Use it when |
|---|---|---|
| -migrate-state | Reads state from the old backend and writes it to the new one, asking for confirmation | Moving from local to S3, or to a new bucket or key |
| -reconfigure | Forgets the old backend and uses the new one as is | Switching between environments that each have state already |
| -backend=false | Skips backend setup completely | Running validate in CI without cloud access |
| -force-copy | Answers yes to the migration prompt | Scripted migrations you have tested by hand first |

After either flag, run `terraform plan`. A correct migration shows *No changes*. A plan full of creates means Terraform is pointing at an empty or wrong state, so stop before applying.

---

## 7. Other Backends You Will Meet

The block shape is the same everywhere; only the arguments change.

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "medisetutfstate"
    container_name       = "tfstate"
    key                  = "platform/network.tfstate"
    use_azuread_auth     = true
  }
}
```

*Azure Blob Storage. Locking uses a blob lease, built in.*

```hcl
terraform {
  backend "gcs" {
    bucket = "medisetu-tfstate"
    prefix = "platform/network"
  }
}
```

*Google Cloud Storage. Locking is built in.*

```hcl
terraform {
  cloud {
    organization = "medisetu"

    workspaces {
      name = "platform-network-prod"
    }
  }
}
```

*HCP Terraform uses a cloud block instead of a backend block.*

| Backend | Where state lives | Locking | Typical user |
|---|---|---|---|
| local | terraform.tfstate on disk | Local file lock only | Learning and quick tests |
| s3 | S3 object | use_lockfile (dynamodb_table is deprecated) | AWS teams |
| azurerm | Blob in a storage account | Blob lease | Azure teams |
| gcs | Object in a GCS bucket | Built in | GCP teams |
| cloud block | HCP Terraform or Terraform Enterprise | Managed by the platform | Teams wanting runs, policies and UI |

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a folder with its backend block | The copy plans against the wrong state | Keep keys per stack and environment in tfbackend files |
| Putting access keys in backend values | Secrets land in .terraform and plan files | Use AWS_PROFILE, SSO or OIDC roles |
| Using -reconfigure when state should move | New backend is empty; plan wants to create everything | Use -migrate-state, then check plan |
| Committing .terraform to Git | Stale backend cache confuses teammates | Add .terraform/ to .gitignore, keep the lock file |
| Forgetting -input=false in CI | Pipeline hangs on a prompt for a missing value | Always pass -input=false and all values |

---

## 9. Common Myths

**✅ Pros**

- Reality: partial configuration with tfbackend files gives you per environment values without variables.
- Reality: .terraform/terraform.tfstate only caches backend settings; real state lives in the backend.
- Reality: changing a key without migrating leaves the old state behind and starts fresh.
- Reality: one folder with several backend files is easier to keep in sync than copied folders.

**❌ Cons**

- Myth: you need variables in the backend block to support many environments.
- Myth: the .terraform folder holds a copy of your infrastructure state.
- Myth: renaming the key in the backend block moves the state automatically.
- Myth: each environment needs its own copied folder of code.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why can you not use variables in a backend block? | Backend loads at init before expressions are evaluated |
| What is partial configuration? | Leave values out of the block, pass them with -backend-config files or flags |
| -migrate-state vs -reconfigure? | Copy state to the new backend versus switch without copying |
| Where does Terraform remember the backend? | .terraform/terraform.tfstate locally, and inside saved plan files |
| How do you run one codebase for three environments? | One folder, one tfbackend file each, one init script, separate keys or accounts |

#### A weak answer and a strong one

> I put the bucket name in a variable and pass a different tfvars file for each environment.

> Backend blocks cannot use variables because init reads them first. I keep shared values like key and use_lockfile in the block and put bucket, region and the state role in one tfbackend file per environment. CI runs init with -input=false, -reconfigure and the right file. When we moved state to a new bucket I used -migrate-state and checked for No changes before anything else.

---

## 11. Try This Today

No cloud account needed. The local backend accepts a `path` argument, so you can practise every flag on your laptop in 15 minutes.

1. Create a folder with a `terraform_data` resource and `backend "local" {}` in the terraform block.
2. Make `dev.local.tfbackend` with `path = "state/dev.tfstate"` and `prod.local.tfbackend` with `path = "state/prod.tfstate"`.
3. Run `terraform init -backend-config=dev.local.tfbackend` and `terraform apply`.
4. Run init with the prod file and read the *Backend configuration changed* error.
5. Try `-reconfigure` and see an empty prod state, then repeat with `-migrate-state` and compare.
6. Open `.terraform/terraform.tfstate` and find the path value.

---

## 12. Key Takeaways

Esha deleted the three copied folders. The repo now had one set of code, `backends/dev`, `staging`, `prod` and later `perf` files, and `tf-init.sh`. Creating the perf environment took ten minutes, and its first plan showed only new resources in its own state. Nobody has seen a surprise *61 to destroy* since.

- The backend is chosen at init and cached in .terraform; every change needs init again.
- Backend blocks accept only literal values: no variables, locals or functions on the Terraform CLI.
- Partial configuration plus NAME.BACKEND.tfbackend files is the clean way to handle many environments.
- Use -migrate-state when state should move and -reconfigure when it should not, then always check the plan.
- Keep credentials out of backend values; they end up in the .terraform folder and plan files.
- Next up is **Remote State Best Practices**, which covers how to split, secure, back up and share remote state across a growing team.
