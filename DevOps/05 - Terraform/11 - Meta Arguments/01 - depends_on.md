# depends_on

*Terraform › Meta Arguments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-depends-on

Advik ran DevOps for a healthtech startup in Chennai that delivered lab reports to about 1,200 clinics. Every pull request got its own preview environment: a CI job ran `terraform apply`, built a small EC2 server in a private subnet, and the server downloaded its config file from S3 on first boot. Developers loved it, until roughly one preview in four started coming up broken.

The pattern made no sense at first. The same Terraform code, the same AMI, and yet three or four of the fifteen daily previews showed a dead app. Each rerun took 20 minutes, and developers started skipping previews entirely, which is how a broken PDF template reached two clinics in Madurai. When Advik finally opened `/var/log/cloud-init-output.log` on a failed server, the answer was one line: the S3 download had been refused with a 403.

The IAM policy that allowed the download existed. It had simply not existed yet when the server booted. Terraform had no idea the server needed it, so it built both at the same time. This lesson is about telling Terraform what it cannot see.

![Map of this topic. At the top is depends_on. Below it are six parts: what it does, an order Terraform cannot see. Implicit edges, references come first. Modules and data sources, costly side effects. Hidden dependency, an IAM policy race. The graph, parallel and then reverse. And interview questions, what they really ask.](../images/terraform-depends-on/1796030917060-848957096.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What depends_on Actually Is

> 💡 **In one line**
> 
> `depends_on` is a Terraform meta-argument that adds an explicit ordering edge, telling Terraform to finish creating or updating the listed resources or modules before working on this one, for dependencies that no reference in the code reveals.

Terraform builds a dependency graph from your configuration and then creates everything it can in parallel. Most of the time it figures out the order by itself. `depends_on` is the escape hatch for the cases where it cannot.

- **Where it works:** on resource blocks, data blocks, module blocks (since Terraform 0.13) and even output blocks.
- **What it takes:** a list of whole objects such as `aws_iam_role_policy.config_read` or `module.network`, written as plain references, never strings or computed expressions.
- **What it changes:** only ordering. It never passes values, and for a resource with `count` or `for_each` it applies to every instance.

---

## 2. Implicit Dependencies Come First

Whenever one block reads an attribute of another, Terraform records an edge. That is an **implicit dependency**, and it covers the vast majority of real code.

```hcl
resource "aws_iam_role" "app" {
  name = "report-app-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "config_read" {
  name = "read-app-config"
  role = aws_iam_role.app.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "arn:aws:s3:::${var.config_bucket}/*"
    }]
  })
}

resource "aws_iam_instance_profile" "app" {
  name = "report-app-profile"
  role = aws_iam_role.app.name
}

resource "aws_instance" "app" {
  ami                  = var.ami_id
  instance_type        = "t3.small"
  subnet_id            = var.private_subnet_id
  iam_instance_profile = aws_iam_instance_profile.app.name
  user_data            = file("${path.module}/bootstrap.sh")
}
```

*Advik's original code. Every arrow Terraform knows about comes from a reference like aws_iam_role.app.name.*

You can ask Terraform which edges it found. `terraform graph` prints the graph in DOT format; filtering the arrows on Terraform 1.x gives this for the code above:

```bash
terraform graph | grep -- '->'
```

```plaintext
  "aws_iam_instance_profile.app" -> "aws_iam_role.app";
  "aws_iam_role_policy.config_read" -> "aws_iam_role.app";
  "aws_instance.app" -> "aws_iam_instance_profile.app";
```

Read each arrow as "depends on". The instance waits for the profile, and both the profile and the policy wait for the role. Nothing connects the instance to the policy. To Terraform, they are strangers, so they can be built side by side.

---

## 3. The Hidden Dependency Problem

The instance profile points at the role, not at the policy attached to the role. Yet the app on the instance cannot work until that policy exists. The dependency is real, it just lives inside AWS behaviour and a boot script, not in any Terraform reference.

![The IAM race, from top to bottom. The IAM role is created first, shown in black. Two things depend on it: the instance profile, which references the role, and the role policy that allows s3:GetObject on the config bucket, shown in yellow. The EC2 instance depends only on the instance profile, then boots and runs user_data. A dotted line from the role policy to the instance is labelled no edge without depends_on. The instance leads to the failure in grey: 403 on config download, so the app never starts.](../images/terraform-depends-on/1796030918928-371502662.png)

*The policy and the instance have no edge between them, so Terraform is free to build them at the same time.*

A trimmed apply log from a failed preview shows the race. The instance starts while the policy is still being created:

```plaintext
aws_iam_role.app: Creation complete after 2s [id=report-app-role]
aws_iam_instance_profile.app: Creating...
aws_iam_role_policy.config_read: Creating...
aws_iam_instance_profile.app: Creation complete after 1s [id=report-app-profile]
aws_instance.app: Creating...
aws_iam_role_policy.config_read: Creation complete after 2s [id=report-app-role:read-app-config]
```

On the server, the boot log told the other half of the story:

```plaintext
fatal error: An error occurred (403) when calling the HeadObject operation: Forbidden
```

Classic hidden dependencies look like this one: IAM permissions an app needs at boot, a NAT route a private server needs before installing packages, a bucket policy a service needs before writing logs, or a database parameter that must be in place before a migration job runs.

---

## 4. Writing depends_on

Advik added one argument to the instance. The second entry fixes a related problem: private servers sometimes booted before the route to the NAT gateway existed, so package installs timed out.

```hcl
resource "aws_instance" "app" {
  ami                  = var.ami_id
  instance_type        = "t3.small"
  subnet_id            = var.private_subnet_id
  iam_instance_profile = aws_iam_instance_profile.app.name
  user_data            = file("${path.module}/bootstrap.sh")

  depends_on = [
    aws_iam_role_policy.config_read,
    aws_route.private_internet,
  ]
}
```

*The instance now waits for the policy and for the private route to the NAT gateway.*

Running the graph again shows the new edges:

```plaintext
  "aws_instance.app" -> "aws_iam_instance_profile.app";
  "aws_instance.app" -> "aws_iam_role_policy.config_read";
  "aws_instance.app" -> "aws_route.private_internet";
```

The syntax is strict. You can name a resource, a single instance like `aws_subnet.private[0]`, a data source or a module, but not an attribute. Terraform 1.x rejects this:

```plaintext
Error: Invalid depends_on reference

  on main.tf line 11, in resource "aws_instance" "app":
  11:   depends_on = [aws_iam_role_policy.config_read.id]

References in depends_on must be to a whole object (resource, etc), not to an
attribute of an object.
```

> **Note**
> 
> depends_on guarantees that the AWS API call for the policy has finished. IAM changes can still take a few seconds to be visible everywhere, so a boot script that reads S3 should also retry. Ordering and retries solve different halves of the problem.

```bash
#!/bin/bash
set -euo pipefail
for attempt in 1 2 3 4 5; do
  if aws s3 cp s3://report-app-config-prod/app.env /etc/report-app/app.env; then
    systemctl restart report-app
    exit 0
  fi
  echo "config download failed on attempt ${attempt}, retrying in 10 seconds"
  sleep 10
done
echo "config download failed after 5 attempts" >&2
exit 1
```

*bootstrap.sh: five tries, ten seconds apart, and a clear failure message if the config never arrives.*

---

## 5. depends_on on Modules and Data Sources

`depends_on` on a module is allowed and sometimes necessary, but it is a blunt tool.

```hcl
module "app" {
  source     = "./modules/app"
  depends_on = [module.network]
}
```

*Every resource and data source inside module.app now waits for everything inside module.network.*

- **Modules:** the whole module waits for the whole dependency. Applies get slower, and a change to any network resource can affect how the app module plans. Prefer passing outputs like `module.network.private_subnet_ids` as inputs, which creates precise implicit edges.
- **Data sources:** if a data block depends on something with pending changes, Terraform defers reading it until apply. Its values show as *known after apply*, and every resource using them can show changes in every plan.
- **Outputs:** `depends_on` in an output block is rare, but useful when a module output should only be considered ready after a hidden step, such as a policy attachment.

---

## 6. How Terraform Orders the Work

Once the graph is built, Terraform walks it. Anything with no unfinished parents starts right away, up to 10 operations at the same time by default. You can change that with `terraform apply -parallelism=5`, but you rarely need to.

![How Terraform orders the work, in two rows. First row, left to right: build the graph from references plus depends_on. Walk it in parallel, up to 10 operations at once, shown in yellow. Each child waits for its parents and starts after them. Second row: apply completes with every edge respected. Destroy reverses the graph so children go first, shown in yellow. The result in black: a safe order in both directions.](../images/terraform-depends-on/1796030920185-258715244.png)

*One graph drives both create order and destroy order.*

Destroy uses the same graph backwards. With a depends_on from the instance to the policy, a `terraform destroy` removes the instance before the policy, so the app never runs without its permissions during teardown.

|  | Implicit dependency | Explicit depends_on |
|---|---|---|
| Created by | Referencing an attribute | Listing an object in depends_on |
| Passes data | Yes, the referenced value | No, ordering only |
| Precision | Exact, one attribute | Whole object or module |
| Effect on plans | None beyond ordering | Can defer data sources and slow applies |
| When to use | Almost always | Only for dependencies no reference can express |

---

## 7. Advik's Fix, Done Properly

Advik treated it like an incident, not a quick patch.

1. **Prove the cause:** compare apply logs of good and bad previews; the bad ones always started the instance before the policy finished.
2. **Look for a reference first:** nothing on the instance can naturally read the policy, so an implicit edge is not possible here.
3. **Add depends_on** on the instance for the policy and the private route, and nothing else.
4. **Check the graph:** `terraform graph` now shows both new arrows.
5. **Add retries** in `bootstrap.sh` for IAM propagation delay.
6. **Write a one line reason** in the pull request description so the next engineer knows why the edge exists.

> 💡 **Why both changes mattered**
> 
> depends_on removed the race inside Terraform. The retry loop covered the few seconds AWS sometimes needs after the API call returns. Either one alone would have left a small failure rate; together, the next 200 previews all came up healthy.

Developers started trusting previews again, and the next template bug was caught in review instead of at a clinic in Madurai.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform already orders anything you reference, so most code needs no depends_on.
- Reality: depends_on only orders work; it never passes a value.
- Reality: extra depends_on slows applies and can make plans noisy.
- Reality: depends_on finishes the API call, but cloud propagation may still need a retry.

**❌ Cons**

- Myth: add depends_on everywhere to be safe.
- Myth: depends_on lets one resource read another's attributes.
- Myth: unnecessary depends_on is harmless.
- Myth: depends_on guarantees the cloud side is fully ready.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| depends_on for something already referenced | Clutter with no benefit | Trust implicit edges from references |
| Referencing an attribute in depends_on | Invalid depends_on reference error | List the whole resource or module |
| depends_on on a data source with pending changes | Values become known after apply, noisy plans | Pass a reference instead, or avoid the edge |
| Whole module depends_on a whole module | Slow applies and broad waits | Pass outputs as inputs for precise edges |
| Expecting depends_on to fix propagation delay | Rare failures continue | Add retries in the consumer as well |

---

## 10. Interview Questions on This Topic

This topic tests whether a candidate understands the dependency graph or just sprinkles depends_on until things work.

| Question | What a strong answer includes |
|---|---|
| Implicit vs explicit dependency? | References create edges automatically; depends_on adds edges for hidden dependencies |
| Give a real case for depends_on | IAM policy needed at boot, NAT route before package installs |
| Downsides of depends_on? | Slower applies, broad module waits, deferred data source reads |
| How do you see dependencies? | terraform graph, and the order in apply logs |
| What happens on destroy? | The graph runs in reverse, dependents are destroyed first |

#### A weak answer and a strong one

> depends_on is used to make one resource wait for another. I add it when resources need to be created in order.

> Terraform builds a graph from references and runs independent nodes in parallel, ten at a time by default. depends_on adds an edge only for dependencies no reference shows, like an EC2 instance whose boot script needs an IAM role policy that the instance profile never references. I keep it narrow because on modules it makes everything wait, and on data sources it can defer reads to apply. In one case I combined depends_on with retries in user_data, because IAM can take a few seconds to propagate.

The strong answer explains the graph, gives a concrete hidden dependency, knows the costs, and separates ordering from cloud propagation.

---

## 11. Try This Today

Only the Terraform CLI is needed. `terraform_data` is built in, so nothing is created in any cloud.

```hcl
resource "terraform_data" "role" {
  input = "app-role"
}

resource "terraform_data" "policy" {
  input = "s3-read-for-${terraform_data.role.output}"
}

resource "terraform_data" "server" {
  input      = "server-using-${terraform_data.role.output}"
  depends_on = [terraform_data.policy]
}
```

*Save as main.tf in an empty folder.*

- **Step 1:** run `terraform init` and `terraform graph`. Find the arrow from server to policy.
- **Step 2:** run `terraform apply -auto-approve` and watch role, then policy, then server get created.
- **Step 3:** run `terraform destroy -auto-approve` and confirm server goes first and role goes last.
- **Step 4:** delete the depends_on line, run `terraform graph` again and see that server and policy are now independent.

---

## 12. Key Takeaways

- Terraform builds a dependency graph from references and runs independent work in parallel, up to 10 at a time by default.
- depends_on adds an explicit edge for dependencies no reference can express, like an IAM policy needed at boot.
- It takes whole objects, never attributes, and only changes order, never values.
- On modules and data sources it is costly, so prefer passing outputs as inputs.
- Destroy walks the same graph in reverse, and cloud propagation can still need retries.
- Next up is **provider**, which shows how one configuration can use several provider configurations, such as two AWS regions, and how a resource picks the right one.
