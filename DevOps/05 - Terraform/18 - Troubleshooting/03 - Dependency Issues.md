# Dependency Issues

*Terraform › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-dependency-issues

Harsh looked after infrastructure at a payroll software company in Gurugram. Every pull request got its own preview environment built by Terraform: an IAM role, an EC2 instance and a small database, about 25 environments a week. Terraform always reported *Apply complete!*, but roughly one environment in four came up broken. The app returned 502, and someone had to SSH in and restart the service by hand. At 20 minutes each, that was about 8 engineer hours a month spent on a problem nobody could reproduce on demand.

Then a teammate refactored the security groups so the app and database groups referenced each other, and every pipeline started failing with `Error: Cycle`. No preview environment could be built for an entire afternoon, during the week before payroll day. Both problems had the same root: Terraform's idea of what depends on what did not match reality. This topic is about finding and fixing those gaps.

![Map of this topic. At the top is Dependency Issues in a black box. Below it are six parts in two rows inside a dashed box. Top row: how order is decided, references build a graph, in yellow. Seeing the graph with terraform graph output. Hidden dependencies, depends_on and time_sleep. Bottom row: cycle errors, where A needs B and B needs A, in yellow. Destroy and replace problems, objects still in use. And interview questions, what they really ask, in grey.](../images/terraform-dependency-issues/1796031574353-963204313.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Dependency Issue Is

> 💡 **In one line**
> 
> A dependency issue happens when the order Terraform works out from your code does not match the order the real system needs, so something is created, changed or destroyed before the thing it relies on is ready or after the thing that relies on it is gone.

They show up in three shapes:

- **Missing edge:** Terraform does not know B needs A, so it creates them at the same time. Failures are random, like Harsh's 502s.
- **Cycle:** A needs B and B needs A, so there is no valid order at all. Terraform refuses to plan.
- **Wrong destroy or replace order:** Terraform tries to delete something still in use, by another resource or by something Terraform does not manage.

The random ones are the worst, because a retry often "fixes" them and hides the real cause.

---

## 2. How Terraform Decides the Order

Terraform reads every reference like `aws_iam_role.app.name` in your code and turns it into an edge in a **dependency graph**. Then it walks the graph, running up to 10 operations at once by default. Anything without an edge between them can run in parallel.

Here is Harsh's original configuration. Read it carefully and look for what is missing.

```hcl
resource "aws_iam_role" "app" {
  name = "payroll-app"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "app_s3" {
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_iam_instance_profile" "app" {
  name = "payroll-app"
  role = aws_iam_role.app.name
}

resource "aws_instance" "app" {
  ami                  = "ami-0abcdef1234567890"
  instance_type        = "t3.medium"
  iam_instance_profile = aws_iam_instance_profile.app.name

  user_data = <<-EOT
    #!/bin/bash
    aws s3 cp s3://payroll-releases/app.jar /opt/app/app.jar
    systemctl start payroll
  EOT
}
```

![Dependency graph of the broken configuration. The IAM role app has no dependencies. Both the instance profile and the policy attachment, shown in yellow, use role.name, so they wait for the role. The EC2 instance uses profile.name, so it waits for the instance profile. A dotted arrow from the policy attachment to the instance is labelled no edge, because nothing references it, so the instance does not wait. The final black box shows user_data at boot failing the S3 download with AccessDenied.](../images/terraform-dependency-issues/1796031575323-943738208.png)

*The instance waits for the profile, but nothing makes it wait for the policy.*

The instance references the profile, and the profile references the role. Nothing references the policy attachment. So Terraform attaches the S3 policy and launches the instance at the same time. When the instance boots fast, its user data runs `aws s3 cp` before the permission exists, gets AccessDenied, and the app never starts. Terraform has no idea, because the instance itself was created successfully.

---

## 3. Seeing the Graph

You do not have to guess the order. `terraform graph` prints it in the DOT format. It works offline after `terraform init`. This is the real output for the configuration above on Terraform 1.17:

```bash
terraform graph
```

```plaintext
digraph G {
  rankdir = "RL";
  node [shape = rect, fontname = "sans-serif"];
  "aws_iam_instance_profile.app" [label="aws_iam_instance_profile.app"];
  "aws_iam_role.app" [label="aws_iam_role.app"];
  "aws_iam_role_policy_attachment.app_s3" [label="aws_iam_role_policy_attachment.app_s3"];
  "aws_instance.app" [label="aws_instance.app"];
  "aws_iam_instance_profile.app" -> "aws_iam_role.app";
  "aws_iam_role_policy_attachment.app_s3" -> "aws_iam_role.app";
  "aws_instance.app" -> "aws_iam_instance_profile.app";
}
```

Each arrow reads "depends on". There is no line from `aws_instance.app` to the policy attachment, which proves the bug. For a picture, install Graphviz and run `terraform graph | dot -Tsvg > graph.svg`. On a big project, filter the text instead with `terraform graph | grep aws_instance.app`.

---

## 4. Hidden Dependencies and depends_on

A **hidden dependency** is one that exists in the real world but not in any attribute. The instance does not use any value from the policy attachment, so a reference is impossible. That is exactly what `depends_on` is for.

```hcl
resource "aws_instance" "app" {
  ami                  = "ami-0abcdef1234567890"
  instance_type        = "t3.medium"
  iam_instance_profile = aws_iam_instance_profile.app.name

  depends_on = [aws_iam_role_policy_attachment.app_s3]
}
```

*user_data unchanged and left out here. depends_on takes a list of whole resources or modules, never single attributes.*

```plaintext
  "aws_instance.app" -> "aws_iam_instance_profile.app";
  "aws_instance.app" -> "aws_iam_role_policy_attachment.app_s3";
```

The new edge appears in the graph. Common hidden dependencies worth knowing:

- **IAM policy before compute:** instances, Lambda functions or pods that use permissions at startup.
- **Internet gateway before EIP and NAT gateway:** the AWS provider docs recommend depends_on on the internet gateway for both.
- **Bucket policy before a service writes:** for example, load balancer access logs going to an S3 bucket.

Some cloud APIs are **eventually consistent**: the create call succeeds, but the change takes a few seconds to be visible everywhere. The AWS provider already retries many of these cases. When it does not, a deliberate pause is the honest fix, using the `hashicorp/time` provider.

```hcl
resource "time_sleep" "iam_propagation" {
  create_duration = "20s"

  depends_on = [aws_iam_role_policy_attachment.app_s3]
}
```

*Then make the instance depend on time_sleep.iam_propagation. Use this only for real propagation delays, not to hide a missing reference.*

---

## 5. Cycles: When Two Resources Need Each Other

Harsh's teammate wrote inline rules so the app group allowed the database group and the database group allowed the app group. Each group needed the other's ID before it could exist. `terraform validate` catches it straight away:

```plaintext
╷
│ Error: Cycle:
│   aws_security_group.db
│   aws_security_group.app
│
╵
```

The fix is to break the loop by moving the rules into their own resources. Both groups can now be created first, with no rules, and the rules come after.

```hcl
resource "aws_security_group" "app" {
  name   = "payroll-app"
  vpc_id = var.vpc_id
}

resource "aws_security_group" "db" {
  name   = "payroll-db"
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_db" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.db.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}
```

The same pattern breaks most cycles: split the thing that creates the loop, usually a rule, policy or attachment, into a separate resource. Cycles can also come from `depends_on` you added yourself, or from modules whose outputs feed each other, so read every name in the error.

---

## 6. Destroy and Replace Order Problems

Terraform destroys in reverse graph order, so a correct graph usually means a correct destroy. Problems come from objects Terraform does not manage, or from replacing something still in use.

| Error you see | Usual cause | Fix |
|---|---|---|
| DependencyViolation: resource sg-... has a dependent object | A network interface created outside Terraform, for example by a Kubernetes load balancer, still uses the group | Delete the Kubernetes Service or other owner first, then destroy |
| DependencyViolation: The vpc ... has dependencies and cannot be deleted | A load balancer or endpoint made by a controller still sits in the VPC | Clean up controller made resources before destroying the network |
| ResourceInUse: Target group is currently in use by a listener | A replaced target group must be deleted while the listener still points to it | create_before_destroy with name_prefix |
| DeleteConflict: Cannot delete entity, must detach all policies first | A policy was attached to the IAM role outside Terraform | Manage every attachment in code, or set force_detach_policies = true |

```hcl
resource "aws_lb_target_group" "app" {
  name_prefix = "pay-"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}
```

*name_prefix avoids a name clash, because the old and new target groups exist together for a moment.*

---

## 7. Reading the Error and Picking the Fix

![Decision flow for dependency errors. At the top, in black: apply or destroy fails, read the exact error. Three branches. Error Cycle, A and B need each other, leads to split the link with separate rule resources, in yellow. AccessDenied, something not ready yet, leads to add the missing edge with a reference or depends_on, in yellow. DependencyViolation or ResourceInUse leads to fix the order by cleaning up or creating first with create_before_destroy, in yellow.](../images/terraform-dependency-issues/1796031576272-641391114.png)

*The error message itself usually tells you which kind of dependency problem you have.*

#### Harsh's fix, step by step

1. **Reproduce:** check the boot log with `sudo grep -i denied /var/log/cloud-init-output.log` on a broken instance and find the AccessDenied from `aws s3 cp`.
2. **Prove it:** run `terraform graph` and confirm there is no edge from the instance to the policy attachment.
3. **Add the edge:** put `depends_on = [aws_iam_role_policy_attachment.app_s3]` on the instance.
4. **Break the cycle:** move the security group rules into `aws_vpc_security_group_ingress_rule` resources.
5. **Check in CI:** run `terraform validate` on every pull request so a cycle fails in seconds, not after merge.
6. **Measure:** over the next 60 preview environments, none came up broken.

> 💡 **What changed**
> 
> Retrying had made the problem look random. Once Harsh read the graph instead of the symptoms, both bugs were visible in a few lines of DOT output, and each fix was one small change to the code.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform orders resources only by references and depends_on, not by file order.
- Reality: a real attribute reference is better than depends_on whenever one exists.
- Reality: lowering -parallelism slows applies but does not fix a missing edge.
- Reality: a successful apply only means the API calls succeeded, not that the app works.

**❌ Cons**

- Myth: resources are created in the order they appear in the .tf files.
- Myth: adding depends_on everywhere is the safe choice.
- Myth: running with -parallelism=1 fixes ordering bugs for good.
- Myth: Apply complete means everything is working.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding an ID or name instead of referencing the resource | No edge, so the order is random | Reference the attribute, like aws_iam_role.app.name |
| depends_on on a whole module | Everything waits, and its data sources may be read only at apply | Depend on the specific resource or output |
| depends_on on a data source | Its values become known after apply, causing noisy plans | Pass a real attribute into the data source instead |
| Retrying until it passes | The race stays and returns at the worst time | Read terraform graph and add the missing edge |
| time_sleep for every failure | Slow applies that still fail sometimes | Use it only for real propagation delays |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does Terraform decide order? | References build a graph; it walks it in parallel, 10 at a time by default |
| Implicit vs explicit dependency? | Implicit from attribute references, explicit from depends_on; prefer implicit |
| When is depends_on needed? | Real dependencies with no attribute to reference, like IAM permissions used at boot |
| How do you fix Error: Cycle? | Read the names, split rules or attachments into separate resources |
| Destroy fails with DependencyViolation. Why? | Something outside Terraform still uses the object; clean it up first |

#### A weak answer and a strong one

> Terraform figures out the order automatically, and if something fails I add depends_on or run apply again.

> Terraform builds a graph from attribute references and walks it in parallel. If a real dependency has no attribute to reference, like an instance that needs an IAM policy at boot, I add depends_on on that specific resource and confirm with terraform graph. For a cycle, such as two security groups referencing each other, I move the rules into separate ingress rule resources. We once cut broken preview environments from one in four to zero this way.

---

## 11. Try This Today

This needs no cloud account, only Terraform on your machine.

- **Build a graph:** create two `terraform_data` resources where the second uses `terraform_data.first.output` in its `input`, run `terraform init` and `terraform graph`, and find the edge.
- **Remove the edge:** replace the reference with a plain string and run `terraform graph` again. The edge is gone.
- **Make a cycle:** make each resource reference the other and run `terraform validate` to see `Error: Cycle`.
- **Fix it:** remove one reference, add `depends_on` instead where it makes sense, and validate again.

---

## 12. Key Takeaways

- Terraform orders work only from references and depends_on, then runs independent resources in parallel.
- terraform graph shows the real order; a missing arrow explains most random failures.
- Use depends_on for real dependencies that have no attribute to reference, and keep it narrow.
- Break cycles by splitting rules, policies or attachments into their own resources.
- Destroy errors usually mean something outside Terraform still uses the object.
- Next up is **Provider Errors**, which covers authentication failures, version conflicts and API errors that come from the provider itself.
