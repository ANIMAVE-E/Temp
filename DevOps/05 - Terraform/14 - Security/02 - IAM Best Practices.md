# IAM Best Practices

*Terraform › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-iam-best-practices

Vanya was a platform engineer at a delivery startup in Hyderabad that moved parcels for about 300 online sellers with 1,200 riders on the road. The company had six AWS accounts: one each for dev, staging and prod, plus shared networking, logging and security. Every Terraform pipeline used the same IAM role, `ci-admin`, which had `AdministratorAccess` and could be assumed into all six accounts. It was simple, and nobody had complained.

On a Thursday evening a developer cleaned up an old feature branch. The pipeline on that branch ran `terraform destroy` for what was meant to be a temporary test stack. A copied backend block pointed at the prod state, and the role had every permission it needed. In 4 minutes, 11 security groups and the prod Redis cluster were gone. Rider apps could not fetch routes for 38 minutes, and about 3,400 delivery scans failed before Vanya restored Redis from a snapshot.

The postmortem had one uncomfortable line: *the pipeline could do anything, anywhere, from any branch*. A month later a large retail client asked for a security review and flagged the same thing. This lesson follows how Vanya fixed IAM around Terraform so that the next mistake would be stopped by AWS itself.

![Map of this topic. At the top is IAM Best Practices. Below it are six parts: who needs access, humans, CI and workloads. Assume a role from the provider. Least privilege with policy documents. Split plan and apply, two roles and two triggers. Boundaries and denies, guardrails that hold. And interview questions, what they really ask.](../images/terraform-iam-best-practices/1796031482761-710214687.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What IAM Best Practices Mean for Terraform

> 💡 **In one line**
> 
> IAM best practices for Terraform mean every person and pipeline gets short lived credentials through a role, each role can do only what its job needs in the account it works on, and hard guardrails stop the most dangerous actions even when a role is misused.

Terraform is unusual. It is a tool that creates IAM roles, security groups and databases, so it needs strong permissions. That makes its credentials one of the most valuable targets in your cloud. The goal is not to make Terraform weak. The goal is to make each Terraform identity exactly as strong as one job needs, and no stronger.

> Ask two questions about every role: what is the worst thing it can do, and from where can someone use it?

---

## 2. Who Needs Access, and What Kind

There are usually four identities around a Terraform setup. Mixing them up is how most problems start.

| Identity | How it gets credentials | What it should be able to do |
|---|---|---|
| Engineers on laptops | IAM Identity Center with `aws sso login` | Read most things; write only in dev accounts |
| CI plan job | OIDC role, allowed from pull requests | Read resources, read state, take the state lock |
| CI apply job | OIDC role, allowed only from `main` | Change the services this repo owns, in one account |
| Workload roles Terraform creates | Assumed by EC2, ECS, Lambda | Only what the app needs, under a permission boundary |

Notice what is missing: IAM users with access keys. AWS recommends federation and roles for humans and temporary credentials for workloads. An `aws_iam_access_key` resource also writes the secret key into Terraform state, which is one more reason to avoid it.

---

## 3. Assuming a Role From the Provider

A common pattern is one identity that logs in, then assumes a different role in each target account. The AWS provider does this with an `assume_role` block.

```hcl
provider "aws" {
  region = "ap-south-1"

  assume_role {
    role_arn     = "arn:aws:iam::222233334444:role/terraform-apply"
    session_name = "tf-delivery-prod"
  }

  default_tags {
    tags = {
      managed_by = "terraform"
      repo       = "delivery-infra"
    }
  }
}

provider "aws" {
  alias  = "network"
  region = "ap-south-1"

  assume_role {
    role_arn     = "arn:aws:iam::555566667777:role/terraform-dns-records"
    session_name = "tf-delivery-prod"
  }
}
```

*The default provider works in the prod account. The aliased one works in the shared networking account with a much smaller role.*

The `session_name` shows up in CloudTrail, so every change can be traced to a pipeline or person. Before a risky apply, check which identity you really are:

```bash
aws sts get-caller-identity --output json
```

From a laptop logged in through Identity Center and then assuming the plan role, the output looks like this; your IDs will differ:

```plaintext
{
    "UserId": "AROATX3PZEXAMPLE7ABCD:vanya-plan",
    "Account": "222233334444",
    "Arn": "arn:aws:sts::222233334444:assumed-role/terraform-plan/vanya-plan"
}
```

---

## 4. Least Privilege With Policy Documents

Write IAM policies with the `aws_iam_policy_document` data source instead of raw JSON strings. Terraform checks the structure, you can use variables and conditions, and diffs in plan are easier to read.

```hcl
data "aws_iam_policy_document" "apply_delivery" {
  statement {
    sid       = "ManageDeliveryCompute"
    actions   = ["ecs:*", "elasticloadbalancing:*", "application-autoscaling:*"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["ap-south-1"]
    }
  }

  statement {
    sid       = "ManageDeliveryBuckets"
    actions   = ["s3:*"]
    resources = ["arn:aws:s3:::delivery-prod-*", "arn:aws:s3:::delivery-prod-*/*"]
  }

  statement {
    sid       = "PassOnlyAppRoles"
    actions   = ["iam:PassRole"]
    resources = ["arn:aws:iam::222233334444:role/app/delivery-*"]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_policy" "apply_delivery" {
  name   = "terraform-apply-delivery"
  policy = data.aws_iam_policy_document.apply_delivery.json
}
```

*Services this repo owns, one region, buckets with one prefix, and `iam:PassRole` limited to app roles for ECS tasks.*

You rarely get least privilege right on day one. A practical loop is to start a little broad in dev, then use **IAM Access Analyzer** to generate a policy from the actions CloudTrail actually recorded, and to check new policies before applying them:

```bash
aws accessanalyzer validate-policy \
  --policy-type IDENTITY_POLICY \
  --policy-document file://apply-policy.json \
  --query 'findings[].[findingType,issueCode]' \
  --output table
```

```plaintext
---------------------------------------------------------
|                     ValidatePolicy                    |
+-------------------+-----------------------------------+
|  SECURITY_WARNING |  PASS_ROLE_WITH_STAR_IN_RESOURCE  |
+-------------------+-----------------------------------+
```

That output came from Vanya's first draft, which had `iam:PassRole` on `*`. Allowing PassRole on every role lets the pipeline hand an admin role to a new Lambda function, which is a classic privilege escalation path. The final policy above fixes it.

---

## 5. Split Plan and Apply Into Two Roles

Plan runs on every pull request, from any branch, written by anyone with commit access. Apply should run only after review. So they should never share a role.

![Two pipeline paths. In the first row, a pull request from any branch uses the terraform-plan role, which is read only, and the plan is posted for review. In the second row, the approved merge to main, highlighted in yellow, uses the terraform-apply role with scoped write access, and the change is applied only after review, shown in black.](../images/terraform-iam-best-practices/1796031484306-612712866.png)

*Unreviewed code only ever gets a read only role.*

The trust policy decides which pipeline may assume each role. GitHub puts the trigger into the OIDC token's `sub` claim, so AWS can tell a pull request from a push to `main`.

```hcl
data "aws_iam_policy_document" "apply_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = ["arn:aws:iam::222233334444:oidc-provider/token.actions.githubusercontent.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:delivery-co/delivery-infra:environment:production"]
    }
  }
}

resource "aws_iam_role" "terraform_apply" {
  name                 = "terraform-apply"
  assume_role_policy   = data.aws_iam_policy_document.apply_trust.json
  max_session_duration = 3600
}
```

*The apply role trusts only jobs running in the protected production environment of one repo. The plan role uses the same shape with `repo:delivery-co/delivery-infra:pull_request`.*

The `production` environment in GitHub is set to deploy only from `main` and to need a reviewer. A feature branch, like the one that destroyed Redis, simply cannot get the apply role. The plan role starts from AWS managed `ReadOnlyAccess` plus state access, then gets trimmed, because `ReadOnlyAccess` can still read S3 object contents.

---

## 6. Permission Boundaries and Explicit Denies

The apply role must be able to create IAM roles for apps. Without a guardrail, it could create a role with `AdministratorAccess` and escalate itself. A **permission boundary** is a managed policy that sets the maximum permissions a role can ever have. You can require that every role the pipeline creates carries one:

```hcl
data "aws_iam_policy_document" "create_bounded_roles" {
  statement {
    sid       = "CreateOnlyBoundedRoles"
    actions   = ["iam:CreateRole", "iam:PutRolePolicy", "iam:AttachRolePolicy", "iam:PutRolePermissionsBoundary"]
    resources = ["arn:aws:iam::222233334444:role/app/*"]

    condition {
      test     = "StringEquals"
      variable = "iam:PermissionsBoundary"
      values   = ["arn:aws:iam::222233334444:policy/app-boundary"]
    }
  }

  statement {
    sid       = "NeverDeleteProdData"
    effect    = "Deny"
    actions   = ["rds:DeleteDBInstance", "rds:DeleteDBCluster", "elasticache:DeleteReplicationGroup", "s3:DeleteBucket"]
    resources = ["*"]
  }
}

resource "aws_iam_role" "rider_api" {
  name                 = "delivery-rider-api"
  path                 = "/app/"
  assume_role_policy   = data.aws_iam_policy_document.ecs_tasks_trust.json
  permissions_boundary = "arn:aws:iam::222233334444:policy/app-boundary"
}

data "aws_iam_policy_document" "ecs_tasks_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}
```

*Roles under `/app/` can be created only with the boundary attached, and deleting prod databases, caches or buckets is denied outright.*

When AWS evaluates a request, every layer must allow it, and one explicit deny anywhere ends the discussion.

![How AWS decides a request, in two rows read left to right. An API request, for example iam:CreateRole, first meets the check for any explicit Deny, highlighted in yellow; if there is one, it is refused. Next, does the service control policy, the organisation guardrail, allow it. Then does the permission boundary, the maximum for the role, allow it. Then does the role policy, what was granted, allow it. At the bottom, in black: allowed only if every layer says yes.](../images/terraform-iam-best-practices/1796031485470-633358424.png)

*Effective permissions are the overlap of every layer, and any explicit deny wins.*

> 💡 **Deny is the safety net**
> 
> Least privilege policies drift over time as people add permissions to unblock work. An explicit Deny on a few destructive actions in prod does not drift. Deleting a prod database becomes a deliberate break glass step with a separate role, not something a pipeline can do by accident.

---

## 7. Vanya's Rollout

Vanya rolled this out over three weeks, one account at a time, starting with dev so nothing broke in prod.

1. **Turn on CloudTrail everywhere** and leave it running for two weeks so real usage could be measured.
2. **Create per account roles:** `terraform-plan` and `terraform-apply` in each of the six accounts, with OIDC trust as shown above.
3. **Generate and trim policies** with IAM Access Analyzer from the recorded activity, then check them with `validate-policy`.
4. **Add the boundary and the deny statement** to every apply role in staging and prod.
5. **Add an SCP** at the organisation level denying `iam:CreateUser` and `iam:CreateAccessKey` outside the security account.
6. **Delete `ci-admin`** once CloudTrail showed no use for seven days.

Two months later a new engineer copied a backend block from prod into a test stack again. This time the plan on the pull request showed 14 resources to destroy, a reviewer caught it in minutes, and the apply role could not be assumed from that branch anyway. The riders never noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform needs strong rights only for the services a repo owns, in the account it targets.
- Reality: a plan can run code through data sources and providers, so it needs its own limited role.
- Reality: a boundary limits what a role can do; it grants nothing by itself.
- Reality: generating policies from CloudTrail makes least privilege a few hours of work, not weeks.

**❌ Cons**

- Myth: Terraform must have AdministratorAccess to work.
- Myth: plan is read only, so it is safe to give it the apply role.
- Myth: attaching a permission boundary gives the role those permissions.
- Myth: least privilege is too slow for a small team.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One admin role for every pipeline and account | Any branch or typo can change prod | Separate plan and apply roles per account |
| Using `aws_iam_policy_attachment` | It is exclusive and detaches the policy from roles it does not list | Use `aws_iam_role_policy_attachment` |
| `iam:PassRole` on `*` | The pipeline can hand an admin role to a new service | Limit resources and add `iam:PassedToService` |
| Creating IAM users and access keys in Terraform | Long lived keys exist and the secret lands in state | Use roles, Identity Center and OIDC |
| Trust policy with `repo:org/*` | Any repo in the organisation can assume the role | Match the exact repo and environment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does your CI authenticate Terraform to AWS? | OIDC, role per account, trust policy pinned to repo and environment |
| Why separate plan and apply roles? | Plan runs unreviewed code; apply only after merge and approval |
| What is a permission boundary? | A maximum on a role's permissions; effective access is the overlap |
| How do you stop privilege escalation by the pipeline? | Scoped `iam:PassRole`, required boundary on new roles, SCPs |
| How do you get to least privilege? | CloudTrail, Access Analyzer policy generation, validate-policy, trim over time |

#### A weak answer and a strong one

> We follow least privilege and do not hardcode keys. Terraform uses an IAM role in CI.

> Each account has a terraform-plan role for pull requests and a terraform-apply role that only the protected production environment on main can assume through OIDC. Apply policies are generated from CloudTrail with Access Analyzer, PassRole is limited to app roles, and any role the pipeline creates must carry a permission boundary. Prod also has an explicit deny on deleting databases and buckets.

The weak answer repeats slogans. The strong one names the roles, the trigger that unlocks each, and the guardrails that work even if a policy is too broad.

---

## 11. Try This Today

This takes about 30 minutes on an AWS free tier account. IAM itself costs nothing.

- **Step one:** create a role named `tf-lab` that your own user can assume, with only `AmazonS3ReadOnlyAccess` attached.
- **Step two:** add an `assume_role` block for it to a small Terraform config and run `aws sts get-caller-identity` with the same profile to compare identities.
- **Step three:** try to create an S3 bucket with that config. Read the `AccessDenied` error and note which action it names.
- **Step four:** write an `aws_iam_policy_document` that allows exactly that action on one bucket prefix, attach it, and apply again.

---

## 12. Key Takeaways

- Humans, plan jobs, apply jobs and app workloads are different identities and need different roles.
- Use `assume_role` and OIDC for short lived credentials; avoid IAM users and access keys.
- Write policies with `aws_iam_policy_document`, scope by service, region and resource, and limit `iam:PassRole`.
- Plan gets a read only role from pull requests; apply gets a scoped role only after merge.
- Permission boundaries, SCPs and explicit denies stop escalation and destruction even when a policy is too broad.
- Next up is **State Security**, which shows how to protect the state file itself with encryption, access control and auditing.
