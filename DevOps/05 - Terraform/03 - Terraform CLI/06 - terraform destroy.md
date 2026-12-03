# terraform destroy

*Terraform › Terraform CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-destroy

Saanvi was a DevOps engineer at an HR software startup in Gurugram. Every pull request got its own preview environment on AWS: a small VPC, an Application Load Balancer, two EC2 instances, an RDS PostgreSQL database and a NAT gateway. Developers loved it. Nobody cleaned up after themselves. In March the AWS bill came to ₹3.9 lakh, and finance found that ₹1.6 lakh of it came from nine preview environments whose pull requests had closed weeks earlier.

Saanvi spent a Saturday afternoon deleting things by hand in the AWS console. It took three hours. Security groups refused to go because network interfaces still used them, the VPCs would not delete, and in April the bill still showed two NAT gateways and four Elastic IPs that had been missed, about ₹38,000 more. Every one of those environments had been created by Terraform. Terraform already knew exactly what existed and in which order it had to go. Saanvi just had not asked it.

![Map of this topic. In the centre is terraform destroy. Around it are six parts: what destroy does, apply in reverse. Guard rails, keep what must survive. Order of deletion, the VPC goes last. Preview environments, Saanvi's cleanup job. Preview first, plan with destroy. And when destroy fails, common AWS errors.](../images/terraform-terraform-destroy/1796030047829-792211684.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What terraform destroy Actually Does

> 💡 **In one line**
> 
> `terraform destroy` deletes every resource that the current configuration and workspace track in state, in reverse dependency order, after showing you the plan and asking for confirmation.

`terraform destroy` is simply a shortcut for `terraform apply -destroy`. It goes through the same locking, refresh, plan and approval steps you saw in the previous topic, but the desired state is "nothing". Every resource in state becomes a `-` line.

Two limits matter. Destroy only touches resources recorded in the state of the folder and workspace you are in. Anything created by hand in the console is invisible to it. And it cannot be undone. A deleted RDS database without a snapshot is gone, and a deleted S3 bucket name may even be taken by someone else.

> Destroy is the most honest command in Terraform. It removes exactly what the state says you own, nothing more, nothing less.

---

## 2. How Destroy Decides the Order

![Steps inside terraform destroy. First row from left to right: read state, everything Terraform owns. Refresh, check what still exists. Plan deletes by walking the graph in reverse, highlighted in yellow. Second row: confirm by typing yes. Delete dependents first, such as the listener, ALB, RDS and EC2. Delete foundations last, subnets and then the VPC. Final box in black: state is empty and Terraform prints Destroy complete.](../images/terraform-terraform-destroy/1796030049291-45952885.png)

*Destroy uses the same dependency graph as apply, walked backwards.*

When you created the stack, the VPC came first, then subnets, then the load balancer and servers inside them. Destroy flips that graph. Things that depend on others go first, so the VPC is deleted last. Independent resources are still removed in parallel, 10 at a time by default.

This is exactly what Saanvi fought in the console. AWS will not delete a security group while a network interface uses it, or a VPC while it still has subnets. Terraform knows those links from your references, such as `vpc_id = aws_vpc.preview.id`, and simply goes in the right order.

---

## 3. Preview First: plan -destroy

Never run destroy blind. Make a destroy plan, read it, and apply that exact file. This works the same way saved plans did for apply.

```bash
terraform plan -destroy -out=destroy.tfplan
terraform apply destroy.tfplan
```

*The first command only shows what would be deleted. The second deletes exactly that, with no extra prompt.*

Here is a shortened run for one preview environment in ap-south-1. Your IDs and timings will differ.

```plaintext
Plan: 0 to add, 0 to change, 14 to destroy.

aws_lb_listener.http: Destroying... [id=arn:aws:elasticloadbalancing:ap-south-1:123456789012:listener/app/pr-212-alb/5c1e9f0a7b3d2e46/8a2f61c4d9b07e35]
aws_db_instance.app: Destroying... [id=db-7QJ2K4M6N8P0R2T4V6X8Z0B2D4]
aws_instance.app[0]: Destroying... [id=i-0c1d2e3f4a5b6c7d8]
aws_instance.app[1]: Destroying... [id=i-09f8e7d6c5b4a3f21]
aws_lb_listener.http: Destruction complete after 1s
aws_lb.app: Destroying... [id=arn:aws:elasticloadbalancing:ap-south-1:123456789012:loadbalancer/app/pr-212-alb/5c1e9f0a7b3d2e46]
aws_lb.app: Destruction complete after 3s
aws_db_instance.app: Still destroying... [id=db-7QJ2K4M6N8P0R2T4V6X8Z0B2D4, 03m20s elapsed]
aws_db_instance.app: Destruction complete after 4m31s
aws_vpc.preview: Destroying... [id=vpc-0e4b2d6f8a1c3e5b7]
aws_vpc.preview: Destruction complete after 1s

Destroy complete! Resources: 14 destroyed.
```

#### Check which workspace you are in

Preview environments usually share one folder of code and use a separate workspace per pull request. Destroy works on the current workspace, so always select it first. Outside the default workspace, Terraform even names it in the prompt.

```bash
terraform workspace show
terraform workspace select pr-212
terraform destroy -var="env=pr-212"
```

```plaintext
Do you really want to destroy all resources in workspace "pr-212"?
  Terraform will destroy all your managed infrastructure, as shown above.
  There is no undo. Only 'yes' will be accepted to confirm.

  Enter a value:
```

> **Note**
> 
> Destroy needs the same variable values you used for apply. If a variable has no default, pass it with -var or -var-file, or the run stops and asks for it.

---

## 4. Removing Only Part of a Stack

Most of the time you do not want everything gone. There are three different tools, and picking the wrong one is a common mistake.

| Goal | What to do | What happens to the real resource |
|---|---|---|
| Delete one resource for good | Remove its block from the code, then plan and apply | Deleted, and the change is visible in Git |
| Delete one resource in an emergency | `terraform destroy -target=ADDRESS` | Deleted, but code and state now disagree until you fix the code |
| Stop managing it but keep it running | A `removed` block with `destroy = false` | Kept, only forgotten by Terraform |
| Delete the whole environment | `terraform destroy` in the right workspace | Everything in that state is deleted |

The `removed` block arrived in Terraform 1.7 and replaces risky manual `terraform state rm` commands, because it goes through plan and review like any other change.

```hcl
removed {
  from = aws_s3_bucket.audit_logs

  lifecycle {
    destroy = false
  }
}
```

*Terraform forgets the bucket on the next apply, and the bucket and its objects stay in AWS.*

---

## 5. Guard Rails for Things That Must Survive

Some resources should be very hard to destroy, even by accident. Saanvi's company had one shared staging database that every preview environment read from. It got three layers of protection.

```hcl
resource "aws_db_instance" "staging" {
  identifier                = "staging-db"
  engine                    = "postgres"
  engine_version            = "16.4"
  instance_class            = "db.t4g.medium"
  allocated_storage         = 50
  username                  = "app"
  manage_master_user_password = true
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "staging-db-final"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket" "uploads" {
  bucket        = "hrapp-staging-uploads"
  force_destroy = false
}
```

- **prevent_destroy:** a Terraform setting. Any plan that would delete this resource fails before anything happens.
- **deletion_protection:** an AWS setting on the database itself. Even the console or CLI cannot delete it until someone turns it off.
- **final_snapshot_identifier:** if the database is deleted, AWS takes a last snapshot first, so the data can be restored.
- **force_destroy = false:** the default for buckets. Terraform will not empty a bucket full of objects just to delete it.

This is the actual message when a destroy plan hits `prevent_destroy`:

```plaintext
Error: Instance cannot be destroyed

  on main.tf line 1:
   1: resource "aws_db_instance" "staging" {

Resource aws_db_instance.staging has lifecycle.prevent_destroy set, but the
plan calls for this resource to be destroyed. To avoid this error and continue
with the plan, either disable lifecycle.prevent_destroy or reduce the scope
of the plan using the -target option.
```

---

## 6. When Destroy Fails

Like apply, destroy stops on the first error it cannot get past, and everything already deleted stays deleted and leaves state. Fix the cause and run destroy again; it continues with whatever is left.

| Error you see | Why it happens | Fix |
|---|---|---|
| BucketNotEmpty | The S3 bucket still has objects or versions | Empty it first, or set force_destroy = true for throwaway buckets only |
| final_snapshot_identifier is required when skip_final_snapshot is false | RDS wants a name for its last snapshot | Set a snapshot name, or skip_final_snapshot = true for previews |
| Cannot delete protected DB Instance | deletion_protection is on | Turn it off in code and apply first, if deleting is really intended |
| DependencyViolation | Something outside Terraform still uses the resource, often an ENI | Find and remove the hand made resource, then retry |
| Instance cannot be destroyed | prevent_destroy is set | Remove it from the plan scope, or from the code on purpose |

---

## 7. Saanvi's Cleanup, Done Properly

Saanvi turned cleanup into a workflow that runs whenever a pull request closes. Preview resources got `skip_final_snapshot = true` and `force_destroy = true`, because they hold only test data, while the shared staging database kept all three guard rails.

```yaml
name: preview-cleanup

on:
  pull_request:
    types: [closed]

permissions:
  id-token: write
  contents: read

jobs:
  destroy:
    runs-on: ubuntu-24.04
    env:
      WORKSPACE: pr-${{ github.event.pull_request.number }}
    defaults:
      run:
        working-directory: preview
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/preview-cleanup
          aws-region: ap-south-1
      - run: terraform init -input=false
      - run: terraform workspace select "$WORKSPACE"
      - run: terraform destroy -auto-approve -input=false -var="env=$WORKSPACE"
      - run: terraform workspace select default
      - run: terraform workspace delete "$WORKSPACE"
```

*.github/workflows/preview-cleanup.yml*

![Preview cleanup flow. First row from left to right: a pull request is closed, merged or abandoned. The cleanup workflow starts in GitHub Actions. It selects the workspace pr-212. Second row: terraform destroy runs with auto approve, highlighted in yellow. The workspace is deleted, so its state is gone too. Final box in black: no more bill for that preview.](../images/terraform-terraform-destroy/1796030050691-206692333.png)

*Every preview environment now ends the same way its pull request does.*

Deleting a workspace that still tracks resources fails with *Workspace is not empty*, which makes the last step a free safety check. Before turning the workflow on, Saanvi cleared the nine old environments in order:

1. **List them** with `terraform workspace list` and match each to a closed pull request.
2. **Select one** with `terraform workspace select pr-187`.
3. **Preview** with `terraform plan -destroy -out=destroy.tfplan` and check no shared resource appears.
4. **Apply** the saved file and wait for *Destroy complete!*
5. **Delete the workspace** after switching back to default.
6. **Check the console** for anything created by hand that Terraform never knew about.

> 💡 **What changed**
> 
> All nine environments, 126 resources in total, were gone in 14 minutes with zero DependencyViolation errors. The next month the bill dropped by about ₹1.5 lakh. The only thing Saanvi still deleted by hand was an EC2 instance a developer had launched from the console, which was exactly the kind of thing destroy can never see.

---

## 8. Myths and Beginner Mistakes

**✅ Pros**

- Reality: destroy only deletes what is in the current state; console resources are untouched.
- Reality: a failed destroy can simply be run again; it picks up what is left.
- Reality: destroy is a normal, healthy part of short lived environments.
- Reality: prevent_destroy blocks the whole plan, not just one resource.

**❌ Cons**

- Myth: terraform destroy wipes the whole AWS account.
- Myth: if destroy fails halfway, the environment is stuck forever.
- Myth: good engineers never need to run destroy.
- Myth: prevent_destroy quietly skips that resource and deletes the rest.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running destroy in the wrong workspace | A teammate's environment disappears | Run terraform workspace show first, every time |
| Deleting a resource block to keep the resource | The next apply deletes it in AWS | Use a removed block with destroy = false |
| force_destroy on important buckets | Years of uploads vanish with the bucket | Only for throwaway preview buckets |
| Destroying shared resources from a preview stack | Every other preview breaks | Keep shared things in a separate root module |
| Using -target as a cleanup habit | Code and state disagree | Change the code and apply instead |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does terraform destroy delete? | Only resources in the current state and workspace, in reverse dependency order |
| How do you preview a destroy? | terraform plan -destroy -out=file, then apply that file |
| How do you protect a production database? | prevent_destroy, deletion_protection, final snapshot, separate state |
| Stop managing a resource without deleting it? | removed block with destroy = false, or terraform state rm on older versions |
| Destroy failed with DependencyViolation. Why? | Something outside Terraform still uses the resource; find it, remove it, retry |

#### A weak answer and a strong one

> terraform destroy deletes all the infrastructure. You should be careful when running it.

> Destroy is apply with an empty desired state. It removes only what the current workspace's state tracks, walking the graph in reverse so load balancers go before subnets and the VPC goes last. I always run plan -destroy first. In my last team we destroyed preview environments automatically when a pull request closed, while the shared database had prevent_destroy and deletion_protection, and that cut about ₹1.5 lakh a month from the bill.

The strong answer explains how destroy works, shows how to use it safely, and backs it with a real result.

---

## 10. Try This Today

Practise on your laptop for free with the built in `terraform_data` resource. No cloud account is needed.

```hcl
resource "terraform_data" "network" {
  input = "vpc"
}

resource "terraform_data" "server" {
  input = terraform_data.network.output
}

resource "terraform_data" "database" {
  input = "keep me"

  lifecycle {
    prevent_destroy = true
  }
}
```

*main.tf in an empty folder*

- **Step 1:** run `terraform init` and `terraform apply`.
- **Step 2:** run `terraform plan -destroy` and read the *Instance cannot be destroyed* error.
- **Step 3:** delete the database block and add a `removed` block with `destroy = false` for it, then apply. Terraform forgets it.
- **Step 4:** run `terraform destroy` and watch the server go before the network.
- **Step 5:** create a workspace with `terraform workspace new pr-1`, apply there, and try deleting it before and after destroy.

---

## 11. Key Takeaways

- terraform destroy is terraform apply -destroy: same locking, plan and approval, with every resource marked for deletion.
- It only deletes what the current workspace's state tracks, in reverse dependency order.
- Preview with plan -destroy -out and apply that exact file.
- Protect what must survive with prevent_destroy, deletion_protection and final snapshots.
- Use a removed block with destroy = false to stop managing something without deleting it.
- Next up is **terraform show**, which lets you read the state and saved plans in detail, in plain text or JSON, before you apply or destroy anything.
