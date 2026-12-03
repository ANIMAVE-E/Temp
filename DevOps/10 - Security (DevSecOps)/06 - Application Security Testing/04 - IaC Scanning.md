# IaC Scanning

*Security (DevSecOps) › Application Security Testing*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-iac-scanning

Shanaya was the only DevOps engineer at a diagnostics startup in Chennai that delivered lab reports to about 60,000 patients a month. All infrastructure lived in Terraform, and every change went through a pull request. One Friday a developer needed to share reports with a new partner hospital. To make a quick test work, the pull request set all four S3 public access block settings to `false`. The reviewer saw a small, tidy diff and approved it. A second change in the same PR opened SSH to `0.0.0.0/0` on a bastion host "just for the weekend".

Nine days later a security researcher emailed: the reports bucket could be listed from the internet, and about 18,000 PDF lab reports were readable by anyone with the URL. The bucket was locked within ten minutes, but the next three weeks went to log reviews, legal advice and notifying patients. In the review meeting Shanaya pointed out something painful: both problems were plain text in the pull request. A tool that reads Terraform would have flagged them in under a minute.

![Map of this topic. A black header node labelled IaC Scanning points to six parts. Check before apply, catch risky settings early. Plans and Kubernetes, tfplan.json, manifests and Helm. How scanners work, parse, evaluate and report. Skips and pipeline, baselines and PR gates. Your first scan, Checkov on Terraform. Interview questions, what they really ask.](../images/security-devsecops-iac-scanning/1796024826774-372570027.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IaC Scanning Actually Is

> 💡 **In one line**
> 
> IaC scanning is static analysis of infrastructure code, such as Terraform, CloudFormation, Kubernetes manifests, Helm charts and Dockerfiles, that flags insecure or non compliant settings before anything is created in the cloud.

When infrastructure is code, a security mistake is just a line in a file: `publicly_accessible = true`, `cidr_blocks = ["0.0.0.0/0"]`, `privileged: true`. An IaC scanner reads those files, compares every resource with a library of security rules, and reports what is risky with the exact file and line. It runs in seconds and needs no cloud credentials, so it fits on a laptop and in every pull request.

| Tool | Maintained by | Good at |
|---|---|---|
| Checkov | Palo Alto Networks (Prisma Cloud), open source | Terraform, plans, CloudFormation, Kubernetes, Helm, Dockerfile |
| Trivy (trivy config) | Aqua Security, open source; tfsec checks now live here | One tool for IaC, images, SCA and secrets |
| KICS | Checkmarx, open source | Very wide platform coverage |
| Conftest with OPA | Open Policy Agent community | Your own policies written in Rego |
| kube-linter, Kubescape | StackRox community, Kubescape project | Kubernetes focused checks |

---

## 2. How an IaC Scanner Works

![Flow of an IaC scan from top to bottom. A black node, IaC files such as .tf, YAML, Dockerfile and Helm. Then Parse, build a graph of resources. Then Evaluate policies in yellow, hundreds of built in checks. Then Findings, with check ID, resource, file and line. At the bottom a black node, Gate, pass, fail or skip with a reason.](../images/security-devsecops-iac-scanning/1796024827564-488878832.png)

*The graph step lets a scanner check relationships, such as whether a bucket has a matching public access block.*

The scanner does not call AWS or Kubernetes. It reads the code, understands resource types and attributes, and runs checks such as "no security group allows port 22 from the whole internet" or "containers must not run privileged". These are the findings that show up again and again in real teams:

| Resource | Risky setting | Why it hurts |
|---|---|---|
| S3 bucket | Public access block set to false | Data can become readable from the internet |
| Security group | 0.0.0.0/0 on 22, 3389 or database ports | Brute force and exploit traffic from everywhere |
| RDS instance | publicly_accessible = true, no encryption | Database reachable and unencrypted at rest |
| IAM policy | Action "*" on Resource "*" | One leaked key controls the whole account |
| Kubernetes pod | privileged: true, running as root | A container escape gives node access |
| Dockerfile | No USER line, latest tags | Root processes and unpredictable builds |

---

## 3. Your First Scan with Checkov

Here is a trimmed version of the Terraform from Shanaya's pull request. It is valid Terraform and would apply without a single error, which is exactly the problem.

```hcl
variable "vpc_id" {
  type = string
}

resource "aws_s3_bucket" "reports" {
  bucket = "medi-reports-prod"
}

resource "aws_s3_bucket_public_access_block" "reports" {
  bucket                  = aws_s3_bucket.reports.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_security_group" "bastion" {
  name   = "bastion-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
```

*infra/main.tf before the fix.*

```bash
pip install checkov
checkov -d infra --framework terraform --compact
```

*`-d` scans a folder, `--framework` limits it to Terraform, and `--compact` hides the code snippet under each finding.*

This is the relevant part of the output from a Checkov 3.2 run on that file. The banner and the other S3 hardening checks, such as versioning and access logging, are trimmed, so your counts will be higher.

```plaintext
terraform scan results:

Passed checks: 9, Failed checks: 6, Skipped checks: 0

Check: CKV_AWS_53: "Ensure S3 bucket has block public ACLS enabled"
	FAILED for resource: aws_s3_bucket_public_access_block.reports
	File: /main.tf:9-15
Check: CKV_AWS_54: "Ensure S3 bucket has block public policy enabled"
	FAILED for resource: aws_s3_bucket_public_access_block.reports
	File: /main.tf:9-15
Check: CKV_AWS_55: "Ensure S3 bucket has ignore public ACLs enabled"
	FAILED for resource: aws_s3_bucket_public_access_block.reports
	File: /main.tf:9-15
Check: CKV_AWS_56: "Ensure S3 bucket has 'restrict_public_buckets' enabled"
	FAILED for resource: aws_s3_bucket_public_access_block.reports
	File: /main.tf:9-15
Check: CKV_AWS_24: "Ensure no security groups allow ingress from 0.0.0.0:0 to port 22"
	FAILED for resource: aws_security_group.bastion
	File: /main.tf:17-28
Check: CKV_AWS_23: "Ensure every security group and rule has a description"
	FAILED for resource: aws_security_group.bastion
	File: /main.tf:17-28
```

Each finding gives a stable check ID, a plain English rule, the resource address and the line range. Checkov exits with code 1 when any check fails, so a CI job fails without extra scripting. Add `--soft-fail` to report without failing while you roll it out.

---

## 4. Fixing the Findings

Fixing usually means changing a few attributes, not redesigning anything. The partner hospital got a presigned URL per report instead of a public bucket, and SSH was limited to the office VPN range.

```hcl
variable "office_vpn_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

resource "aws_s3_bucket_public_access_block" "reports" {
  bucket                  = aws_s3_bucket.reports.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_security_group" "bastion" {
  name        = "bastion-sg"
  description = "SSH only from the office VPN"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH from the office VPN"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.office_vpn_cidr]
  }
}
```

*The fixed public access block and security group. The bucket and vpc_id variable are unchanged.*

Even better for the bastion: drop inbound SSH entirely and use AWS Systems Manager Session Manager, which needs no open port. The scanner pushes you towards these designs because the easy path stops being the insecure one.

> **Note**
> 
> Turn on S3 Block Public Access at the account level as well. Then even a bucket level mistake that slips through cannot make data public, which is defense in depth in practice.

---

## 5. Scanning Plans, Kubernetes and Helm

#### Scan the plan, not only the files

Raw `.tf` files often hide values in variables and modules. A plan has the final values, so it catches what static files miss.

```bash
terraform plan -input=false -out=tfplan
terraform show -json tfplan > tfplan.json
checkov -f tfplan.json --framework terraform_plan --compact
```

*Run this in the same CI job that already has credentials to plan. The scan itself never touches the cloud.*

#### Kubernetes manifests and Helm charts

The same tools read Kubernetes YAML. A hardened container spec that passes the common checks looks like this.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: report-api
  template:
    metadata:
      labels:
        app: report-api
    spec:
      containers:
        - name: report-api
          image: registry.example.com/report-api:1.8.0
          securityContext:
            privileged: false
            allowPrivilegeEscalation: false
            runAsNonRoot: true
            readOnlyRootFilesystem: true
            capabilities:
              drop: ["ALL"]
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
```

*k8s/report-api.yaml. No privilege escalation, non root, read only filesystem, all Linux capabilities dropped and resource limits set.*

```bash
checkov -d k8s --framework kubernetes --compact
helm template ./charts/report-api > rendered.yaml
trivy config rendered.yaml
```

*Render Helm charts first so the scanner sees the final manifests. `trivy config` works on folders and single files.*

---

## 6. Skips, Baselines and Custom Rules

No team passes every check on day one, and some checks do not fit your design. Handle that openly, in code.

```yaml
directory:
  - infra
framework:
  - terraform
  - kubernetes
skip-check:
  - CKV_AWS_144
compact: true
quiet: true
```

*.checkov.yaml in the repo root. Checkov reads it automatically, or you pass `--config-file`.*

- **Skip one check everywhere:** `skip-check` in the config, here cross region replication, because this data must stay in one region by policy. Write the reason in the pull request description.
- **Skip one resource:** an inline annotation such as `checkov:skip=CKV_AWS_18:central log bucket` on that resource, so the reason lives next to the code.
- **Freeze old debt:** `checkov -d infra --create-baseline` writes a baseline file, and `--baseline` then fails only on new findings.
- **Company rules:** Checkov accepts custom checks in YAML or Python through `--external-checks-dir`; Conftest runs OPA Rego policies, for example "every bucket needs a data-class tag".

> 💡 **Skips are decisions, so review them**
> 
> Shanaya made one rule: any new skip needs a reason and an approval from someone outside the authoring team. Skips are fine. Silent skips are how the next public bucket happens.

---

## 7. IaC Scanning in the Pipeline

![Two row pipeline. First row: Pre-commit, seconds on the laptop. Then PR scan in yellow, the Checkov gate. Then Plan scan in yellow, with real values. Second row: Apply, after review. Then Runtime checks, AWS Config and drift. Then a black node, Safe cloud, problems caught early.](../images/security-devsecops-iac-scanning/1796024830169-66977405.png)

*Each layer is cheaper than the next one. Runtime checks catch what was clicked in the console and never went through code.*

```yaml
name: iac-scan

on:
  pull_request:
    paths:
      - "infra/**"
      - "k8s/**"

permissions:
  contents: read

jobs:
  checkov:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
      - name: Install Checkov
        run: pip install "checkov>=3.2,<4"
      - name: Scan Terraform and Kubernetes
        run: checkov --config-file .checkov.yaml
```

*.github/workflows/iac-scan.yml. It runs only when infrastructure or Kubernetes files change.*

1. **Run once in report mode** with `--soft-fail` and count findings per check.
2. **Fix the dangerous few first:** public storage, open admin ports, wildcard IAM, privileged pods.
3. **Create a baseline** for the remaining old findings and track them as tickets.
4. **Turn on the PR gate** so new findings fail the build.
5. **Add the plan scan** and runtime rules such as the AWS Config rule `s3-bucket-public-read-prohibited`.

Six weeks after the incident, another developer opened a pull request that set `publicly_accessible = true` on a staging RDS instance to debug from home. The Checkov job failed in 40 seconds with a clear message, the developer switched to Session Manager port forwarding, and nobody outside the company ever saw that database.

---

## 8. Common Myths

**✅ Pros**

- Reality: code review misses small attribute changes; a scanner checks every attribute every time.
- Reality: scanners read code only and need no cloud credentials, so they are safe in any PR.
- Reality: IaC scanning covers only what is in code; runtime checks are still needed.
- Reality: a skip with a written reason is normal; a hidden skip is the real risk.

**❌ Cons**

- Myth: careful reviewers make IaC scanning unnecessary.
- Myth: scanning Terraform needs access to the AWS account.
- Myth: if the IaC scan is clean, the cloud account is secure.
- Myth: a good team never skips a check.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Scanning only .tf files | Values from variables and modules are missed | Also scan terraform show -json output |
| Gating on every check on day one | Hundreds of failures and the job gets disabled | Soft fail first, then baseline, then gate |
| Skipping checks without reasons | Nobody knows which risks were accepted | Reason in code or config, reviewed in PR |
| Forgetting Kubernetes and Helm | Privileged pods ship while Terraform is clean | Scan rendered manifests too |
| Trusting IaC scans alone | Console changes and drift go unseen | Add AWS Config rules and drift detection |
| Treating scanner output as noise | Real public exposure hides in a long list | Fix public, admin port and IAM findings first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is IaC scanning and why do it? | Static checks on infra code before apply, file and line feedback, no credentials |
| Which tools have you used? | Checkov, Trivy config, KICS, Conftest with OPA, with one real example |
| Why scan a Terraform plan as well as files? | Plans have resolved variables and module values |
| How do you handle false positives? | Skips with reasons, baselines for old debt, reviewed exceptions |
| What does IaC scanning not catch? | Console changes, drift, runtime behaviour; pair it with AWS Config or CSPM tools |

#### A weak answer and a strong one

> IaC scanning checks Terraform for security problems. We use Checkov in our pipeline.

> IaC scanning statically checks Terraform, Kubernetes and Helm before apply, so problems like a public S3 bucket or SSH open to 0.0.0.0/0 fail the pull request with the exact file and line. We run Checkov on every infra PR, scan the plan JSON for resolved values, baseline old findings and require a written reason for any skip. Runtime rules in AWS Config cover console changes. That gate stopped a publicly accessible RDS change within a minute of the PR opening.

The strong answer covers what is scanned, when, how exceptions work, what the scan cannot see and a real result.

---

## 11. Try This Today

This exercise is free, takes about 20 minutes and needs no cloud account.

- **Install:** run `pipx install checkov` or `pip install checkov`.
- **Scan a bad file:** copy the insecure `main.tf` from section 3 into a folder and run `checkov -d . --compact`.
- **Fix it:** apply the changes from section 4 and scan again until those checks pass.
- **Go bigger:** clone `bridgecrewio/terragoat`, a deliberately vulnerable Terraform project, scan it, and pick the five findings you would fix first and say why.
- **Compare:** run `trivy config .` on the same folder and note which findings both tools agree on.

---

## 12. Key Takeaways

- IaC scanning reads Terraform, Kubernetes, Helm and Dockerfiles and flags risky settings before anything is created.
- Checkov, Trivy config and KICS are free, fast and need no cloud credentials.
- Scan the Terraform plan JSON too, because variables and modules hide real values.
- Roll out in stages: soft fail, fix the dangerous few, baseline the rest, then gate new findings.
- Every skip needs a written reason, and runtime checks cover what never went through code.
- Next up is **Secret Scanning**, which finds passwords, API keys and tokens that slipped into code and Git history.
