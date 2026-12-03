# Locking Issues

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-locking-issues

Charvi was the only platform engineer at a logistics startup in Pune that ran 1,800 delivery bikes across four cities. All infrastructure lived in Terraform, and every merge to main triggered a GitHub Actions job that ran `terraform apply` against production. One Friday at 6:10 PM a change went in to move the main RDS database to a bigger instance class. RDS took its time. At exactly 30 minutes the job hit its `timeout-minutes` limit, GitHub killed the runner, and the pipeline turned red.

Ten minutes later a payment partner asked for a new IP to be allowed in a security group. That pipeline failed in 4 seconds with `Error acquiring the state lock`. So did the next two. Seven engineers had changes waiting, and one of them posted in Slack: "Just run it locally with `-lock=false`, it is only a security group." Charvi spent almost two hours that evening searching the bucket and worrying about the database. This lesson is the version of that evening that takes six minutes.

![Map of this topic. At the top is Locking Issues. Below it are six parts: what a lock is, one writer at a time. Reading the error, the ID, Who and Created fields. Where locks live, in S3, Azure, GCS and HCP Terraform. Stale or alive, check before acting. force-unlock safely, then run a plan. And interview questions, what they really ask.](../images/terraform-locking-issues/1796031142675-581290149.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a State Lock Actually Is

> 💡 **In one line**
> 
> A state lock is a small marker that Terraform creates in the backend before any operation that could write state, so that only one run can change a given state file at a time, and that it removes again when the run finishes.

If two people run `apply` against the same state at the same moment, both read the same starting state, both change real resources, and the one that writes last wins. The other run's changes vanish from state even though they exist in AWS. That is how teams end up with orphaned load balancers.

Locking prevents this. Every command that works with state, such as `plan`, `apply`, `destroy`, `import` and the `state` subcommands, asks the backend for the lock first. If someone else holds it, Terraform refuses to continue. A **locking issue** is any situation where that refusal blocks you: either a genuine second run is in progress, or a run died and left its lock behind.

---

## 2. Where the Lock Lives in Each Backend

You cannot debug a lock without knowing where to look for it. Each backend stores it differently.

| Backend | Where the lock lives | How you see it |
|---|---|---|
| S3 with use_lockfile | A `.tflock` object next to the state, same key plus the suffix | `aws s3 ls` on the state prefix |
| S3 with dynamodb_table (older setups) | An item in a DynamoDB table whose LockID is bucket/key | `aws dynamodb get-item` on that table |
| azurerm | A lease on the state blob in the storage container | `az storage blob show`, look at the lease state |
| gcs | A `default.tflock` object under the prefix, one per workspace | `gcloud storage ls` on the prefix |
| HCP Terraform | A workspace lock; runs queue one after another | The workspace page shows who locked it |
| local | An OS file lock plus `.terraform.tfstate.lock.info` | `ls -la` in the working directory |

Since Terraform 1.10 the S3 backend can lock with a lock file in the bucket itself by setting `use_lockfile = true`. HashiCorp has deprecated the DynamoDB option in favour of this, but many older projects still use it, so you will meet both.

```hcl
terraform {
  required_version = ">= 1.11.0"

  backend "s3" {
    bucket       = "shipfast-tfstate"
    key          = "prod/core/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*S3 backend with native locking. The lock object becomes `prod/core/terraform.tfstate.tflock` in the same bucket.*

---

## 3. How Locking Works During a Run

With S3 native locking, Terraform writes the lock object using a conditional request that only succeeds if the object does not already exist. If another run created it first, S3 answers with HTTP 412 Precondition Failed, and Terraform reports the lock error.

![The life of a lock in two rows. Top row: the run starts with plan or apply, then Terraform acquires the lock by creating the .tflock file, highlighted in yellow, then reads the latest terraform.tfstate. Bottom row: it calls cloud APIs to create, update or delete resources, writes the new state back to the bucket, and finally releases the lock by deleting the .tflock file, shown in black as the end of a healthy run.](../images/terraform-locking-issues/1796031144357-96008900.png)

*A healthy run always ends by deleting its own lock. A killed run never reaches that last box.*

If the process is killed, the machine loses power or a CI job hits its timeout, Terraform never releases the lock. The marker stays, and every future run sees a lock held by a run that no longer exists.

A single Ctrl+C is different. Terraform prints `Interrupt received. Please wait for Terraform to exit or data loss may occur. Gracefully shutting down...`, lets in flight API calls finish, writes state and releases the lock. Pressing Ctrl+C a second time forces an exit and is how many stale locks are born on laptops.

---

## 4. Reading the Lock Error

This is the exact error Charvi's second pipeline printed. It came from Terraform 1.17 with an S3 backend using `use_lockfile`; your IDs and times will differ.

```plaintext
Error: Error acquiring the state lock

Error message: operation error S3: PutObject, https response error
StatusCode: 412, RequestID: 7QK2M9X4TB1HZPWA, api error
PreconditionFailed: At least one of the pre-conditions you specified did
not hold
Lock Info:
  ID:        3f9c2e71-5a0d-8b4e-c217-9d6a40e8f1b3
  Path:      shipfast-tfstate/prod/core/terraform.tfstate
  Operation: OperationTypeApply
  Who:       runner@fv-az417-226
  Version:   1.17.2
  Created:   2026-11-27 12:40:12.418836 +0000 UTC
  Info:

Terraform acquires a state lock to protect the state from being written
by multiple users at the same time. Please resolve the issue above and try
again. For most commands, you can disable locking with the "-lock=false"
flag, but this is not recommended.
```

- **ID:** the lock ID. You need this exact value for `force-unlock`.
- **Operation:** `OperationTypeApply` or `OperationTypePlan`. A stale apply lock is more worrying than a stale plan lock, because an apply may have been halfway through changing resources.
- **Who:** user and hostname of the process that took the lock. `runner@fv-az...` is a GitHub hosted runner; a laptop shows something like `charvi@Charvis-MacBook-Air.local`.
- **Created:** when the lock was taken, always in UTC. 12:40 UTC is 6:10 PM IST, the moment the RDS job started.

---

## 5. Stale or Alive: Check Before You Act

The one rule of lock handling is simple: never remove a lock until you are sure the run that owns it is dead. Three checks settle it.

#### Look at the lock object itself

```bash
#!/usr/bin/env bash
set -euo pipefail

bucket="shipfast-tfstate"
key="prod/core/terraform.tfstate"

if aws s3api head-object --bucket "$bucket" --key "${key}.tflock" >/dev/null 2>&1; then
  aws s3 cp "s3://${bucket}/${key}.tflock" - | python3 -m json.tool
else
  echo "No lock file. The state is free."
fi
```

*check-lock.sh prints the lock contents if a lock exists. It only reads, so it is safe to run any time.*

```plaintext
{
    "ID": "3f9c2e71-5a0d-8b4e-c217-9d6a40e8f1b3",
    "Operation": "OperationTypeApply",
    "Info": "",
    "Who": "runner@fv-az417-226",
    "Version": "1.17.2",
    "Created": "2026-11-27T12:40:12.418836Z",
    "Path": "shipfast-tfstate/prod/core/terraform.tfstate"
}
```

#### Match it to a real run

- **CI runner:** open the Actions run that started at that time. If it shows *The job has exceeded the maximum execution time* or was cancelled, the process is gone.
- **A person:** the hostname tells you whose laptop. Message them and ask.
- **Age:** an apply lock from two hours ago with no matching running job is almost certainly stale.

> **Note**
> 
> A run sitting at the approval prompt holds the lock the whole time. Many lock errors in a team are just someone who typed `terraform apply`, saw the plan and went for chai.

---

## 6. Clearing a Stale Lock Safely

Once you are certain the owner is dead, `terraform force-unlock` removes the lock. It must run from the same working directory and workspace, with the same backend configuration, as the locked state.

```bash
cd infra/prod/core
terraform init -input=false
terraform force-unlock 3f9c2e71-5a0d-8b4e-c217-9d6a40e8f1b3
```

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

`-force` skips the prompt. The command only deletes the lock marker and repairs nothing, which is why the plan afterwards matters more than the unlock.

1. **Read the error:** copy the lock ID, Who and Created from the output.
2. **Prove the owner is dead:** find the CI run or the person and confirm nothing is still running.
3. **Tell the team:** one line in the infra channel saying you are unlocking prod core and why.
4. **Unlock:** `terraform force-unlock <ID>` from the right directory and workspace.
5. **Check the damage:** run `terraform plan` and read it fully before anyone applies anything.
6. **Fix the cause:** raise the CI timeout, add a concurrency group, or stop the habit that left the lock.

That is exactly what Charvi did on the replay. The lock was 22 minutes old and the Actions run showed it was killed at the timeout. AWS had kept working on the RDS change even after the runner died, so the plan afterwards refreshed the instance, found it already on the new class, and showed only the waiting security group change. Charvi applied that, and the partner was unblocked. Six minutes in total, and nobody touched `-lock=false`.

---

## 7. Preventing Stale Locks

Most stale locks come from CI, so most of the fixes live in the pipeline.

```yaml
name: terraform-prod-core

on:
  push:
    branches: [main]
    paths: ["infra/prod/core/**"]

concurrency:
  group: terraform-prod-core
  cancel-in-progress: false

permissions:
  contents: read
  id-token: write

jobs:
  apply:
    runs-on: ubuntu-24.04
    timeout-minutes: 90
    defaults:
      run:
        working-directory: infra/prod/core
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-ci
          aws-region: ap-south-1
      - run: terraform init -input=false
      - run: terraform apply -input=false -auto-approve -lock-timeout=10m
```

*.github/workflows/terraform-prod-core.yml, checked with actionlint.*

- **concurrency:** GitHub queues a second run for the same group instead of starting it in parallel, so two pipelines never fight over one state.
- **cancel-in-progress: false:** a newer push must not cancel a running apply. Cancelling mid apply is a direct way to create a stale lock.
- **timeout-minutes: 90:** longer than your slowest real apply. RDS class changes and EKS node group updates can take 30 to 60 minutes.
- **-lock-timeout=10m:** if the lock is busy, Terraform retries for up to 10 minutes instead of failing in 4 seconds.

Permissions matter too. With `use_lockfile` the CI role needs to create and delete the lock object. If `s3:DeleteObject` is missing, every apply succeeds but then fails with `Error releasing the state lock`, and the lock stays behind each time.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::shipfast-tfstate"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::shipfast-tfstate/prod/core/terraform.tfstate"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::shipfast-tfstate/prod/core/terraform.tfstate.tflock"
    }
  ]
}
```

*Minimum S3 permissions for state plus a native lock file.*

![Decision flow for a lock error, top to bottom. A state lock error, shown in black, stops your run. Next, read the Lock Info: Who, Operation and Created. Then the key question in yellow: is that run still alive? Check CI or ask the person. If yes, wait for it or use -lock-timeout. If no, because it was killed, run terraform force-unlock with the exact lock ID, also in yellow. That leads to terraform plan, shown in black, to see what the dead run left behind.](../images/terraform-locking-issues/1796031145565-802970916.png)

*The whole decision fits on a sticky note. The question in yellow is the one people skip.*

> 💡 **Why -lock=false is the wrong shortcut**
> 
> Turning locking off does not remove anyone's lock. It just lets your run ignore it. If the other run is alive, you now have two writers on one state, which is the exact corruption locking exists to prevent. If it is dead, force-unlock is the honest fix and takes the same ten seconds.

---

## 8. Common Myths

**✅ Pros**

- Reality: most lock errors are a run waiting at a prompt or a killed CI job, not a Terraform bug.
- Reality: force-unlock only removes the marker; you still need a plan to see what the dead run left.
- Reality: -lock-timeout makes queued runs wait politely instead of failing instantly.
- Reality: S3 can lock on its own with use_lockfile; a DynamoDB table is no longer needed.

**❌ Cons**

- Myth: a lock error means the state file is corrupted.
- Myth: force-unlock fixes whatever the interrupted apply broke.
- Myth: if a lock is busy, the only option is to fail and retry by hand.
- Myth: you always need DynamoDB for locking with the S3 backend.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running with -lock=false to get unblocked | Two writers on one state; resources vanish from state | Find the owner, then force-unlock if it is dead |
| Force-unlocking without checking Who | You break a colleague's apply that was still running | Match the lock to a CI run or a person first |
| CI timeout shorter than the slowest apply | Long RDS or EKS changes leave a lock every time | Set timeout-minutes above your real worst case |
| cancel-in-progress: true on apply jobs | A new push kills a running apply mid change | Queue applies with cancel-in-progress set to false |
| Applying right after an unlock | You build on state that misses the dead run's changes | Run terraform plan and read it fully first |
| Role without s3:DeleteObject on the lock | Every run fails to release its lock | Grant Get, Put and Delete on the .tflock key |

---

## 10. Interview Questions on This Topic

Lock questions are a favourite in Terraform rounds because they test whether you have actually run Terraform in a team.

| Question | What a strong answer includes |
|---|---|
| Why does Terraform lock state? | Prevents concurrent writes that lose resources from state |
| How do you handle Error acquiring the state lock? | Read Lock Info, confirm owner is dead, force-unlock with ID, then plan |
| How does S3 locking work today? | use_lockfile writes a .tflock object with a conditional put; DynamoDB is deprecated |
| How do you stop stale locks in CI? | Concurrency groups, no cancel in progress, realistic timeouts, -lock-timeout |
| Is -lock=false ever okay? | Almost never on shared state; it bypasses protection rather than fixing anything |

#### A weak answer and a strong one

> If the state is locked I run terraform force-unlock and then apply again.

> First I read the Lock Info: the ID, who took it and when. I match that to a CI run or a person and only force-unlock once I know the owner is dead. Then I run a plan before any apply, because a killed apply can leave real changes that never reached state. When a 30 minute CI timeout kept killing RDS changes, we raised it to 90 minutes and added a concurrency group, and stale locks stopped.

---

## 11. Try This Today

You can see a real lock error on your own laptop in about ten minutes with no cloud account, using only the local backend.

```hcl
resource "terraform_data" "slow" {
  provisioner "local-exec" {
    command = "sleep 60"
  }
}
```

*main.tf in an empty folder. The provisioner keeps apply busy for a minute.*

- **Terminal one:** run `terraform init`, then `terraform apply -auto-approve`.
- **While it sleeps:** run `cat .terraform.tfstate.lock.info` to see the lock as JSON.
- **Terminal two:** run `terraform plan` and read the *Error acquiring the state lock* output. On the local backend the error message is `resource temporarily unavailable`.
- **Then:** run `terraform plan -lock-timeout=90s` and watch it wait until the apply finishes instead of failing.

---

## 12. Key Takeaways

- A state lock lets only one run write a state at a time; a lock error means Terraform is protecting you.
- Stale locks come from runs that died before releasing the lock, mostly killed CI jobs and double Ctrl+C.
- Read ID, Who, Operation and Created, and prove the owner is dead before using force-unlock.
- force-unlock removes only the marker, so always run a plan afterwards before any apply.
- Prevent locks with use_lockfile, concurrency groups, realistic timeouts and -lock-timeout, never with -lock=false.
- Next up is **Failed Apply**, which shows how to recover when an apply stops halfway and leaves real resources and state out of step.
