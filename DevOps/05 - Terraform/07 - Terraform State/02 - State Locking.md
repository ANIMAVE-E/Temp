# State Locking

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-locking

Esha was one of six SREs at a payments company in Gurugram that processed about 9 lakh UPI and card transactions a day. Forty Terraform stacks lived in S3, and the checkout stack alone held 140 resources. The state files were remote and versioned, which felt safe. Nobody had noticed that the backend block had no locking turned on.

At 7:40 PM on the Friday before the Diwali sale, Farhan applied the checkout stack from a laptop to add a new target group called `checkout-v2` for a canary release. In the same minute, a merge to main started the GitHub Actions pipeline, which applied the same stack to tune a CloudWatch alarm. Both runs read the same state. Farhan's run finished first and wrote state with `checkout-v2` in it. The pipeline finished 40 seconds later and wrote its own copy, which had never heard of `checkout-v2`.

On Monday the next plan tried to create `checkout-v2` again and failed, because a target group with that name already existed. It existed in AWS, but no state file knew about it. Esha spent three hours finding out why. The fix was one line in the backend and one block in the pipeline.

![Map of this topic. At the top is State Locking. Below it are six parts: the core idea, one writer at a time. Life without a lock, the lost update. How a lock works, take, work, release. S3 native locking, use_lockfile and IAM. Stuck locks, timeouts and force-unlock. And interview questions, what they really ask.](../images/terraform-state-locking/1796030402908-210759480.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What State Locking Actually Is

> 💡 **In one line**
> 
> State locking is how Terraform makes sure only one operation at a time can write a given state file: a run takes the lock before reading state, holds it while it works, and releases it after the new state is saved, so any other run must wait or fail.

You learnt in the last lesson that state is Terraform's memory. Locking protects that memory from two writers. It is the same idea as a lock on a shared Google Sheet row, or a database transaction: whoever gets it first works, everyone else waits.

Locking is automatic. If the backend supports it and it is turned on, every command that can change state takes the lock without you asking. Your job is to make sure the backend actually has locking enabled, and to know what to do when a lock gets stuck.

> Remote state without locking is a shared file with no rules. It works until two people save at once.

---

## 2. Life Without a Lock: The Lost Update

Esha's incident is a classic **lost update**. Each run loads state into memory at the start and writes its whole in memory copy back at the end. Without a lock, whichever run writes last silently erases what the other one recorded.

![The lost update without locking. Farhan's apply reads state at 7:40 PM, and the CI apply reads the same state. Farhan writes state first, including checkout-v2. The CI run writes 40 seconds later, highlighted in yellow, with its own copy that has no checkout-v2. Both arrows end at the black box: last writer wins, and checkout-v2 is orphaned.](../images/terraform-state-locking/1796030408826-44803092.png)

*Both runs succeeded. The damage only showed up in the next plan.*

- **Orphaned resources:** real objects that state forgot, like `checkout-v2`. Terraform will try to create them again.
- **Ghost resources:** objects state still lists after another run deleted them, which shows up as surprise creates.
- **Corrupted state:** in the worst case two writes interleave and the file no longer parses.

---

## 3. How a Lock Works

With locking on, every run follows the same order. On S3 with native locking, the lock is a small object named after your state key with `.tflock` added.

![How a lock works. terraform apply starts, shown in black. It tries to create the lock object checkout.tfstate.tflock, highlighted in yellow. If the lock is created, the lock is held and Terraform reads, changes and writes state, then deletes the lock so the next run may start, shown in black. If the lock already exists, the run gets a lock error, or retries until the -lock-timeout runs out, shown in grey.](../images/terraform-state-locking/1796030410304-330040385.png)

*Taking the lock is a create that only succeeds if nobody else holds it.*

The S3 backend creates the lock object with a conditional write, so if two runs race, S3 itself lets only one of them succeed. Not every command needs the lock. Here is what the Terraform CLI does.

| Command | Takes the lock? | Notes |
|---|---|---|
| terraform plan | Yes, by default | Accepts -lock=false and -lock-timeout |
| terraform apply and destroy | Yes | Held for the whole run, including the approval prompt |
| terraform import, refresh | Yes | Both write state |
| terraform state mv, rm, push | Yes | Direct state edits |
| terraform state list, state show, output | No | Read only |

> **Note**
> 
> The lock is held while apply waits for you to type yes. If you start an apply and walk away for lunch, nobody else can plan or apply that stack until you come back.

---

## 4. Locking on Each Backend

| Backend | How it locks | What to set |
|---|---|---|
| local | An OS file lock plus .terraform.tfstate.lock.info | Nothing, but it only protects one machine |
| s3 | A .tflock object next to the state (Terraform 1.10 and later) | use_lockfile = true |
| s3 (older setups) | An item in a DynamoDB table with a LockID key | dynamodb_table, deprecated since Terraform 1.11 |
| azurerm | A lease on the state blob | Nothing, built in |
| gcs | A .tflock object in the bucket | Nothing, built in |
| HCP Terraform | Workspace lock and a run queue | Nothing, built in |
| pg, kubernetes | Postgres advisory locks, a Kubernetes Lease | Nothing, built in |

The S3 backend is the one teams most often get wrong, because locking there is opt in. A bucket and key alone give you remote state with no lock at all, which is exactly what Esha's team had.

---

## 5. Turning On S3 Native Locking

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "paynest-tfstate-ap-south-1"
    key          = "prod/checkout.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*The only new line for Esha was use_lockfile = true.*

```bash
terraform init -reconfigure
```

*Run after changing backend settings. The state itself stays where it is.*

The identity that runs Terraform also needs permission to create and delete the lock object. Without it, every run fails at the lock step with an access denied error.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::paynest-tfstate-ap-south-1"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::paynest-tfstate-ap-south-1/prod/checkout.tfstate"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::paynest-tfstate-ap-south-1/prod/checkout.tfstate.tflock"
    }
  ]
}
```

*IAM policy for the CI role. Note the separate statement for the .tflock object.*

#### Moving off DynamoDB

If an older stack uses `dynamodb_table`, you can set both `use_lockfile = true` and `dynamodb_table` for a while. Terraform then takes both locks, so old and new pipelines stay safe during the switch. Once every pipeline and laptop runs a recent Terraform, remove `dynamodb_table`, run `terraform init -reconfigure` and delete the table.

---

## 6. Reading a Lock Error and Clearing Stuck Locks

Two weeks later Farhan started a plan while the pipeline was applying. This is what came back on the laptop, from Terraform with the S3 backend; your IDs and times will differ.

```plaintext
Acquiring state lock. This may take a few moments...

Error: Error acquiring the state lock

Error message: operation error S3: PutObject, https response error
StatusCode: 412, api error PreconditionFailed: At least one of the
pre-conditions you specified did not hold
Lock Info:
  ID:        b41d7c2e-58fa-0e19-6a3c-9d27f1e4a805
  Path:      paynest-tfstate-ap-south-1/prod/checkout.tfstate
  Operation: OperationTypeApply
  Who:       runner@fv-az1432-117
  Version:   1.17.2
  Created:   2026-11-14 14:12:03.418 +0000 UTC
  Info:

Terraform acquires a state lock to protect the state from being written
by multiple users at the same time. Please resolve the issue above and try
again. For most commands, you can disable locking with the "-lock=false"
flag, but this is not recommended.
```

- **ID:** the lock ID. You need it only for force-unlock.
- **Operation:** what the holder is doing, here an apply.
- **Who:** user and host of the holder, here a GitHub hosted runner.
- **Created:** when the lock was taken, in UTC. 14:12 UTC is 7:42 PM in India.

If you just need to wait your turn, ask Terraform to retry instead of failing at once.

```bash
terraform plan -lock-timeout=10m
```

*Keeps retrying the lock for up to ten minutes. The default is 0s, fail immediately.*

#### When a lock is stuck

A lock stays behind when a run dies before releasing it: a cancelled CI job, a laptop that lost Wi-Fi, a killed process. Clear it carefully.

1. **Read the lock info:** note the ID, Who and Created time.
2. **Confirm nobody is running:** check the CI run named in Who, or message the person. Never guess.
3. **Unlock with the exact ID:** run force-unlock from the same stack folder.
4. **Check state:** run `terraform plan`. If the dead run was mid apply, expect some changes still pending.

```bash
terraform force-unlock b41d7c2e-58fa-0e19-6a3c-9d27f1e4a805
```

*Asks for confirmation. -force skips the prompt, which is only for scripts that have already checked.*

> **Note**
> 
> `-lock=false` skips locking for one command. On a shared stack it recreates the exact lost update you just fixed. Keep it for emergencies where you are certain nothing else can run.

---

## 7. Locking in CI and Esha's Fix

A lock stops two writers from corrupting state, but in CI you also want runs to queue politely instead of failing. GitHub Actions has a `concurrency` setting for exactly this.

```yaml
name: checkout-prod

on:
  push:
    branches: [main]
    paths: ["stacks/checkout/**"]

concurrency:
  group: terraform-prod-checkout
  cancel-in-progress: false

permissions:
  id-token: write
  contents: read

jobs:
  apply:
    runs-on: ubuntu-24.04
    defaults:
      run:
        working-directory: stacks/checkout
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-ci
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - run: terraform apply -input=false -auto-approve -lock-timeout=10m
```

*.github/workflows/checkout-prod.yml*

- **concurrency.group:** only one run of this group is active at a time; the next one waits.
- **cancel-in-progress: false:** never cancel a running apply. Cancelling halfway is the most common source of stuck locks.
- **-lock-timeout=10m:** if a person is applying from a laptop, the pipeline waits up to ten minutes instead of failing.

1. **Turn on locking:** add `use_lockfile = true` to all 40 backends and run `terraform init -reconfigure`.
2. **Grant the lock permissions:** update the CI role and the engineers' roles with the .tflock statement.
3. **Queue pipelines:** one concurrency group per stack and environment, never cancel in progress.
4. **Repair the damage:** bring the orphaned target group back with `terraform import` so state knows it again, then confirm a clean plan.
5. **Limit laptop applies:** production applies go through the pipeline; laptops run plan only.

> 💡 **What changed**
> 
> Same stacks, same people, same pipeline. Before, two applies could both succeed and quietly erase each other's work. After, the second one either waits its turn or stops with a clear message naming who holds the lock. During the Diwali sale the team ran 31 applies on checkout and not one record was lost.

---

## 8. Common Myths

**✅ Pros**

- Reality: on S3, remote state has no lock unless use_lockfile or dynamodb_table is set.
- Reality: since Terraform 1.10, S3 can lock on its own; DynamoDB is now the deprecated path.
- Reality: a stuck lock is normal after a crash and is cleared with force-unlock after checking.
- Reality: locking protects the state file, not your intent; two people can still push conflicting code, so plans still need review.

**❌ Cons**

- Myth: moving state to S3 automatically gives you locking.
- Myth: you must create a DynamoDB table to lock S3 state.
- Myth: a stuck lock means the state is corrupted.
- Myth: once locking is on, nothing can go wrong with concurrent changes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| S3 backend without use_lockfile | Lost updates and orphaned resources | Set use_lockfile = true on every stack |
| Using -lock=false to get past an error | Two writers again, the exact bug locks prevent | Wait with -lock-timeout or find the holder |
| force-unlock without checking | A live apply loses its lock and state gets corrupted | Confirm the run in Who has really stopped |
| No .tflock permission in IAM | Every run fails at the lock step | Allow Put, Get and Delete on key.tflock |
| Cancelling CI applies midway | Stuck locks and half applied changes | cancel-in-progress: false for apply jobs |
| Leaving an apply waiting at the prompt | Everyone else is blocked | Answer it or cancel it with Ctrl+C right away |

---

## 10. Interview Questions on This Topic

Locking questions are a quick way for interviewers to tell people who have worked in a team from people who have only used Terraform alone.

| Question | What a strong answer includes |
|---|---|
| Why does Terraform lock state? | Prevent lost updates and corruption when two runs write the same state |
| How do you lock S3 state today? | use_lockfile = true, .tflock object, DynamoDB deprecated, IAM for the lock key |
| A run says the state is locked. What do you do? | Read Who and Created, wait or use -lock-timeout, force-unlock only after checking |
| Is -lock=false ever okay? | Almost never on shared state; explain the risk |
| How do you avoid lock fights in CI? | Concurrency groups per stack, no cancel in progress, applies only from CI |

#### A weak answer and a strong one

> Locking means only one person can use Terraform at a time, and we use DynamoDB for that.

> Locking stops two runs from writing the same state, which otherwise causes lost updates where the last writer erases the other's changes. On AWS I use the S3 backend with use_lockfile, which creates a .tflock object with a conditional write; DynamoDB locking is deprecated now. When I hit a lock error I check Who in the lock info, wait with -lock-timeout or force-unlock only after confirming the run is dead. In CI I add a concurrency group per stack so applies queue instead of fighting.

The strong answer explains the failure locking prevents, names the current mechanism and shows a safe routine for stuck locks.

---

## 11. Try This Today

You can watch a lock happen on your own laptop for free, with no cloud account.

- **Step 1:** in an empty folder, create main.tf with `resource "terraform_data" "demo" { input = "one" }`, then run `terraform init` and `terraform apply -auto-approve`.
- **Step 2:** change the input to `"two"` and run `terraform apply` in terminal one. Do not answer the prompt.
- **Step 3:** in terminal two, in the same folder, run `terraform plan`. You get Error acquiring the state lock, with your own user name under Who.
- **Step 4:** look at `.terraform.tfstate.lock.info`, then run `terraform plan -lock-timeout=60s` in terminal two and answer yes in terminal one. The plan finishes as soon as the lock is released.

---

## 12. Key Takeaways

- Locking lets only one run write a state file at a time, which prevents lost updates.
- Without it, the last writer silently erases the other run's record and leaves orphaned resources.
- On S3, turn on use_lockfile = true and allow Put, Get and Delete on the .tflock key; DynamoDB locking is deprecated.
- Use -lock-timeout to wait, force-unlock only after confirming the holder is gone, and avoid -lock=false.
- In CI, queue applies with a concurrency group and never cancel a running apply.
- Next up is **Remote State**, which covers storing state in a shared backend and reading one stack's outputs from another.
