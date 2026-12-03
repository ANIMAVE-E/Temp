# State Management

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-state-management

Esha was a platform engineer at a grocery delivery company in Pune that handled about 60,000 orders a day. All of production lived in one Terraform folder called `infra-prod` with one state file. It held 1,850 resources, from the VPC to 40 ECS services. A `terraform plan` took 14 minutes because Terraform refreshed every single resource, even when someone only changed one tag.

Nine engineers shared that state. Every apply took the lock, so others waited in a queue that often reached 45 minutes. One Friday evening a developer got tired of waiting, saw the lock error, and ran `terraform force-unlock`. The lock belonged to a colleague whose apply was still running. Both applies finished, and the second state write replaced the first. Twenty three resources that really existed in AWS vanished from the state file. The next plan wanted to create them again, including a security group already attached to the payment service.

Releases were frozen for five hours while Esha imported resources back one by one. In the post incident review Esha said the problem was never one person pressing the wrong command. The problem was how the team managed state. This lesson walks through the practices Esha put in place.

![Map of this topic. A black header node, State Management, points to six parts. The core rules, remote, locked and versioned. Splitting state, small blast radius. Sharing outputs, SSM or remote state. Safe refactors, moved, import and removed blocks. Stuck locks and state recovery. And interview questions, what they really ask.](../images/terraform-state-management/1796031323361-438740555.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What State Management Actually Means

> 💡 **In one line**
> 
> State management is the set of decisions and habits that keep Terraform state safe, small, shared correctly and changed only through reviewed code, so that the state always matches what really exists in the cloud.

You already know what the state file is: Terraform's record that maps each resource address, such as `aws_db_instance.orders`, to a real object ID in the cloud. State management is the layer above that. It answers practical questions: where state lives, who can read it, how big one state should be, how states share values, and how to change state safely.

> The state file is the most important file in your Terraform project, and the one nobody should ever edit by hand.

---

## 2. The Core Rules for Every State

These rules apply to every state file in a team, no matter how you split them later.

| Rule | How you do it on AWS | Why it matters |
|---|---|---|
| Store state remotely | S3 backend, or HCP Terraform workspaces | Nobody's laptop is the source of truth |
| Lock every write | `use_lockfile = true` on the S3 backend | Two applies can never write at the same time |
| Keep old versions | S3 bucket versioning turned on | You can roll back a damaged state in minutes |
| Encrypt it | `encrypt = true` plus SSE with KMS | State holds passwords and connection strings in plain text |
| Restrict access | IAM policy limited to the CI role and a few admins | Read access to state is read access to secrets |
| Never commit it | `*.tfstate` and `*.tfstate.*` in .gitignore | Git history keeps secrets forever |
| Change it through code | `moved`, `import`, `removed` blocks | Every state change is reviewed in a pull request |

Here is the backend block Esha now uses in every root module. Since Terraform 1.11 the S3 backend can lock with a small lock file in the same bucket, so a separate DynamoDB table is no longer needed. The older `dynamodb_table` argument still works but is deprecated.

```hcl
terraform {
  backend "s3" {
    bucket       = "platform-tfstate-prod"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*The `key` is the path of this state inside the bucket. Each root module gets its own key.*

Create the bucket once from a small bootstrap configuration. Versioning, encryption and the public access block are the parts people forget.

```hcl
resource "aws_s3_bucket" "tfstate" {
  bucket = "platform-tfstate-prod"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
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

*`prevent_destroy` stops anyone from deleting the state bucket with a stray destroy.*

---

## 3. Splitting State: How Big Should One State Be?

One giant state means slow plans, long lock queues and a huge **blast radius**, because a bad apply can touch anything in the file. The fix is to split state along lines that change at different speeds and are owned by different people.

![Layered state layout for production, read from top to bottom. A yellow node, prod/network, holds the VPC, subnets and NAT gateways. It feeds a white node, prod/data, which holds RDS, Redis and S3 buckets. That feeds a dashed group of three application states side by side: prod/orders-api with its ECS service and ALB rules, prod/payments with its ECS service and SQS, and prod/search with OpenSearch and ECS. At the bottom a black node says one state per box, each with its own lock and its own pipeline.](../images/terraform-state-management/1796031324059-655389981.png)

*Slow changing layers sit at the top. Fast changing app states sit at the bottom and never block each other.*

| Way to split | Example keys | Good for | Watch out for |
|---|---|---|---|
| By environment | dev/, stage/, prod/ | Stopping dev mistakes from reaching prod | Must be combined with another split as you grow |
| By layer | network, data, compute | Shared foundations that rarely change | Layers depend on each other in one direction only |
| By service or team | orders-api, payments | Teams shipping daily without waiting | Too many tiny states means many pipelines |

Rule of thumb: if plans take several minutes or teams wait for each other's lock, the state is too big. If one small feature needs five ordered applies, you split too far.

---

## 4. Sharing Values Between States

Once state is split, the app states need values from the network state, such as subnet IDs. There are two common ways. The first publishes values to SSM Parameter Store from the producer, and the consumer reads them with a data source.

```hcl
resource "aws_ssm_parameter" "private_subnets" {
  name  = "/prod/network/private_subnet_ids"
  type  = "StringList"
  value = join(",", aws_subnet.private[*].id)
}
```

*In the network root module: publish the subnet IDs.*

```hcl
data "aws_ssm_parameter" "private_subnets" {
  name = "/prod/network/private_subnet_ids"
}

locals {
  private_subnet_ids = split(",", data.aws_ssm_parameter.private_subnets.value)
}
```

*In the orders-api root module: read them back as a list.*

The second reads the other state's outputs directly with `terraform_remote_state`. It is quick to set up, but the consumer needs read access to the whole producer state, including any secrets in it.

```hcl
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "platform-tfstate-prod"
    key    = "prod/network/terraform.tfstate"
    region = "ap-south-1"
  }
}
```

*Then use `data.terraform_remote_state.network.outputs.private_subnet_ids`. Only values declared as outputs in the network module are visible.*

---

## 5. Changing State Safely With moved, import and removed

Sooner or later you rename a resource, adopt something created by hand, or stop managing something without deleting it. The old way was `terraform state mv` and `terraform state rm`, run from a laptop with no review. The modern way is config blocks that show up in a pull request and in the plan.

```hcl
moved {
  from = aws_security_group.web
  to   = aws_security_group.web_v2
}

import {
  to = aws_s3_bucket.logs
  id = "platform-prod-alb-logs"
}

removed {
  from = aws_db_instance.legacy_reports
  lifecycle {
    destroy = false
  }
}
```

*`moved` needs Terraform 1.1 or later, `import` blocks 1.5, and `removed` blocks 1.7.*

- **moved:** tells Terraform the object at the old address is now at the new address. The plan shows *has moved to* instead of destroy and create.
- **import:** brings an existing cloud object under management. The plan shows *will be imported*, so a reviewer sees it before it happens.
- **removed:** drops a resource from state. With `destroy = false` the real object stays in the cloud untouched.

This is what the plan looks like for a moved block. The output is from Terraform 1.17 on a local test project using the built in `terraform_data` resource; your IDs will differ.

```plaintext
Terraform will perform the following actions:

  # terraform_data.web has moved to terraform_data.frontend
    resource "terraform_data" "frontend" {
        id     = "e8a4ec7a-ce63-0463-e38b-576bca38c477"
        # (2 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

To see what a state holds before and after a change, use the read only commands. They are always safe.

```bash
terraform state list | wc -l
terraform state list | grep aws_security_group
terraform state show aws_security_group.web_v2
```

*`state list` prints every resource address. `state show` prints the attributes of one.*

---

## 6. Stuck Locks and Recovering a Damaged State

When a run crashes, its lock can stay behind and block everyone. Terraform prints who holds it. This is the shape of the message from an S3 backend; the values will be yours.

```plaintext
Error: Error acquiring the state lock

Lock Info:
  ID:        9f1c2b7e-41d8-6a0e-3b55-c2d1e0a4f7b9
  Path:      platform-tfstate-prod/prod/orders-api/terraform.tfstate
  Operation: OperationTypeApply
  Who:       runner@ip-10-0-12-34
  Version:   1.17.2
  Created:   2026-11-20 13:42:11.318 +0000 UTC
  Info:
```

![Decision flow for a stuck lock, top to bottom. A white node, State lock error, read the Who and Created fields. It leads to a yellow question node: is that run still alive? Check CI and ask the person. One branch, yes, still running, means wait for it to finish. The other branch, no, it crashed, means run terraform force-unlock with the lock ID. Both branches lead to a black node: run plan again and review before any apply.](../images/terraform-state-management/1796031324697-217280372.png)

*force-unlock is only for locks whose owner is confirmed dead.*

```bash
terraform force-unlock 9f1c2b7e-41d8-6a0e-3b55-c2d1e0a4f7b9
```

*Run it from the same root module. Terraform asks for confirmation before removing the lock.*

If a state does get damaged, S3 versioning is your undo button. List the versions of the state object, download the last good one, check it, and push it back.

```bash
aws s3api list-object-versions --bucket platform-tfstate-prod --prefix prod/orders-api/terraform.tfstate --query 'Versions[0:5].[VersionId,LastModified]' --output table
aws s3api get-object --bucket platform-tfstate-prod --key prod/orders-api/terraform.tfstate --version-id 3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY good.tfstate
terraform state push good.tfstate
```

*Use the version ID from the first command. `state push` refuses an older serial or a different lineage unless you add `-force`, which is a good safety check.*

> **Note**
> 
> A downloaded state file holds secrets in plain text. Delete it once you are done.

---

## 7. Esha's Fix, Step by Step

The migration took three weeks and never froze releases.

1. **Lock the door first:** turned on S3 versioning for the state bucket and switched the backend to `use_lockfile = true`.
2. **Limit writes:** only the CI role and two admins kept write access to state.
3. **Draw the split:** network, data and one state per service team, 11 states in total, written down in a one page design note.
4. **Move resources across:** for each new root module, added `import` blocks for its resources and `removed` blocks with `destroy = false` in the old one, both reviewed in the same pull request.
5. **Connect the layers:** the network module published subnet and VPC IDs to SSM Parameter Store, and app modules read them.
6. **Write the lock rule:** force-unlock only after confirming in the CI logs that the owning run is dead, and post in the team channel first.

The numbers afterwards told the story. The orders-api plan dropped from 14 minutes to 70 seconds, lock waits disappeared, and the next six months had no state incidents.

> 💡 **What changed**
> 
> Terraform itself did not change. What changed was that state became small, owned by one team at a time, locked, versioned and modified only through reviewed code. Good state management turns a scary file into a boring one.

---

## 8. Common Myths

**✅ Pros**

- Reality: smaller states give faster plans and a smaller blast radius, as long as dependencies flow one way.
- Reality: moved, import and removed blocks handle most state changes with a review trail.
- Reality: state stores secrets in plain text, so it needs encryption and tight access.
- Reality: since Terraform 1.11 the S3 backend locks on its own with use_lockfile.

**❌ Cons**

- Myth: one state for everything is simpler, so it is always better.
- Myth: changing state always means running terraform state commands by hand.
- Myth: sensitive = true keeps secrets out of the state file.
- Myth: you always need a DynamoDB table to lock an S3 backend.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping state on a laptop | A lost laptop means lost state, and nobody else can apply | Use a remote backend from day one |
| Force unlocking to skip a queue | Two applies overwrite each other and resources drop out of state | Confirm the lock owner is dead first |
| Editing the JSON by hand | Broken lineage or serial, or a corrupt file | Use moved, import and removed blocks |
| Bucket without versioning | No way back after a bad write | Enable versioning before the first apply |
| Wide remote state access | Every consumer can read every secret in the producer | Share values through SSM parameters |

---

## 10. Interview Questions on This Topic

State questions quickly show whether someone has worked in a real team.

| Question | What a strong answer includes |
|---|---|
| How do you store state for a team? | Remote backend, locking, versioning, encryption, limited IAM access |
| How would you split a large state? | By environment, layer and team, with one way dependencies |
| How do states share values? | SSM parameters or terraform_remote_state, and the access trade off |
| How do you rename a resource safely? | A moved block, checked in the plan as has moved to |
| A lock is stuck. What do you do? | Read Who and Created, confirm the run is dead, then force-unlock with the ID |

#### A weak answer and a strong one

> We keep state in S3 and use DynamoDB for locking so it is safe.

> Every root module has its own state in an encrypted, versioned S3 bucket with native lockfile locking, and only the CI role can write. We split by environment, then by layer and team, so a payments apply cannot touch the VPC. Values cross states through SSM parameters. Renames go through moved blocks and adoption through import blocks, so every state change is in a pull request. When a lock is stuck we check the CI run first and only then force-unlock.

The second answer covers storage, access, splitting, sharing and daily changes, and shows real experience with a stuck lock.

---

## 11. Try This Today

Practise safe state changes for free on your own machine. You need only the Terraform CLI; the built in `terraform_data` resource needs no cloud account.

- **Create:** a folder with two resources, `terraform_data.web` and `terraform_data.worker`, each with an `input` string. Run `terraform init` and `terraform apply`.
- **Rename:** `web` to `frontend` and add a `moved` block. Run `terraform plan` and confirm it says *has moved to* with 0 to destroy.
- **Stop managing:** delete the worker resource and add a `removed` block with `destroy = false`. Read the warning in the plan.
- **Inspect:** run `terraform state list` after each apply, and open `terraform.tfstate` read only to see the `serial` number go up.

---

## 12. Key Takeaways

- Every state should be remote, locked, versioned, encrypted and writable only by CI and a few admins.
- Split state by environment, then by layer and team, so plans stay fast and the blast radius stays small.
- Share values between states through SSM parameters or terraform_remote_state, knowing the access trade off.
- Use moved, import and removed blocks so every state change is reviewed in a pull request.
- force-unlock only after confirming the owning run is dead, and keep S3 versioning as your undo button.
- Next up is **Version Pinning**, which shows how to lock Terraform, provider and module versions so every run uses exactly the code you tested.
