# Git for Infrastructure as Code

*Git › 18: System Design + Git*

Source: https://algorithmxlr8.io/software-engineer/cs-core/git/git-for-infrastructure-as-code

Infrastructure as code puts servers, networks and permissions in a repository. Git then gives you review, history and rollback for infrastructure.

---

## 1. Review Before Apply

![A plan shown in review before infrastructure is applied](../images/git-for-infrastructure-as-code/1785586812986-669156133.png)

```hcl
resource "aws_instance" "app" {
  instance_type = "t3.medium"
  ami           = var.ami_id
}
```

```yaml
- run: terraform plan -no-color
- uses: actions/github-script@v7        # post the plan as a comment
```

The plan in the pull request shows exactly what will change. That is the single most valuable practice here.

---

## 2. Why It Matters More Than Application Code

A bad application deploy can be rolled back. A deleted database or a changed security group can be considerably harder to undo.

Review, an audit trail and a plan you can read are worth more here than almost anywhere else.

---

## 3. A Real-Life Analogy

Building plans submitted for approval.

Nobody starts digging based on a conversation. The drawings are checked, signed and kept, and the site matches them.

---

## 4. State Is Not in Git

```hcl
terraform {
  backend "s3" {
    bucket         = "company-tfstate"
    dynamodb_table = "tfstate-lock"
  }
}
```

> **Never commit state files**
> 
> Terraform state contains resource identifiers and often secrets. It belongs in a locked remote backend not in the repository.

---

## 5. Secrets Do Not Go In Either

```bash
# .gitignore
*.tfvars
*.pem
.env

# use a secrets manager, referenced by name
data "aws_secretsmanager_secret_version" "db" { ... }
```

Infrastructure repositories are the single most common place credentials get committed, because the configuration and the credentials sit next to each other.

---

## 6. Environments as Directories

```bash
environments/dev/main.tf
environments/staging/main.tf
environments/production/main.tf
modules/vpc/
```

Shared modules with per environment configuration. Environment branches are the other approach and directories are easier to diff.

---

## 7. Drift

```bash
terraform plan -detailed-exitcode        # exit 2 means drift
# run it nightly and alert on a non-empty plan
```

Someone changes something in the console and the repository no longer describes reality. Detecting that quickly is what keeps the repository trustworthy.

---

