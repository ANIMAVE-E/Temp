# IAM

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-iam

Aadhya was the only DevOps engineer at a logistics startup in Pune. The orders API ran on six EC2 instances, and every one of them had the same `.env` file with an access key for an IAM user called `app-prod`. That user had `AdministratorAccess`, because two years earlier someone needed it to work quickly and nobody went back to fix it.

One Saturday a contractor copied the `.env` file into a debugging branch and pushed it to a public GitHub repository. Within 11 minutes a bot had found the key and started 40 large instances in another region to mine cryptocurrency. AWS emailed a warning and Aadhya disabled the key by 1:30 AM, but the bill for those few hours came to about ₹3.4 lakh. On Monday the CTO asked a simple question: why does a server need a password at all?

The honest answer was that it did not. Aadhya spent the next week moving every permission into Terraform: roles instead of users, small policies instead of admin, and no long lived keys on any server or in any pipeline. This lesson walks through exactly what was built.

![Map of this topic. At the top is a black header node, IAM with Terraform. It points to six parts. Roles and trust policies, who may wear the role. Instance profiles, roles for EC2 servers. Policy documents, least privilege in HCL. OIDC for pipelines, no keys in GitHub. Aadhya's leaked key, a 3.4 lakh rupee night. And interview questions, what they really ask.](../images/terraform-iam/1796031023844-734986775.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IAM Means When You Use Terraform

> 💡 **In one line**
> 
> IAM (Identity and Access Management) decides who can do what on which AWS resource, and Terraform lets you write those roles, policies and trust rules as reviewed code instead of clicking them into the console.

IAM has four building blocks. **Users** are long lived identities for people or old style apps. **Groups** collect users. **Roles** are identities with no password or permanent key; something must *assume* a role to get temporary credentials. **Policies** are JSON documents that allow or deny actions on resources.

IAM is a global service. A role you create is visible in every region of the account, so you do not set a region on IAM resources in the way you do for EC2 or S3. The provider still needs a region for its API calls, and `ap-south-1` (Mumbai) works fine.

Terraform adds three things the console cannot: every permission change goes through a pull request, `terraform plan` shows exactly which actions are being granted before anything changes, and the same code builds identical roles in dev, staging and prod.

---

## 2. Roles, Trust Policies and Permission Policies

Every role has two separate policies, and mixing them up is the most common confusion in interviews.

| Policy | Question it answers | Where it lives in Terraform |
|---|---|---|
| Trust policy | Who is allowed to assume this role? | assume_role_policy argument on aws_iam_role |
| Permission policy | What can the role do after it is assumed? | aws_iam_policy plus an attachment, or aws_iam_role_policy |
| Permissions boundary | What is the maximum this role could ever do? | permissions_boundary argument on aws_iam_role |
| Resource policy | Who may touch this one bucket, key or queue? | aws_s3_bucket_policy, aws_kms_key policy and similar |

Here is the role Aadhya created for the orders API. The trust policy says only the EC2 service may assume it. The `aws_iam_policy_document` data source writes the JSON for you and catches typos at plan time.

```hcl
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "orders_api" {
  name               = "orders-api-prod"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = {
    team = "orders"
    env  = "prod"
  }
}
```

*role.tf: the trust policy names EC2 as the only principal that may assume the role.*

You can also write policies with `jsonencode()` and a plain HCL map. Both work. The data source is easier to read when you have conditions and several statements, and it merges cleanly with `source_policy_documents` when you want to reuse a base policy.

---

## 3. Writing a Least Privilege Policy

The old `app-prod` user could do anything. The orders API really needed three things: read invoices, write invoices and list the invoice bucket. Aadhya also wanted Session Manager access so nobody needed SSH keys.

```hcl
data "aws_iam_policy_document" "orders_s3" {
  statement {
    sid       = "ReadWriteInvoices"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["arn:aws:s3:::shipfast-invoices-prod/*"]
  }

  statement {
    sid       = "ListInvoiceBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::shipfast-invoices-prod"]
  }
}

resource "aws_iam_policy" "orders_s3" {
  name        = "orders-api-s3-prod"
  description = "Read and write invoices for the orders API"
  policy      = data.aws_iam_policy_document.orders_s3.json
}

resource "aws_iam_role_policy_attachment" "orders_s3" {
  role       = aws_iam_role.orders_api.name
  policy_arn = aws_iam_policy.orders_s3.arn
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.orders_api.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
```

*policy.tf: one customer managed policy for the bucket, plus the AWS managed policy for Session Manager.*

Look closely at the two resource ARNs. Object actions like `s3:GetObject` apply to `bucket/*`, while `s3:ListBucket` applies to the bucket itself, without `/*`. Getting this wrong is why so many people give up and write `s3:*`.

- **aws_iam_policy:** a customer managed policy with its own ARN. Reusable across roles and versioned by AWS.
- **aws_iam_role_policy_attachment:** attaches one policy to one role. Safe to use many times.
- **aws_iam_role_policy:** an inline policy that lives inside the role and is deleted with it. Good for small, one off permissions.
- **aws_iam_policy_attachment:** note the missing word role. It manages *every* attachment of a policy across the whole account and removes ones it does not know about. Avoid it.

---

## 4. Instance Profiles: Giving the Role to EC2

An EC2 instance cannot use a role directly. It needs an **instance profile**, a small container that holds exactly one role. The console creates the profile silently when you pick a role, which is why many engineers never hear of it until Terraform asks for one.

```hcl
resource "aws_iam_instance_profile" "orders_api" {
  name = "orders-api-prod"
  role = aws_iam_role.orders_api.name
}

resource "aws_instance" "orders" {
  ami                  = data.aws_ami.al2023.id
  instance_type        = "t3.small"
  iam_instance_profile = aws_iam_instance_profile.orders_api.name
}
```

*The instance references the profile, and the profile references the role.*

![How an EC2 instance gets credentials, from top to bottom. A trust policy that lets ec2.amazonaws.com assume the role, and a permission policy allowing Get and Put on one bucket, both feed into the aws_iam_role named orders-api-prod, shown in yellow. The role is wrapped by an aws_iam_instance_profile. The EC2 instance is launched with that profile. The instance metadata service hands out short lived credentials. Finally the app calls S3 with no access key anywhere, shown in black.](../images/terraform-iam/1796031027313-282631726.png)

*The role never leaves AWS. The app only ever sees credentials that expire on their own.*

Running `terraform apply` on the files so far produced this on Aadhya's laptop. Your IDs will differ.

```plaintext
aws_iam_policy.orders_s3: Creating...
aws_iam_role.orders_api: Creating...
aws_iam_role.orders_api: Creation complete after 1s [id=orders-api-prod]
aws_iam_instance_profile.orders_api: Creating...
aws_iam_role_policy_attachment.ssm_core: Creating...
aws_iam_policy.orders_s3: Creation complete after 1s [id=arn:aws:iam::123456789012:policy/orders-api-s3-prod]
aws_iam_role_policy_attachment.orders_s3: Creating...
aws_iam_role_policy_attachment.ssm_core: Creation complete after 0s [id=orders-api-prod-20261130061524318700000001]
aws_iam_role_policy_attachment.orders_s3: Creation complete after 0s [id=orders-api-prod-20261130061524905200000002]
aws_iam_instance_profile.orders_api: Creation complete after 7s [id=orders-api-prod]

Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

To prove the server is really using the role, connect with Session Manager and ask STS who you are.

```bash
aws sts get-caller-identity
```

*Run this on the EC2 instance. No keys are configured; the CLI finds the role credentials through instance metadata.*

```plaintext
{
    "UserId": "AROAEXAMPLEROLEID7XYZ:i-0a1b2c3d4e5f67890",
    "Account": "123456789012",
    "Arn": "arn:aws:sts::123456789012:assumed-role/orders-api-prod/i-0a1b2c3d4e5f67890"
}
```

The `assumed-role` in the ARN is the proof. The credentials behind it rotate automatically, and the AWS SDKs refresh them without any code change.

---

## 5. No Keys in Pipelines Either: GitHub OIDC

Fixing the servers was half the job. The GitHub Actions pipeline that ran `terraform plan` also had an access key stored as a repository secret. Aadhya replaced it with OpenID Connect, so GitHub proves who it is and AWS hands back a one hour session.

```hcl
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "github_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:shipfast/orders-infra:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "github_deploy" {
  name                 = "github-orders-deploy"
  assume_role_policy   = data.aws_iam_policy_document.github_assume.json
  max_session_duration = 3600
}
```

*oidc.tf: only the main branch of one repository can assume this role.*

The `sub` condition is the important line. Without it, any GitHub repository in the world that targets your account could try to assume the role. On the workflow side, the job needs permission to request an ID token.

```yaml
name: terraform-plan

on:
  push:
    branches: [main]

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
          role-to-assume: arn:aws:iam::123456789012:role/github-orders-deploy
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init
      - run: terraform plan -input=false
```

*.github/workflows/plan.yml*

![OIDC flow in two rows. First row, left to right: the GitHub workflow requests a token. AWS STS receives the web identity call, AssumeRoleWithWebIdentity, in yellow. Second row, left to right: the trust policy confirms the repo and branch match, in yellow. Temporary keys valid for one hour are returned. Then terraform plan runs with no stored secrets, in black.](../images/terraform-iam/1796031028428-686728043.png)

*Nothing secret is stored in GitHub. A stolen workflow log contains no reusable key.*

> 💡 **Why this matters**
> 
> A leaked access key works until someone notices and disables it. Role credentials from instance metadata or OIDC expire on their own, usually within an hour. Aadhya's 3.4 lakh rupee night needed a key that stayed valid; roles take that ingredient away.

---

## 6. Aadhya's Migration, Step by Step

1. **Inventory:** list every access key with `aws iam list-access-keys --user-name app-prod` and check last use with `aws iam get-access-key-last-used`.
2. **Find real usage:** pull 30 days of CloudTrail events for the user to see which actions the app actually called.
3. **Write the role and policy in Terraform:** trust EC2, allow only those actions on only those ARNs.
4. **Attach the instance profile:** add `iam_instance_profile` to the launch template so new instances pick it up during a rolling refresh.
5. **Remove keys from servers:** delete the `.env` entries and redeploy. The SDK falls back to the role automatically.
6. **Switch the pipeline to OIDC:** delete the GitHub secret once a plan succeeds with the new role.
7. **Deactivate, then delete:** set the old key inactive for a week, watch for errors, then delete the user.

Before step 5, Aadhya tested the new policy without touching production, using the IAM policy simulator from the CLI.

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/orders-api-prod \
  --action-names s3:GetObject s3:DeleteObject \
  --resource-arns arn:aws:s3:::shipfast-invoices-prod/2026/11/inv-88213.pdf \
  --query 'EvaluationResults[].[EvalActionName,EvalDecision]' \
  --output text
```

```plaintext
s3:GetObject	allowed
s3:DeleteObject	implicitDeny
```

`implicitDeny` means nothing allowed it. That is exactly what you want for delete. An `explicitDeny` would mean a Deny statement matched, and an explicit deny always wins over any allow.

---

## 7. IAM Resources You Will Use Most

| Terraform resource or data source | What it creates | When to use it |
|---|---|---|
| aws_iam_policy_document (data) | Policy JSON from HCL blocks | Almost every policy and trust document |
| aws_iam_role | A role with a trust policy | Servers, Lambda, ECS tasks, pipelines, cross account access |
| aws_iam_policy | Customer managed policy | Permissions shared by several roles |
| aws_iam_role_policy_attachment | One policy on one role | The safe default for attaching |
| aws_iam_role_policy | Inline policy inside a role | Tiny permissions that belong to one role only |
| aws_iam_instance_profile | Wrapper that gives a role to EC2 | Every EC2 instance or launch template with a role |
| aws_iam_openid_connect_provider | Trust link to GitHub, GitLab or EKS | Keyless CI and Kubernetes service accounts |
| aws_iam_user and aws_iam_access_key | Long lived identity and key | Rarely; the secret ends up in state |

---

## 8. Common Myths

**✅ Pros**

- Reality: an instance profile gives a server credentials that rotate on their own, so it needs no stored key.
- Reality: a scoped policy with exact ARNs takes ten extra minutes and limits the blast radius of any leak.
- Reality: IAM changes take a few seconds to spread, so a fresh role can fail once and work on retry.
- Reality: the access key secret from aws_iam_access_key is written to state in plain text unless you encrypt it.

**❌ Cons**

- Myth: every app needs an IAM user and an access key to call AWS.
- Myth: least privilege is too slow, so start with admin and tighten later.
- Myth: if apply succeeds, the new role works everywhere instantly.
- Myth: Terraform state never contains secrets for IAM resources.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Action "*" on Resource "*" | One leaked credential can do anything in the account | List exact actions and ARNs, then widen only with evidence |
| Using aws_iam_policy_attachment | It removes attachments made elsewhere for that policy | Use aws_iam_role_policy_attachment |
| ListBucket on bucket/* | Listing fails with AccessDenied | ListBucket targets the bucket ARN without /* |
| OIDC trust with no sub condition | Other repositories may assume the role | Pin the repo and branch or environment in sub |
| Creating access keys in Terraform | The secret sits in state and in backups | Use roles, or pass pgp_key and keep state encrypted |
| Forgetting the instance profile | Terraform errors or the instance has no credentials | Create aws_iam_instance_profile and set iam_instance_profile |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Role versus user? | Roles have no permanent keys and are assumed for temporary credentials; users are long lived |
| Trust policy versus permission policy? | Who can assume versus what the role can do once assumed |
| How does an EC2 app get AWS access safely? | Role plus instance profile, credentials from instance metadata, SDK refreshes them |
| How does CI reach AWS without secrets? | OIDC provider, AssumeRoleWithWebIdentity, sub condition pinned to repo and branch |
| What happens with an allow and an explicit deny? | Explicit deny always wins; no matching allow means implicit deny |
| Why avoid aws_iam_policy_attachment? | It is exclusive across the account and can detach policies other teams rely on |

#### A weak answer and a strong one

> I create an IAM user for the app, give it the permissions it needs, and put the access key in the server's environment variables.

> I write a role in Terraform with a trust policy for ec2.amazonaws.com and a policy built with aws_iam_policy_document that allows only the actions and ARNs the app uses. The instance gets it through an instance profile, so the SDK picks up rotating credentials from metadata. CI uses GitHub OIDC with the sub pinned to main. After we moved off static keys at my last job, a leaked config file no longer meant a leaked credential.

The strong answer names the exact resources, explains why roles are safer, covers both servers and pipelines, and ends with a real outcome.

---

## 11. Try This Today

This exercise stays inside the AWS free tier, because IAM itself has no charge.

- **Write:** a role, an `aws_iam_policy_document` that allows only `s3:ListAllMyBuckets`, an attachment and an instance profile.
- **Check:** run `terraform fmt`, `terraform validate` and `terraform plan`, and read the policy JSON that plan prints.
- **Apply and test:** launch a free tier `t3.micro` or `t2.micro` with the profile, connect with Session Manager and run `aws sts get-caller-identity` and `aws s3 ls`.
- **Prove the limit:** run `aws s3 mb s3://some-unique-name` and confirm it fails with AccessDenied.
- **Clean up:** run `terraform destroy` so nothing keeps running.

---

## 12. Key Takeaways

- Every role has a trust policy (who can assume it) and permission policies (what it can do).
- aws_iam_policy_document turns readable HCL into policy JSON and catches mistakes at plan time.
- EC2 gets a role through aws_iam_instance_profile, and the SDK reads rotating credentials from instance metadata.
- Pipelines should assume roles through OIDC with the sub claim pinned to a repo and branch, not stored keys.
- Prefer aws_iam_role_policy_attachment, avoid aws_iam_policy_attachment, and keep access keys out of Terraform state.
- Next up is **S3**, which builds a properly locked down bucket with versioning, encryption, lifecycle rules and a bucket policy, all in Terraform.
