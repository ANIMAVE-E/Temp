# Resource Block

*Terraform › Resources & Providers*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-resource-block

Samar had been a DevOps engineer for a year at a payroll software company in Noida. About 1,200 client companies used the product to run salaries, and the 30th of every month was the busiest day of the year, twelve times a year. The Terraform code was older than Samar's job. Resources had names like `server1`, `server2` and `sg_new_final`, and nobody could tell which one did what.

On the 29th, Samar picked up a cleanup ticket: give the resources meaningful names. `aws_instance.server1` became `aws_instance.payroll_api`. The plan said *1 to add, 0 to change, 1 to destroy*. Samar assumed Terraform would simply rename the server and typed `yes`. Terraform terminated the running payroll API instance and launched a fresh one.

The new instance came up with a different private IP, 10.40.1.87 instead of 10.40.1.25. That old IP was hardcoded in an internal DNS record and in two batch servers. Payroll runs failed for 47 minutes on the evening before salary day, and the support team handled more than 300 tickets. Samar had not broken Terraform. Samar had misunderstood how a resource block is identified. This lesson is everything Samar wished someone had explained first.

![Map of this topic. A black header node, Resource Block, points to six parts. The core idea, one block describes one object. Anatomy, the type, name and arguments. Plan actions, create, update and replace. Meta arguments, count, for_each and lifecycle. Renaming safely with the moved block. And interview questions, what they really ask.](../images/terraform-resource-block/1796031026441-58978387.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource Block Is

> 💡 **In one line**
> 
> A resource block declares one piece of infrastructure that Terraform should create and manage, such as an EC2 instance, an S3 bucket or a DNS record, by giving it a type, a local name and the arguments that describe how it should look.

Everything else in Terraform exists to support resource blocks. Variables feed them, locals shape their inputs, data sources look up things they need, providers talk to the APIs that create them, and outputs report on them. If you can read a resource block confidently, you can read most Terraform code.

A resource block is *declarative*. You do not write "create an instance". You write "an instance like this should exist", and Terraform works out whether that means create, change, replace or do nothing.

---

## 2. Anatomy of a Resource Block

Here is the payroll API server, written the way Samar's team writes it today.

```hcl
resource "aws_instance" "payroll_api" {
  ami                    = var.ami_id
  instance_type          = "t3.large"
  subnet_id              = aws_subnet.private_a.id
  vpc_security_group_ids = [aws_security_group.api.id]

  root_block_device {
    volume_size = 40
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "payroll-api"
  }
}
```

- **resource:** the keyword that starts the block.
- **"aws_instance":** the resource type. The prefix before the first underscore, `aws`, tells Terraform which provider handles it. The provider's documentation lists every argument the type accepts.
- **"payroll_api":** the local name. It only exists inside your code and state. AWS never sees it.
- **Arguments:** `ami`, `instance_type` and the rest. Some are required, many are optional with defaults.
- **Nested blocks:** `root_block_device` has no equals sign. It is a block inside the block, used for grouped settings.

Type plus name gives the resource **address**: `aws_instance.payroll_api`. That address is the key Terraform uses to match your code with an entry in the state file. It must be unique in the module. This one fact explains Samar's incident: change the name, and you change the address.

---

## 3. Arguments In, Attributes Out

You set **arguments**. After creation, the provider fills in **attributes** that only exist once the object is real, such as the instance ID, the ARN and the private IP. Other resources read them with the address plus the attribute name.

```hcl
resource "aws_route53_record" "api" {
  zone_id = aws_route53_zone.internal.zone_id
  name    = "api.payroll.internal"
  type    = "A"
  ttl     = 60
  records = [aws_instance.payroll_api.private_ip]
}
```

*The DNS record reads the instance's private IP instead of a hardcoded address, and Terraform creates the instance first because of that reference.*

To see every attribute Terraform stored for a resource, use `terraform state show`. This is from the payroll account in ap-south-1, trimmed; your values will differ.

```bash
terraform state show aws_instance.payroll_api
```

```plaintext
# aws_instance.payroll_api:
resource "aws_instance" "payroll_api" {
    ami                          = "ami-0e35ddab05955cf57"
    arn                          = "arn:aws:ec2:ap-south-1:123456789012:instance/i-0a7c3e91d24f5b6e8"
    availability_zone            = "ap-south-1a"
    id                           = "i-0a7c3e91d24f5b6e8"
    instance_state               = "running"
    instance_type                = "t3.large"
    private_ip                   = "10.40.1.25"
    subnet_id                    = "subnet-0b4d2e6f81a3c5d79"
    tags                         = {
        "Name" = "payroll-api"
    }
}
```

---

## 4. What Terraform Does With Each Block

On every plan, Terraform refreshes what it knows about real objects, then compares each resource block with state and reality. The answer decides the symbol you see in the plan.

![Decision flow from top to bottom. A black start node, the resource block aws_instance.payroll_api. First question: is it in state at this address, checked by type and name? If no, create, shown as plus in the plan. If yes, second question: does the real object differ, compared after refresh? If no, no changes, shown in grey. If yes, third question: can it update in place, which the provider decides? If yes, update in place, shown as tilde in the plan. If no, replace, shown as minus slash plus with forces replacement, highlighted in yellow.](../images/terraform-resource-block/1796031027789-119033992.png)

*Create, update in place or replace. A block whose address vanished from the code is destroyed.*

| Plan symbol | Meaning | Example |
|---|---|---|
| + create | Address in code, not in state | A new aws_s3_bucket block |
| ~ update in place | Same object, changed argument the API can modify | instance_type t3.large to t3.xlarge |
| -/+ replace | Argument cannot change on a live object | A new ami on aws_instance |
| - destroy | Address in state, gone from code | A deleted or renamed block |

Here is what a replacement looks like. The comment `# forces replacement` points at the argument responsible.

```plaintext
  # aws_instance.payroll_api must be replaced
-/+ resource "aws_instance" "payroll_api" {
      ~ ami        = "ami-0e35ddab05955cf57" -> "ami-02b8269d5e85954ef" # forces replacement
      ~ id         = "i-0a7c3e91d24f5b6e8" -> (known after apply)
      ~ private_ip = "10.40.1.25" -> (known after apply)
        tags       = {
            "Name" = "payroll-api"
        }
        # (28 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

> **Note**
> 
> Update in place does not always mean zero downtime. Changing `instance_type` on an EC2 instance is an in place update, but AWS has to stop and start the instance to do it. Always read what the change means for the real service.

---

## 5. Meta Arguments

Meta arguments work on every resource type, because Terraform itself handles them, not the provider.

| Meta argument | What it does | Example |
|---|---|---|
| count | Creates N copies; addresses get [0], [1] | count = 2 for two batch servers |
| for_each | One copy per map key or set item; addresses get ["key"] | One bucket per city |
| depends_on | Adds a dependency Terraform cannot see from references | Wait for a NAT gateway before boot scripts run |
| provider | Picks a non default provider configuration | provider = aws.singapore |
| lifecycle | Changes how create, update and destroy happen | prevent_destroy = true |

```hcl
resource "aws_instance" "batch" {
  count         = 2
  ami           = var.ami_id
  instance_type = "c6i.xlarge"
  subnet_id     = aws_subnet.private_a.id

  tags = {
    Name = "payroll-batch-${count.index}"
  }
}

resource "aws_s3_bucket" "payslips" {
  for_each = toset(["mumbai", "hyderabad"])
  bucket   = "acme-payslips-${each.key}"
}
```

*Addresses become aws_instance.batch[0], aws_instance.batch[1], aws_s3_bucket.payslips["mumbai"] and aws_s3_bucket.payslips["hyderabad"].*

Prefer `for_each` when items have names. With `count`, removing the first item shifts every index, and Terraform may replace resources that did not really change.

---

## 6. The lifecycle Block in Practice

These are the lifecycle settings you will meet most at work.

```hcl
resource "aws_security_group" "api" {
  name_prefix = "payroll-api-"
  vpc_id      = var.vpc_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "api_https" {
  security_group_id = aws_security_group.api.id
  cidr_ipv4         = "10.40.0.0/16"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
```

*create_before_destroy builds the replacement first. name_prefix avoids a name clash while both exist.*

```hcl
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["LastPatched"]]
  }
```

*Added inside aws_instance.payroll_api. ignore_changes stops Terraform fighting the patching tool that writes that tag.*

- **prevent_destroy:** any plan that would destroy this resource fails with an error. It is a seatbelt for databases and critical servers.
- **create_before_destroy:** for replacements, the new object is created before the old one is removed.
- **ignore_changes:** Terraform stops reporting drift on the listed arguments.
- **replace_triggered_by:** forces a replacement when another resource or attribute changes.

With `prevent_destroy` set, a risky plan stops like this. The message is from Terraform 1.x.

```plaintext
Error: Instance cannot be destroyed

  on main.tf line 18:
  18: resource "aws_instance" "payroll_api" {

Resource aws_instance.payroll_api has lifecycle.prevent_destroy set, but
the plan calls for this resource to be destroyed. To avoid this error and
continue with the plan, either disable lifecycle.prevent_destroy or reduce
the scope of the plan using the -target option.
```

---

## 7. Renaming Safely With moved

Samar's rename was a perfectly good idea. The missing piece was telling Terraform that the old address and the new address are the same object. Since Terraform 1.1, a `moved` block does exactly that.

![Two rows. Top row from left to right: the state address is aws_instance.server1, the code is renamed to payroll_api, and a moved block from old to new is added, highlighted in yellow. An arrow goes down to the bottom row. Bottom row from left to right: terraform plan shows has moved with 0 to destroy, the state is updated with the new address and the same ID, and the result, shown in black, is the same EC2 instance with the same IP and no downtime.](../images/terraform-resource-block/1796031029637-910024878.png)

*A moved block changes the address in state, not the real server.*

```hcl
moved {
  from = aws_instance.server1
  to   = aws_instance.payroll_api
}
```

```plaintext
  # aws_instance.server1 has moved to aws_instance.payroll_api
    resource "aws_instance" "payroll_api" {
        id                           = "i-0a7c3e91d24f5b6e8"
        tags                         = {
            "Name" = "payroll-api"
        }
        # (30 unchanged attributes hidden)
    }

Plan: 0 to add, 0 to change, 0 to destroy.
```

*Same instance ID, nothing to add or destroy.*

> 💡 **Read the last line first**
> 
> Before typing yes, read the Plan line. Any number in *to destroy* during a change you thought was harmless is a stop sign. Find out which address is being destroyed and why before going further.

After the incident, Samar fixed the code properly.

1. **Rename with moved blocks** for all 14 badly named resources, so the plan showed *0 to destroy*.
2. **Replace hardcoded IPs** with references like `aws_instance.payroll_api.private_ip` in the Route 53 record.
3. **Add prevent_destroy** to the payroll API instance and the RDS database.
4. **Switch count to for_each** for the city buckets so adding a city never shifts indexes.
5. **Add a CI check** that fails the pipeline when a plan destroys anything without an approval label.

The next cleanup renamed 14 resources in one pull request. The plan showed 14 moves and nothing else, and salary day ran without a single failed payroll job.

---

## 8. Common Myths

**✅ Pros**

- Reality: the local name lives only in your code and state; changing it changes the address.
- Reality: in place updates can still restart the service, like resizing an EC2 instance.
- Reality: Terraform infers order from references; depends_on is only for hidden dependencies.
- Reality: lifecycle and count work on every resource type because Terraform core handles them.

**❌ Cons**

- Myth: renaming a resource block renames the real object in AWS.
- Myth: ~ in the plan always means no downtime.
- Myth: you must list every dependency with depends_on.
- Myth: meta arguments only work on some providers.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming a block without moved | Terraform destroys and recreates the object | Add a moved block with from and to |
| Hardcoding IDs and IPs of other resources | Breaks when that resource is replaced | Reference attributes like aws_instance.x.private_ip |
| Using count for named items | Removing one item shifts indexes and replaces others | Use for_each with a set or map |
| Adding depends_on everywhere | Slower plans and hidden real dependencies | Use references; keep depends_on for hidden ones |
| Ignoring forces replacement | A live server or database gets recreated | Check that line and plan a safe change |

---

## 10. Interview Questions on This Topic

Expect resource blocks to be the base of most hands on Terraform questions.

| Question | What a strong answer includes |
|---|---|
| What are the parts of a resource block? | Type, local name, arguments, nested blocks, meta arguments; type prefix selects the provider |
| What is a resource address? | type.name, plus [index] or ["key"]; the key that links code to state |
| Argument vs attribute? | You set arguments; the provider returns attributes like id and arn |
| How do you rename without recreating? | A moved block, or terraform state mv in older setups |
| count or for_each? | for_each for named items so removals do not shift indexes |

#### A weak answer and a strong one

> A resource block creates a resource in the cloud, like an EC2 instance, with some settings.

> A resource block declares one managed object with a type, a local name and arguments. Type plus name is the address Terraform uses to match code with state, so renaming the block without a moved block means destroy and create. The provider returns attributes such as id and private_ip, which other resources reference, and that builds the dependency graph. I also use lifecycle settings like prevent_destroy on databases and for_each instead of count for named items.

---

## 11. Try This Today

You can practise every idea in this lesson for free with the built in `terraform_data` resource, which needs no cloud account.

- **Step 1:** write `resource "terraform_data" "server1" { input = "v1" }`, then run `terraform init` and `terraform apply`.
- **Step 2:** rename it to `payroll_api` and run `terraform plan`. Note the destroy and create.
- **Step 3:** add a `moved` block from `terraform_data.server1` to `terraform_data.payroll_api` and plan again. Confirm 0 to destroy, then apply.
- **Step 4:** add `triggers_replace = ["a"]` and `lifecycle { prevent_destroy = true }`, apply, then change the trigger to `"b"` and read the error.

---

## 12. Key Takeaways

- A resource block declares one managed object: type, local name, arguments and nested blocks.
- Type plus name is the address that links code to state; renaming without moved means destroy and create.
- Arguments go in, attributes like id and private_ip come out, and references between them set the order.
- Read plan symbols carefully: +, ~, -/+ and -, and always check the to destroy count.
- count, for_each, depends_on, provider and lifecycle are meta arguments that work on every resource.
- Next up is **Provider Block**, which explains how Terraform connects to AWS and other platforms, sets regions and credentials, and uses aliases for more than one account or region.
