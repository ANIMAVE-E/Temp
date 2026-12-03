# Resources

*Terraform › Terraform Core Concepts*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resources

Kartik was a cloud engineer at a payments startup in Chennai that handled UPI collections for about 2.3 lakh small merchants. One Friday at 6:15 PM, Kartik raised a cleanup pull request on the Terraform code. Among 30 small edits, it renamed the database block from `aws_db_instance.db` to `aws_db_instance.payments`, because "db" said nothing about what it held. The change was only in a name inside the code. The database itself was not touched.

The CI plan disagreed. At the bottom it said `Plan: 1 to add, 3 to change, 1 to destroy`. The one thing being destroyed was the production Postgres database, 180 GB of transaction history, and the old code had `skip_final_snapshot = true` and no deletion protection. A teammate spotted the line while approving and called Kartik instead of clicking merge. Nothing was lost, but Kartik spent that weekend learning how Terraform actually thinks about resources, which is exactly what this lesson covers.

![Map of this topic. At the top is Resources. Below it are six parts: what a resource is, one real object in code. Lifecycle rules, prevent_destroy and friends. Anatomy of a block, type, name and arguments. Renaming safely, moved blocks and state list. Reading a plan, create, update and replace. And interview questions, what they really ask.](../images/terraform-resources/1796030907331-155156068.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Actually Is

> 💡 **In one line**
> 
> A resource is a block in your Terraform code that describes one real infrastructure object, such as a VPC, a security group or a database, which Terraform creates, tracks in state, updates and deletes through a provider.

Everything you build with Terraform is a resource. The provider from the last topic supplies the resource *types*, like `aws_vpc` or `aws_db_instance`, and you write one `resource` block for each object you want.

The most important idea in this lesson is the **resource address**. Terraform identifies a resource by `TYPE.NAME`, for example `aws_db_instance.db`. The state file links that address to a real ID in the cloud, such as `db-7KXQ2M4ZP3RLTN5VYJ6WAB2CDE`. Change the address, and Terraform no longer knows they are the same thing. That is what happened in Kartik's pull request.

> To Terraform, a resource is its address. Rename the address and you have described a different resource.

---

## 2. Anatomy of a Resource Block

Here is the network part of Kartik's payments stack in Mumbai (`ap-south-1`).

```hcl
resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "payments-vpc"
  }
}

resource "aws_subnet" "db_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.20.10.0/24"
  availability_zone = "ap-south-1a"
}

resource "aws_subnet" "db_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.20.11.0/24"
  availability_zone = "ap-south-1b"
}

resource "aws_security_group" "db" {
  name   = "payments-db-sg"
  vpc_id = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "postgres_from_app" {
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = "10.20.0.0/20"
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
}
```

*network.tf: five resources. Each block is `resource "TYPE" "NAME" { arguments }`.*

- **Type:** `aws_vpc`, `aws_subnet` and so on. The part before the first underscore is the provider.
- **Name:** a local label like `main` or `db_a`. It only exists in your code and state, never in AWS.
- **Arguments:** the values you set, such as `cidr_block`. Some are required, most are optional, and the provider docs on the Registry list them all.
- **Attributes:** values the provider fills in after creation, such as `id` and `arn`. You read them as `aws_vpc.main.id`.
- **Nested blocks:** like `tags = { }` here, or `lifecycle { }` later, group related settings.

---

## 3. References and the Dependency Graph

Look at `vpc_id = aws_vpc.main.id`. That reference does two jobs. It passes the real VPC ID into the subnet, and it tells Terraform the subnet *depends on* the VPC. Terraform builds a graph from these references and works out the order by itself.

![Dependency graph for the payments stack from top to bottom. aws_vpc.main, shown in black, is created first. Three resources depend on it: aws_subnet.db_a in ap-south-1a, aws_subnet.db_b in ap-south-1b, and aws_security_group.db, which needs vpc_id. Both subnets lead to aws_db_subnet_group.db, which needs both subnet IDs. The security group leads to the ingress rule for port 5432 from the app. The subnet group and the security group both lead to aws_db_instance.payments, highlighted in yellow, which is created last.](../images/terraform-resources/1796030912138-106175516.png)

*Terraform reads the references and builds this graph. Independent boxes are created in parallel.*

Resources with no path between them, like the two subnets, are created at the same time. Terraform runs up to 10 operations in parallel by default, which you can change with `-parallelism`. On destroy, it walks the same graph backwards, so the database goes before the subnets and the VPC goes last.

Sometimes a dependency is real but invisible in the arguments, for example an app server that must wait for an IAM policy it uses at boot. For that you add `depends_on = [aws_iam_role_policy.app]`. Use it rarely; a normal reference is always clearer.

---

## 4. Reading a Plan: Create, Update, Replace, Destroy

For every address, Terraform asks the same questions in the same order.

![Decision flow from top to bottom. Start, in black: compare code and state for each address. First question: is the address in state? If no, the result is plus create, in yellow. If yes, next question: is it still in code? If no, minus destroy, in grey. If yes, next question: have arguments changed? If no, no changes. If yes, final question: does the change force replacement? If no, tilde update in place, in yellow. If yes, minus plus replace, in black, where the old object is deleted.](../images/terraform-resources/1796030913369-432863631.png)

*Renaming an address hits the first two answers at once: the new address is created and the old one is destroyed.*

| Symbol | Meaning | Risk |
|---|---|---|
| + | Create a new object | Low, but check names and costs |
| ~ | Update in place, same object | Usually low |
| -/+ | Destroy, then create a replacement | High for databases, disks and anything with data |
| +/- | Create the replacement first, then destroy | Medium, needs create_before_destroy |
| - | Destroy | Highest, read every one |
| <= | Read a data source | None |

Some arguments cannot be changed on a live object, so the provider must replace it. A security group's `name` is one of them. On Kartik's laptop the plan for renaming the group looked like this; IDs will differ for you.

```plaintext
  # aws_security_group.db must be replaced
-/+ resource "aws_security_group" "db" {
      ~ arn                    = "arn:aws:ec2:ap-south-1:111122223333:security-group/sg-0b1c2d3e4f5a6b7c8" -> (known after apply)
      ~ id                     = "sg-0b1c2d3e4f5a6b7c8" -> (known after apply)
      ~ name                   = "payments-db-sg" -> "payments-postgres-sg" # forces replacement
        # (7 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

> **Note**
> 
> Search every plan for `must be replaced`, `forces replacement` and `will be destroyed` before you approve it. In CI you can save the plan with `terraform plan -out=tfplan` and apply exactly that file.

---

## 5. Lifecycle Rules That Protect You

Every resource accepts a `lifecycle` block. These meta arguments change how Terraform treats the resource, not what the provider builds. Here is the database as Kartik rewrote it.

```hcl
resource "aws_db_subnet_group" "db" {
  name       = "payments-db"
  subnet_ids = [aws_subnet.db_a.id, aws_subnet.db_b.id]
}

resource "aws_db_instance" "payments" {
  identifier                  = "payments-prod"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 200
  max_allocated_storage       = 500
  db_name                     = "payments"
  username                    = "app_admin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.db.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  deletion_protection         = true
  final_snapshot_identifier   = "payments-prod-final"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [allocated_storage]
  }
}

output "db_endpoint" {
  value = aws_db_instance.payments.endpoint
}
```

*database.tf: `manage_master_user_password` keeps the password in AWS Secrets Manager instead of in code or state.*

| Lifecycle setting | What it does | Use it for |
|---|---|---|
| prevent_destroy = true | Any plan that would destroy it fails with an error | Databases, state buckets, KMS keys |
| create_before_destroy = true | Builds the replacement first, then deletes the old one | Launch templates, certificates, anything behind traffic |
| ignore_changes = [ ... ] | Ignores drift in the listed arguments | Values changed outside Terraform, like autoscaled storage |
| replace_triggered_by = [ ... ] | Replaces this resource when another one changes | Recreating instances when their config changes |

Here `ignore_changes` is there because RDS storage autoscaling grows the disk up to 500 GB on its own, and without it every plan would try to shrink the disk back to 200 GB. Note the two layers of safety: `prevent_destroy` stops Terraform, while `deletion_protection` stops anyone, including the AWS console.

> 💡 **Why two locks**
> 
> prevent_destroy lives only in your code, so deleting the block or removing the line also removes the lock. deletion_protection lives on the real database in AWS, so even a careless apply or a console click cannot delete it until someone turns it off on purpose.

---

## 6. Renaming and Inspecting Resources

Kartik's rename was a good idea done the wrong way. Since Terraform 1.1, the right way is a `moved` block, which tells Terraform that an old address and a new one are the same object.

```hcl
moved {
  from = aws_db_instance.db
  to   = aws_db_instance.payments
}
```

*Keep the block until everyone and every workspace has applied it, then you can delete it.*

```plaintext
  # aws_db_instance.db has moved to aws_db_instance.payments
    resource "aws_db_instance" "payments" {
        id                          = "db-7KXQ2M4ZP3RLTN5VYJ6WAB2CDE"
        # (61 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

A few commands let you look at resources without changing anything.

```bash
terraform state list
terraform state show aws_security_group.db
terraform output db_endpoint
```

```plaintext
aws_db_instance.payments
aws_db_subnet_group.db
aws_security_group.db
aws_subnet.db_a
aws_subnet.db_b
aws_vpc.main
aws_vpc_security_group_ingress_rule.postgres_from_app

# aws_security_group.db:
resource "aws_security_group" "db" {
    arn    = "arn:aws:ec2:ap-south-1:111122223333:security-group/sg-0b1c2d3e4f5a6b7c8"
    id     = "sg-0b1c2d3e4f5a6b7c8"
    name   = "payments-db-sg"
    vpc_id = "vpc-0a1b2c3d4e5f60718"
}

"payments-prod.c9akciq32xyz.ap-south-1.rds.amazonaws.com:5432"
```

The `state show` output above is trimmed to the main attributes. Two more tools matter when something goes wrong: `terraform apply -replace=aws_instance.web` forces one resource to be rebuilt (it replaced the old `taint` command), and an `import` block brings an object created by hand under Terraform's control.

---

## 7. Kartik's Friday, Done Properly

On Monday Kartik reopened the pull request with the same rename and a very different plan. The review took 10 minutes, and the merge was boring, which is how a database change should feel.

1. **Rename with moved:** a `moved` block from `aws_db_instance.db` to `aws_db_instance.payments`.
2. **Lock the database twice:** `prevent_destroy` in the lifecycle block and `deletion_protection = true` on the instance.
3. **Keep a last snapshot:** removed `skip_final_snapshot = true` and set `final_snapshot_identifier`.
4. **Stop the false drift:** `ignore_changes = [allocated_storage]` because storage autoscaling is on.
5. **Small pull requests:** the 30 cleanups were split into three pull requests, so each plan fits on one screen.
6. **Check the summary line:** CI now fails the job if the plan for the production workspace contains any destroy, unless a reviewer adds an approval label.

The final plan said `Plan: 0 to add, 1 to change, 0 to destroy`. The one change was the database itself getting deletion protection and a final snapshot name.

---

## 8. Common Myths

**✅ Pros**

- Reality: the resource name is part of the address, and changing it means a new resource unless you add a moved block.
- Reality: some arguments force replacement, and the plan marks them with forces replacement.
- Reality: Terraform orders resources from references, so file order and block order do not matter.
- Reality: prevent_destroy only guards against Terraform; deletion_protection guards the real resource.

**❌ Cons**

- Myth: the name after the type is just a comment and safe to change anytime.
- Myth: changing any argument just edits the existing object in place.
- Myth: you must write resources in the order they should be created.
- Myth: prevent_destroy makes a database impossible to delete.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming a resource label | Plan destroys and recreates the object | Add a moved block |
| Approving only the summary line | A hidden replacement deletes data | Read every must be replaced line |
| Using depends_on everywhere | Slower plans and confusing graphs | Use references; depends_on only for hidden links |
| skip_final_snapshot = true in production | No backup if the database is deleted | Set final_snapshot_identifier |
| Fixing drift by editing the console | The next apply reverts the change | Change the code, or use ignore_changes deliberately |

---

## 10. Interview Questions on This Topic

Resource questions test whether you can read a plan safely, which is the skill that protects production.

| Question | What a strong answer includes |
|---|---|
| What is a resource address? | TYPE.NAME, mapped to a real ID in state |
| Argument vs attribute? | Arguments you set; attributes the provider returns, like id and arn |
| What does -/+ mean in a plan? | Destroy then create, because an argument forces replacement |
| How do you rename a resource safely? | A moved block, or terraform state mv in older versions |
| How do you protect a database? | prevent_destroy, deletion_protection and a final snapshot |

#### A weak answer and a strong one

> A resource is something Terraform creates, like an EC2 instance. You write it in a resource block.

> A resource block describes one real object, and Terraform tracks it by its address, TYPE.NAME, in state. References between resources build the dependency graph, so order is automatic. In plans I watch for -/+ and forces replacement. When I renamed our RDS block I used a moved block so the plan showed zero destroys, and the database has prevent_destroy plus deletion_protection.

The strong answer connects addresses, state and plans, and shows a real case where that knowledge prevented damage.

---

## 11. Try This Today

Every behaviour in this lesson can be seen with the free `random` provider, in about 20 minutes and with no cloud account.

```hcl
terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

resource "random_pet" "server" {
  length = 2
}
```

*lab/main.tf: one tiny resource.*

- **Step 1:** run `terraform init` and `terraform apply`, then `terraform state list` and `terraform state show random_pet.server`.
- **Step 2:** change `length = 2` to `3` and run `terraform plan`. You will see `must be replaced` and `# forces replacement`. Change it back.
- **Step 3:** rename `server` to `web` and plan. It shows 1 to add and 1 to destroy. Add a `moved` block and plan again for 0 to destroy, then apply.
- **Step 4:** add `lifecycle { prevent_destroy = true }` and run `terraform destroy`. Read the *Instance cannot be destroyed* error.

```plaintext
Error: Instance cannot be destroyed

  on main.tf line 10:
  10: resource "random_pet" "web" {

Resource random_pet.web has lifecycle.prevent_destroy set, but the plan calls
for this resource to be destroyed. To avoid this error and continue with the
plan, either disable lifecycle.prevent_destroy or reduce the scope of the
plan using the -target option.
```

---

## 12. Key Takeaways

- A resource block describes one real object, and Terraform knows it by its address, TYPE.NAME.
- References like aws_vpc.main.id pass values and build the dependency graph automatically.
- Read plans for -/+, forces replacement and will be destroyed before approving anything.
- Use moved blocks to rename, and lifecycle rules plus deletion_protection to guard data.
- state list, state show and apply -replace let you inspect and rebuild single resources.
- Next up is **Data Sources**, which shows how to read existing infrastructure, such as an AMI or a VPC you did not create, without managing it.
