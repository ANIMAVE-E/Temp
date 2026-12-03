# Module Outputs

*Terraform › Modules*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-module-outputs

Saanvi was an SRE at a food delivery startup in Gurugram. Two teams shared one AWS account. The network team owned the VPC through a Terraform module, and the orders team ran its API servers from its own Terraform folder. To connect the two, the orders team had copied the VPC ID and six subnet IDs from the AWS console and pasted them straight into their code.

It worked for eight months. Then the private subnets started running out of IP addresses, and the network team rebuilt them as larger `/22` ranges. Nobody told the orders team, because nobody remembered the pasted IDs existed. That Friday, the release for the dinner rush failed with `InvalidSubnetID.NotFound`. The orders team spent 52 minutes at peak dinner time finding new IDs in the console while a fix for a payment bug waited to ship.

The subnets were never the problem. The missing piece was a proper way for the network module to hand its IDs to everyone else. That is exactly what module outputs are for, and this lesson covers how to write them, read them and use them to wire modules together.

![Map of this topic. A black header node, Module Outputs, points to six parts. The output block, value and friends. Dependency wiring, the order of apply. How values leave, one level up. Saanvi's fix, no more copied IDs. Reading outputs, from the root and the CLI. And interview questions, what they really ask.](../images/terraform-module-outputs/1796031426749-132675304.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Module Output Is

> 💡 **In one line**
> 
> A module output is an output block inside a module that exposes one chosen value, such as a VPC ID or a list of subnet IDs, so the calling module can read it as module.NAME.OUTPUT and pass it on to other resources, modules or the CLI.

A module is a closed box. Everything inside it, resources, data sources and locals, is private. The caller cannot reach in and read `aws_vpc.this.id` directly. The only values that leave the box are the ones the author declares with `output` blocks.

If inputs are the questions a module asks, outputs are the answers it gives back. Together they form the module's public interface. Anything not in that interface can change in a future version without breaking any caller.

---

## 2. How a Value Leaves a Module

![How a value leaves a module, in two rows. First row: a resource inside the module, aws_subnet.private, feeds the output block private_subnet_ids, shown in yellow, which the root reads under module.network, also in yellow. From there it goes two ways in the second row: into another module as the module.app input, and into a black root output node, read by the CLI and remote state.](../images/terraform-module-outputs/1796031427963-92747433.png)

*A value moves one level at a time. A child output reaches the parent, and the parent decides where it goes next.*

Outputs move exactly one level up. A child module's output is visible to its direct caller as `module.network.vpc_id`, and nowhere else. If the CLI, a CI pipeline or another team's state needs that value, the root module must re-export it with its own `output` block. Only root outputs appear in `terraform output` and in the `terraform_remote_state` data source.

---

## 3. The Output Block, Argument by Argument

| Argument | What it does | When to use it |
|---|---|---|
| value | Any expression: an attribute, a list, a map built with for | Always; it is the only required argument |
| description | Explains the value for callers and docs tools | Always |
| sensitive | Hides the value in plan, apply and the terraform output summary | Passwords, tokens, connection strings |
| precondition | A check that must pass before the output is accepted, Terraform 1.2 and later | Guarding a promise, such as at least two subnets |
| depends_on | Adds an extra dependency the value does not show | Rarely; only for hidden ordering needs |
| ephemeral | Passes a value up without storing it in state, child modules only, Terraform 1.10 and later | Short lived secrets between modules |

> **Note**
> 
> An output's name is what callers type. Pick names that describe the value, like private_subnet_ids, not the resource, like aws_subnet_private. Renaming an output later breaks every caller.

---

## 4. Writing Useful Outputs

Here is the network module's `outputs.tf` after Saanvi's change. It exposes the VPC ID and range, the subnet IDs as a list, and the same IDs as a map keyed by availability zone.

```hcl
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR range of the VPC"
  value       = aws_vpc.this.cidr_block
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, same order as azs"
  value       = aws_subnet.private[*].id

  precondition {
    condition     = length(aws_subnet.private) >= 2
    error_message = "At least two private subnets are needed for high availability."
  }
}

output "private_subnet_ids_by_az" {
  description = "Map of availability zone to private subnet ID"
  value       = { for s in aws_subnet.private : s.availability_zone => s.id }
}
```

*modules/network/outputs.tf*

- **Splat for lists:** `aws_subnet.private[*].id` collects the ID of every subnet created with count.
- **A for expression for maps:** a map keyed by zone lets callers ask for `["ap-south-1a"]` instead of trusting a list position.
- **Precondition:** if someone calls the module with one subnet, plan fails with the error message instead of building a fragile single zone network.

The orders API now lives in a small `app` module with its own outputs, and the root wires the two modules together:

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "network" {
  source = "../../modules/network"

  name = "zippy-prod"
  azs  = ["ap-south-1a", "ap-south-1b"]
}

module "app" {
  source = "../../modules/app"

  name      = "orders-api"
  vpc_id    = module.network.vpc_id
  subnet_id = module.network.private_subnet_ids_by_az["ap-south-1a"]
  ami_id    = "ami-0f58b397bc5c1f2e8"
}

output "vpc_id" {
  description = "VPC ID for other teams and pipelines"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs for other teams and pipelines"
  value       = module.network.private_subnet_ids
}

output "app_private_ip" {
  description = "Private IP of the orders API server"
  value       = module.app.private_ip
}
```

*envs/prod/main.tf. No ID is typed by hand anywhere.*

---

## 5. Reading Outputs From the Root and the CLI

After apply, Terraform prints root outputs and stores them in state. These commands read them back. The values below are from Saanvi's prod apply; yours will differ.

```bash
terraform output
terraform output -raw vpc_id
terraform output -json private_subnet_ids
```

```plaintext
app_private_ip = "10.0.1.84"
private_subnet_ids = [
  "subnet-07c2e9a4d1b85f360",
  "subnet-0e91b3f7a6c24d58b",
]
vpc_id = "vpc-0d4e7a91c2b38f165"

vpc-0d4e7a91c2b38f165
["subnet-07c2e9a4d1b85f360","subnet-0e91b3f7a6c24d58b"]
```

- **terraform output:** prints every root output in HCL style.
- **-raw:** prints a single string with no quotes, ideal for shell scripts such as `VPC=$(terraform output -raw vpc_id)`.
- **-json:** prints JSON that tools like `jq` can read; it works for lists and maps, where `-raw` does not.

#### Reaching for something that is not an output

If the root tries to read a resource inside the module instead of an output, Terraform stops at plan:

```plaintext
Error: Unsupported attribute

  on main.tf line 16, in module "app":
  16:   vpc_id    = module.network.aws_vpc.this.id
    ├────────────────
    │ module.network is object with 4 attributes

This object does not have an attribute named "aws_vpc".
```

The message is honest: `module.network` is just an object whose attributes are its four outputs. The fix is always to add or use an output, never to work around the box.

#### Sensitive values

If a child output carries a sensitive value, such as a connection string built from a sensitive variable, the sensitivity travels with it. A root output that exposes it must say `sensitive = true`, or plan fails with `Error: Output refers to sensitive values`. Even then, `terraform output db_url` or `terraform output -json` prints the real value, and state holds it in plain text. Sensitive hides values from logs; it does not encrypt them.

---

## 6. Outputs Wire the Dependency Graph

![Apply order created by an output, in two rows. First row: aws_vpc.this is created first, then aws_subnet.private, after which the subnet IDs are known, then in yellow the output private_subnet_ids_by_az resolves. Second row: in yellow, the module.app input subnet_id is set, then in black, aws_instance.app is created in that subnet.](../images/terraform-module-outputs/1796031429171-194264296.png)

*Referencing an output creates a dependency. Terraform works out the order; you never write it by hand.*

When `module.app` uses `module.network.private_subnet_ids_by_az`, Terraform adds an edge to its graph: the instance waits for exactly the subnets that output depends on, not for the whole network module. During the first plan those IDs do not exist yet, so the plan shows them as unknown. A trimmed excerpt:

```plaintext
  # module.app.aws_instance.app will be created
  + resource "aws_instance" "app" {
      + ami                    = "ami-0f58b397bc5c1f2e8"
      + instance_type          = "t3.small"
      + private_ip             = (known after apply)
      + subnet_id              = (known after apply)
      + vpc_security_group_ids = (known after apply)
    }

Plan: 5 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + app_private_ip     = (known after apply)
  + private_subnet_ids = [
      + (known after apply),
      + (known after apply),
    ]
  + vpc_id             = (known after apply)
```

Five resources: the VPC, two subnets, the security group and the instance. When a module uses `count` or `for_each`, you index the module first, for example `module.network["mumbai"].vpc_id`.

> 💡 **Why outputs beat copied IDs**
> 
> A copied ID is a snapshot of the past. An output is a live reference that Terraform re-reads on every plan. When the network team replaces a subnet, every resource that reads the output sees the new ID in the same plan, and the change shows up as a clear diff instead of a failed release.

---

## 7. Saanvi's Fix, Step by Step

1. **Find every pasted ID:** `grep -rnE '(vpc|subnet|sg)-[0-9a-f]{8,17}' envs/` found 11 hard coded IDs in the orders folder.
2. **Add the missing outputs** to the network module: VPC ID, CIDR, subnet list and the by zone map, each with a description.
3. **Replace each pasted ID** with a `module.network` reference and run `terraform plan`. It showed no changes, which proved the references pointed at the same live resources.
4. **Re-export what other teams need** as root outputs, so pipelines read `terraform output -raw vpc_id` instead of the console.
5. **Add a precondition** so the network can never be built with fewer than two private subnets.

Two months later the network team grew the subnets again. This time the plan for the orders API showed the instance being replaced into the new subnet, reviewed in the pull request like any other change. The dinner rush release that week went out in nine minutes, and nobody opened the AWS console to look for an ID.

---

## 8. Common Myths

**✅ Pros**

- Reality: callers can read only declared outputs; module.network.aws_vpc fails with Unsupported attribute.
- Reality: child outputs reach only the parent; the root must re-export them for the CLI and remote state.
- Reality: sensitive hides values in output summaries, but state and terraform output -json still hold them.
- Reality: expose what callers need; every extra output is a promise you must keep.

**❌ Cons**

- Myth: you can reach any resource inside a module with module.name.resource.
- Myth: terraform output shows every output of every module.
- Myth: sensitive = true encrypts a value.
- Myth: outputting every attribute makes a module more useful.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying IDs from the console | Replaced resources break releases with NotFound errors | Read them from module outputs |
| Relying on list order across teams | A new zone shifts positions and the wrong subnet is used | Also output a map keyed by zone |
| Forgetting to re-export at the root | Pipelines and remote state cannot see the value | Add a root output for what others need |
| Outputting whole resource objects | Callers depend on internal attributes you later change | Output specific IDs and values |
| Renaming outputs casually | Every caller breaks on the next plan | Treat output names as a public API |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a root module read a value from a child? | Child declares an output; root uses module.NAME.OUTPUT |
| Why can't you reference a module's resource directly? | Modules are encapsulated; only outputs are exposed |
| How does another state or pipeline get the value? | Root re-exports it; terraform output or terraform_remote_state |
| What does sensitive = true do on an output? | Hides it in CLI output; required at the root for sensitive data; still in state |
| How do outputs affect apply order? | A reference creates a graph edge; consumers wait for what the output depends on |

#### A weak answer and a strong one

> Outputs print values after apply so you can see them.

> A module output is the only way a value leaves a module. The parent reads it as module.network.vpc_id, and only root outputs show in terraform output or terraform_remote_state, so I re-export what other teams need. References to outputs also build the dependency graph. I once replaced pasted subnet IDs with outputs after a subnet rebuild broke a release; the next rebuild showed up as a reviewed diff instead.

The strong answer covers encapsulation, the one level rule, the graph and a real incident.

---

## 11. Try This Today

About 25 minutes, free, no cloud account. It uses the built in `terraform_data` resource.

- **Module:** in `mod/main.tf`, create `terraform_data` with `count = 2` and an output `ids` set to `terraform_data.this[*].id`.
- **Root:** call it with `source = "../mod"`, add a root output reading `module.m.ids`, then run `terraform init` and `terraform apply`. It only writes a local state file.
- **Read it:** run `terraform output`, `terraform output -json ids` and try `-raw` on the list to see why it refuses.
- **Break it:** reference `module.m.terraform_data` and read the Unsupported attribute error. Clean up with `terraform destroy`.

---

## 12. Key Takeaways

- Only declared outputs leave a module; everything else stays private.
- Outputs move one level up, so the root re-exports values for the CLI, pipelines and remote state.
- Use splat for lists, for expressions for maps keyed by zone, and preconditions to guard promises.
- Referencing an output wires the dependency graph and replaces fragile copied IDs.
- Sensitive outputs hide values in logs but not in state or terraform output -json.
- Next up is **Module Versioning**, which shows how to release modules with version tags so callers can upgrade safely when inputs or outputs change.
