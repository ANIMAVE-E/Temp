# Backend Errors

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-backend-errors

Kartik was a platform engineer at a payroll software company in Bengaluru whose product paid salaries for 2,800 client companies. On the last working day of the month, payroll night, the team needed one small change: a bigger ECS task size for the salary slip generator. Earlier that week someone had reorganised the Terraform repository and changed the S3 state key from `prod/terraform.tfstate` to `payroll/prod/terraform.tfstate`. At 11:15 PM the GitHub Actions job failed with `Backend initialization required`.

A teammate tried to help. They ran `terraform init -reconfigure` on a laptop, then `terraform plan`, and posted the result in Slack: `Plan: 64 to add, 0 to change, 0 to destroy`. Sixty four resources, including the RDS database and the load balancer, that already existed and were serving traffic. Kartik saw it at 11:40 PM and typed one word: STOP. Nothing had been applied, but it was close. This lesson explains every backend error in that night and the safe way out of each.

![Map of this topic. At the top is Backend Errors. Below it are six parts: what a backend error is, when state cannot be reached. Reconfigure versus migrate, the dangerous choice. Init required, when the block changed. Access errors, covering credentials, 403 and a missing bucket. Block mistakes, such as variables and typos. And interview questions, what they really ask.](../images/terraform-backend-errors/1796032275771-792767704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backend Error Is

> 💡 **In one line**
> 
> A backend error is Terraform failing to set up, reach, read or write the place where state is stored, such as an S3 bucket, an Azure storage container, a GCS bucket or HCP Terraform, before it can plan anything.

The **backend** decides where `terraform.tfstate` lives. State is Terraform's memory of which real resources it manages. If Terraform cannot read the right state, it either stops, or worse, it reads an empty state and decides everything must be created again.

That second case is why backend errors deserve more care than any other Terraform error. A provider error or a variable error stops the run. A backend mistake can produce a perfectly valid plan that is completely wrong, exactly like the 64 resources in Kartik's Slack channel.

---

## 2. What init Does With a Backend

Backend errors make sense once you know what `terraform init` does with the backend block.

![Steps terraform init takes with a backend, in two rows. First row: read the backend block plus any -backend-config values. Find credentials from environment variables, a profile or an OIDC role. Reach the bucket and key, highlighted in yellow, which means listing and reading the state. Second row: save the backend settings in the .terraform folder. Finally, plan reads state from the same key.](../images/terraform-backend-errors/1796032276472-707074130.png)

*Each step can fail on its own, and the error message tells you which one.*

| Step | Typical error | Usual cause |
|---|---|---|
| Read the block | Variables not allowed, Unsupported argument | var.x in the block, a misspelt argument |
| Compare with saved settings | Backend initialization required | The block changed since the last init |
| Find credentials | No valid credential sources found | No role or keys in this shell or runner |
| Reach bucket and key | S3 bucket does not exist, AccessDenied | Wrong name or region, missing IAM permission |
| Read state | Checksum mismatch, newer state version | Old DynamoDB digest, older Terraform binary |

Init stores the resolved settings in `.terraform/terraform.tfstate` inside your working folder. That small file is not your infrastructure state; it only remembers which backend this folder was set up for.

---

## 3. Backend Changed: reconfigure or migrate-state

When the backend block no longer matches what init saved, every other command refuses to run. With Terraform 1.17 the plan stops like this:

```plaintext
Error: Backend initialization required, please run "terraform init"

Reason: Backend configuration block has changed

The "backend" is the interface that Terraform uses to store state,
perform operations, etc. If this message is showing up, it means that the
Terraform configuration you're using is using a custom configuration for
the Terraform backend.

Changes to backend configurations require reinitialization. This allows
Terraform to set up the new configuration, copy existing state, etc. Please
run
"terraform init" with either the "-reconfigure" or "-migrate-state" flags to
use the current configuration.
```

On a fresh CI runner the reason line says `Initial configuration of the requested backend "s3"` instead, which just means init has not run yet. Plain `terraform init` in an existing folder gives a sharper message:

```plaintext
Error: Backend configuration changed

A change in the backend configuration has been detected, which may require
migrating existing state.

If you wish to attempt automatic migration of the state, run "terraform init
-migrate-state".
If you wish to store the current configuration with no changes to the state,
run "terraform init -reconfigure".
```

This is the most important choice in this lesson. The two flags do very different things.

|  | init -migrate-state | init -reconfigure |
|---|---|---|
| What it does | Copies state from the old location to the new one | Forgets the old location and uses the new one as is |
| Use it when | You moved the key, bucket or backend type | State already exists at the new location |
| If the new key is empty | It fills it with your existing state | Terraform sees zero resources and plans to create all |
| Old state | Left in place at the old key | Left in place, and now ignored |

Kartik's teammate picked `-reconfigure`. The new key was empty, so the plan wanted to create all 64 resources again. With `-migrate-state`, Terraform asks before copying; type `yes`, or pass `-force-copy` in automation:

```plaintext
Initializing the backend...
Backend configuration changed!

Terraform has detected that the configuration specified for the backend
has changed. Terraform will now check for existing state in the backends.
Do you want to copy existing state to the new backend?
  Pre-existing state was found while migrating the previous "s3" backend to the
  newly configured "s3" backend. No existing state was found in the newly
  configured "s3" backend. Do you want to copy this state to the new "s3"
  backend? Enter "yes" to copy and "no" to start with an empty state.

  Enter a value: yes

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
```

> **Note**
> 
> After any backend change, the very next command is `terraform plan`, and the answer you want is `No changes. Your infrastructure matches the configuration.` A plan full of creates after a backend change means Terraform is reading the wrong or an empty state. Stop there.

---

## 4. Mistakes Inside the Backend Block

The backend block is read before variables exist, so it follows stricter rules than the rest of your code.

#### Variables not allowed

```plaintext
Error: Variables not allowed

  on main.tf line 7, in terraform:
   7:     bucket       = "acme-tfstate-${var.env}"

Variables may not be used here.
```

You cannot use `var` or `local` values in a backend block. Use **partial configuration** instead: leave the changing values out of the block and pass them at init time.

#### A misspelt argument

```plaintext
Error: Unsupported argument

  on main.tf line 6, in terraform:
   6:     use_lock_file  = true

An argument named "use_lock_file" is not expected here. Did you mean
"use_lockfile"?
```

#### The clean pattern: one tfbackend file per environment

```hcl
terraform {
  backend "s3" {}
}
```

*backend.tf: an empty s3 block. Every value comes from the file passed at init.*

```hcl
bucket       = "payrollco-tfstate-prod"
key          = "payroll/prod/terraform.tfstate"
region       = "ap-south-1"
encrypt      = true
use_lockfile = true
```

*prod.s3.tfbackend: use_lockfile turns on S3 native locking, which replaced the old dynamodb_table setting from Terraform 1.11.*

```bash
terraform init -backend-config=prod.s3.tfbackend
```

Each environment gets its own file, the same `backend.tf` stays in every folder, and nobody edits the block by hand on a busy night.

---

## 5. Access Errors: Credentials, Missing Bucket, 403

These happen when init actually tries to reach the bucket. With no AWS identity at all, the S3 backend fails like this:

```plaintext
Error: No valid credential sources found

Please see https://developer.hashicorp.com/terraform/language/backend/s3
for more information about providing credentials.

Error: failed to refresh cached credentials, no EC2 IMDS role found,
operation error ec2imds: GetMetadata, request canceled, context deadline exceeded
```

A wrong bucket name or a typo in the region gives a missing bucket error. The request IDs will differ on your machine:

```plaintext
Error: Failed to get existing workspaces: S3 bucket "payrollco-tfstate-prd" does not exist.

The referenced S3 bucket must have been previously created. If the S3 bucket
was created within the last minute, please wait for a minute or two and try
again.
```

That night Kartik hit a third one. The CI role's policy only allowed the old key path, so after the move it got `api error AccessDenied` on the new key. Three quick commands narrow down any access error:

```bash
aws sts get-caller-identity
aws s3api head-bucket --bucket payrollco-tfstate-prod
aws s3 ls s3://payrollco-tfstate-prod/ --recursive | grep tfstate
```

*Who am I, can I see the bucket, and which state files exist in it.*

```plaintext
{
    "UserId": "AROAXXXXXXXXXXXXXXXXX:GitHubActions",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/gha-terraform/GitHubActions"
}
{
    "BucketRegion": "ap-south-1",
    "AccessPointAlias": false
}
2026-11-25 18:42:10     412873 prod/terraform.tfstate
```

The listing gave the game away: the only state file was still at the old key. The role needs these permissions on the new one. With `use_lockfile`, it also needs to create and delete the `.tflock` object next to the state:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::payrollco-tfstate-prod"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": "arn:aws:s3:::payrollco-tfstate-prod/payroll/prod/terraform.tfstate"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::payrollco-tfstate-prod/payroll/prod/terraform.tfstate.tflock"
    }
  ]
}
```

*The minimum IAM policy for one S3 state key with native locking. Add kms permissions too if the bucket uses a customer managed KMS key.*

---

## 6. State Read Errors

Sometimes Terraform reaches the bucket but the state it finds is not what it expects.

| Symptom | Real cause | Safe fix |
|---|---|---|
| Plan wants to create everything, no error | Wrong key, wrong bucket or wrong workspace | Check the key and run terraform workspace show |
| state snapshot was created by a newer Terraform | Someone applied with a newer binary | Upgrade your Terraform to at least that version |
| checksum does not match the one stored in DynamoDB | Legacy DynamoDB digest out of step with S3 | Wait and retry, then fix the digest or move to use_lockfile |
| Error acquiring the state lock | Another run holds the lock | Covered in the next lesson |

Workspaces are a common surprise. With the S3 backend, any workspace other than `default` is stored under `env:/WORKSPACE/` plus your key. If you are in the wrong workspace, Terraform reads an empty state without any error at all. `terraform workspace show` takes one second and rules it out.

---

## 7. Kartik's Payroll Night, Replayed Properly

Here is the same night once the team knows the rules. The real fix took 12 minutes.

![Decision flow for a backend error. It starts with a backend error where init or plan stops. Then a yellow decision: did the backend change, compared with the last init? If yes and state should move, run terraform init -migrate-state to copy the old state across. If yes and the state is already there at the new location, run terraform init -reconfigure, only after checking the key. If no, it is an access problem with the identity, bucket or policy. All three paths end with terraform plan, where you expect no changes.](../images/terraform-backend-errors/1796032277181-317728898.png)

*One question decides between migrate and reconfigure. The plan afterwards proves you chose right.*

1. **Stop the wrong plan:** nobody applies a plan that creates resources which already exist.
2. **Find where state really is:** `aws s3 ls` showed the state only at `prod/terraform.tfstate`.
3. **Fix the permission:** added the new key and its `.tflock` object to the CI role's policy.
4. **Move the state properly:** pointed the backend back at the old key, ran a clean init, then switched to the new key and ran `terraform init -migrate-state`.
5. **Prove it:** `terraform state list | wc -l` printed 64, and `terraform plan` showed only the ECS task size change.
6. **Apply and clean up later:** applied at 11:58 PM, and kept the old state object for a week thanks to bucket versioning before deleting it.

> 💡 **The rule Kartik wrote on the team wiki**
> 
> A backend change is a state migration, not a config edit. It gets its own pull request, someone runs init -migrate-state once, and the plan that follows must say No changes before anything else is merged.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: -reconfigure ignores old state, so it is only safe when state already sits at the new location.
- Reality: backend blocks cannot use variables; partial configuration files solve this cleanly.
- Reality: a plan with no error can still be reading the wrong state, so always check the counts.
- Reality: bucket versioning turns most backend accidents into a quick restore.

**❌ Cons**

- Myth: -reconfigure and -migrate-state are two ways of doing the same thing.
- Myth: you can pick the state bucket with var.env like any other value.
- Myth: if init succeeds, the backend is set up correctly.
- Myth: once state is in S3, nothing can go wrong with it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running -reconfigure to make the error go away | Terraform reads an empty state and plans to create everything | Use -migrate-state when state needs to move |
| Changing the key in the same PR as other changes | Reviewers miss the state move | Give backend changes their own PR |
| IAM policy scoped to the old key only | AccessDenied after a key move | Update the policy before moving state |
| Committing .terraform to Git | Other machines inherit stale backend settings | Ignore .terraform; commit only the lock file |
| State bucket without versioning | A bad write cannot be undone | Turn on versioning and encryption from day one |

---

## 10. Interview Questions on This Topic

Backend questions separate people who used Terraform alone from people who ran it with a team.

| Question | What a strong answer includes |
|---|---|
| -reconfigure vs -migrate-state? | Migrate copies state to the new location; reconfigure ignores old state and can plan to recreate everything |
| Why can't a backend block use variables? | It is read before variables are evaluated; use -backend-config files |
| Init fails with AccessDenied on S3. Steps? | sts get-caller-identity, head-bucket, check ListBucket and object permissions |
| Plan suddenly wants to create everything. Why? | Wrong key, bucket or workspace, or an unmigrated backend change |
| How do you lock state on S3 today? | use_lockfile = true, with dynamodb_table deprecated |

#### A weak answer and a strong one

> If init says the backend changed, I run init with -reconfigure and continue.

> I first ask whether state needs to move. If it does, I run init -migrate-state so Terraform copies it, and if it is already at the new key I use -reconfigure. Either way the next plan must say No changes. On payroll night our team caught a -reconfigure that planned 64 creates, migrated properly, and made backend changes their own pull request after that.

---

## 11. Try This Today

You can practise every dangerous case with the local backend. It is free and takes about 15 minutes.

- **Set up:** create a folder with `backend "local" { path = "state/old.tfstate" }` and one `terraform_data` resource, then run `terraform init` and `terraform apply`.
- **Change it:** edit the path to `state/new.tfstate` and run `terraform plan` to see Backend initialization required.
- **Do it wrong:** run `terraform init -reconfigure` and `terraform plan`. Notice it wants to add the resource again.
- **Do it right:** point back to the old path, run `terraform init -reconfigure`, change to the new path and run `terraform init -migrate-state`. The plan now says No changes.
- **Break the block:** put `${var.env}` in the path and read the Variables not allowed error.

---

## 12. Key Takeaways

- A backend error means Terraform cannot set up, reach or read the state it needs.
- -migrate-state copies state to the new location; -reconfigure ignores the old one.
- Backend blocks cannot use variables, so use per environment .tfbackend files.
- For access errors, check identity, bucket and IAM permissions on the key and its .tflock.
- After any backend change, the next plan must say No changes.
- Next up is **Locking Issues**, which covers how state locks work, how to read a lock error and when force-unlock is safe.
