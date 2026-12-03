# Folder Organization

*Terraform › Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-folder-organization

Yuvan was a cloud engineer at a health tech startup in Chennai that runs doctor appointment booking for about 900 clinics. All of the company's AWS infrastructure lived in one Terraform folder: a 2,600 line `main.tf`, three workspaces called dev, stage and prod, and one state file per workspace holding more than 600 resources. A plan took 14 minutes, and nine engineers queued behind the same state lock every afternoon.

Then came the bad Tuesday. An engineer wanted to cut the dev API down to one task to save money, changed `desired_count` to 1 and ran apply. The terminal was still on the prod workspace from a debugging session that morning. Production dropped from six API tasks to one for 18 minutes, and about 4,000 patients saw booking errors before the alarms reached anyone.

In the post incident review Yuvan said the honest thing: the code was fine, the layout was the problem. One folder meant one blast radius, and the only thing separating dev from production was a word in a hidden workspace setting. This lesson is the folder structure Yuvan moved the company to.

![Map of this topic. A black header node, Folder Organization, points to a dashed box with six parts in two rows of three. The first row has modules and live, reusable versus deployed, in yellow. Split by environment and part, for a small blast radius. A backend per folder, one state key each. The second row has sharing outputs, remote state between roots, in yellow. Moving resources, with removed and import blocks. Interview questions, what they really ask, in grey.](../images/terraform-folder-organization/1796031136661-86498881.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Folder Organization Means

> 💡 **In one line**
> 
> Folder organization is how you lay out a Terraform repository so reusable modules live apart from deployed root modules, and each environment and component gets its own small folder, its own state and its own plan.

Terraform treats every folder you run it in as a **root module**. Each root has its own backend, its own state and its own lock. That one fact makes the folder layout far more than tidiness: the layout decides what a single `terraform apply` can touch.

- **Blast radius:** a mistake can only damage what is in the state of the folder you ran.
- **Speed:** a plan refreshes only the resources in that state, so smaller states plan faster.
- **Locking:** two engineers working in different folders never wait for each other.
- **Access:** the CI role for `live/prod` can be stricter than the one for `live/dev`.

---

## 2. The Layout Yuvan Chose

The repository has two top level folders. `modules/` holds reusable building blocks that never run on their own. `live/` holds the roots that actually create infrastructure, one per environment and component.

```plaintext
infra/
  modules/
    network/
    database/
    service/
  live/
    dev/
      network/
      data/
      app/
    stage/
      network/
      data/
      app/
    prod/
      network/
        backend.tf
        providers.tf
        versions.tf
        main.tf
        variables.tf
        terraform.tfvars
        outputs.tf
      data/
      app/
  .tflint.hcl
  README.md
```

*Every folder under live/ is a separate root module with its own state.*

![Repository layout from top to bottom. The black infra repository node splits into two yellow folders. modules holds network, database and service. live holds one root per environment and part. live then splits into three white folders side by side: live/dev, live/stage and live/prod, each containing network, data and app.](../images/terraform-folder-organization/1796031138072-921183393.png)

*modules/ is the library. live/ is what is actually deployed.*

- **network:** VPC, subnets, NAT gateways, route tables. Changes maybe twice a year.
- **data:** RDS and ElastiCache. Changes rarely and must never be destroyed by accident.
- **app:** ECS services, load balancer rules, autoscaling. Changes every week.

Splitting by how often things change is the key idea. The app team can apply ten times a day without the database ever being in the plan.

---

## 3. Comparing the Common Layouts

| Layout | State isolation | Risk of wrong environment | Repetition | Good fit |
|---|---|---|---|---|
| One folder, one state | None | Everything shares one state | Lowest | Learning, tiny projects |
| One folder, workspaces per env | One state per workspace | High, the workspace is easy to forget | Low | Identical short lived copies, like feature test stacks |
| Folder per environment | One state per environment | Low, the path says the environment | Some | Small teams, few components |
| Folder per environment and component | One state per env and part | Low, and the blast radius is small | More, kept thin by modules | Growing teams and production systems |

Terraform's own documentation says CLI workspaces are not a good fit when environments need separate credentials or strong isolation, which is exactly the situation with production. Tools such as Terragrunt and HCP Terraform Stacks exist to cut down the repetition in larger setups, but the plain folder layout works with nothing beyond the Terraform CLI.

---

## 4. A Backend per Folder

Each root gets its own `backend.tf`. The state key mirrors the folder path, so anyone can find the state for a folder without asking.

```hcl
terraform {
  backend "s3" {
    bucket       = "medibook-tfstate-prod"
    key          = "prod/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*live/prod/network/backend.tf: use_lockfile turns on S3 native locking, available since Terraform 1.10, so no DynamoDB table is needed.*

- **Separate bucket for prod:** `medibook-tfstate-prod` lives in the production account, and dev state sits in a dev bucket. A dev role cannot even read production state.
- **Key equals path:** `live/prod/app` uses `prod/app/terraform.tfstate`. A copy paste mistake that reuses a key is easy to spot in review.
- **Same versions everywhere:** every root has the same `versions.tf`, so all folders upgrade providers together.

> **Note**
> 
> Never copy a backend.tf to a new folder without changing the key. Two roots writing to the same key will each try to delete the other's resources on the next apply.

---

## 5. Sharing Outputs Between Roots

Splitting state creates a new question: how does `app` find the subnets that `network` created? The network root exposes outputs, and the app root reads them with the `terraform_remote_state` data source.

```hcl
output "vpc_id" {
  value = module.network.vpc_id
}

output "private_subnet_ids" {
  value = module.network.private_subnet_ids
}
```

*live/prod/network/outputs.tf: only root outputs are visible to other roots.*

```hcl
data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "medibook-tfstate-prod"
    key    = "prod/network/terraform.tfstate"
    region = "ap-south-1"
  }
}

module "service" {
  source = "../../../modules/service"

  name          = "mb-prod-api"
  subnet_ids    = data.terraform_remote_state.network.outputs.private_subnet_ids
  desired_count = var.desired_count
  cpu           = var.cpu
  memory        = var.memory
}
```

*live/prod/app: the app root reads network outputs but cannot change any network resource.*

![How two roots share data. From top to bottom: live/prod/network runs terraform apply. Its state is written to the yellow S3 key prod/network/terraform.tfstate. The outputs vpc_id and private_subnet_ids are saved in that state. Next, live/prod/app, in yellow, reads those outputs with terraform_remote_state, and writes its own state to a separate key, prod/app/terraform.tfstate, shown in black.](../images/terraform-folder-organization/1796031140341-847062247.png)

*Data flows one way. The app can read network outputs but never edits network state.*

Reading remote state needs read access to the whole state file of the other root, which may hold sensitive values. Some teams prefer data sources that look resources up by tag, such as `data "aws_vpc"` with a `tags` filter. Both work; pick one and use it consistently.

---

## 6. Thin Roots and Environment Differences

The prod and dev app folders have the same `main.tf`. Everything that differs between environments sits in `terraform.tfvars`, which Terraform loads automatically.

```hcl
desired_count = 6
cpu           = 1024
memory        = 2048
```

*live/prod/app/terraform.tfvars*

```hcl
desired_count = 1
cpu           = 256
memory        = 512
```

*live/dev/app/terraform.tfvars*

To run a folder you do not even need to `cd` into it. The global `-chdir` option makes the path part of the command, which is also how CI runs it:

```bash
terraform -chdir=live/dev/app init
terraform -chdir=live/dev/app plan -out=dev-app.tfplan
```

When Yuvan's teammate repeated the original change in the new layout, the plan output looked like this, shortened. Your IDs will differ:

```plaintext
module.service.aws_ecs_service.this: Refreshing state... [id=arn:aws:ecs:ap-south-1:210987654321:service/mb-dev/mb-dev-api]

Terraform will perform the following actions:

  # module.service.aws_ecs_service.this will be updated in-place
  ~ resource "aws_ecs_service" "this" {
      ~ desired_count = 2 -> 1
        name          = "mb-dev-api"
        # (14 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

The path says `dev`, the service name says `mb-dev-api`, and the account ID is the dev account. There is no hidden setting left to forget.

> 💡 **The path is the safety check**
> 
> In a good layout you can tell what a command will touch just by reading it. terraform -chdir=live/prod/data apply should make anyone pause, and that pause is the whole point.

---

## 7. Yuvan's Restructure, Step by Step

Moving 600 resources out of one state without recreating anything needed care. Terraform 1.7 and later make this possible with plain configuration: a `removed` block in the old root forgets a resource without destroying it, and an `import` block in the new root adopts it.

```hcl
removed {
  from = aws_vpc.main

  lifecycle {
    destroy = false
  }
}
```

*Old root: Terraform drops aws_vpc.main from state and leaves the real VPC alone.*

```hcl
import {
  to = module.network.aws_vpc.this
  id = "vpc-0c4f8e2a91d7b3e65"
}
```

*live/prod/network/main.tf: the new root takes ownership of the same VPC.*

1. **Freeze changes** to the old root for the migration window and take a copy of its state with `terraform state pull`.
2. **Create the new folders** and backends, starting with dev.
3. **Add import blocks** in the new root and run plan until it shows only imports, with 0 to add and 0 to destroy.
4. **Apply the new root**, so the resources now live in the new state.
5. **Add removed blocks** in the old root with `destroy = false`, plan, check that nothing will be destroyed, and apply.
6. **Repeat** for network, then data, then app, and then for stage and prod.
7. **Delete the workspaces** and the old folder once its state is empty.

The migration took four weeks. Plans now take 40 seconds to 2 minutes depending on the folder, nobody waits on someone else's lock, and production lives in a separate account with its own state bucket. Three months later nobody has applied a dev change to production, because there is no longer a way to do it by accident.

---

## 8. Common Myths

**✅ Pros**

- Reality: a folder per environment and component keeps each apply small and safe.
- Reality: some repetition in thin roots is fine when the logic lives in modules.
- Reality: resources can move between states with removed and import blocks, without downtime.
- Reality: workspaces suit identical short lived copies, not strongly isolated production.

**❌ Cons**

- Myth: one big folder is simpler, so it is safer.
- Myth: any repeated line across environment folders is a design failure.
- Myth: once resources are in a state file, they are stuck there forever.
- Myth: workspaces are the standard way to separate dev and production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying backend.tf without changing the key | Two roots fight over one state and plan to delete each other's resources | Make the key mirror the folder path |
| Putting resource logic in live folders | Dev and prod drift because fixes land in only one | Keep logic in modules, keep roots thin |
| Splitting into dozens of tiny folders | Every change needs five applies in the right order | Split by lifecycle: network, data, app |
| Prod and dev state in the same bucket | A dev role can read production secrets in state | Separate state buckets per account |
| Reading remote state of everything | Roots become tightly coupled and over privileged | Read only the outputs you need, or use tag based data sources |
| Moving resources by deleting and recreating | Downtime and data loss | Use import blocks in the new root and removed blocks in the old |

---

## 10. Interview Questions on This Topic

Layout questions come up for any role that owns Terraform in production, often as "how would you structure this repository?"

| Question | What a strong answer includes |
|---|---|
| How do you structure a Terraform repository? | modules/ for reusable code, live/ with a root per environment and component, a backend per root |
| Workspaces or folders for environments? | Folders for isolated environments with separate credentials; workspaces for identical temporary copies |
| How do separate roots share data? | Root outputs read with terraform_remote_state, or data sources that look resources up by tags |
| Why split state by component? | Smaller blast radius, faster plans, less lock contention, tighter permissions |
| How would you move resources into a new state? | import blocks in the new root, removed blocks with destroy = false in the old, plans showing 0 to destroy |

#### A weak answer and a strong one

> I keep everything in one folder and use workspaces for dev and prod, because then there is no duplicate code.

> I keep reusable modules in modules/ and deployed roots in live/, split by environment and by lifecycle, so network, data and app each have their own S3 backend key and lock. Roots stay thin and differ only in tfvars. The app reads network outputs through terraform_remote_state. When we split our old 600 resource state, we used import and removed blocks, and every plan showed 0 to destroy.

The strong answer explains the reasons behind the layout, not just the folder names, and shows experience migrating a real state.

---

## 11. Try This Today

Practise the layout on your laptop with the free `hashicorp/local` provider and the default local backend. It takes about 25 minutes.

- **Build the tree:** create `modules/note` with one `local_file` resource, and roots at `live/dev/app` and `live/prod/app` that call it with different values in `terraform.tfvars`.
- **Apply both:** run `terraform -chdir=live/dev/app apply` and the same for prod, then confirm each folder has its own `terraform.tfstate`.
- **Share an output:** add a `live/dev/base` root with an output, and read it from `live/dev/app` using `terraform_remote_state` with `backend = "local"` and a `path`.
- **Move a resource:** move the file resource from `live/dev/app` to `live/dev/base` using an `import` block in the new root and a `removed` block in the old one, keeping every plan at 0 to destroy.

---

## 12. Key Takeaways

- Every folder you run Terraform in is a root module with its own state, lock and blast radius.
- Keep reusable code in modules/ and deployed roots in live/, split by environment and by how often things change.
- Give each root its own backend key that mirrors its path, and keep production state in its own bucket.
- Share data through root outputs and terraform_remote_state or tag based lookups, and keep roots thin with tfvars.
- Move resources between states with import and removed blocks instead of recreating them.
- Next up is **State Management**, which covers how to protect, inspect, back up and safely change the state files that this layout creates.
