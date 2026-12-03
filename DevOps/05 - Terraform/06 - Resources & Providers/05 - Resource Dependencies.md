# Resource Dependencies

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resource-dependencies

Aarav joined a truck tracking company in Hyderabad as its second platform engineer. The product followed about 2,000 trucks across South India, and every large customer wanted its own isolated environment on AWS. Creating one was a ritual written in a runbook by the previous engineer: run `terraform apply -target=aws_vpc.main`, copy the new VPC ID into `staging.tfvars`, run a second targeted apply for the subnets, copy three subnet IDs, and so on through six rounds.

One environment took about 50 minutes of careful copying. In October a single pasted subnet ID belonged to a different customer's VPC, and the apply failed halfway with `InvalidParameter` after creating 14 resources that then had to be cleaned up by hand. The runbook said the steps existed because "Terraform does not know what to create first". Aarav suspected the opposite was true, and set out to prove it. This lesson follows that proof.

![Map of this topic. At the top is a black header node, Resource Dependencies, pointing to six parts. The core idea, references set the order. What counts as a reference, resources, locals, data sources and modules. The dependency graph, shown with terraform graph. Walking the graph, in parallel and 10 at a time. Destroy and cycles, reverse order and broken loops. And interview questions, what they really ask.](../images/terraform-resource-dependencies/1796030270063-21294889.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Dependency Is

> 💡 **In one line**
> 
> A resource dependency is an ordering rule Terraform works out by itself: when one block uses an attribute of another, such as `aws_vpc.main.id`, Terraform creates the referenced resource first and passes its real value along.

These are called **implicit dependencies**, because you never write "create the VPC first" anywhere. You simply write `vpc_id = aws_vpc.main.id` inside the subnet, and that one expression tells Terraform two things. The subnet needs a value that only exists after the VPC is created, so the VPC must come first. And when the VPC changes in a way that changes its ID, the subnet is affected too.

The order of blocks in your files means nothing. You can put the subnet at the top of `main.tf` and the VPC at the bottom of `network.tf`, and the result is identical. Terraform reads all `.tf` files in the folder as one configuration before deciding anything.

> Terraform does not read your code like a script from top to bottom. It reads it like a map of who needs whom.

---

## 2. What Counts as a Reference

Any expression that points at another object in the configuration creates an edge, even when the path goes through something in between.

| Reference in your code | Example | Dependency created |
|---|---|---|
| Resource attribute | subnet_id = aws_subnet.app.id | On aws_subnet.app |
| Inside a list or string | vpc_security_group_ids = [aws_security_group.api.id] | On aws_security_group.api |
| Through a local value | cidr_block = local.app_cidrs[0] | On whatever the local uses, such as aws_vpc.main |
| Data source attribute | ami = data.aws_ami.ubuntu.id | On data.aws_ami.ubuntu, read before the resource |
| Module output | subnet_id = module.network.private_subnet_ids[0] | On the resources behind that output |
| Input variable | instance_type = var.instance_type | On the variable only, which has a value before any resource |

Locals are a common surprise. If a local calls `cidrsubnet(aws_vpc.main.cidr_block, 8, 1)`, every resource that uses that local now depends on the VPC, even though the word `aws_vpc` never appears in the resource block itself.

```hcl
locals {
  app_subnet_cidrs = [for i in range(2) : cidrsubnet(aws_vpc.main.cidr_block, 8, i)]
}

resource "aws_subnet" "app" {
  count      = 2
  vpc_id     = aws_vpc.main.id
  cidr_block = local.app_subnet_cidrs[count.index]
}
```

*Both subnets depend on the VPC twice over: directly through vpc_id and indirectly through the local.*

---

## 3. The Dependency Graph

Every reference becomes an arrow in a **dependency graph**, a directed graph with no loops allowed. Here is the small stack Aarav used to test the idea: a VPC, a subnet, a security group, an EC2 instance and an Elastic IP.

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.20.0.0/16"
}

resource "aws_subnet" "app" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.20.1.0/24"
}

resource "aws_security_group" "api" {
  name   = "tracking-api"
  vpc_id = aws_vpc.main.id
}

resource "aws_instance" "api" {
  ami                    = var.ami_id
  instance_type          = "t3.small"
  subnet_id              = aws_subnet.app.id
  vpc_security_group_ids = [aws_security_group.api.id]
}

resource "aws_eip" "api" {
  instance = aws_instance.api.id
  domain   = "vpc"
}
```

*No ordering instructions anywhere. Only references.*

![Dependency graph from top to bottom. aws_vpc.main has no references and is created first, highlighted in yellow. Two arrows go from it to aws_subnet.app and aws_security_group.api, which both use aws_vpc.main.id. Both of those point to aws_instance.api, which uses the subnet and security group IDs. The instance points to aws_eip.api at the bottom, in black, which uses aws_instance.api.id.](../images/terraform-resource-dependencies/1796030272111-353536839.png)

*Arrows read as "must exist before". The subnet and the security group have no edge between them, so they can be created at the same time.*

You can print the graph yourself. Since Terraform 1.7, `terraform graph` shows a short summary with only resources, in the DOT language. You need `terraform init` first, but no cloud credentials.

```bash
terraform graph
```

*Run inside the project folder after terraform init.*

```plaintext
digraph G {
  rankdir = "RL";
  node [shape = rect, fontname = "sans-serif"];
  "aws_eip.api" [label="aws_eip.api"];
  "aws_instance.api" [label="aws_instance.api"];
  "aws_security_group.api" [label="aws_security_group.api"];
  "aws_subnet.app" [label="aws_subnet.app"];
  "aws_vpc.main" [label="aws_vpc.main"];
  "aws_eip.api" -> "aws_instance.api";
  "aws_instance.api" -> "aws_security_group.api";
  "aws_instance.api" -> "aws_subnet.app";
  "aws_security_group.api" -> "aws_vpc.main";
  "aws_subnet.app" -> "aws_vpc.main";
}
```

Read each line as "left depends on right". `aws_instance.api -> aws_subnet.app` means the instance needs the subnet. If Graphviz is installed, `terraform graph | dot -Tsvg > graph.svg` turns this into a picture. For the full internal graph with providers and other nodes, add `-type=plan`.

---

## 4. How Terraform Walks the Graph

![Two rows. First row from left to right: read .tf files in any order. Find references, every attribute use. Build the graph with an edge per reference, highlighted in yellow. An arrow goes down to the second row: walk the graph, ready nodes in parallel, in yellow. Then apply complete, safe order kept, in black.](../images/terraform-resource-dependencies/1796030275474-114824326.png)

*Terraform builds the whole graph first, then walks it.*

During `plan` and `apply`, Terraform starts with every node that has no unfinished dependencies and runs them together. When a node finishes, any node that was waiting only on it becomes ready. By default, at most 10 operations run at once. You can change this with `-parallelism=N`, which is useful when a cloud API starts throttling you.

In the plan, values that do not exist yet are shown as `(known after apply)`. That is the visible sign of a dependency. This plan excerpt is trimmed to the relevant attributes:

```plaintext
  # aws_subnet.app will be created
  + resource "aws_subnet" "app" {
      + cidr_block = "10.20.1.0/24"
      + id         = (known after apply)
      + vpc_id     = (known after apply)
    }
```

The apply output shows the walk in action. Here is a typical run of Aarav's test stack in `ap-south-1`; your IDs and timings will differ.

```plaintext
aws_vpc.main: Creating...
aws_vpc.main: Creation complete after 2s [id=vpc-0c4a1e9b27d3f5a61]
aws_subnet.app: Creating...
aws_security_group.api: Creating...
aws_subnet.app: Creation complete after 1s [id=subnet-07b2d4e6f8a1c3e59]
aws_security_group.api: Creation complete after 3s [id=sg-0e5f7a9c1b3d2e4f6]
aws_instance.api: Creating...
aws_instance.api: Creation complete after 14s [id=i-0a8c6e4f2b1d3a5c7]
aws_eip.api: Creating...
aws_eip.api: Creation complete after 2s [id=eipalloc-03d5f7b9a1c2e4f68]

Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

Notice the subnet and the security group start together, because neither needs the other. The instance waits for both. The Elastic IP waits for the instance.

---

## 5. Destroy and Replace Run in Reverse

The same graph protects you when things are removed. On `terraform destroy`, Terraform walks the edges backwards: the Elastic IP goes first, then the instance, then the subnet and security group together, and the VPC last. AWS would refuse to delete a VPC that still has a subnet in it, and the reversed graph avoids that error.

```plaintext
aws_eip.api: Destroying... [id=eipalloc-03d5f7b9a1c2e4f68]
aws_eip.api: Destruction complete after 2s
aws_instance.api: Destroying... [id=i-0a8c6e4f2b1d3a5c7]
aws_instance.api: Destruction complete after 41s
aws_subnet.app: Destroying... [id=subnet-07b2d4e6f8a1c3e59]
aws_security_group.api: Destroying... [id=sg-0e5f7a9c1b3d2e4f6]
aws_subnet.app: Destruction complete after 1s
aws_security_group.api: Destruction complete after 1s
aws_vpc.main: Destroying... [id=vpc-0c4a1e9b27d3f5a61]
aws_vpc.main: Destruction complete after 1s

Destroy complete! Resources: 5 destroyed.
```

Dependencies also spread changes. If you change the VPC's CIDR block, the VPC must be replaced, so its ID changes, so the subnet and security group must be replaced too. The plan shows these as `# forces replacement`. Reading the graph helps you predict how far one small edit will travel.

---

## 6. Cycles and How to Break Them

A graph cannot have a loop. The classic way to create one is two security groups that allow each other with inline rules: the app group references the database group, and the database group references the app group.

```hcl
resource "aws_security_group" "app" {
  name   = "app"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.db.id]
  }
}

resource "aws_security_group" "db" {
  name   = "db"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }
}
```

*Each group needs the other's ID before it can be created.*

Terraform catches this before touching AWS. With Terraform 1.17, `terraform validate` prints:

```plaintext
Error: Cycle:
  aws_security_group.db
  aws_security_group.app
```

The fix is to move the rule out into its own resource, so both groups can be created first and the rule joins them afterwards.

```hcl
resource "aws_security_group" "app" {
  name   = "app"
  vpc_id = aws_vpc.main.id
}

resource "aws_security_group" "db" {
  name   = "db"
  vpc_id = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}
```

*Now both groups depend only on the VPC, and the rule depends on both groups.*

> **Note**
> 
> When you see a cycle, look for two resources that each hold a piece of the other. Splitting the shared piece into a separate resource breaks the loop almost every time.

---

## 7. Aarav's Environment, Rebuilt Properly

Aarav spent one afternoon removing the runbook instead of following it.

1. **Find the pasted IDs:** `grep -En 'vpc-|subnet-|sg-' *.tfvars` listed 11 hard coded IDs.
2. **Replace each with a reference:** `vpc_id = var.vpc_id` became `vpc_id = aws_vpc.main.id`, and the matching variables were deleted.
3. **Check the graph:** `terraform graph` showed every expected edge, with no orphan resources waiting on a variable.
4. **Plan a new customer:** one `terraform plan` showed 63 resources to add, with IDs as `(known after apply)`.
5. **Apply once:** a single `terraform apply` finished in about 6 minutes, with no `-target` flags.
6. **Delete the runbook:** the six manual rounds were replaced by one command in the pipeline.

> 💡 **What changed**
> 
> Terraform always knew how to order the resources. The old runbook hid that knowledge by feeding IDs in as plain strings, which carry no dependency at all. Once the code said where each value came from, the 50 minute ritual became a 6 minute apply and the wrong ID mistake became impossible.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform ignores block and file order and follows references only.
- Reality: independent resources are created in parallel, up to 10 at a time by default.
- Reality: a reference through a local, data source or module output still creates an edge.
- Reality: destroy uses the same graph in reverse, so dependents are removed first.

**❌ Cons**

- Myth: put the VPC at the top of the file so it is created first.
- Myth: Terraform creates resources one by one in a fixed sequence.
- Myth: only a direct aws_xxx.name.id inside the block counts.
- Myth: destroy needs its own careful ordering with -target.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pasting IDs from an earlier apply | No dependency exists, and a wrong ID slips in | Reference the resource attribute directly |
| Using -target to force an order | Slow manual steps and partial state | Let references drive the order in one apply |
| Inline rules that point at each other | Error: Cycle and nothing is created | Use separate rule resources |
| Building names with a hard coded string | The resource is created before the thing it names | Interpolate the attribute, such as aws_s3_bucket.logs.id |
| Assuming a dependency exists without a reference | Random failures when things run in parallel | Add a reference, or an explicit depends_on in the next topic |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Terraform decide creation order? | References build a directed acyclic graph; file order is ignored |
| What is an implicit dependency? | One created by using another object's attribute in an expression |
| Does Terraform create resources in parallel? | Yes, ready nodes run together, default parallelism is 10 |
| What order does destroy use? | The reverse of the dependency graph |
| How do you fix a cycle error? | Find the mutual references and split the shared part into its own resource |
| How do you see the graph? | terraform graph, piped to Graphviz dot if you want an image |

#### A weak answer and a strong one

> Terraform creates resources in the order you write them, so I keep the VPC at the top.

> Terraform reads all the .tf files, turns every reference such as aws_vpc.main.id into an edge in a dependency graph, and walks it with up to 10 operations in parallel. Destroy walks it backwards. In my last role I replaced pasted subnet IDs with references, which removed six targeted applies and cut environment creation from 50 minutes to about 6.

The strong answer explains the mechanism, mentions parallelism and destroy order, and ends with a real result that invites good follow up questions.

---

## 11. Try This Today

This exercise needs Terraform and about 20 minutes. Planning and graphing need no AWS account at all.

- **Write the stack:** copy the VPC, subnet, security group, instance and Elastic IP blocks from section 3 into `main.tf`, with an `aws` provider block and a `variable "ami_id"`.
- **Initialise:** run `terraform init` and then `terraform validate`.
- **Print the graph:** run `terraform graph` and check that you see the five edges from section 3.
- **Break it on purpose:** paste the two security groups with inline rules from section 6, run `terraform validate` and read the cycle error.
- **Fix it:** split the rule into `aws_vpc_security_group_ingress_rule` and validate again.
- **Optional:** on a free tier account, apply with a `t3.micro` instance, watch the parallel creation lines, then run `terraform destroy` straight away.

---

## 12. Key Takeaways

- Using one object's attribute inside another creates an implicit dependency.
- Terraform builds a directed graph from all references and ignores file and block order.
- Ready resources run in parallel, 10 at a time by default, and destroy runs the graph in reverse.
- References through locals, data sources and module outputs count too.
- A cycle means two objects need each other; split the shared piece into its own resource.
- Next up is **Explicit Dependencies (depends_on)**, which covers the rare cases where a real dependency has no reference to carry it.
