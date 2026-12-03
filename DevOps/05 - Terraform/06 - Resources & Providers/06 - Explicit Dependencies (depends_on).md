# Explicit Dependencies (depends_on)

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-explicit-dependencies-depends-on

Saanvi was an SRE at a payments company in Mumbai that settled money to about 12,000 merchants every night. The payouts service ran on EC2 instances built by Terraform. Each new instance downloaded the release jar from S3 in its boot script and started the service. Most of the time it worked. About one launch in five, the instance came up, the jar never arrived, and the load balancer marked it unhealthy.

The worst night was a Tuesday. A fresh instance failed at 11:40 PM, the nightly batch started 35 minutes late, and the support team spent the next morning answering merchants. `/var/log/cloud-init-output.log` on the broken instance showed one line that mattered: `An error occurred (AccessDenied) when calling the GetObject operation`. The role had S3 read access in the code. It just did not have it yet when the instance booted. Terraform had created the instance and the policy attachment at the same time, because nothing in the code said one needed the other.

![Map of this topic. At the top is a black header node, Explicit Dependencies, pointing to six parts. The core idea, order without a reference. Hidden dependencies such as IAM, NAT and boot scripts. Syntax and rules, whole objects and a static list. Modules and data, the hidden costs. Not a timer, time_sleep for propagation. And interview questions, what they really ask.](../images/terraform-explicit-dependencies-depends-on/1796030720834-598455205.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What depends_on Is

> 💡 **In one line**
> 
> `depends_on` is a meta argument that tells Terraform "finish these objects before this one", for the rare cases where a real dependency exists but no attribute reference in the code shows it.

In the previous topic you saw that references build the dependency graph. `depends_on` adds an edge by hand. No value flows along that edge. It only changes the order: create the listed objects first, and on destroy, remove this object before them.

It works on every `resource` block whatever the provider, and also on `data` blocks, `module` blocks and `output` blocks. Because it is a meta argument, Terraform handles it itself; the AWS or Azure provider never sees it.

> A reference says "I need your value". depends_on says "I need you to exist, even though I never read anything from you".

---

## 2. Dependencies That References Cannot See

Hidden dependencies almost always involve something that happens outside Terraform's view: a permission checked later by a cloud service, a script that runs on boot, or a side effect inside another module.

| Situation | Why no reference exists | Common fix |
|---|---|---|
| EC2 boot script reads S3 | The instance uses the role, not the policy attachment | depends_on the policy attachment |
| EKS node group needs IAM policies | The node group only takes the role ARN | depends_on the role policy attachments |
| NAT gateway in a public subnet | It needs the internet gateway but never references it | depends_on aws_internet_gateway |
| Lambda writes logs at first run | The function references the role, not its logging policy | depends_on the policy attachment |
| Database module needs the network module's routes | Only subnet IDs are passed, not the routes | depends_on = [module.network] on the module |

The AWS provider documentation itself uses `depends_on` in the NAT gateway and EKS node group examples. A bonus of the EKS case is destroy order: the IAM policies stay attached until the node group has been fully deleted, so the nodes can clean up properly.

---

## 3. Syntax and Rules

```hcl
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id

  depends_on = [aws_internet_gateway.main]
}
```

*The NAT gateway references the Elastic IP and subnet, and waits for the internet gateway through depends_on.*

- **Always a list:** even for one object, it is `[aws_internet_gateway.main]`, with square brackets.
- **Whole objects only:** you list a resource, data source or module address, never one of its attributes.
- **Static:** the list is read before any values are known, so it cannot contain variables, conditionals or function calls.
- **Order inside the list does not matter:** Terraform waits for all of them.

If you point at an attribute, `terraform validate` stops you. This is the real Terraform 1.17 message:

```plaintext
Error: Invalid depends_on reference

  on app.tf line 8, in resource "aws_s3_bucket" "artifacts":
   8:   depends_on = [aws_iam_role.payouts.arn]

References in depends_on must be to a whole object (resource, etc), not to an
attribute of an object.
```

---

## 4. Saanvi's Fix in Code

Saanvi first drew the real picture. The instance referenced the instance profile, and the profile referenced the role. The policy attachment also referenced the role. So the attachment and the instance were siblings with no edge between them, and Terraform happily created them in parallel. The boot script also had the bucket name typed as a plain string, so there was no edge to the S3 object either.

![Dependency picture for the payouts instance. At the top, aws_iam_role.payouts, the EC2 role. From it, arrows go to the instance profile, which references the role, and to the policy attachment for S3 read access, highlighted in yellow. Separately there is aws_s3_object.app_jar, the release file. The instance profile points with a solid arrow to aws_instance.payouts at the bottom, in black, whose boot script gets the jar. The policy attachment points to the instance with a dashed arrow labelled depends_on. The S3 object points to the instance with a solid arrow labelled reference in user_data.](../images/terraform-explicit-dependencies-depends-on/1796030722234-343823944.png)

*Solid arrows come from references. The dashed arrow is the one edge only depends_on can add.*

The fix used each tool for what it is good at. The jar location became a reference, which gives a real edge for free. The permission, which nothing reads, got `depends_on`.

```hcl
resource "aws_instance" "payouts" {
  ami                  = var.ami_id
  instance_type        = "t3.medium"
  subnet_id            = var.subnet_id
  iam_instance_profile = aws_iam_instance_profile.payouts.name

  user_data = <<-EOT
    #!/bin/bash
    aws s3 cp s3://${aws_s3_object.app_jar.bucket}/${aws_s3_object.app_jar.key} /opt/payouts/app.jar
    systemctl start payouts
  EOT

  depends_on = [aws_iam_role_policy_attachment.s3_read]
}
```

*The user_data interpolation creates an implicit edge to the jar. depends_on adds the edge to the policy attachment.*

`terraform graph` confirmed both new edges. This is the relevant part of the output from the validated configuration:

```bash
terraform graph | grep '"aws_instance.payouts" ->'
```

```plaintext
  "aws_instance.payouts" -> "aws_iam_instance_profile.payouts";
  "aws_instance.payouts" -> "aws_iam_role_policy_attachment.s3_read";
  "aws_instance.payouts" -> "aws_s3_object.app_jar";
```

---

## 5. The Hidden Cost on Modules and Data Sources

`depends_on` is safe on a single resource. On modules and data sources it has side effects worth knowing before you use it.

#### On a module

```hcl
module "database" {
  source     = "./modules/database"
  depends_on = [module.network]
}
```

*Every object inside the database module now waits for every object inside the network module.*

That is a coarse edge. If the network module has 40 resources and the database needs only the route tables, the whole database module still waits for all 40. Worse, any data source inside the database module now waits for pending changes in the network module, which brings us to the second cost.

#### On a data source

Normally a data source is read during `plan`. With `depends_on`, if anything it depends on has changes pending, Terraform must wait and read it during `apply`. Every attribute becomes `(known after apply)`, and anything that uses it may show as changing in every plan. A trimmed plan excerpt looks like this:

```plaintext
  # data.aws_caller_identity.current will be read during apply
  # (depends on a resource or a module with changes pending)
 <= data "aws_caller_identity" "current" {
      + account_id = (known after apply)
      + arn        = (known after apply)
      + id         = (known after apply)
      + user_id    = (known after apply)
    }
```

> **Note**
> 
> Before adding depends_on to a module or data source, check whether passing one specific output into it, such as a route table ID, would create a smaller and more honest edge.

---

## 6. depends_on Is Not a Timer

`depends_on` waits until Terraform has finished creating an object. It does not wait until the cloud has fully spread that change everywhere. AWS IAM is eventually consistent, and AWS documents that new permissions can take a short time to take effect in every place. On most days the instance boot takes longer than that, so ordering alone is enough. When it is not, a pause made with the `hashicorp/time` provider adds a real delay to the graph.

```hcl
resource "time_sleep" "iam_propagation" {
  depends_on      = [aws_iam_role_policy_attachment.s3_read]
  create_duration = "20s"
}

resource "aws_instance" "worker" {
  ami                  = var.ami_id
  instance_type        = "t3.small"
  subnet_id            = var.subnet_id
  iam_instance_profile = aws_iam_instance_profile.payouts.name
  depends_on           = [time_sleep.iam_propagation]
}
```

*The sleep starts after the attachment, and the instance starts after the sleep.*

Use this only when you have seen a propagation failure. A boot script that retries `aws s3 cp` a few times is often the more robust fix, because it also survives a slow network.

---

## 7. Choosing the Right Tool

![Decision flow from top to bottom. First yellow question: does B use an attribute of A? If yes, use the reference, implicit, nothing to add. If no, a second yellow question: must A exist before B works? If no, there is no dependency, let them run in parallel, in grey. If yes, add depends_on on the smallest object, in black.](../images/terraform-explicit-dependencies-depends-on/1796030723819-907780189.png)

*Reach for depends_on last, and point it at the smallest object that solves the problem.*

| Tool | Passes a value | Controls order | Waits real time | Use it when |
|---|---|---|---|---|
| Reference | Yes | Yes | No | B reads any attribute of A |
| depends_on | No | Yes | No | B needs A to exist but reads nothing from it |
| time_sleep with depends_on | No | Yes | Yes | A exists but takes time to spread, like IAM |
| -target on the command line | No | Only for that run | No | Emergency fixes, never as a design |

---

## 8. Common Myths

**✅ Pros**

- Reality: depends_on is for hidden dependencies only; references remain the first choice.
- Reality: it orders destroy too, removing this object before what it depends on.
- Reality: it waits for creation to finish, not for the cloud to finish spreading a change.
- Reality: on modules and data sources it can slow applies and cause noisy plans.

**❌ Cons**

- Myth: add depends_on everywhere to be safe.
- Myth: depends_on only affects terraform apply, not destroy.
- Myth: depends_on guarantees an IAM permission works the moment it is created.
- Myth: depends_on is free, so module level edges cost nothing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| depends_on where a reference already exists | Extra noise and a less readable graph | Remove it; the reference already orders things |
| Pointing at an attribute like .arn | Invalid depends_on reference error | List the whole object address |
| Module wide depends_on for one resource | Slow applies and deferred data sources | Pass the specific output the module needs |
| Typing names as plain strings | No edge, random ordering failures | Interpolate the attribute so a reference exists |
| Treating depends_on as a delay | IAM errors still appear now and then | Add retries or a time_sleep after the dependency |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When do you need depends_on? | A real dependency with no attribute reference, like IAM permissions |
| Implicit vs explicit dependency? | References create implicit edges; depends_on adds one by hand with no value |
| Can depends_on take an expression? | No, a static list of whole object addresses |
| Risks of depends_on on a module? | Every object waits, data sources defer to apply, plans get noisy |
| Does it fix IAM propagation delays? | No, it orders creation; use retries or time_sleep for propagation |

#### A weak answer and a strong one

> depends_on makes one resource wait for another, so I add it whenever I am not sure about the order.

> I prefer references because they carry a value and an order. I use depends_on only when a dependency is invisible to Terraform, like an EC2 boot script that needs an IAM policy attachment. I avoid it on modules and data sources because it defers reads to apply. When I fixed this for a payouts service, the reference covered the S3 object and depends_on covered the policy, and the one in five boot failures stopped.

The strong answer shows judgement: when to use it, when not to, and a real case with a measurable result.

---

## 11. Try This Today

About 20 minutes with Terraform installed. Validating and graphing need no AWS credentials.

- **Build the siblings:** write an `aws_iam_role`, an `aws_iam_role_policy_attachment`, an `aws_iam_instance_profile` and an `aws_instance` that uses the profile.
- **Look for the gap:** run `terraform init` and `terraform graph`, and notice there is no edge from the instance to the attachment.
- **Add the edge:** add `depends_on = [aws_iam_role_policy_attachment.s3_read]` and run `terraform graph` again.
- **Break the rule:** change it to `.policy_arn` and read the error from `terraform validate`.
- **Compare:** remove depends_on and instead interpolate an attribute of the attachment into a tag; check the graph shows the same edge.

---

## 12. Key Takeaways

- depends_on adds an ordering edge when no reference exists; no value flows along it.
- It works on resources, data sources, modules and outputs, and also orders destroy.
- It takes a static list of whole objects, never attributes or expressions.
- On modules and data sources it is coarse and can defer reads to apply, so prefer passing outputs.
- It orders creation but does not wait for eventual consistency; retries or time_sleep handle that.
- Next up is **Resource Lifecycle**, which shows how create_before_destroy, prevent_destroy and ignore_changes change the way Terraform replaces and protects resources.
