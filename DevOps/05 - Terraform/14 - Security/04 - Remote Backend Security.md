# Remote Backend Security

*Terraform › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-backend-security

Charvi was the only platform engineer at an edtech company in Pune whose app served about 3.5 lakh students. All of production lived in Terraform: VPCs, load balancers, an RDS database and 212 resources in the network stack alone. The state files sat in an S3 bucket called `learnhub-shared-prod`, under a `terraform/` folder, right next to two years of load balancer logs.

One Monday morning a developer opened a pull request to add a subnet, and the plan said *Plan: 212 to add*. Terraform wanted to build the entire network again. The night before, a small Lambda function that deleted objects older than 30 days to save storage cost had run across the whole bucket. The network state had not changed in 41 days, so it was deleted with the old logs. Versioning was off. Charvi spent nine hours importing resources one by one while every deploy stayed frozen.

The security review that followed was worse. Around 140 IAM users and roles had `s3:GetObject` on that bucket because of a broad logs policy, and the state held the RDS master password in plain text. Nothing had leaked yet, but only by luck. This lesson is how Charvi rebuilt the backend so the state was hard to read, hard to destroy and easy to restore.

![Map of this topic. At the top is Remote Backend Security. Below it are six parts: why state is a target, secrets and blast radius. A hardened bucket, versioning, KMS and no public access. The bucket policy, TLS only and named roles. The backend block, KMS key, lock file and role. Audit and recover, s3api commands and delete markers. And interview questions, what they really ask.](../images/terraform-remote-backend-security/1796031201400-488710164.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Remote Backend Security Means

> 💡 **In one line**
> 
> Remote backend security is the set of controls on the storage that holds your Terraform state, so that only the right identities can read or change it, every copy is encrypted, and any bad write or delete can be undone.

A remote backend fixes the problem of state living on one laptop. It does not automatically make that state safe. The backend is just a bucket, a storage account or a service, and it inherits whatever permissions, encryption and retention you give it.

In practice the job has three parts: **confidentiality** (who can read the state), **integrity** (who can write or delete it) and **recoverability** (how you get yesterday's copy back). Charvi's old bucket failed all three.

> Treat the state bucket like a database of secrets that also controls your whole infrastructure, because that is what it is.

---

## 2. Why State Is Such a Valuable Target

State is not a harmless cache. It is a full inventory of your infrastructure plus many of its secrets.

| Threat | What happens | Control that stops it |
|---|---|---|
| Over broad read access | Anyone with s3:GetObject reads database passwords and keys | Bucket policy that allows only named Terraform roles |
| Accidental delete | Next plan wants to recreate everything | Versioning plus a deny on DeleteObjectVersion |
| Corrupt or bad write | A wrong apply leaves state out of sync | Versioning, then restore an older version |
| Public bucket | State is downloadable from the internet | Block Public Access on all four settings |
| Stolen long lived keys | Attacker uses them for months | Assume role with short lived credentials and OIDC in CI |
| No audit trail | You cannot tell who read the state | CloudTrail data events on the bucket |

Notice that most of these are not fancy attacks. They are everyday mistakes, like a logs policy that is a bit too wide or a cleanup job that is a bit too eager.

---

## 3. Building a Hardened State Bucket

Charvi created a new, dedicated bucket that holds only Terraform state. This bootstrap code lives in its own small Terraform project with local state that is committed to nobody and backed up separately, because the bucket cannot store its own state before it exists.

```hcl
resource "aws_kms_key" "state" {
  description             = "Encrypts Terraform state for LearnHub"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_s3_bucket" "state" {
  bucket = "learnhub-tfstate-prod-ap-south-1"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.state.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    id     = "keep-old-state-90-days"
    status = "Enabled"
    filter {}
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}
```

*The bootstrap project for the state bucket, written for AWS provider 6.x. It passes terraform validate.*

- **aws_kms_key:** a customer managed key with yearly rotation. Access to state now needs permission on the key as well as the bucket, which is a second lock on the same door.
- **prevent_destroy:** makes Terraform refuse any plan that would delete the bucket.
- **Versioning:** every write keeps the previous copy, and a delete only adds a delete marker. This alone would have saved Charvi nine hours.
- **bucket_key_enabled:** reduces the number of KMS requests, which keeps the KMS bill small.
- **Public access block:** all four settings on. New buckets already default to this, but writing it in code means any drift shows up in a plan.
- **BucketOwnerEnforced:** turns ACLs off completely, so access is decided only by policies.
- **Lifecycle rule:** old versions are kept for 90 days, then expire. The current state is never touched by it, unlike the old Lambda.

---

## 4. The Bucket Policy: TLS Only and Named Roles

IAM policies decide what an identity may do. A bucket policy decides who may touch this bucket at all, and an explicit deny there beats any allow anywhere else in the account. That is how Charvi closed the 140 principal hole without auditing every policy in the account.

```hcl
locals {
  terraform_roles = [
    "arn:aws:iam::111122223333:role/tf-plan",
    "arn:aws:iam::111122223333:role/tf-apply",
    "arn:aws:iam::111122223333:role/tf-breakglass",
  ]
}

data "aws_iam_policy_document" "state" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.state.arn, "${aws_s3_bucket.state.arn}/*"]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }

  statement {
    sid       = "OnlyTerraformRolesTouchState"
    effect    = "Deny"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.state.arn}/*"]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = local.terraform_roles
    }
  }

  statement {
    sid       = "OnlyBreakGlassDeletesVersions"
    effect    = "Deny"
    actions   = ["s3:DeleteObjectVersion", "s3:PutBucketVersioning", "s3:DeleteBucketPolicy"]
    resources = [aws_s3_bucket.state.arn, "${aws_s3_bucket.state.arn}/*"]
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::111122223333:role/tf-breakglass"]
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.state.json
}
```

*Three deny statements: no plain HTTP, no object access outside the Terraform roles, and only the break glass role can delete versions or switch versioning off.*

The `aws:PrincipalArn` condition matches the role itself, so it works for every session of that role. The break glass role is used only during incidents, needs MFA to assume and raises an alert when used. Without it, a wrong policy could lock even administrators out of their own state.

![How one state read is checked, in two rows. First row: terraform plan runs in CI, then it assumes the tf-plan role and gets short lived credentials, then the bucket policy checks that the request uses TLS and comes from an allowed role, highlighted in yellow. Second row: the KMS check confirms the role may decrypt with the state key, highlighted in yellow, and finally the state is read and CloudTrail logs it, shown in black.](../images/terraform-remote-backend-security/1796031203163-95539158.png)

*A read must pass the role, the bucket policy and the KMS key policy. Failing any one of them returns Access Denied.*

---

## 5. Pointing Terraform at It: The Backend Block

Now each project uses the new bucket. Since Terraform 1.11 the S3 backend can lock state with a small lock object in the same bucket, so a DynamoDB table is no longer needed and the `dynamodb_table` argument is deprecated.

```hcl
terraform {
  required_version = ">= 1.11"

  backend "s3" {
    bucket       = "learnhub-tfstate-prod-ap-south-1"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    kms_key_id   = "arn:aws:kms:ap-south-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    use_lockfile = true

    assume_role {
      role_arn     = "arn:aws:iam::111122223333:role/tf-apply"
      session_name = "terraform-network"
    }
  }
}
```

*encrypt and kms_key_id make Terraform write state with the customer managed key. use_lockfile creates terraform.tfstate.tflock next to the state during each operation.*

The `assume_role` block means no long lived access keys sit on laptops or in CI secrets. In GitHub Actions or GitLab CI, the job first gets credentials through OIDC and then Terraform assumes the role. Many teams also keep the bucket name and role out of the code with partial configuration, running `terraform init -backend-config=prod.s3.tfbackend` per environment.

#### The role that runs plan

The plan role needs much less than people think. It reads one state key, manages its lock file and uses the KMS key.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListOwnPrefix",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::learnhub-tfstate-prod-ap-south-1",
      "Condition": { "StringLike": { "s3:prefix": ["prod/network/*"] } }
    },
    {
      "Sid": "ReadState",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::learnhub-tfstate-prod-ap-south-1/prod/network/terraform.tfstate"
    },
    {
      "Sid": "ManageLockFile",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::learnhub-tfstate-prod-ap-south-1/prod/network/terraform.tfstate.tflock"
    },
    {
      "Sid": "UseStateKey",
      "Effect": "Allow",
      "Action": ["kms:Decrypt", "kms:GenerateDataKey"],
      "Resource": "arn:aws:kms:ap-south-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    }
  ]
}
```

*The tf-plan role cannot write the state itself. The tf-apply role adds s3:PutObject on the state key.*

> **Note**
> 
> Plan also takes a lock by default, so a plan role without PutObject and DeleteObject on the .tflock key fails with Access Denied while acquiring the lock. Running plan with -lock=false to dodge that is a bad habit; grant the lock file permissions instead.

---

## 6. Auditing a Backend and Recovering From a Delete

Before trusting any existing backend, Charvi now runs three read only checks. The output below is from the new LearnHub bucket in ap-south-1; your key ID will differ.

```bash
BUCKET=learnhub-tfstate-prod-ap-south-1
aws s3api get-public-access-block --bucket "$BUCKET"
aws s3api get-bucket-versioning --bucket "$BUCKET"
aws s3api get-bucket-encryption --bucket "$BUCKET" \
  --query 'ServerSideEncryptionConfiguration.Rules[0]'
```

```plaintext
{
    "PublicAccessBlockConfiguration": {
        "BlockPublicAcls": true,
        "IgnorePublicAcls": true,
        "BlockPublicPolicy": true,
        "RestrictPublicBuckets": true
    }
}
{
    "Status": "Enabled"
}
{
    "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "aws:kms",
        "KMSMasterKeyID": "arn:aws:kms:ap-south-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    },
    "BucketKeyEnabled": true
}
```

If versioning shows nothing at all, it was never enabled. That empty output is exactly what Charvi would have seen on the old bucket.

#### The recovery drill

A month after the migration, Charvi ran a planned drill in staging: delete the network state on purpose and bring it back. With versioning on, a normal delete only places a delete marker on top of the real object.

![Recovery flow from top to bottom: the state object is deleted by a cleanup script. Versioning adds only a delete marker, highlighted in yellow. Find the marker with list-object-versions. Remove the marker using the break glass role. Finally terraform plan reports No changes, shown in black.](../images/terraform-remote-backend-security/1796031207445-22645160.png)

*With versioning on, a delete is a reversible event instead of a disaster.*

```bash
BUCKET=learnhub-tfstate-prod-ap-south-1
KEY=prod/network/terraform.tfstate
aws s3api list-object-versions --bucket "$BUCKET" --prefix "$KEY" \
  --query 'DeleteMarkers[?IsLatest].[VersionId,LastModified]' --output text
MARKER=$(aws s3api list-object-versions --bucket "$BUCKET" --prefix "$KEY" \
  --query 'DeleteMarkers[?IsLatest].VersionId' --output text)
aws s3api delete-object --bucket "$BUCKET" --key "$KEY" --version-id "$MARKER"
terraform plan -lock-timeout=60s
```

*Run with the break glass role, because removing a delete marker needs s3:DeleteObjectVersion.*

```plaintext
Wd8Yq2lJx.Ttk0bR6m9pZ3VvHn1cE4sA	2026-11-24T03:15:42+00:00
{
    "DeleteMarker": true,
    "VersionId": "Wd8Yq2lJx.Ttk0bR6m9pZ3VvHn1cE4sA"
}
...
No changes. Your infrastructure matches the configuration.
```

The whole drill took under four minutes. If the problem is a bad write rather than a delete, the same idea applies: list the versions, pick the last good `VersionId` and copy it back over the current key.

> 💡 **Why the drill matters**
> 
> A backup you have never restored is a hope, not a backup. Charvi now runs this drill every quarter in staging, so the steps and permissions are known before a real incident at 2 AM.

---

## 7. Backend Security Across Clouds

The same three goals apply on every platform. Only the switch names change.

| Control | AWS S3 | Azure Blob Storage | Google Cloud Storage |
|---|---|---|---|
| Encryption at rest | SSE-KMS with a customer managed key | On by default, customer managed keys optional | On by default, kms_encryption_key in the gcs backend |
| Block public access | S3 Block Public Access | Disable anonymous blob access | public_access_prevention enforced |
| Identity based auth | assume_role, OIDC in CI | use_azuread_auth = true, shared keys disabled | Service account with IAM on the bucket |
| Recover old state | Object versioning | Blob versioning and soft delete | Object versioning |
| Locking | use_lockfile = true | Blob lease, built in | Lock file, built in |
| Audit reads | CloudTrail data events | Storage diagnostic logs | Cloud Audit Logs data access |

HCP Terraform takes most of this off your plate: state is stored and encrypted by the service, access follows workspace permissions, and older state versions are kept in the workspace history. You still decide who gets access.

---

## 8. Common Myths

**✅ Pros**

- Reality: encryption at rest protects the disk, not the data from anyone who has read permission.
- Reality: sensitive = true only hides values in CLI output; state still stores them in plain text.
- Reality: a private bucket can still be readable by hundreds of identities inside the account.
- Reality: without versioning, one delete or bad write can cost hours of imports.

**❌ Cons**

- Myth: the bucket is encrypted, so the state is safe.
- Myth: marking variables sensitive keeps secrets out of state.
- Myth: if the bucket is not public, nobody else can read it.
- Myth: remote state is already a backup.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sharing a bucket with logs or app data | Unrelated policies and cleanup jobs reach the state | A dedicated bucket used only for state |
| Leaving versioning off | A delete or bad apply cannot be undone | Enable versioning from day one |
| Only checking IAM policies | Some other wide policy still grants read | A bucket policy deny for everyone except named roles |
| Access keys in CI secrets | Keys leak and stay valid for months | OIDC plus assume_role with short lived credentials |
| Giving the plan role full bucket access | Every pull request job can overwrite state | Read state, manage only the .tflock key |
| No break glass path | A bad policy locks everyone out | One MFA protected role with alerts on use |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you secure an S3 backend? | Dedicated bucket, SSE-KMS, versioning, public access block, bucket policy, assume_role, audit logs |
| Why is state sensitive? | Plain text secrets and a full inventory; sensitive = true only hides output |
| How does S3 locking work now? | use_lockfile writes a .tflock object; DynamoDB locking is deprecated |
| Someone deleted the state. What now? | Freeze applies, find the delete marker, remove it with a privileged role, run plan |
| Who should read prod state? | Only the CI roles and a break glass role, not every developer |

#### A weak answer and a strong one

> I store the state in S3 with encryption turned on, so it is secure.

> I keep state in a dedicated S3 bucket with versioning, SSE-KMS using a customer managed key and Block Public Access. A bucket policy denies plain HTTP and denies object access to anyone except the plan, apply and break glass roles. CI reaches it through OIDC and assume_role, locking uses use_lockfile, and CloudTrail data events log every read. When a cleanup job once removed a state file, versioning let us remove the delete marker and plan showed no changes.

The strong answer covers read, write and recovery, names the real settings and ends with a real recovery, which is exactly the follow up an interviewer wants to dig into.

---

## 11. Try This Today

Harden a practice state bucket in about 30 minutes. Small objects and a few requests cost almost nothing, and the AWS managed key `aws/s3` has no monthly key fee.

1. Create a bucket with versioning on and all four Block Public Access settings, using Terraform with local state.
2. Set default encryption to `aws:kms` with the AWS managed key and add the DenyInsecureTransport statement as a bucket policy.
3. Point a tiny project (one `terraform_data` resource is enough) at the bucket with `use_lockfile = true` and run `terraform apply`.
4. Run the three audit commands from section 6 and compare your output.
5. Delete the state object with `aws s3 rm`, then restore it by removing the delete marker and confirm `terraform plan` shows no changes.
6. Destroy the practice resources and empty the bucket, including old versions, when you are done.

---

## 12. Key Takeaways

- State holds secrets and controls your infrastructure, so the backend needs real access control, not just encryption.
- Use a dedicated bucket with versioning, SSE-KMS, Block Public Access and ACLs disabled.
- A bucket policy deny that allows only named Terraform roles closes holes no IAM audit will find.
- Use assume_role with short lived credentials and `use_lockfile = true` for locking.
- Practise recovery: with versioning, a deleted state file is a four minute fix instead of a nine hour one.
- Next up is **Least Privilege**, which shows how to scope the roles that run Terraform so a mistake or a leaked credential can only reach what it really needs.
