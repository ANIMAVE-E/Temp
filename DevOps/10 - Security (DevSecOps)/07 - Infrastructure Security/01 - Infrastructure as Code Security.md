# Infrastructure as Code Security

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-infrastructure-as-code-security

Charvi was the only cloud engineer at a diagnostics lab startup in Pune with 40 collection centres. Two years earlier a contractor had written a shared Terraform module for S3 buckets. It was meant for the marketing website, so its default was `acl = "public-read"`. Over time every team copied that module, and by the time Charvi joined it had created 14 buckets across dev, staging and prod.

One of those buckets held 38,000 PDF lab reports. During an ISO 27001 readiness check, the audit consultant ran a simple external scan and found the bucket readable by anyone on the internet. It had been public for 19 days. The same module also opened SSH on port 22 to `0.0.0.0/0` in 22 security groups. Charvi spent a full weekend closing everything by hand, and on Monday the CTO asked one question: how do we make sure no template ever does this again?

The honest answer was that nothing ever checked the code. Pull requests were reviewed for whether the infrastructure worked, never for whether it was safe.

![Map of this topic. At the top is a black header node, Infrastructure as Code Security, pointing to a dashed box with six parts. Where IaC goes wrong, five risk areas. Secrets and state, what must never leak. Scanning before merge, Checkov and Trivy. A secure pipeline, Charvi's public bucket fix. Policy as code, Conftest on the plan. And interview questions, what they really ask.](../images/security-devsecops-infrastructure-as-code-security/1796024419402-219321146.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Infrastructure as Code Security Is

> 💡 **In one line**
> 
> Infrastructure as Code security means treating Terraform, CloudFormation, Bicep, Helm and similar files as security sensitive code, scanning and policy checking them before they are applied, and protecting the secrets, state and pipelines that turn them into real cloud resources.

When you click in a console, a mistake affects one resource. When you write a template, a mistake becomes a pattern. Every environment that reuses the module inherits the same open port or public bucket. That is the core idea: IaC multiplies good decisions and bad decisions equally.

The same property makes IaC easier to secure. The code sits in Git, so a tool can read it before anything exists in the cloud. A public bucket found in a pull request costs one comment; found in production, it can cost a breach notice under India's DPDP Act.

---

## 2. Where IaC Goes Wrong

Almost every IaC security problem falls into one of five areas. Charvi's incident touched two of them in one module.

| Risk area | Real example | Main control |
|---|---|---|
| Misconfigured resources | Public bucket, SSH open to the world, unencrypted database | Static scanning and policy as code in the pull request |
| Secrets in code | Database password written in a .tf or tfvars file | Secret managers, secret scanning, sensitive variables |
| Exposed state | terraform.tfstate committed to Git with real values | Encrypted remote backend with strict access |
| Over powered pipelines | CI uses a long lived admin access key | OIDC roles, separate plan and apply roles |
| Untrusted modules | Random registry module pinned to no version | Pin versions, review source, use an internal registry |

![Diagram of blast radius. At the top a yellow node, the shared S3 module with acl public-read by default, points to three white nodes in one row: dev with 4 buckets, staging with 4 buckets, and prod with 6 buckets including lab reports. All three point to a black node at the bottom: 14 public buckets, one line copied everywhere.](../images/security-devsecops-infrastructure-as-code-security/1796024420225-36292834.png)

*One insecure default in a shared module spreads to every environment that uses it.*

Drift is a sixth quiet risk: a console change during an incident that the code never learns about. Section 6 shows how to catch it.

---

## 3. Scanning Templates Before Merge

Static IaC scanners compare every resource in your files with hundreds of built in rules. They need no cloud credentials, so they are safe on every pull request. Here is a cut down version of the file behind Charvi's weekend.

```hcl
resource "aws_s3_bucket" "reports" {
  bucket = "medlab-reports-prod"
}

resource "aws_s3_bucket_acl" "reports" {
  bucket = aws_s3_bucket.reports.id
  acl    = "public-read"
}

resource "aws_security_group" "app" {
  name   = "app-sg"
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}
```

*main.tf with two classic mistakes: a public read ACL and SSH open to every IP address.*

#### Running Checkov

Checkov is a free open source scanner from Palo Alto Networks that installs with pip. Here the run is limited to three checks so the output stays short.

```bash
pip install checkov
checkov -d . --framework terraform --compact --check CKV_AWS_20,CKV_AWS_24,CKV2_AWS_6
```

*`-d .` scans the folder, `--compact` hides the code snippets and `--check` runs only the listed rules.*

Run against the file above, the output looks like this. Your Checkov version may word the rule titles slightly differently.

```plaintext
terraform scan results:

Passed checks: 0, Failed checks: 3, Skipped checks: 0

Check: CKV_AWS_20: "S3 Bucket has an ACL defined which allows public READ access."
    FAILED for resource: aws_s3_bucket_acl.reports
    File: /main.tf:5-8
Check: CKV_AWS_24: "Ensure no security groups allow ingress from 0.0.0.0:0 to port 22"
    FAILED for resource: aws_vpc_security_group_ingress_rule.ssh
    File: /main.tf:15-21
Check: CKV2_AWS_6: "Ensure that S3 bucket has a Public Access block"
    FAILED for resource: aws_s3_bucket.reports
    File: /main.tf:1-3
```

Checkov exits with code 1 when any check fails, which is exactly what a CI job needs to block a merge. Use `--soft-fail` only during the first week while you clean up old findings.

#### Running Trivy

Trivy from Aqua Security scans container images, and its `config` mode scans IaC. The older tfsec scanner has been folded into Trivy, so new projects should use Trivy instead of tfsec.

```bash
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

*Report only high and critical findings, and fail the command if any are found.*

| Tool | What it is good at | Cost |
|---|---|---|
| Checkov | Large rule set across Terraform, CloudFormation, Kubernetes, Bicep, plus a secrets scan | Free and open source |
| Trivy config | One tool for images, file systems and IaC; replaces tfsec | Free and open source |
| KICS | Wide IaC format coverage with readable queries | Free and open source |
| Conftest with OPA | Your own company rules written in Rego, on any JSON or YAML | Free and open source |
| Sentinel | Policy checks built into HCP Terraform and Terraform Enterprise | Paid HashiCorp tiers |

---

## 4. Policy as Code With Conftest

Built in rules cover common mistakes. Every company also has its own rules, such as customer data only in `ap-south-1` or every resource tagged with a cost centre. Policy as code means a machine enforces those rules.

The strongest place to check is the Terraform **plan**, not the raw files. The plan shows the final values after variables, modules and defaults are resolved, so a public ACL hidden three modules deep still shows up.

```bash
terraform plan -out=tfplan
terraform show -json tfplan > tfplan.json
conftest test tfplan.json
```

*Save the plan, convert it to JSON, then test it against the policies in the `policy` folder.*

```plaintext
package main

import rego.v1

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_vpc_security_group_ingress_rule"
	rc.change.after.cidr_ipv4 == "0.0.0.0/0"
	rc.change.after.from_port <= 22
	rc.change.after.to_port >= 22
	msg := sprintf("%s opens SSH to the whole internet", [rc.address])
}

deny contains msg if {
	some rc in input.resource_changes
	rc.type == "aws_s3_bucket_acl"
	rc.change.after.acl in {"public-read", "public-read-write"}
	msg := sprintf("%s makes a bucket public", [rc.address])
}
```

*policy/terraform.rego: two company rules written in Rego, the language of Open Policy Agent.*

Each `deny` rule walks every planned change and adds a message on a match. On Charvi's plan the output looks like this:

```plaintext
FAIL - tfplan.json - main - aws_s3_bucket_acl.reports makes a bucket public
FAIL - tfplan.json - main - aws_vpc_security_group_ingress_rule.ssh opens SSH to the whole internet

2 tests, 0 passed, 0 warnings, 2 failures, 0 exceptions
```

> **Note**
> 
> Scanners and policies only see code. Add a cloud side guard as well. S3 Block Public Access at the account level, or a service control policy in AWS Organizations, stops a public bucket even when someone skips the pipeline.

---

## 5. Keeping Secrets Out of Code and State

Secrets leak from two places: the code and the state file. Terraform state records the real attributes of every resource, which can include passwords and private keys in plain text.

- **No secrets in .tf or tfvars files:** read them from AWS Secrets Manager, Azure Key Vault or HashiCorp Vault, or let the cloud service generate them.
- **Mark inputs as sensitive:** `sensitive = true` hides a value in plan output, but it is still stored in state, so it is not encryption.
- **Let the service own the password:** for RDS, `manage_master_user_password = true` makes AWS create the password in Secrets Manager, so it never passes through your code.
- **Encrypt and lock remote state:** store state in a private S3 bucket, Azure Storage account or GCS bucket with encryption and tight IAM, never in Git.

```hcl
terraform {
  required_version = ">= 1.10"
  backend "s3" {
    bucket       = "medlab-tfstate-ap-south-1"
    key          = "prod/storage/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    kms_key_id   = "alias/tfstate"
    use_lockfile = true
  }
}

resource "aws_db_instance" "orders" {
  identifier                  = "orders-prod"
  engine                      = "postgres"
  instance_class              = "db.t4g.medium"
  allocated_storage           = 50
  username                    = "orders_admin"
  manage_master_user_password = true
  storage_encrypted           = true
  publicly_accessible         = false
}
```

*Encrypted state with a KMS key and native S3 locking (Terraform 1.10 and later), and an RDS instance whose password AWS manages.*

Add `*.tfstate`, `*.tfstate.*` and `.terraform/` to `.gitignore` on day one, and run a secret scanner such as Gitleaks or the Checkov `secrets` framework on every pull request.

---

## 6. A Secure IaC Pipeline

Tools only help when they run every time. Here is the order Charvi settled on.

![Pipeline in two rows. First row, left to right: pull request with a Terraform change, static scan with Checkov and a secrets check, plan with OIDC using a short lived read role. The plan step leads to the second row: Conftest on the plan with company rules in Rego, highlighted in yellow, then review and apply after human approval, then a black final node, nightly drift check with plan -detailed-exitcode.](../images/security-devsecops-infrastructure-as-code-security/1796024421849-914931518.png)

*Every change passes the same gates, and a nightly job catches changes made outside the pipeline.*

```yaml
name: iac-checks

on:
  pull_request:
    paths:
      - "infra/**"

permissions:
  contents: read
  id-token: write

jobs:
  scan-and-plan:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: infra
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"

      - name: Checkov static scan
        run: |
          pip install checkov
          checkov -d . --framework terraform secrets --compact

      - uses: hashicorp/setup-terraform@v3

      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-plan
          aws-region: ap-south-1

      - name: Plan
        run: |
          terraform init -input=false
          terraform plan -input=false -out=tfplan
          terraform show -json tfplan > tfplan.json

      - name: Policy check
        run: docker run --rm -v "$PWD":/project openpolicyagent/conftest test tfplan.json
```

*.github/workflows/iac.yml: scan, plan with a short lived OIDC role, then policy check the plan.*

- **id-token: write:** lets the job get an OIDC token, which AWS exchanges for temporary credentials. No access keys are stored in GitHub.
- **Separate roles:** the plan role can only read. A different role, used only on the main branch after approval, can apply.

#### Catching drift

A scheduled job runs `terraform plan -detailed-exitcode` every night. Exit code 0 means no changes, 1 means an error and 2 means the real cloud no longer matches the code. On a drifted environment the end of the output looks like this:

```plaintext
  # aws_vpc_security_group_ingress_rule.ssh will be updated in-place
  ~ resource "aws_vpc_security_group_ingress_rule" "ssh" {
      ~ cidr_ipv4 = "0.0.0.0/0" -> "10.20.0.0/16"
        id        = "sgr-0a1b2c3d4e5f67890"
        # (6 unchanged attributes hidden)
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

Someone widened the SSH rule in the console. The plan wants to put the code value back, and the exit code 2 makes the job fail so the team hears about it the same night.

---

## 7. Charvi's Fix, Step by Step

Over three weeks Charvi rebuilt the process, not just the buckets.

1. **Cloud guard:** enabled S3 Block Public Access at the account level.
2. **Fix the module:** private by default, no ACL resource, a public access block inside.
3. **Scan the backlog:** Checkov across all 9 Terraform repos found 61 high findings, fixed over two sprints.
4. **Add the pipeline:** the workflow above became a required check on `main`.
5. **Company rules:** five Rego policies, including no public buckets and no SSH from the internet.
6. **Move state:** three local state files went into the encrypted backend, and two passwords found in them were rotated.
7. **Watch for drift:** the nightly job posts to Slack whenever exit code 2 appears.

Two months later a new developer copied an old snippet with `0.0.0.0/0` on port 22. The pull request failed within four minutes with a clear Conftest message, and the fix went in before lunch. Nobody had to spend a weekend on it.

> 💡 **What changed**
> 
> Charvi did not start reviewing every line harder. The checks moved to the cheapest moment, the pull request, with a cloud side guard for anything that slips past. Shift left checks plus runtime guardrails is what IaC security really means.

---

## 8. Common Myths

**✅ Pros**

- Reality: a scanner catches known patterns, but company rules and cloud guardrails are still needed.
- Reality: sensitive = true only hides values in output; the state file still holds them.
- Reality: a reviewed module is safe only if its version is pinned and changes are reviewed too.
- Reality: drift detection is needed because people still change things in the console.

**❌ Cons**

- Myth: once Checkov passes, the infrastructure is secure.
- Myth: marking a variable sensitive encrypts it.
- Myth: registry modules are safe because many people use them.
- Myth: if everything is in Terraform, the cloud always matches the code.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing terraform.tfstate | Passwords and resource details end up in Git history forever | Use a remote encrypted backend and ignore state files |
| Running scanners only on main | Problems are found after merge, often after apply | Scan on every pull request and block on failures |
| Skipping checks without a reason | Real risks get silenced and forgotten | Require a written reason and review skips monthly |
| Using admin keys in CI | A leaked runner token can delete the whole account | Use OIDC with separate plan and apply roles |
| Unpinned module versions | An upstream change silently alters prod | Pin exact versions and review upgrades like code |

---

## 10. Interview Questions on This Topic

This topic shows whether you think about prevention or only firefighting.

| Question | What a strong answer includes |
|---|---|
| Why is IaC a security concern? | Mistakes become patterns across environments; code can be checked before deploy |
| How do you scan Terraform? | Checkov or Trivy config in CI, failing builds, plus Conftest on the plan JSON |
| Why check the plan, not just files? | Plan shows resolved values after variables, modules and defaults |
| How do you protect state? | Remote backend, encryption with KMS, locking, tight IAM, never in Git |
| How should CI authenticate to AWS? | OIDC federation with short lived credentials, least privilege roles |

#### A weak answer and a strong one

> We use Terraform, and we review the code in pull requests, so the infrastructure is secure.

> Every Terraform pull request runs Checkov, then plans with a read only OIDC role and runs Conftest on the plan JSON with our own Rego rules, so a public bucket fails the build. State is in an encrypted S3 backend with locking, and a nightly plan with -detailed-exitcode catches drift. We also keep S3 Block Public Access on at the account level in case something slips past.

The strong answer names concrete tools, explains why the plan matters and adds a runtime guardrail, which shows defense in depth thinking.

---

## 11. Try This Today

This takes about 30 minutes, costs nothing and needs no cloud account.

- **Set up:** install Terraform and run `pip install checkov` on your laptop or in a free GitHub Codespace.
- **Write the bad file:** copy the main.tf from section 3 into an empty folder.
- **Scan it:** run `checkov -d . --compact` and count how many checks fail beyond the three shown here.
- **Fix it:** remove the ACL, add an `aws_s3_bucket_public_access_block` and change the SSH CIDR to your office range, then scan again until the three checks pass.
- **Bonus:** if you have an AWS free tier account, install Conftest, save the Rego policy from section 4 in a `policy` folder, create a plan JSON and watch both rules fail.

---

## 12. Key Takeaways

- IaC multiplies mistakes: one insecure module default can reach every environment.
- Scan Terraform on every pull request with Checkov or Trivy, and fail the build on high findings.
- Write company rules as code with Conftest and check the plan JSON, where all values are resolved.
- Keep secrets out of code, encrypt and lock remote state, and never commit tfstate files.
- Use OIDC for CI, run nightly drift checks, and keep cloud guardrails like Block Public Access as a safety net.
- Next up is **Terraform Security**, which goes deeper into state, providers, modules and the Terraform specific controls that keep a real codebase safe.
