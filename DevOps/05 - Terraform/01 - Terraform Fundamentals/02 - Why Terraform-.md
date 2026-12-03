# Why Terraform?

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-why-terraform

Charvi joined a logistics startup in Hyderabad as its first DevOps engineer. The company tracked about 9,000 delivery trucks for clients across South India, and its AWS setup had grown out of a 600 line bash script full of `aws ec2` commands, plus whatever people clicked in the console on busy days.

In the second month, the finance team asked why the AWS bill had jumped. Charvi dug in and found four NAT gateways in a VPC that needed one. The setup script had failed halfway twice, and each time someone had simply run it again, and each rerun created a fresh NAT gateway. At roughly ₹3,500 a month each before data charges, three extra gateways had quietly cost over ₹20,000 across two months. The same week, a client's security audit found port 22 open to the whole internet on a production security group. Nobody knew who had opened it or when.

The CTO asked Charvi a fair question: "We already have scripts. Why should we spend a month moving to Terraform?" This lesson is the answer Charvi gave, with the commands behind it.

![Map of this topic. A black header node, Why Terraform, points to six parts. Safe to rerun, no duplicates. Catching drift, exit code 2. A plan first, review then change. Limits and myths, when to skip it. One workflow, many platforms. And interview questions, what they really ask.](../images/terraform-why-terraform/1796030862937-996692190.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Teams Really Mean by "Why Terraform"

> 💡 **In one line**
> 
> Teams choose Terraform because it gives one declarative, reviewable and repeatable way to manage infrastructure on almost any platform, with a plan you can read before anything changes.

Nobody adopts Terraform because HCL is fun to type. They adopt it because the old ways, console clicks and shell scripts, keep producing the same four problems: duplicate or forgotten resources, changes nobody reviewed, a different tool for every platform, and manual changes that nobody can trace. Each section below takes one of those problems and shows how Terraform handles it.

---

## 2. Life Before Terraform

| Approach | How it works | Where it breaks |
|---|---|---|
| Console clicks | Someone sets things up in the AWS, Azure or GCP web console | No history, no review, impossible to repeat exactly |
| Shell scripts with the AWS CLI | A script runs create commands one by one | Rerunning it creates duplicates; deleting needs another script |
| Cloud specific templates | CloudFormation for AWS, Bicep for Azure | Works well, but only for one cloud |
| Terraform | Declare the end state, plan, then apply | Needs state management and some discipline, covered later in this course |

---

## 3. Declarative Code That Is Safe to Rerun

Here is the heart of Charvi's old setup script. It is *imperative*: it lists steps.

```bash
#!/usr/bin/env bash
set -euo pipefail

SUBNET_ID="subnet-0a12b34c56d78e9f0"

ALLOC_ID=$(aws ec2 allocate-address --domain vpc --query AllocationId --output text)
aws ec2 create-nat-gateway \
  --subnet-id "$SUBNET_ID" \
  --allocation-id "$ALLOC_ID" \
  --tag-specifications 'ResourceType=natgateway,Tags=[{Key=Name,Value=fleet-nat}]'
```

*setup.sh: every run allocates a new Elastic IP and creates a new NAT gateway.*

The script has no memory. Run it three times and you pay for three NAT gateways. To make it safe you would add checks like "does a gateway with this tag already exist?" for every single resource, and soon the checks are longer than the script.

The Terraform version describes the result instead of the steps:

```hcl
resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = var.public_subnet_id

  tags = {
    Name = "fleet-nat"
  }
}
```

*nat.tf: one Elastic IP and one NAT gateway, no matter how often you apply.*

Terraform checks its state, sees that `aws_nat_gateway.main` already exists, and does nothing. That property is called **idempotence**, and it is the first big reason teams switch. The second run of an unchanged configuration prints this:

```plaintext
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against your configuration
and found no differences, so no changes are needed.
```

---

## 4. A Plan Before Every Change

A script acts the moment you press Enter. Terraform shows you exactly what it will do first. In a team, that plan becomes part of code review.

```bash
terraform plan -out=tfplan
terraform show tfplan
terraform apply tfplan
```

*Save the plan to a file, inspect it, then apply exactly that saved plan.*

Applying a saved plan matters in pipelines. If someone merges another change between your plan and your apply, Terraform refuses to apply a stale plan instead of doing something nobody reviewed.

![A plan driven review flow in two rows. First row, left to right: a pull request edits a .tf file. CI runs plan with -out=tfplan, highlighted in yellow. Review, where a teammate reads the plan, for example 2 to add and 1 to change. This leads to the second row: merge after approval. Apply, which runs terraform apply tfplan, highlighted in yellow. The final black node, done, applies only what was reviewed.](../images/terraform-why-terraform/1796030864416-308588720.png)

*The reviewer approves the plan, not just the code, and the pipeline applies that same plan.*

This is also how the open SSH port would have been caught. A rule allowing `0.0.0.0/0` on port 22 shows up in the plan as a new ingress block, in plain text, in front of a reviewer.

---

## 5. One Workflow for Every Platform

Charvi's stack was not only AWS. DNS lived in Cloudflare, alerts in a monitoring tool and code in GitHub. Terraform manages all of them with the same language and the same plan. Here one file builds a VPC from a community module, a load balancer on AWS, and a DNS record on Cloudflare that points at it.

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

provider "cloudflare" {}

variable "zone_id" {
  type = string
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name            = "fleet-prod"
  cidr            = "10.20.0.0/16"
  azs             = ["ap-south-1a", "ap-south-1b"]
  private_subnets = ["10.20.1.0/24", "10.20.2.0/24"]
  public_subnets  = ["10.20.101.0/24", "10.20.102.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true
}

resource "aws_lb" "api" {
  name               = "fleet-api"
  load_balancer_type = "application"
  subnets            = module.vpc.public_subnets
}

resource "cloudflare_dns_record" "api" {
  zone_id = var.zone_id
  name    = "api"
  type    = "CNAME"
  content = aws_lb.api.dns_name
  ttl     = 1
  proxied = true
}
```

*main.tf: two providers and a registry module in one configuration.*

- **Two providers:** the AWS provider reads credentials from your AWS profile or role, and the Cloudflare provider reads an API token from the `CLOUDFLARE_API_TOKEN` environment variable, so no secret sits in the file.
- **A module:** `terraform-aws-modules/vpc/aws` is a widely used community module from the Terraform Registry. Around 20 lines replace the dozens of subnet, route table and gateway resources you would otherwise write.
- **Cross platform wiring:** `aws_lb.api.dns_name` flows straight into the Cloudflare record. Terraform creates the load balancer first, then the DNS record, without being told.
- **One NAT gateway:** `single_nat_gateway = true` keeps cost low outside production. The decision now lives in code where the finance question gets a clear answer.

---

## 6. Catching Drift

**Drift** means the real infrastructure no longer matches the code, usually because someone changed it by hand. Terraform can detect it because every plan refreshes the real state first. The `-detailed-exitcode` flag turns that into something a script can act on.

![Drift detection decision. A black node, the nightly job, runs terraform plan with -detailed-exitcode. A yellow decision asks the exit code. Exit code 0 leads to no drift, the code matches the cloud. Exit code 2 leads to a yellow node, drift found, alert the team channel, which then leads to fix in code or apply to undo it. Exit code 1 leads to a grey node, plan failed, fix credentials or syntax.](../images/terraform-why-terraform/1796030865637-552652983.png)

*Exit code 2 is the signal that someone changed infrastructure outside Terraform.*

```bash
#!/usr/bin/env bash
set -uo pipefail

cd /opt/infra/prod || exit 1
terraform init -input=false > /dev/null
terraform plan -detailed-exitcode -input=false -no-color > plan.txt
code=$?

if [ "$code" -eq 2 ]; then
  echo "Drift found in prod, see plan.txt"
  exit 2
elif [ "$code" -eq 1 ]; then
  echo "terraform plan failed"
  exit 1
fi
echo "No drift"
```

*drift-check.sh: run it from a scheduled CI job.*

When someone opens port 22 by hand, the next night's plan contains a section like this (trimmed; IDs will differ):

```plaintext
Note: Objects have changed outside of Terraform

Terraform detected the following changes made outside of Terraform since the
last "terraform apply" which may have affected this plan:

  # aws_security_group.app has changed
  ~ resource "aws_security_group" "app" {
        id      = "sg-0d4f7a21c9e83b615"
      ~ ingress = [
          + {
              + cidr_blocks = ["0.0.0.0/0"]
              + from_port   = 22
              + to_port     = 22
              + protocol    = "tcp"
            },
        ]
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

The plan proposes to change the group back to what the code says. The team then decides: apply to remove the rule, or add it to code if it was truly needed. Either way, it is no longer a secret.

---

## 7. Limits and Myths

A good answer to "why Terraform" also says when not to use it.

| Situation | Better fit | Why |
|---|---|---|
| Installing packages and editing config inside servers | Ansible, cloud-init | Terraform provisions; it is weak at ongoing server configuration |
| Deploying apps to Kubernetes every day | Helm, Argo CD, Flux | GitOps tools sync app manifests continuously |
| A team fully on AWS that wants AWS managed state | CloudFormation or AWS CDK | No state file to host and protect |
| A strict open source licence requirement | OpenTofu | Same workflow, licensed under MPL 2.0 |

**✅ Pros**

- Reality: Terraform adds a plan and review step, but each change is faster because nobody hunts through the console.
- Reality: Terraform only knows about resources in its state; it does not delete things it never created.
- Reality: drift detection works only if someone runs plan regularly, so schedule it.
- Reality: OpenTofu and Terraform still share most syntax, so the skills carry over.

**❌ Cons**

- Myth: Terraform slows teams down.
- Myth: Terraform will wipe everything not in my code.
- Myth: Terraform stops manual changes from happening.
- Myth: the licence change made Terraform skills useless.

---

## 8. Charvi's Infrastructure, Fixed Properly

1. **Freeze the script:** the 600 line bash script was marked read only, so nobody could create new duplicates.
2. **Clean up:** the three extra NAT gateways and their Elastic IPs were deleted, saving about ₹10,500 a month.
3. **Write the code:** the VPC, security groups, load balancer and Cloudflare records moved into Terraform, using the VPC module.
4. **Plan in pull requests:** CI posts `terraform plan` output on every pull request, and production applies only a saved, approved plan.
5. **Catch drift nightly:** `drift-check.sh` runs at 2 AM and posts to Slack when the exit code is 2.
6. **Lock down the console:** engineers get read only console access in production; changes go through code.

> 💡 **The answer to the CTO**
> 
> Scripts tell the cloud what to do. Terraform tells the cloud what should exist, shows a plan before acting, and notices when reality changes. Three weeks later the drift job caught a manually added rule within a day, not during a client audit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adopting Terraform but still clicking in the console | Drift grows and the next apply reverts the click | Make code the only way to change production |
| Applying without a saved plan in CI | A change merged in between gets applied unreviewed | Use `plan -out` and `apply tfplan` |
| Treating exit code 2 as a failure | CI goes red on every normal change | Exit 2 means changes present; handle 1 and 2 separately |
| Using modules without a version | A new major module release changes resources silently | Always set `version` on registry modules |
| Selling Terraform as "no more outages" | Bad designs are applied perfectly | Present it as repeatable, reviewable change, not magic |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use Terraform over shell scripts? | Declarative, idempotent, state aware, plan before apply, easy deletes |
| Why Terraform over CloudFormation? | Many providers and one workflow; CloudFormation is AWS only but has AWS managed state |
| What is drift and how do you detect it? | Manual changes outside code; scheduled plan with `-detailed-exitcode`, exit 2 |
| Why save a plan with -out? | Apply exactly what was reviewed; stale plans are rejected |
| When would you not use Terraform? | In server configuration, app delivery on Kubernetes, or licence constraints that call for OpenTofu |

#### A weak answer and a strong one

> Terraform is better because it is Infrastructure as Code and it is very popular.

> Scripts are imperative, so rerunning them created duplicate NAT gateways for us. Terraform is declarative and keeps state, so reruns are safe. Every change shows a plan that we review in the pull request, one workflow covers AWS and Cloudflare, and a nightly plan with -detailed-exitcode flags manual changes. For configuring servers we still use Ansible.

The strong answer ties every reason to a real problem and admits where Terraform is not the tool.

---

## 11. Try This Today

Feel drift detection on your own laptop, free, with the `local` provider.

1. Create a folder with a `main.tf` that has a `local_file` resource named `sg_rules` writing `allow 443 from 0.0.0.0/0` into `sg-rules.txt`.
2. Run `terraform init` and `terraform apply -auto-approve`.
3. Play the careless teammate: `echo "allow 22 from 0.0.0.0/0" >> sg-rules.txt`.
4. Run `terraform plan -detailed-exitcode` and then `echo $?`.
5. Run `terraform apply` and check that the file is back to one line.

On Terraform 1.17 with the local provider 2.x, the plan treats the edited file as gone and proposes to recreate it:

```plaintext
local_file.sg_rules: Refreshing state... [id=21d711e84ae02b9e4c8fdb6cf6c2270e47f3d704]

Terraform will perform the following actions:

  # local_file.sg_rules will be created
  + resource "local_file" "sg_rules" {
      + content  = <<-EOT
            allow 443 from 0.0.0.0/0
        EOT
      + filename = "./sg-rules.txt"
    }

Plan: 1 to add, 0 to change, 0 to destroy.
2
```

---

## 12. Key Takeaways

- Scripts list steps and repeat them blindly; Terraform declares an end state and is safe to rerun.
- A saved plan lets a human review the exact change before it reaches production.
- One language and workflow covers AWS, Cloudflare, GitHub and many more, with modules for common patterns.
- `terraform plan -detailed-exitcode` returns 2 when there is drift or any pending change.
- Terraform is for provisioning; pair it with tools like Ansible or Argo CD for configuration and app delivery.
- Next up is **Infrastructure as Code (IaC)**, which steps back from Terraform to the idea behind it and the other tools that follow it.
