# Remote State

*Terraform › Terraform State*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-remote-state

Harsh was a platform engineer at an edtech company in Hyderabad. The platform team of three owned the AWS network in one Terraform project: a VPC, four subnets across two availability zones in Mumbai, NAT gateways and a Site to Site VPN to the office. Four product teams ran their own Terraform projects for their services. Every one of those projects had the subnet IDs pasted into a `prod.tfvars` file, copied from the AWS console months earlier.

In October, ahead of exam result day, Harsh moved production to a new VPC with a cleaner CIDR plan and a third availability zone. Services moved over two weeks, and the old VPC was deleted on a Tuesday. At 6:40 PM the next day the video team deployed a new load balancer, and the apply failed because its subnet IDs belonged to the deleted VPC. The team spent 90 minutes on a call hunting for the right IDs while about 40,000 students waited for lecture replays. The next morning Harsh found the same stale IDs in three more repositories.

The network project already kept its state in S3. What nobody had done was let the other projects read the values inside it. That is what remote state is for, and this lesson walks through how Harsh fixed it, including a security mistake made on the way.

![Map of this topic. At the top is Remote State. Below it are six parts: the core idea, state in one shared place. Splitting into stacks, network, data and apps. Publishing outputs, the producer's contract. terraform_remote_state, reading another stack. The security catch and safer options. And interview questions, what they really ask.](../images/terraform-remote-state/1796030789812-194316311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Remote State Actually Is

> 💡 **In one line**
> 
> Remote state is Terraform state stored in a shared backend such as S3, Azure Blob Storage, Cloud Storage or HCP Terraform instead of a laptop, so every person and pipeline uses one copy, and other Terraform projects can read its outputs.

You already know that Terraform keeps a state file mapping your code to real cloud objects, and that a backend decides where that file lives. Remote state has two sides. The first is **storage**: the state lives in one durable, locked, access controlled place. The second is **sharing**: because the state sits somewhere reachable, another project can look up the root module outputs of this project with the `terraform_remote_state` data source.

The second side is the one most beginners skip, and it is the one that would have saved Harsh's evening. The video team never needed to know subnet IDs. They needed to ask the network project for them at plan time.

> Copying an ID from the console is a snapshot. Reading it from remote state is a live link.

---

## 2. Why Teams Split Infrastructure Into Stacks

A **stack** here means one Terraform root module with its own state file. Small companies often start with one giant stack. As infrastructure grows, teams split it, and the split creates the need to share values.

| One big stack | Several smaller stacks |
|---|---|
| One plan touches 600 resources and takes 8 minutes | Each plan touches 50 to 100 resources and finishes fast |
| A bad apply can damage the network and every app | A mistake stays inside one stack, a smaller blast radius |
| Everyone needs write access to everything | Each team owns and applies its own stack |
| One lock blocks every team during an apply | Teams apply in parallel on separate state files |
| Values are passed with plain references | Values must be shared across state files |

A common layout has a `network` stack, a `data` stack for databases and caches, and one stack per service. Lower layers change rarely and higher layers change daily. Each sits under its own key in the same state bucket, for example `prod/network/terraform.tfstate` and `prod/video-api/terraform.tfstate`.

---

## 3. How One Stack Reads Another

![Flow of remote state sharing in two rows. First row: the network stack apply by the platform team, then the state saved in S3 under the prod/network key, highlighted in yellow, then the outputs inside that state such as vpc_id and subnet IDs. Second row: the app stack plan, where a data source reads that key, highlighted in yellow, then the values are resolved and the load balancer uses the subnet IDs, shown in black.](../images/terraform-remote-state/1796030792273-209026900.png)

*The producer writes outputs into its state. The consumer reads them at plan time.*

- **Producer:** the stack that owns a resource and declares an `output` for each value others may use.
- **Consumer:** the stack that declares a `terraform_remote_state` data source pointing at the producer's backend and key.
- **Read only:** the consumer can read outputs but can never change or destroy anything the producer owns.
- **Root outputs only:** only outputs declared in the producer's root module are visible. Outputs inside child modules must be passed up first.

Values are read during every plan, so when the producer changes a subnet, consumers pick up the new ID on their next plan without anyone editing a tfvars file.

---

## 4. Publishing Outputs From the Producer

Harsh started by treating the network outputs as a contract: a short, documented list of values other teams may depend on.

```hcl
output "vpc_id" {
  description = "ID of the shared production VPC"
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "Private subnets for app servers, one per AZ"
  value       = aws_subnet.private[*].id
}

output "public_subnet_ids" {
  description = "Public subnets for load balancers"
  value       = aws_subnet.public[*].id
}
```

*outputs.tf in the network stack. The splat expression collects the ID of every subnet created with count.*

```bash
terraform apply
terraform output
```

*Run in the network stack folder. Outputs are written into state on apply, then printed from state.*

```plaintext
private_subnet_ids = [
  "subnet-0a4c1e7d93b2f5061",
  "subnet-0f81b2c6d4e7a9350",
  "subnet-07d3e9a1c5b8f2416",
]
public_subnet_ids = [
  "subnet-0c6f2a8e1d4b7930a",
  "subnet-09b4d7e2f1a6c3580",
  "subnet-0e2a5c9b7d1f8436c",
]
vpc_id = "vpc-0c3e5f7a9b1d24680"
```

*Sample output from the network stack after the third AZ was added. Your IDs will differ.*

> **Note**
> 
> Adding or changing an output still needs an apply in the producer stack. Until then the new output does not exist in state, and consumers that reference it fail.

---

## 5. Reading Outputs With terraform_remote_state

In the video team's stack, Harsh replaced the pasted IDs with one data source. Its `config` takes the same settings as the producer's backend block.

```hcl
data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket = "padhai-tfstate-ap-south-1"
    key    = "prod/network/terraform.tfstate"
    region = "ap-south-1"
  }
}

locals {
  vpc_id         = data.terraform_remote_state.network.outputs.vpc_id
  public_subnets = data.terraform_remote_state.network.outputs.public_subnet_ids
}

resource "aws_security_group" "alb" {
  name   = "video-api-alb"
  vpc_id = local.vpc_id
}

resource "aws_lb" "api" {
  name               = "video-api-prod"
  load_balancer_type = "application"
  subnets            = local.public_subnets
  security_groups    = [aws_security_group.alb.id]
}
```

*main.tf in the video team's stack. No subnet ID appears anywhere in this repository now.*

```plaintext
data.terraform_remote_state.network: Reading...
data.terraform_remote_state.network: Read complete after 1s

Terraform will perform the following actions:

  # aws_lb.api will be updated in-place
  ~ resource "aws_lb" "api" {
        id      = "arn:aws:elasticloadbalancing:ap-south-1:111122223333:loadbalancer/app/video-api-prod/4f2c9a7e1b3d5068"
        name    = "video-api-prod"
      ~ subnets = [
          + "subnet-0e2a5c9b7d1f8436c",
            # (2 unchanged elements hidden)
        ]
        # (20 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

*Shortened plan output from the first run after the switch. The emergency fix that night had pasted only two of the three public subnets, so the load balancer now gains the third.*

#### Arguments worth knowing

- **backend:** the producer's backend type: `s3`, `azurerm`, `gcs`, `remote` and others.
- **config:** bucket, key and region for S3; storage account, container and key for azurerm; bucket and prefix for gcs.
- **workspace:** which workspace of the producer to read, `default` unless set. On S3, non default workspaces live under the `env:/` prefix.
- **defaults:** fallback values used when an output is missing, handy while a producer is being migrated.

If a consumer references an output the producer never declared, plan stops with a clear error.

```plaintext
Error: Unsupported attribute

  on main.tf line 13, in locals:
  13:   public_subnets = data.terraform_remote_state.network.outputs.public_subnet_id
    ├────────────────
    │ data.terraform_remote_state.network.outputs is object with 3 attributes

This object does not have an attribute named "public_subnet_id".
```

*A typo in the output name. Check spelling against terraform output in the producer.*

---

## 6. The Security Catch and Safer Options

Two weeks after the rollout, the security team reviewed the IAM policy Harsh had given the product teams: read access on the whole state bucket. The network state held the VPN tunnel pre shared keys, because Terraform stores every attribute of `aws_vpn_connection`, sensitive or not. To use `terraform_remote_state`, the reader must be able to download the entire state file, not just its outputs.

> 💡 **The rule to remember**
> 
> Whoever can read a state file can read every secret in it. Marking an output sensitive hides it from the terminal, not from someone who downloads the file. So grant state read access only to people and pipelines you would also trust with those secrets.

HashiCorp's own documentation recommends publishing shared values somewhere other than the state when readers should not see everything. Harsh used AWS Systems Manager Parameter Store for the product teams.

```hcl
resource "aws_ssm_parameter" "private_subnets" {
  name  = "/prod/network/private_subnet_ids"
  type  = "StringList"
  value = join(",", aws_subnet.private[*].id)
}
```

*Producer side, in the network stack. Only this one value is published.*

```hcl
data "aws_ssm_parameter" "private_subnets" {
  name = "/prod/network/private_subnet_ids"
}

locals {
  private_subnet_ids = split(",", data.aws_ssm_parameter.private_subnets.insecure_value)
}
```

*Consumer side. insecure_value returns the value without marking it sensitive, which is fine for subnet IDs.*

![Decision flow for sharing values between stacks. At the top, shown in black: a stack needs a value from another stack. Then a yellow question: can the reader see the whole state safely? If yes, for example the same team, use terraform_remote_state and read outputs directly. If no, a second yellow question: are you using HCP Terraform? If yes, use the tfe_outputs data source, which returns outputs only and not the full state. If no, use an SSM parameter or a tag lookup and publish only what is needed.](../images/terraform-remote-state/1796030793600-757775994.png)

*Pick the sharing method by who is reading, not by what is easiest to type.*

| Method | What the reader can see | Good fit |
|---|---|---|
| terraform_remote_state | The full producer state | Stacks owned by the same trusted team |
| tfe_outputs (HCP Terraform) | Only the workspace outputs | Organisations already on HCP Terraform |
| SSM Parameter Store | Only the parameters you publish | Cross team sharing on AWS |
| Data source lookup by tag | Whatever the cloud API returns | Stable, well tagged resources like a VPC |

---

## 7. Harsh's Rollout, Done Properly

Here is the version Harsh documented for the other teams after the security review.

1. **Agree the contract:** list the values product teams need, which turned out to be just VPC ID, private subnets and public subnets.
2. **Declare outputs:** add them with descriptions in the network stack and apply.
3. **Publish for other teams:** write the same values to SSM parameters under `/prod/network/`.
4. **Tighten IAM:** remove state bucket read access from product team roles, and keep it only for the platform team and its pipeline.
5. **Swap the consumers:** replace tfvars IDs with SSM data sources in all four repositories, one at a time.
6. **Prove it:** each consumer plan should show *No changes*, which confirms the looked up IDs match what was hard coded.

In January the platform team added two more private subnets for a new internal service. Nobody in the product teams edited a single file. Stacks that spread across all private subnets picked up the new IDs on their next plan, and the video team deployed on the next result day without a single call.

---

## 8. Common Myths

**✅ Pros**

- Reality: terraform_remote_state is read only and can never change the producer's resources.
- Reality: the reader needs access to the full state file, so it can see every stored secret.
- Reality: only root module outputs are exposed, not resources or child module outputs.
- Reality: consumers see new values only after the producer applies and the consumer plans again.

**❌ Cons**

- Myth: reading remote state lets one team modify another team's resources.
- Myth: terraform_remote_state only downloads the outputs, so it is always safe.
- Myth: you can read any resource attribute from another stack's state.
- Myth: changes in the producer flow into consumers instantly.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying IDs from the console into tfvars | IDs go stale and applies fail later | Read them from outputs or parameters |
| Giving every team read on the state bucket | Secrets in state leak to many people | Limit state reads, publish shared values separately |
| Referencing an output before it is applied | Unsupported attribute error in consumers | Apply the producer first, then plan consumers |
| Two stacks that read each other | Neither can be built from scratch | Keep a one way flow from lower to higher layers |
| Renaming an output without warning | Every consumer breaks on its next plan | Add the new name, migrate, then remove the old one |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is remote state? | State in a shared backend for one source of truth, locking and sharing outputs |
| How does one stack use another's values? | Root outputs in the producer, terraform_remote_state in the consumer |
| Is terraform_remote_state safe to give everyone? | No, the reader needs the full state, which includes secrets |
| What alternatives exist? | tfe_outputs, SSM parameters, data source lookups by tag |
| Why split into stacks at all? | Smaller blast radius, faster plans, clear ownership, parallel applies |

#### A weak answer and a strong one

> Remote state means we store the state file in S3 so the team can share it.

> Remote state keeps state in a shared, locked backend like S3, and it lets one stack read another's root outputs with terraform_remote_state. I split our AWS setup into network, data and service stacks. Within the platform team we use terraform_remote_state, but since the reader can download the whole state, product teams get values from SSM parameters instead. After that change a subnet rebuild no longer broke anyone's deploy.

The strong answer covers both storage and sharing, names the security trade off and ends with a real outcome. Expect a follow up about circular dependencies between stacks, so mention the one way flow.

---

## 11. Try This Today

You can practise the producer and consumer pattern for free with the local backend and the built in `terraform_data` resource. No cloud account or provider download is needed.

- **Step 1:** make a folder `network` with a `terraform_data` resource whose input is `"vpc-demo-123"`, and an output `vpc_id` set to `terraform_data.vpc.output`. Run `terraform init` and `terraform apply`.
- **Step 2:** make a sibling folder `app` with a `terraform_remote_state` data source using `backend = "local"` and `config = { path = "../network/terraform.tfstate" }`.
- **Step 3:** add an output in `app` that prints the VPC ID read from the network state, then run `terraform apply` there.
- **Step 4:** change the input in `network`, apply it, then plan in `app` and watch the new value flow through.

---

## 12. Key Takeaways

- Remote state keeps one shared, locked copy of state and lets other stacks read its outputs.
- Split large setups into stacks with a one way flow from network to data to services.
- Producers publish root module outputs; consumers read them with terraform_remote_state.
- Reading remote state means reading the whole file, secrets included, so restrict who can do it.
- For cross team sharing, publish only what is needed through SSM parameters, tag lookups or tfe_outputs.
- Next up is **State Commands**, which shows how to list, inspect, move and remove resources in state safely with the terraform state subcommands.
