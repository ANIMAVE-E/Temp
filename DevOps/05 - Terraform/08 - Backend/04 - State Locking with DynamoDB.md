# State Locking with DynamoDB

*Terraform › Backend*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-locking-with-dynamodb

Yuvan was one of four platform engineers at a lending app startup in Chennai. All of production, a VPC, 18 EC2 instances, two Aurora clusters and a fleet of security groups, was managed by Terraform with state stored in an S3 bucket called `kadan-tfstate-prod`. The bucket had versioning and encryption. What it did not have was a lock. People just said "I am applying" on Slack first.

Then came the Diwali loan offer. At 6:40 PM Yuvan ran `terraform apply` from a laptop to add two Aurora read replicas for the expected traffic. Forty seconds later a GitHub Actions pipeline started its own apply for a merged pull request that opened a port on a security group. Both runs read the same state. The pipeline saved last, and its copy had never heard of the replicas. The next plan wanted to create both replicas again and failed with `DBClusterAlreadyExistsFault`. Two people spent three hours importing resources by hand on the busiest evening of the quarter, while two replicas worth about ₹52,000 a month sat outside Terraform's view.

The fix took one DynamoDB table and one extra line in the backend block. This lesson builds exactly that, and also explains why newer Terraform versions are moving away from it.

![Map of this topic. At the top is State Locking with DynamoDB. Below it are six parts: the core idea, one writer at a time. The lock table, with LockID as the partition key. Backend settings, dynamodb_table inside the s3 backend. Reading a lock error, who holds it and why. Stuck locks, using force-unlock safely. And interview questions, what they really ask.](../images/terraform-state-locking-with-dynamodb/1796030314324-454196615.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What State Locking with DynamoDB Is

> 💡 **In one line**
> 
> State locking with DynamoDB means the S3 backend writes a row into a DynamoDB table before it touches the state file, and any second Terraform run that tries to write the same row is refused until the first run deletes it.

For most of Terraform's history the S3 backend could store state but had no way to say "someone is already working on this". So it borrowed a DynamoDB table, which supports **conditional writes**: put this item only if no item with this key exists. Two machines can never both win that write.

Commands that can change state take the lock: `plan`, `apply`, `destroy`, `import` and the `state` subcommands that write. `terraform output` does not.

> **Note**
> 
> Since Terraform 1.11 the S3 backend has its own native locking with `use_lockfile = true`, and the `dynamodb_table` argument is deprecated. It still works, and thousands of existing setups use it, so you need to understand it and know how to move off it. Section 9 covers that move.

---

## 2. How the Lock Works Inside One Run

The lock wraps the whole run. Terraform takes it before reading state and releases it only after the new state is safely written.

![Flow of one terraform apply with DynamoDB locking, in two rows. First row: terraform apply starts on a laptop or CI runner. It calls PutItem for the LockID, which succeeds only if the item is absent, highlighted in yellow. It then reads the state object from S3 and checks it against the stored digest. Second row: it changes resources through AWS API calls. It writes the new state to S3 and a new md5 digest to DynamoDB, highlighted in yellow. Finally it calls DeleteItem on the LockID and the lock is released.](../images/terraform-state-locking-with-dynamodb/1796030315973-150509262.png)

*The lock is taken first and released last. Everything in between is protected.*

The table holds two items per state file. The **lock item** exists only during a run. The **digest item** stays and stores an MD5 checksum of the last saved state, so a later run can spot an older or edited copy.

| Item | LockID value | Other attribute | When it exists |
|---|---|---|---|
| Lock item | kadan-tfstate-prod/lending/network/terraform.tfstate | Info: JSON with ID, Who, Operation, Created | Only during a run |
| Digest item | kadan-tfstate-prod/lending/network/terraform.tfstate-md5 | Digest: MD5 of the saved state | After the first write, always |

Because the LockID includes the bucket and key, one table can lock hundreds of state files.

---

## 3. Creating the Lock Table

The table has one strict rule: the partition key must be named exactly `LockID` with type String. Anything else and the backend fails on the first run. Create it in a small bootstrap configuration that keeps its own state local or in a separate bucket, because a configuration cannot lock itself with a table it has not created yet.

```hcl
provider "aws" {
  region = "ap-south-1"
}

resource "aws_dynamodb_table" "terraform_locks" {
  name                        = "terraform-locks"
  billing_mode                = "PAY_PER_REQUEST"
  hash_key                    = "LockID"
  deletion_protection_enabled = true

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Purpose = "terraform-state-locking"
    Owner   = "platform-team"
  }
}
```

*bootstrap/main.tf: one on demand table, protected from accidental deletion.*

- **PAY_PER_REQUEST:** on demand pricing. Locking is a few hundred tiny writes a day, so the bill is usually well under one rupee.
- **hash_key = "LockID":** the key name Terraform hard codes. Case matters.
- **attribute block:** declares LockID as type `S` (string). Info and Digest are added at write time.
- **deletion_protection_enabled:** a stray `terraform destroy` cannot remove every team's lock in one go.

---

## 4. Wiring the Table into the S3 Backend

In each configuration that should use the lock, add `dynamodb_table` to the existing S3 backend block. The table is looked up in the same region as the backend.

```hcl
terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket         = "kadan-tfstate-prod"
    key            = "lending/network/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
```

*network/backend.tf: the same bucket and key as before, plus one line for the lock.*

The identity that runs Terraform, a human SSO role or the CI role, needs four DynamoDB actions on that one table, in addition to its S3 permissions on the state key.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "TerraformStateLock",
      "Effect": "Allow",
      "Action": [
        "dynamodb:DescribeTable",
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:DeleteItem"
      ],
      "Resource": "arn:aws:dynamodb:ap-south-1:111122223333:table/terraform-locks"
    }
  ]
}
```

*Least privilege for locking. No Scan, no UpdateTable, no access to other tables.*

Changing the backend block means running `terraform init` again. Because only locking changed and the bucket and key stayed the same, there is no state to migrate. On a Terraform 1.11 or newer CLI you will also see a deprecation warning for `dynamodb_table`, which is expected.

---

## 5. Seeing the Lock Do Its Job

Run a plan or apply with a lock timeout. Without `-lock-timeout` Terraform gives up the moment it finds a lock; with it, Terraform retries until the time runs out.

```bash
terraform init
terraform plan -lock-timeout=5m -out=tfplan
terraform apply -lock-timeout=5m tfplan
```

*-lock-timeout accepts values like 30s, 5m or 10m. The default is 0s.*

If someone else holds the lock and the timeout expires, you get this. The output below is from a Terraform 1.9 CLI on a laptop; the ID, names and times will be your own.

```plaintext
╷
│ Error: Error acquiring the state lock
│
│ Error message: operation error DynamoDB: PutItem, https response error
│ StatusCode: 400, RequestID: 7Q2B..., ConditionalCheckFailedException: The
│ conditional request failed
│ Lock Info:
│   ID:        6c1f0d2e-8a4b-4f3e-9b7a-2d5c1e9f0a13
│   Path:      kadan-tfstate-prod/lending/network/terraform.tfstate
│   Operation: OperationTypeApply
│   Who:       runner@fv-az1104-37
│   Version:   1.9.8
│   Created:   2026-11-27 13:10:41.512 +0000 UTC
│   Info:
│
│
│ Terraform acquires a state lock to protect the state from being written
│ by multiple users at the same time. Please resolve the issue above and try
│ again. For most commands, you can disable locking with the "-lock=false"
│ flag, but this is not recommended.
╵
```

- **ConditionalCheckFailedException:** DynamoDB refused the PutItem because the LockID exists. That is the lock working.
- **Who:** user and hostname of the holder. `fv-az1104-37` is a GitHub hosted runner, not a person.
- **Created:** in UTC. Add five and a half hours for IST before you call a lock old.

You can look at the raw items with the AWS CLI. Scan is fine on a table this small.

```bash
aws dynamodb scan --table-name terraform-locks --region ap-south-1 --output json
```

```plaintext
{
    "Items": [
        {
            "LockID": { "S": "kadan-tfstate-prod/lending/network/terraform.tfstate-md5" },
            "Digest": { "S": "5b1e0a6f3c9d2e47a81b6c0d9f3e2a71" }
        },
        {
            "LockID": { "S": "kadan-tfstate-prod/lending/network/terraform.tfstate" },
            "Info": { "S": "{\"ID\":\"6c1f0d2e-8a4b-4f3e-9b7a-2d5c1e9f0a13\",\"Operation\":\"OperationTypeApply\",\"Who\":\"runner@fv-az1104-37\",\"Version\":\"1.9.8\",\"Created\":\"2026-11-27T13:10:41.512Z\",\"Path\":\"kadan-tfstate-prod/lending/network/terraform.tfstate\"}" }
        }
    ],
    "Count": 2,
    "ScannedCount": 2,
    "ConsumedCapacity": null
}
```

---

## 6. Locking in CI Pipelines

The lock protects state, but it is better if two pipeline runs never race in the first place. Combine a pipeline concurrency group with a lock timeout so a second run queues politely instead of failing.

```yaml
name: terraform-apply
on:
  push:
    branches: [main]
permissions:
  id-token: write
  contents: read
concurrency:
  group: terraform-prod-network
  cancel-in-progress: false
jobs:
  apply:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: network
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-terraform
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - run: terraform apply -auto-approve -input=false -lock-timeout=5m
```

*.github/workflows/apply.yml*

The `concurrency` group lets only one job run at a time, and `cancel-in-progress: false` never kills a running apply, which is the most common cause of a stuck lock. The lock timeout covers a human applying from a laptop at the same moment.

---

## 7. Clearing a Stuck Lock Safely

If a run is killed with Ctrl+C twice, a laptop sleeps, or a CI runner disappears, the lock item is never deleted. Every later run fails with the error above. The fix is `terraform force-unlock`, but only after you are sure the holder is really dead.

![Decision flow for a lock error, top to bottom. A lock error appears: Error acquiring the state lock. Next, highlighted in yellow: is that run still alive? Check the Who and Created fields and the CI logs. If yes, still running, wait for it or retry with lock timeout. If no, it crashed, run force-unlock with the LOCK_ID, highlighted in yellow, which removes the DynamoDB item. Then plan again first, and apply with a fresh lock, shown as the final step.](../images/terraform-state-locking-with-dynamodb/1796030317376-377791189.png)

*force-unlock is the last step of a check, never the first reaction.*

```bash
terraform force-unlock 6c1f0d2e-8a4b-4f3e-9b7a-2d5c1e9f0a13
```

*Run it in the same configuration folder. Add -force only in scripts where nobody can type yes.*

```plaintext
Do you really want to force-unlock?
  Terraform will remove the lock on the remote state.
  This will allow local Terraform commands to modify this state, even though it
  may still be in use. Only 'yes' will be accepted to confirm.

  Enter a value: yes

Terraform state has been successfully unlocked!

The state has been unlocked, and Terraform commands should now be able to
obtain a new lock on the remote state.
```

> 💡 **The rule Yuvan's team wrote down**
> 
> Before any force-unlock, post the lock ID, the Who field and the dead CI run link in the team channel. If Who is a person, ask that person first. Unlocking a live apply brings back the exact race the lock stops.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Naming the key lockid or using type N | init or the first plan fails against the table | Partition key exactly LockID, type S |
| Using -lock=false to get past an error | Two writers race and state is overwritten | Find the holder, wait or force-unlock |
| Running force-unlock while CI is still applying | Both runs write state; resources get orphaned | Check Who, Created and the CI logs first |
| Restoring an old state version in S3 by hand | Checksum mismatch error on the next run | Update or remove the matching -md5 Digest item |
| Forgetting IAM for DynamoDB | AccessDeniedException on PutItem at init or plan | Grant DescribeTable, GetItem, PutItem, DeleteItem |

The checksum error says *state data in S3 does not have the expected content* and prints the MD5 it calculated. If you restored that object on purpose, set the Digest value to the printed checksum. If you did not, stop and find out who changed the file.

---

## 9. Moving to S3 Native Locking

Terraform 1.10 added `use_lockfile` as an experiment, and 1.11 made it generally available. The backend then creates a small `terraform.tfstate.tflock` object next to the state using S3 conditional writes, so no DynamoDB table is needed. HashiCorp has said `dynamodb_table` will be removed in a future minor version, so plan the move.

|  | DynamoDB locking | S3 native locking |
|---|---|---|
| Setting | dynamodb_table = "terraform-locks" | use_lockfile = true |
| Extra resource | A DynamoDB table plus IAM on it | None, just s3:PutObject and s3:DeleteObject on the .tflock key |
| Status | Deprecated since Terraform 1.11 | Recommended for Terraform 1.11 and later |
| Integrity check | MD5 digest item in the table | Relies on S3 strong consistency |
| Who can use it | Any Terraform version with the S3 backend | Terraform 1.10 and later; every runner must be new enough |

1. **Upgrade every runner:** laptops, CI images and cron jobs on Terraform 1.11 or newer.
2. **Grant S3 access:** PutObject and DeleteObject on the `.tflock` key.
3. **Turn on both locks:** add `use_lockfile = true` and keep `dynamodb_table`; Terraform takes both.
4. **Run init:** `terraform init -reconfigure`; bucket and key are unchanged, so no state moves.
5. **Drop dynamodb_table:** after a week of clean runs, delete the line and run init again.
6. **Retire the table:** turn off deletion protection and remove it from the bootstrap code.

```hcl
terraform {
  backend "s3" {
    bucket         = "kadan-tfstate-prod"
    key            = "lending/network/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    use_lockfile   = true
    dynamodb_table = "terraform-locks"
  }
}
```

*The transition step: both locks at once.*

---

## 10. Common Myths

**✅ Pros**

- Reality: S3 versioning keeps old copies but does nothing to stop two writers at once.
- Reality: one on demand table costs almost nothing and serves every state in the account.
- Reality: DynamoDB locking still works today; it is deprecated, not broken, so migrate calmly.

**❌ Cons**

- Myth: a versioned S3 bucket is already safe for a team.
- Myth: a lock table is expensive and each project needs its own.
- Myth: DynamoDB locking stopped working in Terraform 1.11.

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why does Terraform need state locking? | Two concurrent writers overwrite state and orphan resources |
| How does DynamoDB locking work? | Conditional PutItem on LockID, released with DeleteItem, Info holds the holder |
| What must the table look like? | Partition key LockID of type String, on demand billing, one table for many states |
| A pipeline fails with a lock error. What do you do? | Read Who and Created, check the holder, wait or force-unlock, then plan again |
| What is the modern alternative? | use_lockfile in the S3 backend since 1.11, dynamodb_table deprecated, migrate with both set |

#### A weak answer and a strong one

> We use DynamoDB for locking so two people cannot apply together. If it gets stuck we run force-unlock.

> The S3 backend writes an item keyed by bucket and state path into a DynamoDB table with a conditional PutItem, so only one run can hold it, and deletes it at the end. It also keeps an MD5 digest to catch stale reads. When a lock error comes I check the Who and Created fields and the CI run before any force-unlock. Since Terraform 1.11 I prefer use_lockfile, and I moved our team over by enabling both locks first, then dropping the table.

---

## 12. Try This Today and Key Takeaways

In about 30 minutes on a free tier or credit backed AWS account you can watch a lock in action.

- **Create:** a versioned S3 bucket and the lock table from section 3.
- **Configure:** a tiny project with the backend from section 4 and one `aws_ssm_parameter`.
- **Race:** run `terraform apply` in one terminal and leave it at the yes prompt, then run `terraform plan` in a second one.
- **Inspect:** run the scan command and find the lock item and the digest item.
- **Clean up:** destroy everything, including the table and bucket.

A week after the Diwali mess, the same collision happened again: Yuvan applied from a laptop while a pipeline was running. This time the laptop printed the lock error with `runner@fv-az1104-37` in the Who field, Yuvan waited two minutes, planned again and applied. No duplicate replicas, no three hour import session, and no one had to say "I am applying" on Slack.

#### Key Takeaways

- The S3 backend can lock state through a DynamoDB table using a conditional PutItem on the LockID key.
- The table needs a String partition key named exactly LockID; one on demand table serves every state in the account.
- A digest item with an MD5 checksum catches stale or edited state files.
- Read Who, Operation and Created before any force-unlock, and always plan again after one.
- Since Terraform 1.11, use_lockfile is the recommended lock and dynamodb_table is deprecated; migrate by enabling both first.
- Next up is **Backend Configuration**, which covers every way to set backend values, from the backend block to partial config files and init flags.
