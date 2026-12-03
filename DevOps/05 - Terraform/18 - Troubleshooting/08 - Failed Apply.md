# Failed Apply

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-failed-apply

Aarav ran infrastructure for an edtech company in Hyderabad that hosted mock tests for engineering entrance exams. Before the January season, the team needed a new exam stack in Mumbai: a VPC, a PostgreSQL database on RDS, a load balancer and four `c7i.2xlarge` workers to grade answer sheets for 2 lakh students. Aarav merged the Terraform code on a Thursday night and ran `terraform apply`. Twenty three resources were planned.

Eighteen minutes later the terminal filled with red. The VPC, subnets, the database and two workers were up, but workers three and four had failed with `VcpuLimitExceeded`. Aarav panicked, decided the environment was "half broken" and ran `terraform destroy` to start clean. Destroying and recreating the RDS instance alone took 25 minutes, the NAT gateway billed for the whole evening, and the second apply failed in exactly the same place. Three hours went into a problem that needed one quota request and one more apply.

![Map of this topic. At the top is Failed Apply. Below it are six parts: no rollback, state keeps what worked. Reading the error, type, address and line. Recovery routine, fix, plan and apply. Tainted resources, replace or untaint. errored.tfstate, push it and never re-apply. And interview questions, what they really ask.](../images/terraform-failed-apply/1796031352185-285101146.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Failed Apply Really Leaves Behind

> 💡 **In one line**
> 
> A failed apply is a run that stops partway, after some changes have already happened in the cloud, and because Terraform does not roll back, the state keeps a record of everything that succeeded so the next apply only has to finish the rest.

Terraform is **not transactional**. There is no undo for cloud API calls, so when worker three fails, Terraform does not delete the VPC and database it just made. It records them in state exactly as they are. That is good news. It means the half built environment is not broken, it is just unfinished.

The real risk after a failed apply is not the failure itself. It is what people do next: destroying everything, deleting resources by hand in the console, or rerunning blindly without fixing the cause.

> A failed apply is a bookmark, not a crash. Fix the reason it stopped and Terraform picks up from the bookmark.

---

## 2. What Happens Inside a Failed Apply

Terraform walks the dependency graph and runs up to 10 operations in parallel by default. When one of them returns an error, it stops starting new operations, waits for the ones already in flight, and then writes state.

![What happens inside a failed apply, in two rows. Top row: apply walks the dependency graph, up to 10 operations at once. The VPC, RDS database and 2 workers are created and recorded. Then worker 2  fails with VcpuLimitExceeded, highlighted in yellow. Bottom row: Terraform stops new work while running calls finish, writes state with every success saved, highlighted in yellow, and exits with an error, shown in black, with nothing rolled back.](../images/terraform-failed-apply/1796031353062-584717565.png)

*Successes are saved, failures are reported, nothing is undone.*

This is why the order of output lines can look odd. Other branches of the graph may finish after the error has already happened, and their *Creation complete* lines still count.

---

## 3. Reading the Error and Knowing Its Type

This is the end of Aarav's apply with AWS provider 6.x on Terraform 1.17. Request IDs and resource IDs will differ for you.

```plaintext
aws_db_instance.exams: Creation complete after 11m42s [id=db-7KQ2XH4ZP3M6TBNA]
aws_instance.worker[0]: Creation complete after 13s [id=i-0a4f2c9e81b7d3c56]
aws_instance.worker[1]: Creation complete after 14s [id=i-06e1b8d4a2f9c7e03]

Error: creating EC2 Instance: operation error EC2: RunInstances, https response
error StatusCode: 400, RequestID: 5c1e9a7b-3d2f-4e8a-b6c0-91d4f2a7e8b3, api
error VcpuLimitExceeded: You have requested more vCPU capacity than your
current vCPU limit of 32 allows for the instance bucket that the specified
instance type belongs to. Please visit
http://aws.amazon.com/contact-us/ec2-request to request an adjustment to
this limit.

  with aws_instance.worker[2],
  on workers.tf line 9, in resource "aws_instance" "worker":
   9: resource "aws_instance" "worker" {
```

- **The action:** `creating EC2 Instance` tells you which step failed: create, update, delete or a wait.
- **The API error code:** `VcpuLimitExceeded` is the fact to search and to fix. Everything around it is context.
- **The address:** `aws_instance.worker[2]` and the file and line tell you which block to look at.

Most failures fall into a handful of types, and each has a usual fix.

| Type | Typical error text | Usual fix |
|---|---|---|
| Quota or limit | VcpuLimitExceeded, AddressLimitExceeded | Request an increase in Service Quotas, then apply again |
| Permissions | AccessDenied, UnauthorizedOperation | Add the missing action to the role Terraform uses |
| Name already taken | BucketAlreadyExists, EntityAlreadyExists | Pick a unique name, or import the existing object |
| Bad input | InvalidParameterValue, InvalidParameterCombination | Fix the argument in code; plan cannot always catch it |
| Slow resource | timeout while waiting for state to become 'available' | Raise the resource's timeouts block, then apply again |
| Not ready yet | Invalid IAM instance profile right after creating it | Apply again; add depends_on if it keeps happening |

#### Check the quota before you apply again

```bash
aws service-quotas get-service-quota \
  --service-code ec2 \
  --quota-code L-1216C47A \
  --query 'Quota.[QuotaName,Value]' \
  --output text
```

*L-1216C47A is the vCPU quota for standard On-Demand instances, which includes the C family. It is read only.*

```plaintext
Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances	32.0
```

---

## 4. Tainted Resources

Sometimes the cloud object gets created but the step after it fails: a provisioner script exits non zero, or the provider times out waiting for the resource to become healthy. Terraform cannot trust that object, so it records it in state as **tainted**. The next plan replaces it.

```plaintext
  # aws_instance.worker[1] is tainted, so must be replaced
-/+ resource "aws_instance" "worker" {
      ~ id = "i-06e1b8d4a2f9c7e03" -> (known after apply)
        # (31 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

*A tainted resource shows -/+, destroy and then create replacement.*

- **Leave it:** if the object really is broken, let the next apply replace it. That is the default and usually right.
- **terraform untaint:** if you checked by hand and the object is healthy, `terraform untaint 'aws_instance.worker[1]'` clears the mark and the replacement disappears from the plan.
- **-replace:** the opposite case. `terraform apply -replace='aws_instance.worker[1]'` forces a replacement of an object that is not tainted but you know is bad. It replaces the old `terraform taint` command.

```plaintext
Resource instance aws_instance.worker[1] has been successfully untainted.
```

---

## 5. When State Itself Fails to Save

The worst kind of failed apply is when changes succeed but Terraform cannot write state to the backend afterwards. A common cause is a CI role session that expired during a long apply. Terraform then saves the state locally so nothing is lost.

```plaintext
Error: Failed to save state

Error saving state: failed to upload state: operation error S3: PutObject,
https response error StatusCode: 400, api error ExpiredToken: The provided
token has expired.

Error: Failed to persist state to backend

The error shown above has prevented Terraform from writing the updated state
to the configured backend. To allow for recovery, the state has been written
to the file "errored.tfstate" in the current working directory.

Running "terraform apply" again at this point will create a forked state,
making it harder to recover.

To retry writing this state, use the following command:
    terraform state push errored.tfstate
```

Follow the message literally. Get fresh credentials, run `terraform state push errored.tfstate`, and only then plan. In CI the runner disk disappears when the job ends, so upload `errored.tfstate` as a build artifact when the apply step fails, or you lose it.

> **Note**
> 
> If you rerun apply before pushing errored.tfstate, Terraform reads the old remote state, does not know about the new resources, and tries to create them again. You end up with duplicates and two versions of the truth.

---

## 6. A Recovery Routine That Works Every Time

![Recovery flow after a failed apply, top to bottom. Apply failed, shown in black: stop and read. Then the key question in yellow: did state save? Look for errored.tfstate. If no, run terraform state push errored.tfstate first, then go on. If yes, go straight to fix the cause: quota, IAM, name or input. Next, terraform plan -out in yellow, which should show only the missing part. Finally apply the saved plan, shown in black, ending in Apply complete.](../images/terraform-failed-apply/1796031356307-416153158.png)

*Read, save state, fix, plan, apply. Never destroy first.*

1. **Stop:** do not rerun, destroy or click around the console yet.
2. **Read the first error:** later errors are often side effects of the first one.
3. **Protect state:** if you see errored.tfstate, push it before anything else.
4. **Fix the cause:** raise the quota, add the IAM action, rename, correct the argument.
5. **Plan to a file:** the plan should show only what is still missing, plus any tainted replacements.
6. **Apply that saved plan:** so what runs is exactly what you reviewed.

```bash
#!/usr/bin/env bash
set -euo pipefail

terraform plan -input=false -out=retry.tfplan
terraform show -no-color retry.tfplan > retry-plan.txt
echo "Plan saved. Read retry-plan.txt before you continue."
read -r -p "Apply exactly this plan? (yes/no) " answer
if [[ "$answer" == "yes" ]]; then
  terraform apply -input=false retry.tfplan
fi
```

*retry-apply.sh saves the plan, writes it to a text file for review and applies only that plan.*

Here is how Aarav's Thursday goes with this routine. The quota check shows 32 vCPUs, and 16 were already used by other servers in the account, so only two more 8 vCPU workers fit. Aarav requests 64 in Service Quotas and AWS approves it the same evening. The plan then shows exactly `Plan: 2 to add, 0 to change, 0 to destroy.`, the two missing workers. The apply takes 40 seconds.

```plaintext
aws_instance.worker[2]: Creation complete after 13s [id=i-0d3b7f1a9c2e48a65]
aws_instance.worker[3]: Creation complete after 14s [id=i-0f8c2a6e4b1d97c30]

Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

---

## 7. Making Failures Rarer and Cheaper

You cannot stop every failure, but you can make many fail at plan time instead of halfway through apply, and make slow resources less likely to time out.

```hcl
resource "aws_db_instance" "exams" {
  identifier                  = "exams-prod"
  engine                      = "postgres"
  instance_class              = "db.r6g.large"
  allocated_storage           = 100
  username                    = "exams_admin"
  manage_master_user_password = true
  final_snapshot_identifier   = "exams-prod-final"

  timeouts {
    create = "60m"
    update = "80m"
  }
}

resource "aws_instance" "worker" {
  count         = var.worker_count
  ami           = data.aws_ssm_parameter.al2023.value
  instance_type = "c7i.2xlarge"
  subnet_id     = var.subnet_id

  lifecycle {
    precondition {
      condition     = var.worker_count * 8 <= var.vcpu_quota
      error_message = "Not enough EC2 vCPU quota for these workers. Raise the quota before applying."
    }
  }
}
```

*Checked with terraform validate on AWS provider 6.x. The variables and the SSM data source live in other files.*

- **timeouts:** gives slow resources like RDS, EKS and CloudFront more time before the provider gives up and taints them.
- **precondition:** fails during plan with a clear message, before a single resource is touched.
- **Saved plans in CI:** plan on the pull request, apply that exact plan on merge, so surprises are caught in review.
- **Smaller states:** a stack of 40 resources fails in a smaller blast radius than one of 400.

> 💡 **Why destroy is the wrong reflex**
> 
> Destroying after a partial failure throws away the work that succeeded, costs time on slow resources like databases, and can delete data. The failure still has the same cause, so the rebuild usually fails in the same place. Fixing the cause and applying again finishes the job from where it stopped.

---

## 8. Common Myths

**✅ Pros**

- Reality: state records every success, so the next apply only does the remaining work.
- Reality: Terraform never rolls back; you fix forward with another apply.
- Reality: a tainted resource is replaced on the next apply, or untainted if you prove it is healthy.
- Reality: errored.tfstate must be pushed before anything else, or state forks.

**❌ Cons**

- Myth: a failed apply leaves the environment broken and it must be destroyed.
- Myth: Terraform rolls back to the previous state when an apply fails.
- Myth: tainted means the resource was never created.
- Myth: if state failed to save, just run apply again.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Destroying everything after a partial failure | Hours lost and data at risk; same error again | Fix the cause and apply again |
| Deleting half made resources in the console | State still lists them, so the plan gets confusing | Let Terraform manage cleanup through plan and apply |
| Rerunning apply without fixing anything | Same failure, more noise in the logs | Read the first error and fix its cause |
| Ignoring errored.tfstate in CI | The file vanishes with the runner; duplicates follow | Upload it as an artifact and push it |
| Using -target to force things through | State and code drift apart quietly | Use -target only for rare recovery, then run a full plan |
| Short default timeouts on slow resources | RDS or EKS gets tainted and replaced needlessly | Set a timeouts block for slow resources |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What happens when terraform apply fails halfway? | No rollback; successes saved in state; next apply continues |
| What does tainted mean? | Object exists but is untrusted; replaced next apply; untaint or -replace |
| What is errored.tfstate? | Local copy when the backend write fails; push it before any apply |
| How do you recover from a failed apply in CI? | Read first error, fix cause, plan to file, apply saved plan |
| How do you reduce failed applies? | Preconditions, timeouts, saved plans, quota checks, smaller states |

#### A weak answer and a strong one

> If apply fails I destroy the environment and run apply again so everything is clean.

> Terraform does not roll back, but it saves every success in state, so a failed apply is unfinished rather than broken. I read the first error, check whether state saved and push errored.tfstate if it did not, fix the cause, then plan to a file and apply that plan. When a vCPU quota stopped two of four workers, a quota increase and one more apply created just those two.

---

## 11. Try This Today

Watch a real partial failure and a tainted resource on your laptop in about 15 minutes, with no cloud account.

```hcl
resource "terraform_data" "network" {
  input = "vpc-ready"
}

resource "terraform_data" "worker" {
  count = 2
  input = terraform_data.network.output

  provisioner "local-exec" {
    command = "exit 1"
  }
}
```

*main.tf in an empty folder. The worker provisioner always fails.*

- **Apply:** run `terraform init` and `terraform apply -auto-approve`. The network succeeds and both workers fail with *local-exec provisioner error*.
- **Inspect:** run `terraform state list` and `terraform state show 'terraform_data.worker[0]'`; the first line says `(tainted)`.
- **Plan:** run `terraform plan` and read *is tainted, so must be replaced*.
- **Recover:** change the command to `exit 0` and apply again. Only the two workers are replaced.

---

## 12. Key Takeaways

- Terraform never rolls back; it saves every success, so a failed apply is unfinished, not broken.
- Read the first error: the action, the API error code and the resource address tell you what to fix.
- Tainted objects get replaced on the next apply; untaint only after checking they are healthy.
- If you see errored.tfstate, push it before any other command.
- Fix the cause, plan to a file, apply that plan; destroy is almost never the answer.
- Next up is **Import Errors**, which covers what goes wrong when you bring existing resources under Terraform and how to fix each error.
