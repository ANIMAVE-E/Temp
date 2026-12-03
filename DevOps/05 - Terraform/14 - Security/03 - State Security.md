# State Security

*Terraform › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-security

Kartik was an SRE at an edtech company in Noida with about 20 lakh learners on its video platform. The Terraform state for every environment sat in one S3 bucket. The bucket was encrypted with the default S3 key, versioning was on, and Kartik considered the job done.

Then a contractor's laptop was left on a Delhi Metro train. It was never found. While checking what had been on it, Kartik discovered a folder of files named `prod-backup.tfstate`, made with `terraform state pull` during a debugging session three months earlier. That one file held the RDS master password, the Redis auth token, the private key of a TLS certificate and the webhook secret of the payment gateway. Over the weekend the team rotated 23 secrets in about six hours, and a mistake in the payment webhook rotation took checkout down for 12 minutes on Sunday night.

The security review that followed found two more problems. The state bucket was readable by 170 people through a broad S3 role, and the CI system had been keeping every `tfplan` file as a build artifact for 90 days. This lesson follows how Kartik treated state as the sensitive asset it is.

![Map of this topic. At the top is State Security. Below it are six parts: why state is sensitive, what sits inside. Encrypt with your key, using S3 and KMS. Control and audit, with IAM and CloudTrail. Locking and recovery, with versions you can restore. Hidden copies, plan files and laptops. And interview questions, what they really ask.](../images/terraform-state-security/1796031863964-538207529.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why the State File Needs Protecting

> 💡 **In one line**
> 
> State security means treating the Terraform state file like a production secret: encrypting it with a key you control, letting only the identities that need it read or write it, keeping old versions to recover from damage, auditing every access, and removing stray copies from laptops and CI systems.

Terraform records every attribute of every resource it manages so it can compare reality with your code. That includes values you would never put in a document.

| What sits in state | Example | Why it matters |
|---|---|---|
| Passwords and tokens | `aws_db_instance.password`, Redis auth tokens | Direct access to data stores |
| Private keys | `tls_private_key.private_key_pem` | Anyone can impersonate your service |
| Generated secrets | `random_password.result` | Stored in plain text, not hashed |
| Full infrastructure map | VPC IDs, subnets, IPs, security group rules | A ready made attack plan |
| Resource ownership | Which objects Terraform will change or destroy | Edits here change what the next apply does |

Marking values `sensitive` only hides them on screen. The state file still holds the real text, so the file itself must be protected.

---

## 2. Three Threats: Read, Write and Delete

It helps to think about state the way a security team would. There are three things an attacker or a careless teammate can do to it.

![Threats to the state file and their controls. At the top, in black, is the Terraform state file, every attribute in JSON. It branches into three threats in yellow: read, where secrets leak; write, where state is tampered with; and delete, where tracking is lost. Each has a control below it: KMS key and IAM for read, with few readers and every read logged. Locking and review for write, where only the CI apply job writes. Versioning for delete, so any old copy can be restored.](../images/terraform-state-security/1796031865514-820686395.png)

*Each threat has its own control. You need all three.*

- **Read:** anyone who can read the file gets every secret in it. This was Kartik's laptop problem and the 170 readers problem.
- **Write:** someone who can edit state can remove a resource from tracking or point it at a different ID, so the next apply destroys or recreates the wrong thing.
- **Delete:** losing state means Terraform no longer knows what it owns. Rebuilding it with imports can take days.

---

## 3. Encrypt State With a Key You Control

S3 encrypts every new object by default with an S3 managed key. That protects the disks, but anyone with `s3:GetObject` still reads plain text. With a **customer managed KMS key**, a reader also needs `kms:Decrypt` on that key, which gives you a second, separate permission to control.

```hcl
resource "aws_kms_key" "tfstate" {
  description             = "Encrypts Terraform state for LearnHub"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_s3_bucket" "tfstate" {
  bucket = "learnhub-tfstate-prod"

  lifecycle {
    prevent_destroy = true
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

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

*A small bootstrap config that creates the state bucket: KMS encryption with yearly key rotation, versioning, no public access, and protection from an accidental destroy.*

Each project then points its backend at that bucket and key:

```hcl
terraform {
  backend "s3" {
    bucket       = "learnhub-tfstate-prod"
    key          = "video-platform/prod/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:ap-south-1:111122223333:key/7f3c2a1e-9b4d-4c8e-a6f1-2d5e8b9c0a47"
    use_lockfile = true
  }
}
```

*`use_lockfile = true` uses S3 native locking, available since Terraform 1.10, so a DynamoDB table is no longer needed.*

Other platforms have the same building blocks under different names.

| Backend | Encryption at rest | Locking | Access control |
|---|---|---|---|
| AWS S3 | SSE-S3 by default, SSE-KMS with your key | `use_lockfile` lock object | IAM policies, bucket policy, KMS key policy |
| Azure Blob Storage | On by default, customer managed keys optional | Blob lease | Azure RBAC on the storage account or container |
| Google Cloud Storage | On by default, Cloud KMS keys optional | Built in lock file | IAM on the bucket |
| HCP Terraform | Encrypted by the service | Built in per workspace | Team permissions per workspace |

---

## 4. Control and Audit Who Touches State

Split state by environment and component, so each key in the bucket is a separate blast radius. Then give each role access to only its own keys. Here is the state policy for the prod apply role of the video platform:

```hcl
data "aws_iam_policy_document" "state_prod_apply" {
  statement {
    sid       = "ListOwnPrefix"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::learnhub-tfstate-prod"]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["video-platform/prod/*"]
    }
  }

  statement {
    sid       = "ReadWriteState"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["arn:aws:s3:::learnhub-tfstate-prod/video-platform/prod/terraform.tfstate"]
  }

  statement {
    sid       = "LockFile"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::learnhub-tfstate-prod/video-platform/prod/terraform.tfstate.tflock"]
  }

  statement {
    sid       = "UseStateKey"
    actions   = ["kms:Decrypt", "kms:Encrypt", "kms:GenerateDataKey"]
    resources = ["arn:aws:kms:ap-south-1:111122223333:key/7f3c2a1e-9b4d-4c8e-a6f1-2d5e8b9c0a47"]
  }
}
```

*One state key, its lock file, and the KMS key. The role cannot touch other projects or environments, and it cannot delete the state object itself.*

Reads should also leave a trail. S3 object reads are **data events**, which CloudTrail does not record unless you ask for them:

```hcl
resource "aws_cloudtrail" "tfstate_access" {
  name           = "tfstate-access"
  s3_bucket_name = "learnhub-audit-logs"

  advanced_event_selector {
    name = "Reads and writes of Terraform state"

    field_selector {
      field  = "eventCategory"
      equals = ["Data"]
    }

    field_selector {
      field  = "resources.type"
      equals = ["AWS::S3::Object"]
    }

    field_selector {
      field       = "resources.ARN"
      starts_with = ["arn:aws:s3:::learnhub-tfstate-prod/"]
    }
  }
}
```

*Records every GetObject and PutObject on the state bucket, including who made the call and from which IP.*

![A safe read of state, in two rows. First row: the CI apply job assumes its role, makes an S3 GetObject call for the prod state key only, then KMS Decrypt runs, highlighted in yellow, and the key policy is checked. Second row: a CloudTrail data event records who, when and from where, an alarm fires on any other reader, and the final outcome in black is that state is read safely and on record.](../images/terraform-state-security/1796031868609-663077109.png)

*Two separate permissions and one audit trail stand between a reader and the secrets.*

---

## 5. Locking and Recovering From Damage

Locking stops two applies from writing state at the same time and corrupting it. With `use_lockfile`, Terraform creates a `.tflock` object next to the state and removes it when done. Do not reach for `terraform force-unlock` unless you are sure the other run is dead.

Versioning is your undo button. If state is corrupted or a bad `terraform state rm` runs, list the recent versions:

```bash
aws s3api list-object-versions \
  --bucket learnhub-tfstate-prod \
  --prefix video-platform/prod/terraform.tfstate \
  --max-items 3 \
  --query 'Versions[].[VersionId,LastModified,Size]' \
  --output table
```

For a state of this size the output looks like this; IDs and sizes will differ:

```plaintext
--------------------------------------------------------------------------------
|                              ListObjectVersions                              |
+------------------------------------+-----------------------------+-----------+
|  Hk2nB7xQe0Lw9vR3tYp1sMzA5cD8fGjU  |  2026-11-28T10:42:17+00:00  |  1834211  |
|  p9TzW4mKc1XoE6bNq3RyL8aH2uVfJ0sD  |  2026-11-28T09:15:03+00:00  |  1831907  |
|  Yc5LrA0qN8eS2kVw7tBm4XhG1zPdJ6uF  |  2026-11-27T17:58:44+00:00  |  1829544  |
+------------------------------------+-----------------------------+-----------+
```

Sizes are in bytes, about 1.8 MB each. Download a known good version with `aws s3api get-object` and the `--version-id` flag, check it with `terraform show`, and only then upload it back with `terraform state push`, while no one else is running applies. Add a lifecycle rule that expires noncurrent versions after 90 days, so old secrets do not live forever.

---

## 6. Hidden Copies: Plan Files, CI Artifacts and Laptops

Securing the bucket is not enough if copies of state leak out by other routes. A saved plan file contains a snapshot of the prior state and the planned values, including sensitive ones:

```bash
terraform plan -out=tfplan
terraform show -json tfplan | jq -r '.planned_values.root_module.resources[] | select(.type == "aws_db_instance") | .values.password'
```

*JSON output from `terraform show` includes sensitive values in plain text.*

```plaintext
Vq9!xT2mL8#rB4pZ
```

So never keep plan files as long lived CI artifacts. Pass them between the plan and apply steps of one pipeline run, then delete them. Laptops are the other leak. To find stray copies on a Mac or Linux machine:

```bash
find "$HOME" -type f \( -name '*.tfstate' -o -name '*.tfstate.backup' -o -name 'tfplan' \) 2>/dev/null
```

```plaintext
/Users/kartik/work/video-infra/prod-backup.tfstate
/Users/kartik/work/video-infra/.terraform/terraform.tfstate
/Users/kartik/scratch/old-vpc/terraform.tfstate.backup
```

> **Note**
> 
> The file `.terraform/terraform.tfstate` inside a working directory holds backend settings, not your infrastructure state. It is usually harmless, but it can include backend credentials if someone typed them into the backend block.

---

## 7. Kartik's Rollout

1. **Rotate first:** every secret found in the lost state file was rotated before anything else.
2. **Create a KMS key** for state and switch the bucket's default encryption to it. New writes use it at once, and Kartik copied each existing state object onto itself with `aws s3 cp` and `--sse aws:kms` so old objects moved to the new key too.
3. **Split access:** 170 readers became 14 roles, one plan and one apply role per project, each limited to its own state keys.
4. **Turn on CloudTrail data events** for the bucket and alarm when anything other than a pipeline role reads prod state.
5. **Stop keeping plan files:** CI now deletes `tfplan` at the end of each run, and old artifacts were purged.
6. **Ban local copies:** engineers lost `s3:GetObject` on prod state, so `terraform state pull` on prod only works from the pipeline.

> 💡 **What changed**
> 
> Four months later another laptop went missing, this time in a cab in Bengaluru. Kartik ran the same search on the backup of that laptop: no state files, no plan files, and the engineer's role had never been able to read prod state. Nothing needed rotating.

---

## 8. Common Myths

**✅ Pros**

- Reality: default S3 encryption protects disks, not readers; anyone with GetObject sees plain text.
- Reality: `sensitive = true` changes what is printed, not what is stored.
- Reality: plan files and local backups are full copies of secrets and need the same care.
- Reality: versioning protects against deletes and bad edits, but only if old versions are kept long enough to notice.

**❌ Cons**

- Myth: the bucket is encrypted, so state is safe.
- Myth: values marked sensitive are not saved in state.
- Myth: only the backend bucket needs protecting.
- Myth: versioning alone is a security control.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing `terraform.tfstate` to Git | Every clone and fork has your secrets | Use a remote backend and ignore `*.tfstate*` |
| One state for all environments | A dev role can read prod secrets | Separate state keys per environment and component |
| Broad `s3:*` on the state bucket | Anyone can delete or overwrite state | Grant Get and Put on exact keys only |
| Keeping `tfplan` as a CI artifact | Secrets sit in artifact storage for months | Use it within one run, then delete it |
| Running `force-unlock` by habit | Two applies write at once and corrupt state | Confirm the other run is dead first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why is Terraform state sensitive? | Plain text secrets, full infra map, and control over what the next apply does |
| How do you encrypt state on AWS? | S3 backend with a customer managed KMS key, `encrypt` and `kms_key_id` |
| Who should be able to read prod state? | Only the pipeline roles for that project, enforced by IAM and the key policy |
| How do you recover corrupted state? | S3 versioning, inspect an old version, push it back with no applies running |
| Where else can state leak? | Plan files, CI artifacts, `state pull` backups on laptops, logs |

#### A weak answer and a strong one

> We keep state in an encrypted S3 bucket with locking, so it is secure.

> State holds secrets in plain text, so we treat it as one. Each project and environment has its own key in an S3 bucket encrypted with a customer managed KMS key, with versioning and S3 native locking. Only that project's pipeline roles can read or write it, CloudTrail data events alarm on any other reader, and CI deletes plan files after each run because they contain the same secrets.

The strong answer covers read, write and delete, and it remembers the copies outside the bucket, which is where real leaks often happen.

---

## 11. Try This Today

This takes about 20 minutes on your laptop with no cloud account.

- **Step one:** create a config with `resource "random_password" "db"` and a `tls_private_key`, then run `terraform apply`.
- **Step two:** open `terraform.tfstate` and find both secrets in plain text.
- **Step three:** run `terraform plan -out=tfplan` after changing the password length, then use `terraform show -json tfplan | jq` to find the values in the plan file too.
- **Step four:** run the `find` command from section 6 on your own machine and delete any old state or plan files you no longer need.

---

## 12. Key Takeaways

- State holds secrets, private keys and a full map of your infrastructure in plain text, so treat it as a secret.
- Use a customer managed KMS key so reading state needs both S3 and KMS permissions.
- Give each role access to only its own state keys, and log every read with CloudTrail data events.
- Locking prevents corruption and versioning lets you recover; keep both on.
- Plan files, CI artifacts and local backups are copies of state and leak just as badly.
- Next up is **Remote Backend Security**, which goes deeper into hardening the backend itself with bucket policies, TLS and cross account setups.
