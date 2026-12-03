# Trust Policies

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-trust-policies

Kartik was the DevOps engineer at a payments startup in Noida with 12 services, each deployed to AWS by GitHub Actions. Every one of those 12 repositories held the same two secrets: `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` for an IAM user called `github-ci`. The key was 19 months old and the user had `AdministratorAccess`, because that was the quickest way to stop pipelines failing back when the team had four people.

During a quarterly audit the security team made Kartik rotate the key. Kartik updated 9 repositories, missed 3, and the payments API pipeline failed on a release evening. A fix for a UPI reconciliation bug sat undeployed for 3 hours while about 4,000 transactions waited in a manual review queue. The CTO asked for one thing: no long lived AWS keys in GitHub at all. The way to get there runs through a small JSON document on every IAM role, the **trust policy**.

![Map of this topic. A black header node reads Trust Policies and points to six parts. Who can assume, the door to a role. Principal types, service, account and federated. How AssumeRole works, STS and temporary keys. GitHub Actions OIDC, no stored access keys. Vendors and ExternalId, safe third party access. And interview questions, what they really ask.](../images/aws-trust-policies/1796033052612-951721451.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Trust Policy Is

> 💡 **In one line**
> 
> A trust policy is the resource-based policy attached to every IAM role that names which principals, such as an AWS service, another account or an identity provider, are allowed to assume that role and under what conditions.

Every IAM role has two kinds of policy, and mixing them up causes most role confusion.

- **Trust policy:** who can become this role. Exactly one per role, always inline, and it must have a `Principal`. AWS also calls it the *role trust policy* or *assume role policy document*.
- **Permissions policies:** what the role can do once someone has become it. These are normal identity policies, managed or inline, and they can be capped by a permission boundary.

A role with perfect permissions but a trust policy that trusts nobody is useless. A role with a sloppy trust policy is dangerous, because anyone it trusts gets everything the permissions policies allow. A trust policy is a resource-based policy, so everything from the last topic applies, with the role itself as the resource.

---

## 2. Principal Types and the Actions That Go With Them

The `Principal` tells AWS what kind of caller may come in, and the `Action` must match how that caller asks.

| Who assumes | Principal in the trust policy | Action | Example |
|---|---|---|---|
| An AWS service | "Service": "ec2.amazonaws.com" | sts:AssumeRole | EC2 instance profile, Lambda, ECS tasks |
| Another AWS account | "AWS": "arn:aws:iam::999988887777:root" | sts:AssumeRole | Vendor monitoring tool, shared services account |
| A specific role or user | "AWS": "arn:aws:iam::111122223333:role/ops" | sts:AssumeRole | Admin role switching into a read only role |
| OIDC identity provider | "Federated": "arn:...:oidc-provider/..." | sts:AssumeRoleWithWebIdentity | GitHub Actions, EKS IAM roles for service accounts (IRSA) |
| SAML identity provider | "Federated": "arn:...:saml-provider/..." | sts:AssumeRoleWithSAML | Corporate login through Okta or Entra ID |

#### Trusting an AWS service

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Service": "ec2.amazonaws.com" },
      "Action": "sts:AssumeRole"
    }
  ]
}
```

*ec2-trust.json. Only the EC2 service can assume this role, on behalf of an instance that has the role's instance profile.*

#### Trusting a vendor account with an ExternalId

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::999988887777:root" },
      "Action": "sts:AssumeRole",
      "Condition": {
        "StringEquals": { "sts:ExternalId": "acmepay-7f3k9q2m" }
      }
    }
  ]
}
```

*vendor-trust.json for a monitoring vendor. The vendor generates the ExternalId and gives it to you.*

The `:root` ARN does not mean the vendor's root user. It means "this account, and whoever that account's own IAM policies allow". The `sts:ExternalId` condition stops the confused deputy problem: the vendor serves many customers from one account, and the unique ID makes sure a different customer cannot trick the vendor into assuming your role.

---

## 3. How Assuming a Role Works

When a caller assumes a role, AWS Security Token Service (STS) does the work. It checks the trust policy, issues temporary credentials and records the call in CloudTrail.

![Assume role flow from top to bottom. The caller asks STS to AssumeRole on a role ARN. A yellow node checks the trust policy: is this caller allowed in. Next, the caller's own identity policy must allow sts AssumeRole. Then STS returns temporary credentials: access key, secret and session token. At the bottom in black, the caller calls AWS as the role, and the role's permissions policy applies.](../images/aws-trust-policies/1796033053406-574126954.png)

*The trust policy decides who gets in. The permissions policy decides what they can do inside.*

- **Across accounts:** both sides must agree. The trust policy must allow the caller, and the caller's identity policy must allow `sts:AssumeRole` on the role ARN.
- **In the same account:** if the trust policy names the exact user or role ARN, that is enough. If it names the whole account with `:root`, the caller also needs an identity policy allowing `sts:AssumeRole`.
- **Session length:** one hour by default. A role's maximum session duration can be set from 1 to 12 hours. When one role assumes another (role chaining), the session is capped at one hour.

---

## 4. Reading and Changing a Trust Policy

These commands use the AWS CLI v2. The outputs come from a test account; your IDs will differ.

```bash
aws iam get-role \
  --role-name ops-readonly \
  --query 'Role.AssumeRolePolicyDocument'
```

*Shows who can assume the role. The CLI decodes the URL encoded document for you.*

```plaintext
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "AWS": "arn:aws:iam::111122223333:role/platform-admin"
            },
            "Action": "sts:AssumeRole"
        }
    ]
}
```

```bash
aws iam update-assume-role-policy \
  --role-name ops-readonly \
  --policy-document file://ops-trust.json

aws sts assume-role \
  --role-arn arn:aws:iam::111122223333:role/ops-readonly \
  --role-session-name kartik-debug \
  --query 'AssumedRoleUser'
```

*update-assume-role-policy replaces the whole trust policy and prints nothing on success. assume-role then tests it.*

```plaintext
{
    "AssumedRoleId": "AROARZ5EXAMPLE4HQ7VN:kartik-debug",
    "Arn": "arn:aws:sts::111122223333:assumed-role/ops-readonly/kartik-debug"
}
```

When the trust policy does not allow the caller, the error is short and always mentions the role as the resource.

```plaintext
An error occurred (AccessDenied) when calling the AssumeRole operation: User: arn:aws:iam::111122223333:user/intern-test is not authorized to perform: sts:AssumeRole on resource: arn:aws:iam::111122223333:role/ops-readonly
```

> **Note**
> 
> The role session name shows up in CloudTrail as the end of the assumed role ARN. Setting it to a person's name or a pipeline run ID makes audits far easier than a default value.

---

## 5. GitHub Actions Without Access Keys

This is how Kartik removed the stored keys. GitHub can issue a short lived OpenID Connect (OIDC) token for each workflow job. AWS trusts GitHub as an identity provider, and the role's trust policy decides which repositories and environments may swap that token for AWS credentials.

![GitHub OIDC flow in two rows. Top row: a workflow job in the production environment gets an OIDC token signed by GitHub, and sends it to AWS STS in a web identity call, AssumeRoleWithWebIdentity. Bottom row: the role's trust policy, highlighted in yellow, checks the aud and sub claims, and then a role session, shown in black, is issued with keys valid for one hour.](../images/aws-trust-policies/1796033054086-526070225.png)

*Nothing secret is stored in GitHub. Each job gets fresh credentials.*

First, register GitHub as an identity provider once per AWS account. AWS no longer needs a certificate thumbprint for this provider, so the flag can be left out.

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

```plaintext
{
    "OpenIDConnectProviderArn": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
}
```

Then the trust policy on the deploy role. This is the most important JSON in the whole setup.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "GitHubProdDeployOnly",
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:acme-pay/payments-api:environment:production"
        }
      }
    }
  ]
}
```

*Trust policy for github-deploy-prod. Only jobs in the production environment of one repository can assume it.*

- **aud:** the audience. The official AWS action asks for `sts.amazonaws.com`.
- **sub:** the subject, which says where the job runs. For a job with an environment it looks like `repo:ORG/REPO:environment:NAME`; for a branch push without one it is `repo:ORG/REPO:ref:refs/heads/main`; for a pull request it is `repo:ORG/REPO:pull_request`.

The workflow only needs the `id-token: write` permission and the role ARN, which is not a secret.

```yaml
name: deploy-prod

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/github-deploy-prod
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
      - run: aws ecs update-service --cluster prod --service payments-api --force-new-deployment
```

*.github/workflows/deploy-prod.yml. It passes actionlint.*

In the job log, `get-caller-identity` proves the job is running as the role. GitHubActions is the action's default session name.

```plaintext
{
    "UserId": "AROARZ5EXAMPLE9TT2LX:GitHubActions",
    "Account": "111122223333",
    "Arn": "arn:aws:sts::111122223333:assumed-role/github-deploy-prod/GitHubActions"
}
```

If the `sub` does not match, the step fails with *Could not assume role with OIDC: Not authorized to perform sts:AssumeRoleWithWebIdentity*. That message almost always means a typo in the organisation, repository or environment name, or a job that has no environment set.

---

## 6. Trust Policies in Terraform

Kartik kept the provider and roles in Terraform so every new service got the same pattern. This file passes `terraform validate` with AWS provider 6.x.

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

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "github_trust" {
  statement {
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
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:acme-pay/payments-api:environment:production"]
    }
  }
}

resource "aws_iam_role" "github_deploy_prod" {
  name                 = "github-deploy-prod"
  assume_role_policy   = data.aws_iam_policy_document.github_trust.json
  max_session_duration = 3600
}
```

*main.tf. In Terraform the trust policy is the assume_role_policy argument; permissions policies are attached separately.*

---

## 7. Kartik's Migration, Step by Step

The first draft was not safe. A teammate wrote the `sub` condition as `StringLike` with `repo:acme-pay/*`, which meant any repository in the organisation, including an intern's sandbox, could assume the production deploy role. Kartik caught it in review and tightened it before anything shipped.

1. **Create the OIDC provider** once in the production account.
2. **Create one role per service and environment**, each with a trust policy pinned to one repository and one environment.
3. **Attach narrow permissions**: the payments role can update only its own ECS service and push to its own ECR repository.
4. **Protect the production environment** in GitHub with required reviewers, so the `environment:production` claim means a human approved the run.
5. **Switch workflows** to `configure-aws-credentials` with `role-to-assume`, one repository at a time.
6. **Delete the github-ci user** and its key after all 12 pipelines ran green for a week, and remove the old secrets from every repository.

> 💡 **What changed**
> 
> There is no key to rotate, leak or forget in three repositories. Every deploy gets credentials that expire in an hour, CloudTrail shows exactly which repository and environment assumed which role, and the trust policy is the single place that decides who may deploy to production.

At the next audit the security team found zero IAM users with access keys used by CI. A release a month later went out in 11 minutes, and nobody had to touch a secret.

---

## 8. Common Myths

**✅ Pros**

- Reality: the trust policy only controls who can assume the role; permissions policies control what it can do.
- Reality: :root in a Principal means the whole account, delegated to that account's IAM policies.
- Reality: an OIDC trust without a tight sub condition can let other repositories in.
- Reality: cross account assume needs both the trust policy and the caller's sts:AssumeRole permission.

**❌ Cons**

- Myth: a role's trust policy also decides which actions the role can perform.
- Myth: trusting arn:aws:iam::ACCOUNT:root means only the root user can assume it.
- Myth: trusting the GitHub OIDC provider is safe on its own.
- Myth: if my trust policy names your account, you can assume the role straight away.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Wildcard sub like repo:org/* with StringLike | Any repository or fork in the org can deploy | Pin sub to one repo and one environment or branch |
| Principal "AWS": "*" in a trust policy | Anyone in any AWS account may try to assume it | Name exact accounts or role ARNs |
| Vendor trust without sts:ExternalId | Confused deputy: another customer can reach your role | Require the vendor's ExternalId |
| Wrong action for the principal | OIDC jobs fail with AssumeRoleWithWebIdentity errors | Match Service and AWS to AssumeRole, OIDC to AssumeRoleWithWebIdentity |
| Forgetting id-token: write in the workflow | The action cannot get a GitHub token at all | Set it at workflow or job level |

---

## 10. Interview Questions on This Topic

Trust policies come up in almost every AWS and platform interview, often through a CI/CD question.

| Question | What a strong answer includes |
|---|---|
| Trust policy vs permissions policy? | Who can assume the role versus what the role can do |
| How does GitHub Actions get AWS access without keys? | OIDC provider, AssumeRoleWithWebIdentity, aud and sub conditions, id-token: write |
| What is an ExternalId for? | Confused deputy protection when a third party assumes your role |
| What does :root mean in a Principal? | The whole account, which then delegates through its own IAM policies |
| AssumeRole fails across accounts. What do you check? | Trust policy on the role, caller's sts:AssumeRole permission, SCPs, conditions |

#### A weak answer and a strong one

> A trust policy gives a role permissions to access AWS services.

> A trust policy is the resource-based policy on an IAM role that says who may assume it, such as a service principal, another account or an OIDC provider, and under which conditions. What the role can do is set separately by its permissions policies. I moved 12 GitHub pipelines off a shared access key by trusting GitHub's OIDC provider, pinning the sub claim to one repository and the production environment, and checking aud is sts.amazonaws.com.

The strong answer separates the two policy types in its first two sentences, which is exactly what the weak answer gets wrong, and then shows a real migration.

---

## 11. Try This Today

IAM and STS are free, and a public GitHub repository costs nothing. Use a sandbox AWS account and allow about 40 minutes.

- **Register GitHub:** create the OIDC provider with the command from this lesson.
- **Create a role:** with the trust policy pinned to `repo:YOUR_USER/YOUR_REPO:ref:refs/heads/main` and the AWS managed `ReadOnlyAccess` policy.
- **Run a workflow:** with `id-token: write`, `configure-aws-credentials` and `aws sts get-caller-identity`, and check the assumed role ARN in the log.
- **Break it on purpose:** change the branch in the trust policy to `dev`, run again, and read the *Not authorized to perform sts:AssumeRoleWithWebIdentity* error. Then delete the role and provider.

---

## 12. Key Takeaways

- Every IAM role has exactly one trust policy, which says who can assume it; permissions policies say what it can do.
- Principals can be services, accounts, specific roles or users, or OIDC and SAML providers, each with its matching STS action.
- Cross account assume needs the trust policy and the caller's sts:AssumeRole permission.
- For GitHub Actions, trust the OIDC provider and pin aud and sub tightly; never use a broad wildcard.
- Use sts:ExternalId for vendors to avoid the confused deputy problem.
- Next up is **Cross-Account Access**, which puts trust policies to work across separate AWS accounts for teams, environments and partners.
