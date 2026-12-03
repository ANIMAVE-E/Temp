# State Conflicts

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-conflicts

Yuvan was the only platform engineer at a cloud kitchen delivery company in Hyderabad. The production network for 40 kitchens lived in one Terraform stack with 140 resources, and its state sat in an S3 bucket. Three years earlier someone had removed the DynamoDB lock table during a cost cleanup, and nobody noticed, because applies were rare and slow.

One Tuesday at 6:40 PM two pull requests merged within 90 seconds of each other. One added a second NAT gateway in ap-south-1b. The other changed the RDS backup window. Both GitHub Actions runs started, both read the same state, and both applied. The next morning a plan wanted to create a NAT gateway that was already running. A teammate applied it, and the company paid for two NAT gateways for nine days, about ₹1,000 of pure waste, plus a lost afternoon working out why Terraform had "forgotten" a resource. This topic is about that kind of failure: what a state conflict is, how locks stop it, and how to recover when it has already happened.

![Map of this topic. At the top is State Conflicts in a black box. Below it are six parts in two rows inside a dashed box. Top row: what a conflict is, two writers and one state, in yellow. Lost updates, the last write wins. Locks and lock errors, use_lockfile and force-unlock. Bottom row: recovering lost state with S3 versions and import, in yellow. CI concurrency, one run per stack. And interview questions, what they really ask, in grey.](../images/terraform-state-conflicts/1796031145731-930164743.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a State Conflict Really Is

> 💡 **In one line**
> 
> A state conflict happens when two Terraform operations read or write the same state at the same time, so one of them works from an old picture of the world or silently overwrites what the other just recorded.

Terraform state is a JSON file that maps every resource address in your code, like `aws_nat_gateway.az_b`, to a real object ID in the cloud, like `nat-0f3b2a9c71d4e5a62`. Every plan starts by reading this file, and every apply ends by writing a new version of it.

A conflict shows up in a few forms:

- **Lost update:** two applies both finish and the second write replaces the first, so resources exist in the cloud but not in state.
- **Lock error:** a run cannot start because another run, or a crashed one, still holds the lock.
- **Stale plan:** a saved plan file was made from an older state and Terraform refuses to apply it.
- **Serial or lineage mismatch:** someone tries to push a state file that is older than, or unrelated to, the one in the backend.

Only the first one is dangerous. The other three are Terraform protecting you, and the rest of this lesson treats them that way.

---

## 2. How Two Runs Overwrite Each Other

Every state file carries a **serial**, a number that goes up by one each time the state changes, and a **lineage**, a random ID set when the state was first created. Without a lock, the backend accepts any write. Here is exactly what happened to Yuvan's stack.

![Lost update flow. Run A reads state at serial 41, then run A writes serial 42 that includes the new NAT gateway. Run B also reads state at serial 41, then run B writes later with its own serial 42 that has no NAT gateway, shown in yellow. A dotted arrow labelled overwritten by goes from run A's write to run B's write. Final box in black: the NAT gateway runs in AWS but the state has forgotten it.](../images/terraform-state-conflicts/1796031151256-936402972.png)

*Without a lock, the backend keeps whichever write arrives last.*

Run A created the NAT gateway and saved serial 42. Forty seconds later run B, which only changed RDS, saved its own serial 42 built from the old serial 41. Run B's file had never heard of the NAT gateway, so the record vanished. The NAT gateway was fine in AWS, but Terraform had no memory of it, so the next plan proposed creating it again.

> **Note**
> 
> Resources with unique names, like S3 buckets or IAM roles, fail loudly on the second create with errors such as BucketAlreadyOwnedByYou or EntityAlreadyExists. Resources without unique names, like NAT gateways, EC2 instances and Elastic IPs, get duplicated quietly.

---

## 3. Locking: The First Line of Defence

A lock makes the backend refuse a second writer. On Terraform 1.11 and later, the S3 backend can lock with a small object next to the state file. Yuvan added one line and a version constraint.

```hcl
terraform {
  required_version = ">= 1.11"

  backend "s3" {
    bucket       = "tiffinrun-tfstate-prod"
    key          = "network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*`use_lockfile = true` turns on S3 native locking. Run `terraform init -reconfigure` after changing backend settings.*

Before every operation that can write state, Terraform tries to create `network/terraform.tfstate.tflock` with a conditional write that only succeeds if the object does not exist yet. S3 guarantees only one writer wins.

![Lock flow from top to bottom. terraform apply starts. It tries to create the .tflock object with a conditional S3 write, shown in yellow. If the write succeeds, the run holds the lock, then refreshes, plans and applies, and finally saves state and deletes the .tflock object, shown in black. If the object already exists, the lock is busy, Terraform retries until the lock timeout, and then fails clearly and prints the Lock Info, shown in grey.](../images/terraform-state-conflicts/1796031152208-865186317.png)

*The lock turns a silent overwrite into a clear, early failure.*

Every common backend locks in its own way.

| Backend | How it locks | What to watch |
|---|---|---|
| local | Operating system file lock on terraform.tfstate | Only protects one machine; never share local state |
| s3 | use_lockfile creates a .tflock object (1.11 and later) | dynamodb_table still works but is deprecated |
| azurerm | A lease on the state blob | A broken lease can be cleared with force-unlock |
| gcs | A .tflock object next to the state | Needs storage.objects.create and delete permissions |
| HCP Terraform | The workspace is locked and runs are queued | Manual locks from the UI also block runs |

---

## 4. Reading a Lock Error and Using force-unlock

With the lock in place, a second run gets this instead of corrupting state. The output below is what a run sees on Terraform 1.17 with S3 locking; IDs and times will differ.

```bash
terraform apply -lock-timeout=10m
```

```plaintext
Acquiring state lock. This may take a few moments...
╷
│ Error: Error acquiring the state lock
│
│ Error message: operation error S3: PutObject, https response error
│ StatusCode: 412, RequestID: 8XK2M4B7Q1ZP9D3A, api error
│ PreconditionFailed: At least one of the pre-conditions you specified did
│ not hold
│ Lock Info:
│   ID:        6c1f3e8a-2b4d-4f70-9a5e-d3c8b2f4a716
│   Path:      tiffinrun-tfstate-prod/network/terraform.tfstate
│   Operation: OperationTypeApply
│   Who:       runner@fv-az1432-118
│   Version:   1.17.2
│   Created:   2026-11-17 13:10:07.218334 +0000 UTC
│   Info:
│
│ Terraform acquires a state lock to protect the state from being written
│ by multiple users at the same time. Please resolve the issue above and try
│ again. For most commands, you can disable locking with the "-lock=false"
│ flag, but this is not recommended.
╵
```

- **Who:** the user and host holding the lock. Here it is a GitHub hosted runner, so check the Actions tab first.
- **Operation:** what that run was doing: OperationTypeApply, OperationTypePlan and so on.
- **Created:** when the lock was taken, always in UTC. A lock from two minutes ago is a live run; a lock from yesterday is probably a crashed one.
- **-lock-timeout=10m:** tells Terraform to keep retrying for up to ten minutes instead of failing on the first try.

If, and only if, you have confirmed the holder is dead, for example the runner was cancelled mid apply, remove the lock by its ID.

```bash
terraform force-unlock 6c1f3e8a-2b4d-4f70-9a5e-d3c8b2f4a716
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

---

## 5. Serial, Lineage and Stale Plans

You can look at the serial and lineage yourself. This is read only and safe on production.

```bash
terraform state pull | jq '{serial, lineage, terraform_version}'
```

```plaintext
{
  "serial": 43,
  "lineage": "5d1e7c0a-93b2-4f6e-8a41-0c2b7d9e6f15",
  "terraform_version": "1.17.2"
}
```

Terraform uses these two values to refuse dangerous writes. If you save a plan with `-out=tfplan` and someone else applies before you, your plan is built on old state, and Terraform stops you:

```plaintext
╷
│ Error: Saved plan is stale
│
│ The given plan file can no longer be applied because the state was changed
│ by another operation after the plan was created.
╵
```

The fix is simple: run the plan again and review it again. Similarly, `terraform state push` refuses a file with a lower serial or a different lineage, with messages like *cannot import state with serial 41 over newer state with serial 43*. The `-force` flag skips that check. Treat it like `rm -rf`: it is how teams turn a small conflict into a big one.

---

## 6. Stopping Conflicts Before They Start in CI

Locks catch collisions. Better still is never colliding. In GitHub Actions a `concurrency` group makes runs for one stack wait in line.

```yaml
name: terraform-prod-network

on:
  push:
    branches: [main]
    paths: ["infra/prod/network/**"]

concurrency:
  group: terraform-prod-network
  cancel-in-progress: false

permissions:
  contents: read
  id-token: write

jobs:
  apply:
    runs-on: ubuntu-24.04
    defaults:
      run:
        working-directory: infra/prod/network
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-prod
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - run: terraform init -input=false
      - run: terraform plan -input=false -lock-timeout=10m -out=tfplan
      - run: terraform apply -input=false -lock-timeout=10m tfplan
```

*.github/workflows/terraform-prod-network.yml*

- **concurrency.group:** one name per state file. Two stacks can still run in parallel because they have different groups.
- **cancel-in-progress: false:** never kill a running apply halfway. A half finished apply is a classic source of stale locks.
- **Pending runs:** GitHub keeps at most one waiting run per group and cancels older waiting ones. That is fine here, because the newest commit on main already contains the older changes.
- **Plan then apply the saved file:** the apply uses exactly what was planned, and the stale plan check protects it.

Laptops should only run `terraform plan` against production, through a read only role.

---

## 7. Recovering After a Lost Write

Yuvan still had to clean up the original mess. The state bucket had versioning on, so run A's lost write was still there as an older object version. The plan: find what run A knew and the current state did not, then import it back.

```bash
#!/usr/bin/env bash
set -euo pipefail

BUCKET="tiffinrun-tfstate-prod"
KEY="network/terraform.tfstate"

aws s3api list-object-versions --bucket "$BUCKET" --prefix "$KEY" \
  --query 'Versions[0:3].[VersionId,LastModified,Size]' --output table

aws s3api get-object --bucket "$BUCKET" --key "$KEY" \
  --version-id "$1" run-a.tfstate > /dev/null
aws s3api get-object --bucket "$BUCKET" --key "$KEY" current.tfstate > /dev/null

jq -r '.resources[] | select(.mode == "managed") | "\(.type).\(.name)"' run-a.tfstate | sort > run-a.txt
jq -r '.resources[] | select(.mode == "managed") | "\(.type).\(.name)"' current.tfstate | sort > current.txt
comm -23 run-a.txt current.txt
```

*find-lost.sh: pass the version ID of run A's write. It only reads from S3 and never changes state.*

```plaintext
-------------------------------------------------------------------------------------
|                                 ListObjectVersions                                |
+-----------------------------------+-----------------------------+-----------------+
|  Lq0R7uXk2bQ9Wm4tYz8cFhA1nJs3Vd6E |  2026-11-11T13:11:52+00:00  |  412806         |
|  Pp3KfT9vZq1Xy7Lm2Bn8Rc4Ws6Hd0Ja5 |  2026-11-11T13:11:12+00:00  |  414377         |
|  Gh5Ns2Wq8Ty1Uz4Ib7Ox3Kc9Lv6Md0Pe |  2026-11-08T05:42:30+00:00  |  411960         |
+-----------------------------------+-----------------------------+-----------------+
aws_eip.nat_b
aws_nat_gateway.az_b
```

The newest version is run B's write. The one 40 seconds older is run A's, and it is slightly bigger because it holds two extra resources. Instead of hand editing JSON, Yuvan used `import` blocks so the fix went through review like any other change.

```hcl
import {
  to = aws_eip.nat_b
  id = "eipalloc-07c4d1e9b2a6f3058"
}

import {
  to = aws_nat_gateway.az_b
  id = "nat-0f3b2a9c71d4e5a62"
}
```

*IDs come from the old state file or the AWS console. Delete these blocks after the apply.*

```plaintext
Plan: 2 to import, 0 to add, 0 to change, 0 to destroy.
```

Finally Yuvan deleted the duplicate NAT gateway that had been created by the second apply, after confirming no route table pointed at it.

#### Two weeks later, replayed properly

Two weeks later two pull requests merged within a minute again. This time it went like this:

1. **Queue:** the second workflow run showed *Waiting* because the concurrency group was busy.
2. **Lock:** run A took the .tflock object, applied the new subnet and saved state at serial 46.
3. **Release:** run A deleted the lock and finished in 3 minutes 10 seconds.
4. **Fresh read:** run B started, read serial 46 and planned only its own security group change.
5. **Clean finish:** run B saved serial 47. A plan afterwards said *No changes*.
6. **Safety net:** bucket versioning kept every older state in case anything went wrong anyway.

> 💡 **What changed**
> 
> Terraform did not get smarter. Yuvan made sure only one writer could ever touch the state at a time, at two levels: the pipeline queues runs, and the backend lock rejects anything that slips past the queue.

---

## 8. Common Myths

**✅ Pros**

- Reality: remote state alone does not lock. You need use_lockfile, DynamoDB, a blob lease or a platform that queues runs.
- Reality: force-unlock is safe only after you prove the lock holder is dead.
- Reality: a stale plan error is Terraform protecting you; just plan again.
- Reality: versioning on the state bucket is what makes recovery possible at all.

**❌ Cons**

- Myth: moving state to S3 automatically solves conflicts.
- Myth: if a lock error appears, force-unlock it and carry on.
- Myth: a stale plan means the state file is corrupted.
- Myth: state is tiny, so versioning the bucket is not worth it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running with -lock=false to get past an error | Two writers again, so the lost update returns | Find the lock holder and wait or force-unlock properly |
| Force unlocking a live run | Two applies write state at once | Check Who and Created, then the CI run, before unlocking |
| Using state push -force | An older file overwrites newer state | Restore by importing, or copy an S3 version after review |
| Applying from laptops and CI | Runs collide outside the queue | Laptops plan only; CI applies |
| Cancelling an apply mid run | Stale lock and partly created resources | Use cancel-in-progress: false and let it finish |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is state locking and why does it matter? | One writer at a time, how the backend enforces it, what happens without it |
| How does S3 locking work today? | use_lockfile, a .tflock object created with a conditional write, DynamoDB deprecated |
| When would you use force-unlock? | Only after proving the holder is dead, using the Lock Info and CI history |
| What do serial and lineage do? | Serial orders versions, lineage identifies the state; push refuses mismatches |
| A resource exists in AWS but not in state. What now? | Find it in old state versions, import it, never just apply again |

#### A weak answer and a strong one

> If two people apply together the state can get corrupted, so we use DynamoDB to lock it and force-unlock if it gets stuck.

> A conflict is two writers on one state, and the danger is a lost update where the last write wins. On S3 we set use_lockfile, so Terraform creates a .tflock object with a conditional write, and our pipeline has a concurrency group per stack so runs queue. Force-unlock is a last step after I check the Lock Info and confirm the runner is dead. When we once lost a NAT gateway from state, I compared S3 versions of the state and brought it back with import blocks.

---

## 11. Try This Today

You can reproduce a lock conflict on your laptop for free with the local backend and no cloud account.

- **Set up:** create a folder with a `terraform_data` resource and a `local-exec` provisioner that runs `sleep 60`, then run `terraform init`.
- **Collide:** run `terraform apply -auto-approve` in one terminal and, while it sleeps, run it again in a second terminal. Read the lock error and its Lock Info.
- **Wait instead:** repeat with `-lock-timeout=2m` in the second terminal and watch it wait and then succeed.
- **Inspect:** run `terraform state pull | jq .serial` before and after to see the serial increase.

---

## 12. Key Takeaways

- A state conflict is two operations touching one state at once; the dangerous form is a lost update.
- On S3, use_lockfile with Terraform 1.11 or later gives you a lock with no extra service.
- Lock errors, stale plans and serial checks are protection, not bugs.
- Queue runs per stack in CI and keep laptops to plan only.
- Bucket versioning plus import blocks lets you recover a lost write without hand editing JSON.
- Next up is **Drift Detection**, which shows how to catch changes made outside Terraform before they surprise your next apply.
