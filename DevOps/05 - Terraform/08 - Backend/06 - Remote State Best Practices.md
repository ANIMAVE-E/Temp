# Remote State Best Practices

*Terraform › Backend*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-state-best-practices

Harsh joined a payroll SaaS company in Gurugram as its second platform engineer. All of production lived in one Terraform state file: 1,400 resources, 38 MB of JSON, one key called `infra/terraform.tfstate`. A plan took 14 minutes because Terraform refreshed every resource, and because each plan held the lock, pull requests queued behind each other all afternoon. All 22 engineers could read the state bucket, and the RDS master password sat inside it in plain text.

Then a developer cleaning up DNS code ran `terraform state rm module.dns`, meaning to drop one record. It dropped all 212. The bucket had no versioning, so there was no older copy to go back to. Harsh and a colleague spent five hours writing import commands while every apply was frozen. Nothing was deleted in AWS, but for those five hours nobody could ship anything.

Remote state was already in place. What was missing were the habits around it. This lesson covers those habits, in the order Harsh applied them.

![Map of this topic. At the top is Remote State Best Practices. Below it are six parts: split by blast radius, small states with their own keys. Harden the bucket, versioning, KMS and no public access. Access and secrets, who reads and who writes. Sharing outputs, SSM over remote state. Safe changes and recovery, moved and removed blocks and S3 versions. And interview questions, what they really ask.](../images/terraform-remote-state-best-practices/1796030727799-128652872.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Good Remote State Looks Like

> 💡 **In one line**
> 
> Remote state best practices are the rules that keep shared Terraform state small, private, recoverable and changed only through Terraform itself, so one mistake or one leak cannot take down the whole platform.

Moving state to S3 with locking solves the two person problem. It does not stop a 38 MB state from being slow, a password from leaking to every reader, or a bad command from wiping history. The practices below fix those, and none of them need a paid tool.

> Treat the state file like a production database: back it up, restrict it, and never edit it by hand.

---

## 2. Split State by Blast Radius

The **blast radius** of a state is everything a single bad apply or bad state command can touch. Smaller states mean faster plans, shorter locks and smaller accidents. A common split is by environment first, then by layer.

```plaintext
infra/
  prod/
    network/     key: prod/network/terraform.tfstate
    data/        key: prod/data/terraform.tfstate
    platform/    key: prod/platform/terraform.tfstate
    apps/        key: prod/apps/terraform.tfstate
    dns/         key: prod/dns/terraform.tfstate
  staging/
    network/     key: staging/network/terraform.tfstate
    ...
```

*One folder per stack, one state key per folder.*

![Layered states, top to bottom. The network state with VPC, subnets and NAT is highlighted in yellow at the top. It passes vpc_id through SSM to the platform state with the EKS cluster and IAM roles, and subnet ids through SSM to the data state with RDS and ElastiCache. Both lead to the apps state with services and DNS records. The final black box says each state has its own key and lock, so a mistake stays small.](../images/terraform-remote-state-best-practices/1796030729230-637154107.png)

*Layers change at different speeds. Network changes monthly, apps change daily.*

| Split by | Good for | Watch out for |
|---|---|---|
| Environment | Prod mistakes cannot come from a dev change | Must be separate keys, ideally separate accounts |
| Layer (network, data, apps) | Rarely changed parts are rarely locked | Outputs must be shared between layers |
| Team or service | Teams own their own stacks and pipelines | Too many tiny states become hard to track |
| Region | A regional outage or change stays regional | Global resources like IAM need a home |

A rough guide many teams use: if a plan takes more than two or three minutes, or touches more than a few hundred resources, it is time to split.

---

## 3. Harden the State Bucket

Every protection on the bucket belongs in code, in a small bootstrap stack. Here is what Harsh's team now runs for each account.

```hcl
resource "aws_s3_bucket" "state" {
  bucket = "paysutra-tfstate-prod"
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
      kms_master_key_id = "alias/terraform-state"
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
      noncurrent_days           = 90
      newer_noncurrent_versions = 50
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

*bootstrap/state-bucket.tf (provider block not shown). Validated against AWS provider 6.x.*

- **Versioning:** every state write becomes a new version, so a bad write can be undone. This alone would have saved Harsh five hours.
- **SSE-KMS:** encrypts state with a key whose use you can restrict and audit in CloudTrail. Readers also need `kms:Decrypt`, which is a second gate.
- **Public access block:** all four switches on, so no policy or ACL can ever expose state.
- **Lifecycle rule:** noncurrent versions expire after 90 days, but the newest 50 are always kept.
- **TLS only policy:** denies any request not made over HTTPS.

---

## 4. Control Access and Keep Secrets Out

Not everyone who runs `plan` needs to write state. A clean pattern is two roles: the CI apply role reads and writes, and engineers get a plan role that reads state and can only create and delete the lock file.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListStatePrefix",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::paysutra-tfstate-prod",
      "Condition": { "StringLike": { "s3:prefix": ["prod/*"] } }
    },
    {
      "Sid": "ReadState",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::paysutra-tfstate-prod/prod/*"
    },
    {
      "Sid": "LockOnly",
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::paysutra-tfstate-prod/prod/*.tflock"
    }
  ]
}
```

*Plan role policy. Plan takes a lock, so it needs write access to the .tflock objects and nothing else.*

Even with tight access, assume anyone who reads state can see every attribute in it. Marking a variable `sensitive` only hides it from plan output. The real fix is to keep secrets from entering state at all.

```hcl
resource "aws_db_instance" "payroll" {
  identifier                  = "payroll-prod"
  engine                      = "postgres"
  engine_version              = "16.4"
  instance_class              = "db.r6g.large"
  allocated_storage           = 100
  username                    = "payroll_admin"
  manage_master_user_password = true
  storage_encrypted           = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "payroll-prod-final"
}
```

*With manage_master_user_password, RDS creates and rotates the password in Secrets Manager. Terraform state holds only the secret's ARN.*

Where a provider offers them, **ephemeral resources** (Terraform 1.10 and later) and **write only arguments** (Terraform 1.11 and later) are other ways to pass a secret to a resource without it being stored in state.

---

## 5. Share Outputs Without Sharing Everything

Split states still need each other's values: the apps stack needs the VPC id from the network stack. There are two common ways.

```hcl
resource "aws_ssm_parameter" "vpc_id" {
  name  = "/prod/network/vpc_id"
  type  = "String"
  value = aws_vpc.main.id
}
```

*In the network stack: publish only what others need.*

```hcl
data "aws_ssm_parameter" "vpc_id" {
  name = "/prod/network/vpc_id"
}

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "paysutra-tfstate-prod"
    key    = "prod/network/terraform.tfstate"
    region = "ap-south-1"
  }
}
```

*In the apps stack: the SSM lookup, and the remote state alternative for comparison.*

|  | SSM parameter (or a plain data source) | terraform_remote_state |
|---|---|---|
| Access needed | Read on one parameter | Read on the whole state file |
| Exposes secrets? | Only what you chose to publish | Reader can fetch every attribute in that state |
| Coupling | Producer can refactor freely | Consumer breaks if an output is renamed |
| Works outside Terraform | Yes, scripts and apps can read it | No |

`terraform_remote_state` only exposes root outputs to your code, but the identity running it must be able to download the whole file. That is why SSM parameters, or direct lookups such as `data "aws_vpc"` by tag, are usually the safer default.

---

## 6. Change State Safely and Recover Fast

Never open the state JSON in an editor. Refactors have proper tools: `moved` (Terraform 1.1), `import` (1.5) and `removed` (1.7) blocks are code you can review in a pull request.

```hcl
moved {
  from = aws_route53_record.api
  to   = aws_route53_record.api_v2
}

removed {
  from = aws_s3_bucket.old_reports

  lifecycle {
    destroy = false
  }
}

import {
  to = aws_route53_record.status
  id = "Z0123456789ABCDEFGHIJ_status.paysutra.in_CNAME"
}
```

*moved renames without recreating, removed with destroy = false forgets without deleting, import adopts an existing object.*

Before any manual state command, take a copy. Then, if a bad write still happens, follow the recovery path below.

```bash
terraform state pull > "backup-$(date +%Y%m%d-%H%M).tfstate"
aws s3api list-object-versions --bucket paysutra-tfstate-prod --prefix prod/dns/terraform.tfstate --max-items 3 --query 'Versions[].[VersionId,LastModified,Size]' --output text
```

*A local backup, then the three newest versions of the dns state.*

```plaintext
Rk3pW0aLm9QxT2vE8sYbN5cJ1uHd4gZo	2026-11-27T10:42:18+00:00	41250
Qm1xV8yR2nT5kLp0aZcH7uW3eJd9sGfB	2026-11-27T09:15:03+00:00	688412
Jx7dK2pQ9mW4rT0aV6sY1nB8cE3hL5uZ	2026-11-26T13:30:47+00:00	688120
```

*Sample output. The size drop from 688 KB to 41 KB is the bad write.*

![Recovery flow in two rows. First row: a bad state write such as a wrong state rm. Stop all applies by pausing the pipeline. List S3 versions and find the last good one, highlighted in yellow. Second row: copy it back with copy-object and the versionId, highlighted in yellow. Run terraform plan to check it matches reality again. Finally resume CI and write up the incident.](../images/terraform-remote-state-best-practices/1796030730521-51336235.png)

*Stop writers first, restore second, verify third.*

```bash
aws s3api copy-object --bucket paysutra-tfstate-prod --key prod/dns/terraform.tfstate --copy-source "paysutra-tfstate-prod/prod/dns/terraform.tfstate?versionId=Qm1xV8yR2nT5kLp0aZcH7uW3eJd9sGfB"
terraform plan
```

*Copying an old version on top makes it the newest version again; history is kept.*

---

## 7. Catch Drift on a Schedule

State is only useful if it matches reality. A nightly plan with `-detailed-exitcode` tells you when someone changed something in the console. Exit code 0 means no changes, 1 means an error and 2 means changes are pending.

```bash
#!/usr/bin/env bash
set -uo pipefail

for stack in network data platform apps; do
  terraform -chdir="prod/${stack}" init -input=false >/dev/null
  terraform -chdir="prod/${stack}" plan -input=false -lock-timeout=5m -detailed-exitcode -no-color >"drift-${stack}.txt"
  code=$?
  case "$code" in
    0) echo "${stack}: no drift" ;;
    2) echo "${stack}: DRIFT found, see drift-${stack}.txt" ;;
    *) echo "${stack}: plan failed with exit code ${code}" ;;
  esac
done
```

*drift.sh, run by a scheduled pipeline with the read only plan role.*

> 💡 **Why Harsh runs it at 2 AM IST**
> 
> A nightly plan holds each lock for under a minute now that states are small, so it never blocks anyone. When it finds drift, the team fixes the code or reverts the console change the next morning, before drift piles up into a scary plan.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One state for everything | Slow plans, long locks, huge blast radius | Split by environment and layer |
| Bucket without versioning | A bad write cannot be undone | Enable versioning before the first apply |
| Everyone can write state | Laptop applies bypass review | CI writes; humans get a plan role |
| Passwords passed as plain attributes | Secrets sit in state for every reader | manage_master_user_password, ephemeral values |
| Editing state JSON by hand | Serial and lineage break, data is lost | moved, removed, import blocks and state commands |
| terraform_remote_state everywhere | Consumers can read the whole producer state | Publish chosen values to SSM |

---

## 9. Common Myths

**✅ Pros**

- Reality: remote state is the start; versioning, access rules and splitting make it safe.
- Reality: sensitive only hides values from output, they are still stored in state.
- Reality: smaller states plan faster and hold locks for seconds, not minutes.
- Reality: a restored S3 version plus a plan check fixes most bad writes in minutes.

**❌ Cons**

- Myth: once state is in S3, the job is done.
- Myth: marking a value sensitive keeps it out of the state file.
- Myth: splitting state just adds complexity with no real gain.
- Myth: a corrupted state means re-importing everything by hand.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you structure state for a large platform? | Split by environment and layer, one key per stack, shared values via SSM |
| How do you secure the state bucket? | Versioning, SSE-KMS, public access block, TLS only policy, least privilege roles |
| Are secrets in state a problem? | Yes, sensitive does not help; use Secrets Manager integration or ephemeral values |
| Someone ran a wrong state rm. What now? | Pause applies, restore the previous S3 version, plan to verify |
| terraform_remote_state or SSM? | Remote state needs read on the whole file; SSM shares only chosen values |

#### A weak answer and a strong one

> We keep state in S3 with locking, so it is safe and shared.

> We have one state per environment and layer, each with its own key, so plans run in under a minute. The bucket has versioning, SSE-KMS, a public access block and a TLS only policy. Only the CI role writes state. RDS passwords live in Secrets Manager through manage_master_user_password, and stacks share values through SSM. When a bad state rm hit our dns stack, we restored the previous S3 version and confirmed with a clean plan.

---

## 11. Try This Today

About 30 minutes on a free tier or credit backed AWS account.

1. Apply the bucket code from section 3 in a bootstrap folder.
2. Create two small stacks, `network` and `apps`, with separate keys. Publish a value to SSM in one and read it in the other.
3. In `apps`, run `terraform state pull` and save a backup.
4. Run `terraform state rm` on one resource, then list the object versions and restore the previous one with `copy-object`.
5. Run `terraform plan` and confirm it shows No changes.
6. Destroy both stacks, then empty and delete the bucket.

---

## 12. Key Takeaways

Six months later Harsh's company had 11 small states instead of one. Plans took under a minute. Only the pipeline could write state, and the database password lived in Secrets Manager. When a developer again ran a wrong `state rm`, this time in the dns stack, Harsh paused the pipeline, restored the previous version and saw a clean plan, all in six minutes.

- Split state by environment and layer so every mistake has a small blast radius.
- Turn on versioning, SSE-KMS, the public access block and a TLS only policy for every state bucket.
- Let CI write state; give humans a plan role that can only touch lock files.
- Keep secrets out of state with Secrets Manager integrations and ephemeral values; sensitive is not enough.
- Change state with moved, removed and import blocks, and recover bad writes from S3 versions.
- Next up is **What is a Module?**, which shows how to package resources into reusable building blocks for every one of these stacks.
