# S3 Backend

*Terraform › Backend*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-s3-backend

Aadhya was a DevOps engineer at a quick commerce grocery startup in Noida, three days before its biggest Diwali sale. The checkout platform's AWS setup, VPC, load balancers, 14 Auto Scaling groups and an Aurora cluster, was managed by Terraform with state in an S3 bucket. Someone had created that bucket by hand two years earlier with default settings. Nobody had thought about it since.

At 11:40 PM a teammate fixing a broken target group got an error about state serials and decided to push a local copy of the state with `terraform state push -force`. That copy was three weeks old. It replaced the live state in the bucket and quietly dropped 23 resources, including the new Auto Scaling groups added for the sale. The next `terraform plan` wanted to create all 23 again. Because bucket versioning was off, the good state was simply gone.

Aadhya and the teammate wrote `import` blocks until 5:30 AM, while the sale load test was scheduled for 9 AM. Afterwards Aadhya rebuilt the S3 backend properly. This lesson follows that rebuild from the bucket to the backend block, IAM, locking and recovery.

![Map of this topic. At the top is S3 Backend. Below it are six parts in two rows inside a dashed box. Top row: the state bucket, versioned, encrypted and private, in yellow. The backend block, bucket, key and region. Keys and IAM, paths, workspaces and access. Bottom row: locking with use_lockfile and the .tflock object, in yellow. Recovering state from old object versions. And interview questions, what they really ask, in grey.](../images/terraform-s3-backend/1796030813278-809334169.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the S3 Backend Actually Is

> 💡 **In one line**
> 
> The S3 backend is a Terraform remote backend that stores state as an object in an Amazon S3 bucket, at a path you choose with `key`, and on Terraform 1.11 and later can lock that state with a small `.tflock` object in the same bucket.

For teams on AWS, S3 is the most common place for Terraform state. It is durable, cheap, encrypted by default and controlled with the same IAM roles the team already uses. A state file of a few hundred kilobytes costs a fraction of a rupee a month to store.

The S3 backend needs only three settings to work: `bucket`, `key` and `region`. Everything else is about doing it safely: encryption, locking, access control and a way back when state is damaged.

> The bucket is not just storage. It is the single place Terraform remembers your whole AWS account, so build it like production.

---

## 2. Creating the State Bucket the Right Way

The state bucket must exist before any project can use it, and it should not be managed by the same project that stores state in it. Otherwise one `terraform destroy` tries to delete its own memory. Aadhya created a small separate bootstrap project with local state, used only for this bucket.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_s3_bucket" "state" {
  bucket = "kirana-cart-tfstate-prod"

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
      sse_algorithm = "aws:kms"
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

resource "aws_s3_bucket_lifecycle_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    id     = "expire-old-state-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = [aws_s3_bucket.state.arn, "${aws_s3_bucket.state.arn}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
}
```

*Bootstrap project for the state bucket. Apply it once and keep its own small state somewhere safe.*

| Resource | What it protects against |
|---|---|
| prevent_destroy | A plan that would delete the bucket fails instead |
| Versioning | Bad writes like Aadhya's force push; every write keeps the old copy |
| SSE with aws:kms | Plain text secrets at rest; uses the AWS managed aws/s3 key here |
| Public access block | Someone making the bucket or an object public by mistake |
| Lifecycle rule | Old versions piling up forever; keeps 90 days of history |
| Bucket policy | Requests over plain HTTP are denied |

> **Note**
> 
> S3 bucket names are global across all AWS accounts, so pick a name with your company and environment in it. New buckets already block public access and encrypt objects by default, but writing it in code keeps the intent visible and stops drift.

---

## 3. Writing the Backend Block

With the bucket ready, every project points at it with a backend block like this one, which Aadhya used for the checkout network stack.

```hcl
terraform {
  required_version = ">= 1.11"

  backend "s3" {
    bucket       = "kirana-cart-tfstate-prod"
    key          = "checkout/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

- **bucket:** the state bucket created above.
- **key:** the object path of this state. One key per project and environment.
- **region:** the bucket's region. It does not need to match the region of your resources.
- **encrypt:** asks S3 to encrypt the state object server side.
- **use_lockfile:** turns on S3 native locking with a `.tflock` object. It needs Terraform 1.11 or later, which is why `required_version` is set.

```bash
terraform init
```

```plaintext
Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
```

If the project already had state elsewhere, use `terraform init -migrate-state` as in the previous topic. If init fails with an access denied error, the bucket and region are usually fine and the IAM permissions in section 5 are missing.

---

## 4. How Keys and Workspaces Map to Objects

One bucket can hold state for many projects. The `key` decides where each state object sits. If you use Terraform workspaces, every workspace other than `default` is stored under the prefix `env:/`, which you can change with `workspace_key_prefix`.

![Layout of the state bucket. At the top, in black, the bucket kirana-cart-tfstate-prod, one bucket with versioning on. Below it three objects in one row: checkout/network/terraform.tfstate for the default workspace, in yellow. env:/staging/checkout/network/terraform.tfstate for the staging workspace. And the .tflock object, which exists only during a run. Below the default state object, in grey, older versions kept 90 days for rollback.](../images/terraform-s3-backend/1796030816119-580330111.png)

*Keys work like folder paths, and versioning keeps every older copy behind the current one.*

Listing the bucket during a running apply shows all three. This output is from the AWS CLI v2; your dates and sizes will differ.

```bash
aws s3 ls s3://kirana-cart-tfstate-prod --recursive
```

```plaintext
2026-11-26 21:14:08      48213 checkout/network/terraform.tfstate
2026-11-26 21:16:42        231 checkout/network/terraform.tfstate.tflock
2026-11-25 18:02:51      12877 env:/staging/checkout/network/terraform.tfstate
```

| Key pattern | Good for | Watch out for |
|---|---|---|
| team/stack/terraform.tfstate | Clear ownership per stack | Copy pasted blocks keeping the old key |
| One bucket per account | Simple IAM boundary per environment | A bootstrap project per account |
| Workspaces with env:/ prefix | Same code, many short lived copies | IAM must allow the env:/ paths too |

---

## 5. Credentials and IAM Permissions

Never write access keys in the backend block. They end up in Git and in `.terraform/terraform.tfstate`. The backend uses the normal AWS credential chain: environment variables, an AWS CLI profile such as one set up with `aws sso login`, or an instance or CI role. To reach a bucket in another account, give the backend a role to assume.

```hcl
terraform {
  backend "s3" {
    bucket       = "kirana-cart-tfstate-prod"
    key          = "checkout/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true

    assume_role = {
      role_arn     = "arn:aws:iam::123456789012:role/terraform-state-access"
      session_name = "terraform-backend"
    }
  }
}
```

The identity running Terraform needs only a small set of S3 actions. This policy covers one stack, including its lock file.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListStateBucket",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::kirana-cart-tfstate-prod"
    },
    {
      "Sid": "ReadWriteState",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::kirana-cart-tfstate-prod/checkout/network/terraform.tfstate"
    },
    {
      "Sid": "ManageLockFile",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::kirana-cart-tfstate-prod/checkout/network/terraform.tfstate.tflock"
    }
  ]
}
```

*No s3:DeleteObject on the state itself. Normal plan and apply runs never delete the state object, so leave it off unless you also delete workspaces.*

If the bucket uses a customer managed KMS key instead of the AWS managed one, also allow `kms:Encrypt`, `kms:Decrypt` and `kms:GenerateDataKey` on that key. In CI, let GitHub Actions or GitLab assume an IAM role through OIDC so no long lived keys exist at all.

---

## 6. Locking With use_lockfile

Without locking, two applies against the same key can both read the same state and both write, and the second write wins. With `use_lockfile = true`, Terraform first creates `terraform.tfstate.tflock` using an S3 conditional write that fails if the object already exists. Only one run can succeed, and it deletes the lock when done.

![Flow of one apply on the S3 backend in two rows. Top row from left to right: terraform apply from a laptop or CI runner, then create key.tflock with a conditional PutObject, highlighted in yellow, then GetObject to read the state from the bucket and key. Bottom row: call AWS APIs to create, update or delete, then PutObject the new state, which becomes a new version, highlighted in yellow, then delete key.tflock so the next run may start, shown in black.](../images/terraform-s3-backend/1796030814915-544125211.png)

*The lock object is created first and deleted last. Every state write adds a new version.*

Before Terraform 1.11 the standard way to lock S3 state was a DynamoDB table set with `dynamodb_table`. That argument is now deprecated in favour of the lock file, but many existing setups still use it, and you can run both during a move. The next topic covers that in depth.

> **Note**
> 
> With versioning on, each deleted lock file leaves a delete marker and an old version behind. That is harmless, and the lifecycle rule from section 2 cleans the old versions up.

---

## 7. Recovering From a Bad State Write

This is what versioning buys you. List the versions of one state object, newest first. The output below is from the AWS CLI v2 with text output; your IDs will differ.

```bash
aws s3api list-object-versions \
  --bucket kirana-cart-tfstate-prod \
  --prefix checkout/network/terraform.tfstate \
  --query "Versions[?Key=='checkout/network/terraform.tfstate'].[VersionId,LastModified,Size,IsLatest]" \
  --output text
```

```plaintext
c9Tq3Lx8Vb1nRw6Ze0Yk4Hs7Pd2Mf5Ja	2026-11-27T17:22:51+00:00	3811	True
Qm4vT0c8lYb2rWZ1pXo9sE7nK3dH5aUf	2026-11-27T16:05:13+00:00	48390	False
h2Ws9Kd4Np7Xe1Ru5Gt8Ba3Lc6Vy0Zm	2026-11-26T15:44:08+00:00	48213	False
```

The latest version is suddenly 3,811 bytes after being around 48 KB. That is the damaged one. Copy the last good version back on top so it becomes the latest again.

```bash
aws s3api copy-object \
  --bucket kirana-cart-tfstate-prod \
  --key checkout/network/terraform.tfstate \
  --copy-source "kirana-cart-tfstate-prod/checkout/network/terraform.tfstate?versionId=Qm4vT0c8lYb2rWZ1pXo9sE7nK3dH5aUf"
terraform plan -lock-timeout=60s
```

*Make sure nobody is running Terraform on this stack before you restore.*

```plaintext
No changes. Your infrastructure matches the configuration.
```

---

## 8. Aadhya's Backend, Done Properly

After the sale, Aadhya spent two days on the rebuild.

1. **Bootstrap:** created a new versioned, encrypted bucket from the separate bootstrap project.
2. **Migrate:** changed each backend block to the new bucket and ran `terraform init -migrate-state` for all six stacks, then checked each plan was clean.
3. **Lock:** set `use_lockfile = true` and `required_version = ">= 1.11"` everywhere.
4. **Restrict:** one IAM role per stack with the policy from section 5, assumed by CI through OIDC.
5. **Remove risky habits:** applies run only from the pipeline, and `state push -force` needs a second person on the call.
6. **Practise recovery:** wrote a two step runbook using list-object-versions and copy-object.

> 💡 **The payoff**
> 
> Two weeks later a broken script wrote a nearly empty state for the payments stack at 4 PM. Aadhya listed the versions, copied the previous one back and ran a clean plan in under three minutes. The six hour night of imports never happened again.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: S3 alone does not lock; you need use_lockfile or a DynamoDB table.
- Reality: versioning is what lets you roll state back after a bad write.
- Reality: the bucket region and the resource region can be different.
- Reality: encryption at rest does not stop anyone with s3:GetObject reading secrets.

**❌ Cons**

- Myth: storing state in S3 automatically prevents two applies colliding.
- Myth: S3 is durable, so a backup of state is never needed.
- Myth: the bucket must be in the same region as your servers.
- Myth: encrypt = true means nobody can read the secrets in state.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Managing the bucket in the project it stores | Destroy tries to delete its own state | Separate bootstrap project with prevent_destroy |
| Versioning turned off | A bad write cannot be undone | Enable versioning before the first state lands |
| Copying a backend block and keeping the key | Two stacks overwrite one state object | Give every stack and environment its own key |
| Access keys inside the backend block | Secrets leak into Git and .terraform | Use profiles, assume_role or OIDC |
| Running state push -force casually | A stale copy replaces the live state | Restore from a version, with a second person |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the S3 backend need? | bucket, key, region; then encrypt and use_lockfile for safety |
| How does S3 locking work today? | use_lockfile creates key.tflock with a conditional write; DynamoDB is deprecated |
| How do you create the state bucket? | Separate bootstrap project, versioning, encryption, public access block |
| Where do workspace states go? | Under env:/WORKSPACE/KEY, set by workspace_key_prefix |
| How do you recover corrupted state? | list-object-versions, copy the last good version back, run a clean plan |

#### A weak answer and a strong one

> We keep the state file in an S3 bucket with encryption turned on.

> Each stack has its own key in a versioned, KMS encrypted bucket created by a separate bootstrap project with prevent_destroy. We use use_lockfile, so Terraform takes a .tflock object with a conditional write, and IAM allows only Get and Put on the state and Delete on the lock file. When a stale force push once wiped 23 resources from state, the fix in the rebuilt setup was copying the previous object version back and checking for a clean plan.

The strong answer covers creation, locking, least privilege and recovery, the four places interviewers usually push.

---

## 11. Try This Today

This costs almost nothing on an AWS account using the free plan or free tier. Use a test account, not production.

- **Create:** apply the bootstrap project from section 2 with your own unique bucket name.
- **Connect:** in a new folder add the backend block from section 3 and one `terraform_data` resource, then run `terraform init` and `terraform apply`.
- **Look:** run `aws s3 ls s3://YOUR-BUCKET --recursive` during and after an apply to see the lock file come and go.
- **Break and fix:** change the resource input, apply twice, then restore the older version with copy-object and run `terraform plan`.
- **Clean up:** run `terraform destroy` in the test folder, remove `prevent_destroy`, empty all versions of the bucket and destroy the bootstrap project.

---

## 12. Key Takeaways

- The S3 backend stores state as an object at bucket plus key, and needs bucket, key and region.
- Create the bucket in a separate bootstrap project with versioning, encryption, a public access block and prevent_destroy.
- On Terraform 1.11 and later, use_lockfile locks state with a .tflock object and no extra service.
- Grant only Get and Put on the state object, plus Delete on its lock file, and never put keys in the backend block.
- Versioning turns a corrupted state from a night of imports into a three minute restore.
- Next up is **State Locking with DynamoDB**, which explains how the older DynamoDB lock table works, why many teams still run it, and how to move from it to the S3 lock file safely.
