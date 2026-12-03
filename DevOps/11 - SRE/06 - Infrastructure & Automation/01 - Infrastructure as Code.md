# Infrastructure as Code

*SRE › Infrastructure & Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-infrastructure-as-code

Arjun was the senior SRE at a logistics SaaS company in Gurugram whose software tracked 2 lakh shipments a day for retailers. Production lived in AWS Mumbai, `ap-south-1`, and had been built over four years by clicking through the AWS console. A VPC here, a security group there, an RDS instance someone created during a late night launch. Nobody could say for sure how many resources existed or why some of them did.

Then the company signed its largest customer, a retail chain with 900 stores. The contract required a yearly disaster recovery drill: bring the platform up in another region within 4 hours. Arjun's team picked AWS Hyderabad, `ap-south-2`, and followed a 61 step wiki page. The drill took two full days. A missing security group rule kept the app from reaching the database for 6 hours, and an S3 bucket policy was copied wrong. The customer's auditor wrote one line in the report: *recovery is not repeatable.*

Arjun knew the wiki was not the real problem. The real problem was that production existed only as a pile of clicks. This lesson is about the fix SREs reach for first: **Infrastructure as Code**.

![Map of this topic. At the top is Infrastructure as Code, pointing to six parts. What IaC is, infrastructure in files. Why SREs care: rebuild, review and recover. Tools and workflow: write, plan, apply. State and drift, code versus reality. Same code in a new region, Arjun's DR drill. And interview questions, what they really ask.](../images/sre-infrastructure-as-code/1796025582768-874344597.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Infrastructure as Code Is

> 💡 **In one line**
> 
> Infrastructure as Code (IaC) means describing servers, networks, databases and permissions in version controlled text files, and letting a tool create and update the real infrastructure from those files instead of people clicking in a console.

With IaC, the files are the source of truth. If you want a new subnet, you change the code, open a pull request, review the planned change and apply it. If you lose a whole region, you run the same code against another region. The console becomes a place to look, not a place to build.

Most modern IaC tools are **declarative**. You describe the end state you want, such as "a VPC with two private subnets", and the tool works out the API calls needed to get there. Run it twice and nothing changes the second time. That property, called **idempotency**, is what makes IaC safe to run again and again.

> If it is not in code, it does not exist. If it exists and is not in code, it is a risk.

---

## 2. Why SREs Care About IaC

Developers like IaC because it saves time. SREs care for a harder reason: reliability depends on being able to rebuild, review and reason about infrastructure under pressure.

|  | Built by clicking | Built with IaC |
|---|---|---|
| Rebuild in another region | Days, from a wiki, with missed steps | Minutes to hours, from the same code |
| Review before a change | Nobody sees it until it breaks | Pull request shows the exact plan |
| Know what exists | Guesswork and console searching | Read the code and the state |
| Find who changed what | CloudTrail digging | Git history with author and reason |
| Undo a bad change | Remember the old settings | Revert the commit and apply |
| Keep environments alike | Staging slowly drifts from prod | Same modules, different variables |

For an SRE, the disaster recovery row matters most. A recovery plan that depends on people remembering 61 steps at 3 AM is not a plan. A recovery plan that is `terraform apply` plus a database restore is.

---

## 3. The Main IaC Tools

| Tool | Language | Best known for |
|---|---|---|
| Terraform | HCL | Many clouds and SaaS providers with one workflow; from HashiCorp, now part of IBM |
| OpenTofu | HCL | Open source fork of Terraform under the Linux Foundation |
| AWS CloudFormation | YAML or JSON | Native AWS stacks with no state file to manage |
| AWS CDK and Pulumi | TypeScript, Python, Go and more | IaC in a general programming language |
| Azure Bicep | Bicep | Native Azure deployments, compiles to ARM templates |
| Ansible | YAML playbooks | Configuring servers after they exist, plus some provisioning |

Terraform and OpenTofu are the most common choice for SRE teams that span more than one cloud, and they are what the next topic covers in depth. The ideas in this lesson apply to all of these tools.

---

## 4. The IaC Workflow

![A top to bottom flow of five boxes. Write code: .tf files in Git. Pull request: terraform plan runs in CI. Review the plan, highlighted in yellow, checking what will be added, changed and destroyed. Apply after merge, where the cloud APIs are called. And finally, in black, state updated: remote, locked and versioned.](../images/sre-infrastructure-as-code/1796025583508-893251072.png)

*The plan is the safety net. Reviewers approve the exact change before anything touches production.*

Here is a small piece of Arjun's network code. It creates a VPC, two private subnets and a security group that only allows the app port from inside the VPC. Notice that nothing is hard coded to Mumbai.

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "shipfast-tf-state"
    region       = "ap-south-1"
    use_lockfile = true
  }
}
```

*versions.tf. The S3 backend stores state remotely, and `use_lockfile` stops two people applying at the same time. The state key is passed in at init time, one per region.*

```hcl
variable "region" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "app_port" {
  type    = number
  default = 8080
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true

  tags = {
    Name = "${var.environment}-vpc"
  }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 4, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "${var.environment}-private-${count.index}"
  }
}

resource "aws_security_group" "app" {
  name   = "${var.environment}-app"
  vpc_id = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_vpc" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = var.vpc_cidr
  from_port         = var.app_port
  to_port           = var.app_port
  ip_protocol       = "tcp"
}
```

*main.tf. `cidrsubnet` carves /20 subnets out of the VPC range, and `default_tags` marks every resource as managed by Terraform.*

- **Variables:** region, environment and CIDR come from outside, so the same code builds any region.
- **Data source:** `aws_availability_zones` looks up real zone names instead of hard coding `ap-south-1a`.
- **References:** `aws_vpc.main.id` tells Terraform the subnet depends on the VPC, so it creates them in the right order.

---

## 5. State: How the Tool Remembers

Terraform keeps a **state file** that maps each resource in your code to a real object in the cloud, such as `aws_vpc.main` to `vpc-0f3a9c12d4e5b6a78`. Without it, the tool cannot tell what it already created.

- **Keep it remote:** in an S3 bucket, Azure Storage, Google Cloud Storage or HCP Terraform, never only on a laptop.
- **Lock it:** so two applies cannot run at once. Recent Terraform versions lock S3 state with `use_lockfile`; older setups use a DynamoDB table.
- **Protect it:** state can contain secrets such as database passwords, so encrypt the bucket, turn on versioning and limit who can read it.
- **Split it:** one state per region and per layer, so a mistake in one cannot destroy everything.

---

## 6. Drift: When Reality Stops Matching the Code

Drift happens when someone changes infrastructure outside the code. Four months into the migration, an engineer debugging a partner integration at 1 AM widened the app security group rule from the VPC range to `0.0.0.0/0` in the console, and forgot to put it back. The code still said `10.10.0.0/16`.

```bash
terraform plan -detailed-exitcode -var-file=mumbai.tfvars
echo "exit code: $?"
```

*With `-detailed-exitcode`, plan exits 0 when there is nothing to change, 1 on an error and 2 when changes are needed.*

```plaintext
Terraform will perform the following actions:

  # aws_vpc_security_group_ingress_rule.app_from_vpc will be updated in-place
  ~ resource "aws_vpc_security_group_ingress_rule" "app_from_vpc" {
      ~ cidr_ipv4              = "0.0.0.0/0" -> "10.10.0.0/16"
        id                     = "sgr-0a1b2c3d4e5f60718"
        # (8 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
exit code: 2
```

*Trimmed plan output from the Mumbai stack. Applying it would put the rule back as the code says.*

Arjun's team now runs this check every morning in GitHub Actions with a read only role. A non zero exit fails the job and alerts the channel.

```yaml
name: drift-check

on:
  schedule:
    - cron: "30 2 * * *"
  workflow_dispatch:

permissions:
  id-token: write
  contents: read

jobs:
  plan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/terraform-drift-readonly
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_wrapper: false
      - name: Init
        run: terraform init -input=false -backend-config="key=prod/ap-south-1/network.tfstate"
      - name: Detect drift
        run: |
          set +e
          terraform plan -detailed-exitcode -input=false -lock=false -var-file=mumbai.tfvars
          code=$?
          if [ "$code" -eq 2 ]; then
            echo "::error::Drift detected in prod network"
          fi
          exit "$code"
```

*The cron runs at 02:30 UTC, which is 8 AM IST. OIDC gives the job short lived AWS credentials, so no access keys are stored in GitHub.*

> **Note**
> 
> Plan only notices drift in resources that are in your code. A security group created entirely by hand will never show up. Pair IaC with tagging rules or AWS Config to find resources nobody manages.

---

## 7. Same Code, New Region: The DR Drill Done Right

![How one codebase builds two regions, in two rows. Top row from left to right: one codebase, main.tf and versions.tf, highlighted in yellow. mumbai.tfvars for ap-south-1 and prod. hyderabad.tfvars for ap-south-2 and dr. Bottom row: separate state keys, one per region, leading to the black box: identical stacks rebuilt in minutes.](../images/sre-infrastructure-as-code/1796025584263-566070755.png)

*Only the variables and the state key change between regions. The code is identical.*

```hcl
region      = "ap-south-2"
environment = "dr"
vpc_cidr    = "10.20.0.0/16"
```

*hyderabad.tfvars. A different CIDR keeps the option of peering the two VPCs later.*

1. **Import first:** Arjun's team spent six weeks bringing existing Mumbai resources under code with `import` blocks, checking each plan showed no changes.
2. **Point at the DR state:** `terraform init -reconfigure -backend-config="key=dr/ap-south-2/network.tfstate"`.
3. **Plan and save it:** `terraform plan -var-file=hyderabad.tfvars -out=dr.tfplan`.
4. **Apply the saved plan:** `terraform apply dr.tfplan` applies exactly what was reviewed.
5. **Restore data:** restore RDS from a snapshot already copied to `ap-south-2`, because IaC rebuilds infrastructure, not data.
6. **Switch traffic** with a Route 53 record change and run smoke tests.

```plaintext
Plan: 47 to add, 0 to change, 0 to destroy.

Saved the plan to: dr.tfplan

...

Apply complete! Resources: 47 added, 0 changed, 0 destroyed.
```

*Summary lines from the full DR stack, which includes the network, compute, load balancer and IAM layers.*

The second drill took 38 minutes from start to smoke tests passing, well inside the 4 hour target. The security group rule that broke the first drill was simply there, because it was in the code. The same auditor wrote a new line: *recovery is automated and repeatable.*

> 💡 **What really changed**
> 
> The servers were the same AWS services as before. What changed was that production became a description instead of a history of clicks. A description can be reviewed, tested, versioned and replayed in any region.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: IaC rebuilds infrastructure; data still needs backups and replication.
- Reality: small teams gain the most, because they cannot afford long manual rebuilds.
- Reality: existing resources can be imported gradually, one layer at a time.
- Reality: plans must be read; a green pipeline can still destroy a database.

**❌ Cons**

- Myth: with IaC you no longer need backups.
- Myth: IaC is only worth it for very large companies.
- Myth: you must rebuild everything from scratch to adopt IaC.
- Myth: if CI passes, the apply is safe.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping state on a laptop | Lost laptop means lost mapping, and teammates overwrite each other | Remote state with locking and versioning |
| Hotfixing in the console | Code and reality drift, and the next apply reverts the fix | Change code, or import the change straight after |
| Hard coding region and IDs | Code cannot build a second region | Use variables and data sources |
| Skipping plan review | A rename destroys and recreates a database | Read every destroy in the plan before approving |
| Secrets in .tf files | Passwords end up in Git history | Use a secrets manager and mark outputs sensitive |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Infrastructure as Code? | Infrastructure in version controlled files, declarative, idempotent, reviewed like code |
| Declarative vs imperative? | Describe the end state versus list the steps; the tool computes the diff |
| What is Terraform state and why keep it remote? | Maps code to real resources; remote, locked, encrypted, versioned |
| How do you detect drift? | Scheduled plan with -detailed-exitcode, exit 2 means drift, plus AWS Config for unmanaged resources |
| How does IaC help disaster recovery? | Same code with region variables, separate state, data restored from backups |

#### A weak answer and a strong one

> IaC is writing Terraform scripts so you do not have to click in the AWS console. It is faster.

> IaC means the infrastructure is described declaratively in Git and applied by a tool, so every change is reviewed as a plan and can be rebuilt anywhere. In my last role production was built by hand and a DR drill took two days. We imported it into Terraform with region variables and remote locked state, added a daily drift check, and the next drill rebuilt 47 resources in another region in under 40 minutes, with data restored from copied snapshots.

The strong answer covers declarative code, review, state, drift and a measurable reliability result.

---

## 10. Try This Today

You can feel the IaC loop in about 20 minutes, free, without a cloud account.

- **Install:** Terraform or OpenTofu on your laptop or in WSL.
- **Write:** a `main.tf` with a `local_file` resource from the `hashicorp/local` provider that writes a small text file.
- **Run the loop:** `terraform init`, `terraform plan`, `terraform apply`, then `terraform plan` again and see that nothing changes.
- **Cause drift:** delete the file by hand, run `terraform plan -detailed-exitcode` and note the exit code, then apply to bring it back.

---

## 11. Key Takeaways

- IaC describes infrastructure in version controlled files that a tool turns into real resources.
- Declarative, idempotent code lets SREs rebuild, review and recover infrastructure reliably.
- State maps code to reality; keep it remote, locked, encrypted and split by region.
- Run scheduled plans with -detailed-exitcode to catch drift, and remember plan only sees managed resources.
- IaC rebuilds infrastructure, not data, so a real DR plan pairs it with backups.
- Next up is **Terraform**, which goes deep into providers, modules, state commands and the day to day workflow SRE teams use.
