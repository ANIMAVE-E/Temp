# Infrastructure as Code (IaC)

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-infrastructure-as-code-iac

Aarav was a site reliability engineer at a digital lending company in Bengaluru with about 40 lakh app users. One Monday the company signed a deal with a partner bank, and the bank's condition was strict: run a separate copy of the platform in a dedicated AWS account, isolated from everything else, within three weeks.

The production platform had 70 resources across VPCs, subnets, security groups, EC2 servers, an RDS database, S3 buckets and IAM roles. Most were created by hand. It took Aarav and a colleague 11 working days to copy everything, comparing screenshots side by side. Then the bank's auditors asked a second question: "Show us every change made to the network in the last six months, who approved it, and why." The honest answer was a shrug and some Slack messages.

Both problems had the same root. The infrastructure existed only in the cloud and in people's heads. This lesson is about the practice that fixes that root problem, Infrastructure as Code.

![Map of this topic. A black header node, Infrastructure as Code, points to six parts. The idea, infra lives in files. Mutable versus immutable, patch or replace. Core principles, versioned, repeatable and reviewed. Tools and workflow, Git, CI, plan and apply. Declarative versus imperative, one bucket three ways. And interview questions, what they really ask.](../images/terraform-infrastructure-as-code-iac/1796030322716-891228115.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Infrastructure as Code Means

> 💡 **In one line**
> 
> Infrastructure as Code (IaC) is the practice of defining servers, networks, databases and permissions in version controlled files, and letting a tool create and change the real infrastructure from those files instead of people doing it by hand.

IaC is a practice, not a product. Terraform is one tool that follows it. So do OpenTofu, AWS CloudFormation, AWS CDK, Azure Bicep, Pulumi, Ansible and Crossplane. What they share is one rule: **the file is the source of truth**. If the file says two servers, there should be two servers. If someone wants three, they change the file.

The idea grew out of a simple pain. Once teams had hundreds of cloud servers instead of a few machines in a rack, setting each one up by hand became slow and error prone, and nobody could say exactly how any of them was configured. Treating infrastructure like application code brought in the tools developers already trusted: Git, code review, tests and CI.

---

## 2. The Core Principles of IaC

| Principle | What it means | In Aarav's world |
|---|---|---|
| Version controlled | Infra files live in Git like app code | Every network change has a commit, an author and a date |
| Repeatable | The same files build the same setup every time | The bank's account is built from the same code as production |
| Idempotent | Running the tool again changes nothing if nothing changed | Rerunning after a failure is safe |
| Reviewed | Changes go through pull requests and plans | A second engineer sees every rule before it ships |
| Self documenting | The code describes what exists | Auditors read files, not screenshots |
| Automated | A pipeline applies changes, not a person's laptop | Same steps, same credentials, every time |

---

## 3. Declarative vs Imperative: One Bucket, Three Ways

IaC tools come in two styles. **Imperative** means you write the steps. **Declarative** means you describe the end result and the tool works out the steps. Here is the same versioned S3 bucket for loan statements, written three ways.

#### Imperative: a bash script with the AWS CLI

```bash
#!/usr/bin/env bash
set -euo pipefail

BUCKET="statements-prod-7731"

aws s3api create-bucket \
  --bucket "$BUCKET" \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1
aws s3api put-bucket-versioning \
  --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled
```

*create-bucket.sh: works the first time.*

Run it a second time in `ap-south-1` and the AWS CLI stops at the first step, because the script only knows how to create:

```plaintext
An error occurred (BucketAlreadyOwnedByYou) when calling the CreateBucket operation: Your previous request to create the named bucket succeeded and you already own it.
```

#### Declarative: Terraform

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_s3_bucket" "statements" {
  bucket = "statements-prod-7731"
}

resource "aws_s3_bucket_versioning" "statements" {
  bucket = aws_s3_bucket.statements.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

*infra/main.tf: the bucket and its versioning setting as resources.*

#### Declarative: AWS CloudFormation

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Statements bucket for the lending app
Resources:
  StatementsBucket:
    Type: AWS::S3::Bucket
    Properties:
      BucketName: statements-prod-7731
      VersioningConfiguration:
        Status: Enabled
```

*bucket.yaml: deployed as a stack with `aws cloudformation deploy --template-file bucket.yaml --stack-name statements`.*

Both declarative versions can be run again and again. The tool compares what the file wants with what exists and only acts on the difference.

![How a declarative IaC tool works, from top to bottom. Two inputs at the top: desired state, what the code says, and current state, what really exists. Both feed into compare, highlighted in yellow, where the tool finds the difference. That produces actions: create, update or delete. The final black node is converged, reality matches the code.](../images/terraform-infrastructure-as-code-iac/1796030324102-368792464.png)

*Declarative tools reconcile. They compute the steps from the difference, so you never write them.*

> **Note**
> 
> Imperative is not always wrong. A short script is fine for a one time task. The trouble starts when a script becomes the only record of how production was built.

---

## 4. Mutable vs Immutable Infrastructure

A second idea that comes with IaC is how you change a running server.

|  | Mutable | Immutable |
|---|---|---|
| How changes happen | Log in or run a tool to patch the server in place | Build a new image and replace the old server |
| Typical tools | SSH, Ansible, Chef, Puppet | Packer images, Auto Scaling groups, containers |
| Over time | Servers slowly drift apart; each becomes a unique snowflake | Every server matches its image exactly |
| Rollback | Undo each change by hand | Point back to the previous image |
| Good for | Long lived servers, quick fixes | Cloud apps, Kubernetes, auto scaling fleets |

Most modern teams lean immutable: Terraform creates the infrastructure, an image or container holds the software, and a change means a new version, not a patch on a live box.

---

## 5. The IaC Tool Landscape

| Category | Examples | What it is for |
|---|---|---|
| Multi cloud provisioning | Terraform, OpenTofu, Pulumi | Creating cloud resources across many providers |
| Cloud native provisioning | AWS CloudFormation, AWS CDK, Azure Bicep, GCP Infrastructure Manager | Creating resources on one cloud with the cloud's own service |
| Configuration management | Ansible, Chef, Puppet, Salt | Installing and configuring software on servers |
| Image building | Packer, Dockerfiles | Baking software into machine or container images |
| Kubernetes native | Crossplane, Helm, Argo CD | Managing infra or apps through Kubernetes objects |

Real teams combine them. A common stack in Indian startups is Terraform for AWS, Packer or Docker for images, Helm with Argo CD for Kubernetes apps, and Ansible for the few servers that still need hands on configuration.

---

## 6. The IaC Workflow in a Team

IaC only pays off when the files go through the same process as application code.

![The team IaC workflow in two rows. First row, left to right: branch, edit infra/main.tf. Pull request, a teammate reviews. CI checks, highlighted in yellow, run fmt, validate and plan. This leads to the second row: merge to main, an approved change. Apply, highlighted in yellow, the pipeline changes the cloud. The final black node is Git history, recording who, what, when and why.](../images/terraform-infrastructure-as-code-iac/1796030325290-435126284.png)

*The audit trail Aarav's auditors wanted is simply the Git history of this flow.*

Here is a GitHub Actions workflow that runs the checks on every pull request that touches the `infra` folder. It logs in to AWS with OIDC, so no long lived access keys are stored in GitHub.

```yaml
name: terraform-plan

on:
  pull_request:
    paths:
      - "infra/**"

permissions:
  contents: read
  id-token: write

jobs:
  plan:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v5
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: arn:aws:iam::123456789012:role/github-terraform-plan
          aws-region: ap-south-1
      - run: terraform fmt -check -recursive
      - run: terraform init -input=false
      - run: terraform validate
      - run: terraform plan -input=false -out=tfplan
```

*.github/workflows/terraform-plan.yml*

- **paths filter:** the job runs only when infrastructure files change.
- **id-token: write:** lets the job request an OIDC token that AWS trades for short lived credentials of the named IAM role.
- **fmt and validate:** fail fast on formatting and syntax before anyone reads the change.
- **plan -out:** saves the exact plan that reviewers look at in the job log.

---

## 7. Aarav's Bank Setup, Done Properly

After the 11 day scramble, Aarav pushed for IaC before the next partner deal arrived.

1. **Write it down as code:** all 70 resources were described in Terraform and existing ones were imported into state, so nothing was recreated.
2. **Split by environment:** one set of modules, with separate variable files for production and the bank account.
3. **Protect the main branch:** infra changes need a pull request, a green plan job and one approval.
4. **Apply from the pipeline:** only the CI role can change production; engineers have read only console access.
5. **Answer the auditors:** `git log -- infra/network` lists every network change with author, date, reviewer and reason.

> 💡 **The payoff**
> 
> Four months later a second bank asked for the same isolated setup. Aarav created a new AWS account, added a variable file and ran the pipeline. The platform was up in about 40 minutes instead of 11 days, and the audit question took one command to answer.

---

## 8. Common Myths

**✅ Pros**

- Reality: IaC is a practice; Terraform, CloudFormation, Pulumi and Ansible are all ways to do it.
- Reality: a two server setup gains history and repeatability from day one.
- Reality: IaC files sit in Git, and the pipeline still needs access control and review.
- Reality: declarative tools still need you to understand the cloud service you are describing.

**❌ Cons**

- Myth: IaC means Terraform.
- Myth: IaC is only worth it for huge companies.
- Myth: once infra is code, security takes care of itself.
- Myth: declarative tools mean you do not need to know AWS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing code but still fixing things in the console | Code and reality drift; the next run undoes the fix | Make every change through the files |
| Keeping IaC on one laptop | No review, no history, lost when the laptop dies | Push it to a shared Git repo from day one |
| Hardcoding secrets in templates | Passwords end up in Git history forever | Use Secrets Manager, SSM Parameter Store or CI secrets |
| One giant file for everything | Every change risks everything and plans get slow | Split by component and environment |
| Calling a long bash script IaC | It breaks on reruns and cannot delete cleanly | Use a declarative tool for provisioning |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Infrastructure as Code? | Infra defined in version controlled files, applied by a tool, file as source of truth |
| Declarative vs imperative? | End state vs steps; declarative tools compute the difference and are safe to rerun |
| Mutable vs immutable infrastructure? | Patch in place vs replace from a new image; drift and rollback trade offs |
| Name some IaC tools and their roles | Terraform or OpenTofu to provision, Ansible to configure, Packer for images, CloudFormation or Bicep for single cloud |
| How do you run IaC safely in a team? | Git, pull requests, CI plan, protected branch, pipeline applies with short lived credentials |

#### A weak answer and a strong one

> IaC is writing code for infrastructure, like Terraform.

> IaC means the infrastructure is defined in version controlled files and a tool makes reality match them, so the file is the source of truth. I prefer declarative tools like Terraform for provisioning because they are idempotent, and I use Ansible only for server configuration. Changes go through a pull request with a CI plan. On my last team that let us rebuild a full partner environment in 40 minutes and answer audit questions straight from Git history.

The strong answer defines the practice separately from any tool, names the principles and ends with a measurable result.

---

## 11. Try This Today

Build a mini IaC workflow on GitHub, free on a public repository, with no cloud account needed.

1. Create a public GitHub repo with an `infra` folder holding a `main.tf` that uses the `hashicorp/local` provider to write a text file.
2. Add the workflow above as `.github/workflows/terraform-plan.yml`, but delete the `configure-aws-credentials` step since no AWS is involved.
3. Open a pull request that changes the file content and watch the plan appear in the Actions log.
4. Break the formatting on purpose, for example misalign an `=`, and see `terraform fmt -check` fail the job.
5. Merge and read `git log -- infra`. That is your audit trail.

---

## 12. Key Takeaways

- IaC means infrastructure lives in version controlled files and a tool makes reality match them.
- Declarative tools describe the end state and are safe to rerun; imperative scripts list steps.
- Immutable infrastructure replaces servers from new images instead of patching them in place.
- Provisioning, configuration and image tools work together; Terraform is one piece of the picture.
- IaC pays off only with Git, review, CI checks and a pipeline that applies changes.
- Next up is **Benefits of IaC**, which digs into speed, consistency, cost control, security and disaster recovery with real numbers.
