# Terraform Security

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-terraform-security

Nakul was a DevOps engineer at a logistics SaaS company in Gurugram with about 60 engineers. For convenience, the team kept `terraform.tfstate` files inside a private GitHub repo called infra-live. One Thursday a developer copied part of that repo into a personal public repo to prepare a meetup demo. Nobody noticed the state file inside it.

The state held the secret of an IAM access key that Terraform had created for an old CI user, and that user had AdministratorAccess. Automated scanners found the key in minutes. By the time AWS sent an exposed credential alert, someone had launched 30 large compute instances in `us-east-1` to mine cryptocurrency, and they ran for 9 hours. The bill was about ₹4.2 lakh, and Nakul spent the weekend rotating every credential Terraform had ever touched.

The Terraform code itself was fine. Everything around it, the state, the credentials and the pipeline, was not. That is what Terraform security is about.

![Map of this topic. At the top is a black header node, Terraform Security, pointing to a dashed box with six parts. Where secrets hide, state, plans and logs. Supply chain, lock file and pinned modules. Locking down state, KMS, versioning and tight IAM. Plan and apply roles, Nakul's leaked key fix. Ephemeral values, secrets that never persist. And interview questions, what they really ask.](../images/security-devsecops-terraform-security/1796024745508-987923384.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Security Covers

> 💡 **In one line**
> 
> Terraform security is protecting everything Terraform reads, writes and runs with: the state file, saved plans and logs that can hold secrets, the credentials that let it change your cloud, and the providers and modules it downloads and executes.

The previous topic covered scanning IaC for misconfigured resources. This one goes inside Terraform itself. Even a perfectly configured bucket can be the doorway for an attacker if the state that describes it leaks, or if the pipeline that applies it runs with an admin key.

Think of Terraform as a very powerful employee. It holds the keys to production, it keeps detailed notes about everything it builds, and it installs tools from the internet. Each of those needs a control.

---

## 2. Where Terraform Keeps Your Secrets

Terraform must remember the real attributes of each resource to compare them with your code next time. Some of those attributes are secrets.

![Diagram of where a secret ends up. A yellow node, the secret value such as a DB password or access key, flows into terraform plan and apply, which reads and records attributes. That run writes to three white nodes in one row: the state file terraform.tfstate, the saved plan tfplan artifact, and debug logs from TF_LOG=TRACE in CI. All three point to a black node: anyone who reads these can read the secret.](../images/security-devsecops-terraform-security/1796024746251-519269636.png)

*A secret passed through Terraform can land in three places, not one.*

| Where | What can leak | Control |
|---|---|---|
| State file | Passwords, access key secrets, private keys, connection strings | Encrypted remote backend, tight IAM, never in Git |
| Saved plan file | Full config and values, sensitive ones included | Treat tfplan as a secret, short artifact retention |
| Debug logs | API request and response bodies | Never leave TF_LOG on in CI |
| terraform output -json | Outputs marked sensitive, shown in plain text | Avoid outputting secrets at all |
| CI variables | Long lived cloud keys | OIDC with short lived credentials |

Here is how little it took in Nakul's case. Anyone with the state file can run one command.

```bash
terraform state pull | jq -r '.resources[] | select(.type=="aws_iam_access_key") | .instances[0].attributes.secret'
```

*`state pull` prints the raw state as JSON, and `jq` picks out the secret attribute.*

```plaintext
wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
```

This is the AWS documentation example key, but in a real state file it would be live. Creating access keys with Terraform is a design smell for exactly this reason.

---

## 3. Locking Down the State Backend

The state bucket deserves more care than almost any other bucket you own. Create it once, in its own small Terraform root, with these settings.

```hcl
resource "aws_kms_key" "tfstate" {
  description         = "Terraform state encryption"
  enable_key_rotation = true
}

resource "aws_s3_bucket" "tfstate" {
  bucket = "shipfast-tfstate-ap-south-1"
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.tfstate.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = [aws_s3_bucket.tfstate.arn, "${aws_s3_bucket.tfstate.arn}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}
```

*A customer managed KMS key, versioning to recover from a corrupted state, public access blocked and plain HTTP denied.*

- **Versioning:** a bad apply or a bad manual edit can be rolled back to an earlier state version.
- **Customer managed KMS key:** reading state now needs both S3 and KMS permissions, and CloudTrail logs every decrypt.
- **Locking:** set `use_lockfile = true` in the backend block (Terraform 1.10 and later) so two applies never write state at once.
- **One state per environment:** separate keys or buckets for dev and prod, so dev access never reveals prod secrets.

Then give each pipeline role access to only its own state key. This policy lets a role read the prod network state and manage its lock file, nothing else.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::shipfast-tfstate-ap-south-1"
    },
    {
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::shipfast-tfstate-ap-south-1/prod/network/terraform.tfstate"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::shipfast-tfstate-ap-south-1/prod/network/terraform.tfstate.tflock"
    },
    {
      "Effect": "Allow",
      "Action": ["kms:Decrypt", "kms:Encrypt", "kms:GenerateDataKey"],
      "Resource": "arn:aws:kms:ap-south-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    }
  ]
}
```

*State access for a plan role: read the state, write only the .tflock lock file.*

---

## 4. Ephemeral Values and Write Only Arguments

For years the only advice was "state contains secrets, so protect state". Newer Terraform versions let you keep some secrets out of state completely.

- **Ephemeral resources (Terraform 1.10):** fetch a value, such as a secret from Secrets Manager, for the duration of a run without saving it to plan or state.
- **Ephemeral variables (Terraform 1.10):** an input marked `ephemeral = true` is usable during the run but never persisted.
- **Write only arguments (Terraform 1.11):** provider arguments like `password_wo` accept an ephemeral value, send it to the API and never store it.

```hcl
ephemeral "aws_secretsmanager_secret_version" "db" {
  secret_id = "prod/orders/db-password"
}

resource "aws_db_instance" "orders" {
  identifier          = "orders-prod"
  engine              = "postgres"
  instance_class      = "db.t4g.medium"
  allocated_storage   = 50
  username            = "orders_admin"
  password_wo         = ephemeral.aws_secretsmanager_secret_version.db.secret_string
  password_wo_version = 1
  storage_encrypted   = true
  publicly_accessible = false
}
```

*The password is read at run time and sent to RDS, but it never appears in the plan or state.*

Because Terraform does not store the value, it cannot tell when the password changes. Bump `password_wo_version` to 2 when you rotate, and Terraform sends the new value. For RDS specifically, `manage_master_user_password = true` is often simpler still, since AWS generates and rotates the password itself.

> **Note**
> 
> sensitive = true and ephemeral are different. Sensitive only hides a value in CLI output; the value still sits in state. Ephemeral keeps it out of state entirely.

---

## 5. Provider and Module Supply Chain

Every `terraform init` downloads provider binaries and modules, and providers run with your cloud credentials. A tampered provider or a hijacked module is a direct path into production.

```hcl
terraform {
  required_version = ">= 1.11"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = "ap-south-1"
  allowed_account_ids = ["111122223333"]
  default_tags {
    tags = {
      ManagedBy = "terraform"
      Team      = "platform"
    }
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.0.1"
  name    = "shipfast-prod"
  cidr    = "10.40.0.0/16"
}
```

*Pinned provider range, an exact module version, and `allowed_account_ids` so this code refuses to run against the wrong AWS account.*

The `.terraform.lock.hcl` file records checksums of the exact provider builds you approved. Commit it, and record hashes for every platform your team and CI use.

```bash
terraform providers lock -platform=linux_amd64 -platform=darwin_arm64
```

Run in this lesson's example folder with Terraform 1.17, the output looked like this; your provider version will differ.

```plaintext
- Fetching hashicorp/aws 6.74.0 for linux_amd64...
- Retrieved hashicorp/aws 6.74.0 for linux_amd64 (signed by HashiCorp)
- Fetching hashicorp/aws 6.74.0 for darwin_arm64...
- Retrieved hashicorp/aws 6.74.0 for darwin_arm64 (signed by HashiCorp)
- Obtained hashicorp/aws checksums for linux_amd64; This was a new provider and the checksums for this platform are now tracked in the lock file
- Obtained hashicorp/aws checksums for darwin_arm64; This was a new provider and the checksums for this platform are now tracked in the lock file

Success! Terraform has updated the lock file.

Review the changes in .terraform.lock.hcl and then commit to your
version control system to retain the new checksums.
```

If a downloaded provider ever fails to match those checksums, `terraform init` stops with an error. For modules from Git, pin a full commit SHA with `?ref=` rather than a branch name, because a branch can change under you.

---

## 6. Least Privilege for Plan and Apply

Nakul's biggest lesson was that Terraform credentials are the most powerful credentials in the company. The fix is two roles and no stored keys.

![Pipeline in two rows. First row, left to right: pull request with a Terraform change, plan role via OIDC that is read only with state read, and plan posted for human review. That leads to the second row: merge to main after approval, the production environment with a required reviewer gate highlighted in yellow, and a black final node, apply role via OIDC only from this environment.](../images/security-devsecops-terraform-security/1796024746918-990252795.png)

*Anyone can open a pull request, but only an approved run in the production environment can change production.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:shipfast/infra-live:environment:production"
        }
      }
    }
  ]
}
```

*Trust policy of the terraform-apply role: only jobs in the production environment of this one repo can assume it.*

```yaml
name: terraform-apply

on:
  push:
    branches: [main]

permissions:
  contents: read
  id-token: write

jobs:
  apply:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/terraform-apply
          aws-region: ap-south-1
      - run: terraform init -input=false
      - run: terraform apply -input=false -auto-approve
```

*The `environment: production` line puts that value in the OIDC subject and pauses the job until a required reviewer approves.*

The plan role trusts the subject `repo:shipfast/infra-live:pull_request` and gets read only access plus the state policy from section 3. A malicious pull request can at most read, never change, production.

---

## 7. Nakul's Fix, Step by Step

1. **Contain:** deactivated the leaked key, terminated the GPU instances and raised a billing support case with AWS.
2. **Rotate:** treated every secret in every state file as leaked and rotated all of them, including two RDS passwords.
3. **Move state:** ran `terraform init -migrate-state` in each root to move state into the new KMS encrypted bucket, then purged the files from Git history.
4. **Remove long lived keys:** deleted the CI IAM user and switched to OIDC plan and apply roles.
5. **Keep secrets out of state:** moved database passwords to `password_wo` with ephemeral reads from Secrets Manager.
6. **Lock the supply chain:** committed lock files and pinned every module to an exact version or commit SHA.

Three months later a pen tester was given read access to the infra-live repo and asked to reach production. The report said there were no state files, no keys and no way to apply without a reviewer. The next AWS bill was back to normal.

> 💡 **What changed**
> 
> The Terraform resources barely changed. What changed was everything around them: where state lives, who can read it, what it contains, and which identity is allowed to apply. Treat Terraform as a privileged system, not just a tool.

---

## 8. Common Myths

**✅ Pros**

- Reality: a private repo is still copied to laptops, forks and CI caches, so state must never be in Git.
- Reality: sensitive = true hides values in output only; ephemeral and write only arguments keep them out of state.
- Reality: the lock file protects you from changed provider builds, so it belongs in version control.
- Reality: plan can run arbitrary provider and data source code, so plan credentials must be limited too.

**❌ Cons**

- Myth: state in a private repo is safe enough.
- Myth: marking a variable sensitive keeps it out of state.
- Myth: .terraform.lock.hcl is noise and can be gitignored.
- Myth: plan is read only, so any credentials are fine for it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Local state on laptops | Copies spread, and teammates overwrite each other | Remote backend with encryption and locking |
| Uploading tfplan as a long lived artifact | Anyone with CI access reads secrets in the plan | Short retention, restricted access, or no artifact |
| Leaving TF_LOG=TRACE in pipelines | API bodies with secrets land in build logs | Enable debug logs only locally and briefly |
| Module source on a Git branch | Upstream push silently changes prod | Pin an exact version or commit SHA |
| One admin role for plan and apply | Any pull request can change production | Separate read only plan role and gated apply role |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why is Terraform state sensitive? | Stores real attributes, including secrets, in plain JSON |
| How do you secure an S3 backend? | KMS encryption, versioning, public access block, TLS only, lockfile, per env keys |
| Sensitive vs ephemeral? | Sensitive hides output; ephemeral and write only never persist to state or plan |
| What does the lock file do? | Pins provider versions and checksums so init detects tampered builds |
| How should CI authenticate? | OIDC, separate plan and apply roles, apply gated by an environment approval |

#### A weak answer and a strong one

> We store state in S3 with encryption turned on, so Terraform is secure.

> State holds secrets in plain JSON, so it lives in a versioned, KMS encrypted S3 bucket with TLS only access and per environment keys. Where possible we keep secrets out of state with ephemeral resources and write only arguments like password_wo. We commit the lock file, pin modules, and CI uses OIDC with a read only plan role and an apply role only a production environment run can assume.

The strong answer covers state, secrets, supply chain and identity, which are the four places Terraform gets attacked.

---

## 11. Try This Today

About 30 minutes, free, and no cloud account needed for the first three steps.

- **See what state stores:** write a config with the `random_password` resource from the hashicorp/random provider, run `terraform apply` locally, then `grep result terraform.tfstate` and find the password in plain text.
- **Mark it sensitive:** add an output with `sensitive = true`, then run `terraform output -json` and notice the value is still printed.
- **Lock providers:** run `terraform providers lock -platform=linux_amd64 -platform=darwin_arm64` and read the hashes in `.terraform.lock.hcl`.
- **Bonus with a free tier account:** create the state bucket from section 3 and migrate your local state into it with `terraform init -migrate-state`.

---

## 12. Key Takeaways

- Terraform state, saved plans and debug logs can all hold secrets in plain text.
- Keep state in an encrypted, versioned, locked remote backend with access per environment, never in Git.
- Use ephemeral resources and write only arguments to keep secrets out of state altogether.
- Commit the lock file and pin providers and modules to protect the supply chain.
- Use OIDC with a read only plan role and an apply role gated by a production environment approval.
- Next up is **Security Groups**, which shows how to design the network rules Terraform creates so that only the traffic you intend can reach your servers.
