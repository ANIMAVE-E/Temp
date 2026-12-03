# Least Privilege

*Terraform › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-least-privilege

Aarav was the DevOps engineer at a logistics startup in Hyderabad that ran delivery routing for about 900 trucks. Terraform managed everything in AWS, and every pipeline used the same IAM user, `terraform-ci`. It had `AdministratorAccess`, and its access keys sat in GitHub secrets and, as Aarav later found out, on four laptops.

One Saturday a developer pushed a small demo repo to a public GitHub account. A `.env` file in it held those keys. Within nine minutes automated scanners found them. By the time AWS flagged the activity, 64 GPU instances were mining crypto in us-east-1 and eu-west-1, and the bill had crossed ₹7.4 lakh. The keys could just as easily have deleted the production RDS database or created new admin users.

The incident review had one uncomfortable line: the leaked key could do anything, anywhere, forever. Aarav's job for the next month was to make sure that whatever ran Terraform could only do what that pipeline actually needed, only where it needed to and only for an hour at a time.

![Map of this topic. At the top is Least Privilege. Below it are six parts: the core idea, only what the job needs. Plan and apply roles, OIDC with no stored keys. Scoping the apply role by actions, region and tags. IAM created by Terraform, with permission boundaries. Trim over time, using last accessed data. And interview questions, what they really ask.](../images/terraform-least-privilege/1796031423738-518438288.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Means for Terraform

> 💡 **In one line**
> 
> Least privilege means every identity that runs Terraform, whether a person, a pipeline or a tool, gets only the actions, resources, regions and time it needs for its job, so a mistake or a leaked credential has a small, known blast radius.

Terraform is unusual because it needs strong permissions to work at all. It creates networks, databases and IAM roles. That is exactly why the identity running it is the most attractive target in the account.

Least privilege is not one policy you write once. It is a set of decisions: separate identities for separate jobs, short lived credentials, scoped policies, guardrails that stop privilege escalation, and regular trimming of what is not used.

> The question is never whether a credential will leak or a plan will go wrong. The question is how far the damage can travel when it does.

---

## 2. Who Runs Terraform and What Each Needs

Aarav started by listing every identity that touched Terraform, instead of every permission.

| Identity | What it does | What it should get |
|---|---|---|
| Developer laptop | Writes code, runs plan in dev | Read only in prod, write in a sandbox account |
| CI plan job | Runs terraform plan on pull requests | Describe, List and Get for the stack, state read, lock file |
| CI apply job | Runs terraform apply after merge | Write access for one stack, one region, one account |
| Break glass role | Fixes state or locks in an incident | Broad access, MFA, alerts on every use |
| Old terraform-ci user | Did all of the above | Deleted |

One identity per job is the first big win. A plan job that runs on every pull request, including ones from code nobody has reviewed yet, should never be able to change anything.

---

## 3. Plan and Apply Roles With OIDC

Long lived access keys were the root cause, so they went first. GitHub Actions can request a short lived OIDC token, and AWS can trust that token directly. The token's `sub` claim says which repository and which trigger asked, and the role trust policy checks it.

```hcl
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "apply_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:fleetkart/infra-live:environment:production"]
    }
  }
}

resource "aws_iam_role" "tf_apply" {
  name                 = "tf-apply-network"
  assume_role_policy   = data.aws_iam_policy_document.apply_trust.json
  max_session_duration = 3600
}
```

*Only a job in the production environment of the infra-live repo can assume the apply role, and each session lasts at most one hour.*

- **aud condition:** the token must be meant for AWS STS, not for some other service.
- **sub condition:** pins the repo and the trigger. For pull request jobs GitHub sends `repo:fleetkart/infra-live:pull_request`, and that value goes only in the trust policy of the plan role.
- **environment:production:** a GitHub environment can require reviewers before the job starts, so a human approves every apply.
- **max_session_duration:** credentials expire after an hour, so even a stolen session is short lived.

![How a pipeline gets its permissions, from top to bottom. A GitHub Actions job starts because the network folder changed. It receives an OIDC token, highlighted in yellow, whose sub claim names the repo and trigger. A pull request job gets the tf-plan-network role, read only, and its plan is shown on the pull request but cannot change anything. A job in the production environment gets the tf-apply-network role, scoped, and applies in ap-south-1 to network resources only, shown in black.](../images/terraform-least-privilege/1796031425883-879773380.png)

*The trigger decides the role. A pull request can never reach the apply role.*

```yaml
name: network
on:
  pull_request:
    paths: ["network/**"]
  push:
    branches: [main]
    paths: ["network/**"]

permissions:
  id-token: write
  contents: read

jobs:
  plan:
    if: github.event_name == 'pull_request'
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/tf-plan-network
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform -chdir=network init -input=false
      - run: terraform -chdir=network plan -input=false

  apply:
    if: github.event_name == 'push'
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/tf-apply-network
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform -chdir=network init -input=false
      - run: terraform -chdir=network apply -input=false -auto-approve
```

*The workflow passes actionlint. id-token: write lets the job request the OIDC token; there are no AWS secrets anywhere.*

---

## 4. Scoping the Apply Role

The network stack creates VPCs, subnets, route tables and NAT gateways. So that is what its apply role gets, in Mumbai only, and it may delete only things that belong to this stack.

```hcl
data "aws_iam_policy_document" "network_apply" {
  statement {
    sid = "NetworkInMumbaiOnly"
    actions = [
      "ec2:Describe*",
      "ec2:CreateTags",
      "ec2:CreateVpc",
      "ec2:DeleteVpc",
      "ec2:ModifyVpcAttribute",
      "ec2:CreateSubnet",
      "ec2:DeleteSubnet",
      "ec2:CreateRouteTable",
      "ec2:DeleteRouteTable",
      "ec2:CreateRoute",
      "ec2:DeleteRoute",
      "ec2:AssociateRouteTable",
      "ec2:DisassociateRouteTable",
      "ec2:CreateNatGateway",
      "ec2:DeleteNatGateway",
      "ec2:AllocateAddress",
      "ec2:ReleaseAddress",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["ap-south-1"]
    }
  }

  statement {
    sid       = "DeleteOnlyNetworkStack"
    effect    = "Deny"
    actions   = ["ec2:DeleteVpc", "ec2:DeleteSubnet", "ec2:DeleteRouteTable", "ec2:DeleteNatGateway"]
    resources = ["*"]
    condition {
      test     = "StringNotEquals"
      variable = "aws:ResourceTag/stack"
      values   = ["network"]
    }
  }
}

resource "aws_iam_role_policy" "network_apply" {
  name   = "network-apply"
  role   = aws_iam_role.tf_apply.id
  policy = data.aws_iam_policy_document.network_apply.json
}
```

*An excerpt of the apply role policy. A real stack adds the few extra actions its resources need, such as internet gateways.*

Three kinds of scoping are at work here. **Actions** are listed one by one instead of `ec2:*`. The **region** condition means a stolen session cannot launch anything in us-east-1. The **tag** condition means even a buggy plan cannot delete another team's VPC.

The tag only works if every resource carries it, so the provider stamps it on everything automatically, and it refuses to run against the wrong account.

```hcl
provider "aws" {
  region              = "ap-south-1"
  allowed_account_ids = ["111122223333"]

  default_tags {
    tags = {
      stack      = "network"
      managed_by = "terraform"
    }
  }
}
```

*allowed_account_ids makes Terraform stop before doing anything if the credentials belong to a different account.*

---

## 5. When Terraform Creates IAM Roles

Here is the trap. If the apply role can create IAM roles freely, it can create a new role with `AdministratorAccess` and use it. Scoping everything else would then mean nothing. This is called privilege escalation.

A **permission boundary** fixes it. It is a managed policy that sets the maximum a role can ever do, whatever policies are attached to it later. The apply role may create app roles only if they carry the boundary.

```hcl
data "aws_iam_policy_document" "create_app_roles" {
  statement {
    sid       = "CreateRolesOnlyWithBoundary"
    actions   = ["iam:CreateRole", "iam:PutRolePolicy", "iam:AttachRolePolicy"]
    resources = ["arn:aws:iam::111122223333:role/app-*"]
    condition {
      test     = "StringEquals"
      variable = "iam:PermissionsBoundary"
      values   = ["arn:aws:iam::111122223333:policy/app-boundary"]
    }
  }

  statement {
    sid       = "PassOnlyAppRoles"
    actions   = ["iam:PassRole"]
    resources = ["arn:aws:iam::111122223333:role/app-*"]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ec2.amazonaws.com", "ecs-tasks.amazonaws.com"]
    }
  }

  statement {
    sid     = "NeverWeakenBoundary"
    effect  = "Deny"
    actions = ["iam:DeleteRolePermissionsBoundary", "iam:CreatePolicyVersion", "iam:SetDefaultPolicyVersion", "iam:DeletePolicy"]
    resources = [
      "arn:aws:iam::111122223333:role/*",
      "arn:aws:iam::111122223333:policy/app-boundary",
    ]
  }
}
```

*Roles must be named app-*, must carry the boundary, can be passed only to EC2 and ECS tasks, and the boundary itself cannot be removed or rewritten.*

In the app module, each role then sets `permissions_boundary = "arn:aws:iam::111122223333:policy/app-boundary"`. If someone forgets it, the apply fails with Access Denied instead of quietly creating a powerful role.

![Layers that decide effective access, from top to bottom: a service control policy with organisation wide limits. A permission boundary, the ceiling for created roles. The identity policy with the actions the role may use, highlighted in yellow. Conditions on region, tags and resource ARNs. Finally effective access, only where all layers allow, shown in black.](../images/terraform-least-privilege/1796031427134-361920025.png)

*An action works only if every layer allows it. Any explicit deny in any layer wins.*

---

## 6. Finding What a Role Really Uses

Nobody writes the perfect policy on day one. Aarav started each role a little wider, then trimmed it with data. IAM records when each service was last used by a role. The output below is from the network apply role after two weeks; your services and dates will differ.

```bash
ROLE_ARN=arn:aws:iam::111122223333:role/tf-apply-network
JOB=$(aws iam generate-service-last-accessed-details --arn "$ROLE_ARN" \
  --query JobId --output text)
sleep 10
aws iam get-service-last-accessed-details --job-id "$JOB" \
  --query 'ServicesLastAccessed[].[ServiceNamespace,LastAuthenticated]' --output text
```

*The report is generated as a job, so the script waits briefly before reading it.*

```plaintext
ec2	2026-11-27T06:12:44+00:00
elasticloadbalancing	None
iam	None
logs	None
s3	2026-11-27T06:12:39+00:00
```

`None` means the role never used that service in the tracking period, so elasticloadbalancing, iam and logs came out of this role. IAM Access Analyzer can also generate a starting policy from the actions a role actually called in CloudTrail, which helps when a role is new.

#### The steps Aarav followed for every stack

1. List the identities that run Terraform and give each job its own role.
2. Replace access keys with OIDC and an assume role trust policy pinned to repo and trigger.
3. Give the plan role read access and the apply role write access for one stack.
4. Add region and tag conditions, and stamp tags with `default_tags`.
5. Require a permission boundary on any role Terraform creates.
6. After two weeks, check last accessed data and remove what was never used.

#### The game day

A month later Aarav replayed the original leak on purpose. Using a real apply session, as if an attacker had stolen it, Aarav tried to start an instance in us-east-1. This is the AWS CLI response:

```plaintext
An error occurred (UnauthorizedOperation) when calling the RunInstances operation: You are not authorized to perform this operation. User: arn:aws:sts::111122223333:assumed-role/tf-apply-network/game-day is not authorized to perform: ec2:RunInstances on resource: arn:aws:ec2:us-east-1:111122223333:instance/* because no identity-based policy allows the ec2:RunInstances action. Encoded authorization failure message: 4Kq0lV...
```

No instances, no bill, and the session would have expired within the hour anyway. The same leak that cost ₹7.4 lakh now cost nothing.

> 💡 **Scope for the job, not the person**
> 
> Least privilege is easier when you stop asking what an engineer is allowed to do and start asking what this pipeline, for this stack, in this account needs. Jobs are small and predictable. People are not.

---

## 7. Common Myths

**✅ Pros**

- Reality: a scoped apply role still creates everything its stack needs; it just cannot reach anything else.
- Reality: access keys are long lived secrets; OIDC sessions expire on their own within an hour.
- Reality: without a permission boundary, the right to create roles is the right to become admin.
- Reality: last accessed data and CloudTrail make trimming a routine task, not guesswork.

**❌ Cons**

- Myth: Terraform needs AdministratorAccess to work properly.
- Myth: keys in GitHub secrets are safe because GitHub masks them.
- Myth: scoping EC2 and S3 is enough, IAM permissions are a detail.
- Myth: you cannot know which permissions a role really needs.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One admin user for every pipeline | One leak exposes every account and region | A role per stack and per job |
| Same role for plan and apply | Unreviewed pull requests can change prod | Read only plan role, approved apply role |
| Trust policy with sub repo:org/* | Any repo in the org can assume the role | Pin the exact repo and environment |
| iam:CreateRole with no boundary | Terraform can create its own admin role | Require iam:PermissionsBoundary |
| Granting broad access to unblock a task | Nobody trims it back | Grant the exact action, review in two weeks |
| Using -lock=false or skipping refresh to avoid Access Denied | Hidden drift and concurrent writes | Add the missing read or lock permission |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you give CI access to AWS for Terraform? | OIDC, assume role, sub pinned to repo and environment, no access keys |
| Why separate plan and apply roles? | Plan runs on unreviewed code, so it must be read only |
| How do you stop privilege escalation? | Permission boundaries, iam:PassRole limits, deny boundary removal |
| How do you find the right permissions? | Start narrow, read errors, last accessed data, Access Analyzer policy generation |
| What limits a stolen session? | Short duration, region condition, tag conditions, SCPs |

#### A weak answer and a strong one

> I give the Terraform user admin access but keep the keys safe in GitHub secrets.

> Each stack has a plan role and an apply role. GitHub Actions assumes them through OIDC, the trust policy pins the repo, and the apply role only trusts the production environment, which needs approval. The apply role is scoped to the stack's actions, ap-south-1 and resources tagged with its stack name. Any role Terraform creates must carry a permission boundary. Every couple of weeks I remove services that last accessed data shows as unused.

The strong answer shows layers, names real controls and explains why each exists. Interviewers usually follow up on privilege escalation, so being ready to explain permission boundaries matters.

---

## 10. Try This Today

In about 40 minutes, on a free GitHub account and an AWS account, set up a keyless pipeline. IAM roles and OIDC providers have no charge.

- **Create the OIDC provider:** in IAM, add the identity provider `token.actions.githubusercontent.com` with audience `sts.amazonaws.com`.
- **Create a plan role:** trust only `repo:YOUR_USER/YOUR_REPO:pull_request` and attach a read only policy for one service.
- **Run plan from a pull request:** use the workflow from section 3 with a tiny config, such as one S3 bucket.
- **Break it on purpose:** change the sub condition to a wrong repo name and read the AssumeRoleWithWebIdentity error.
- **Check usage:** run the last accessed commands from section 6 against your role.

---

## 11. Key Takeaways

- Least privilege limits how far a mistake or a leaked credential can reach.
- Give each job its own role: read only plan, scoped and approved apply, rare break glass.
- Use OIDC with a trust policy pinned to repo and environment instead of stored access keys.
- Scope apply roles by actions, region and tags, and require permission boundaries on roles Terraform creates.
- Trim permissions with last accessed data; the ₹7.4 lakh leak became a harmless Access Denied.
- Next up is **Project Structure**, which shows how to lay out Terraform folders, stacks and environments so roles, state and code stay neatly separated.
