# Permission Boundaries

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-permission-boundaries

Samar was the only platform engineer at an edtech company in Pune with 45 developers and three AWS accounts. Every new Lambda function needed an IAM role, and every IAM role needed a ticket to Samar. Around 70 such tickets came in each month, and developers waited one to two days for each. The engineering manager got tired of the queue and gave the whole developer group `IAMFullAccess` so they could serve themselves.

It worked for three weeks. Then a developer, in a hurry to test a CI job, created an IAM user called `temp-ci` with `AdministratorAccess` and pasted its access key into a repository that turned out to be public. Within six hours someone had launched 60 GPU instances in `us-east-1`, and the bill crossed ₹5.6 lakh before the alerts woke anyone up. Samar was asked to fix it without bringing the ticket queue back. The answer was a feature most teams ignore: **permission boundaries**.

![Map of this topic. A black header node reads Permission Boundaries and points to six parts. The ceiling idea, the most a role can do. Safe delegation, self service roles. How AWS evaluates, policy and boundary together. Terraform and CLI, attach and check. Writing a boundary, Samar's DevBoundary. And interview questions, what they really ask.](../images/aws-permission-boundaries/1796032617311-857016003.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Permission Boundary Is

> 💡 **In one line**
> 
> A permission boundary is a managed IAM policy that you set on an IAM user or role to define the maximum permissions that its identity based policies can ever grant, so the user or role can do only what both its own policies and the boundary allow.

Think of the identity policy as the list of things a role is allowed to do, and the boundary as a ceiling above that list. If the identity policy says `s3:*` and the boundary says only `s3:GetObject`, the role can only read objects. If the boundary allows `dynamodb:*` but the identity policy allows nothing for DynamoDB, the role still cannot touch DynamoDB. **A boundary never grants anything on its own.**

- **Where it attaches:** IAM users and IAM roles only. You cannot set a boundary on an IAM group.
- **What it can be:** an AWS managed policy or a customer managed policy. Inline policies cannot be boundaries.
- **How many:** one boundary per user or role at a time.
- **Who it protects against:** anyone who can attach policies to that user or role, including the person who created it.

---

## 2. How AWS Evaluates a Boundary

When a role with a boundary makes a request, AWS walks through its policy evaluation logic. An explicit `Deny` anywhere wins straight away. After that, the identity based policies must allow the action, and the boundary must also allow it. The result is the **intersection** of the two.

![Evaluation flow from top to bottom. An API request where a role calls dynamodb PutItem. First check: is there any explicit Deny in any policy, the boundary or an SCP. Next: does the identity policy attached to the role allow it. Next, highlighted in yellow: does the boundary, DevBoundary, also say yes. At the bottom in black: the request is allowed only where both overlap.](../images/aws-permission-boundaries/1796032618127-39993001.png)

*Both the identity policy and the boundary must say yes. Either one alone is not enough.*

| Identity policy allows | Boundary allows | Result |
|---|---|---|
| s3:GetObject, s3:PutObject | s3:* | GetObject and PutObject work |
| AdministratorAccess (*:*) | s3:*, dynamodb:*, lambda:* | Only S3, DynamoDB and Lambda work |
| ec2:RunInstances | s3:*, dynamodb:* | Nothing works, EC2 is outside the ceiling |
| Nothing for SQS | sqs:* | SQS is denied, a boundary never grants |
| iam:CreateUser | Explicit Deny on iam:* | Denied, explicit Deny always wins |

Two more layers can sit on top. Service control policies in AWS Organizations cap whole accounts, and session policies cap a single assumed role session. A request has to survive every layer that applies. Resource based policies have their own special rules, which the next topic covers.

---

## 3. Writing and Attaching a Boundary

Samar wanted developer created roles to work with the services the team actually used for Lambda based apps, only in the Mumbai region, and never to touch IAM, Organizations or billing. This is the boundary policy Samar wrote.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AppServicesInMumbaiOnly",
      "Effect": "Allow",
      "Action": [
        "s3:*",
        "dynamodb:*",
        "lambda:*",
        "sqs:*",
        "logs:*",
        "cloudwatch:*",
        "xray:*"
      ],
      "Resource": "*",
      "Condition": {
        "StringEquals": { "aws:RequestedRegion": "ap-south-1" }
      }
    },
    {
      "Sid": "NeverTouchIdentityOrBilling",
      "Effect": "Deny",
      "Action": ["iam:*", "organizations:*", "account:*", "billing:*"],
      "Resource": "*"
    }
  ]
}
```

*dev-boundary.json. The Allow sets the ceiling. The Deny is a hard wall that no identity policy can get around.*

A boundary is just a normal customer managed policy. You create it once, then point roles at it. The commands below use the AWS CLI v2; the account ID is an example.

```bash
aws iam create-policy \
  --policy-name DevBoundary \
  --policy-document file://dev-boundary.json

aws iam create-role \
  --role-name report-lambda \
  --path /app/ \
  --assume-role-policy-document file://lambda-trust.json \
  --permissions-boundary arn:aws:iam::111122223333:policy/DevBoundary

aws iam get-role --role-name report-lambda --query 'Role.PermissionsBoundary'
```

*Create the boundary policy, create a role with the boundary set from day one, then confirm it is there.*

```plaintext
{
    "PermissionsBoundaryType": "Policy",
    "PermissionsBoundaryArn": "arn:aws:iam::111122223333:policy/DevBoundary"
}
```

For an existing role or user, use `aws iam put-role-permissions-boundary` or `aws iam put-user-permissions-boundary` with `--permissions-boundary`. To see every role that uses the boundary, filter the policy's entities by usage.

```bash
aws iam list-entities-for-policy \
  --policy-arn arn:aws:iam::111122223333:policy/DevBoundary \
  --policy-usage-filter PermissionsBoundary
```

```plaintext
{
    "PolicyGroups": [],
    "PolicyUsers": [],
    "PolicyRoles": [
        {
            "RoleName": "report-lambda",
            "RoleId": "AROARZ5EXAMPLE7QK2MD"
        }
    ]
}
```

#### What a blocked call looks like

Samar attached `AdministratorAccess` to a test copy of the role on purpose, assumed it, and tried two things. In late 2026 the error messages say clearly that a boundary caused the denial; your ARNs will differ.

```plaintext
$ aws iam create-user --user-name backdoor
An error occurred (AccessDenied) when calling the CreateUser operation: User: arn:aws:sts::111122223333:assumed-role/report-lambda-test/samar is not authorized to perform: iam:CreateUser on resource: arn:aws:iam::111122223333:user/backdoor with an explicit deny in a permissions boundary

$ aws dynamodb list-tables --region us-east-1
An error occurred (AccessDeniedException) when calling the ListTables operation: User: arn:aws:sts::111122223333:assumed-role/report-lambda-test/samar is not authorized to perform: dynamodb:ListTables on resource: arn:aws:dynamodb:us-east-1:111122223333:table/* because no permissions boundary allows the dynamodb:ListTables action
```

Notice the two wordings. *With an explicit deny in a permissions boundary* means a Deny statement matched. *Because no permissions boundary allows* means the action simply sits outside the ceiling. Reading that last phrase saves a lot of time on call.

---

## 4. The Real Use Case: Safe Delegation

A boundary on one role is nice. The real power comes when you let developers create roles, but only if they attach the boundary. IAM supports a condition key for exactly this: `iam:PermissionsBoundary`.

![Delegation flow in two rows. Top row: a developer who has the delegation policy calls iam CreateRole, highlighted in yellow because the call must pass DevBoundary, which produces a new role under the path slash app slash. Bottom row: the developer can attach any policy to that role, even AdministratorAccess, and the effective access, shown in black, is still capped by DevBoundary.](../images/aws-permission-boundaries/1796032618828-646826917.png)

*Developers move fast, and the boundary quietly limits everything they create.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ManageAppRolesOnlyWithBoundary",
      "Effect": "Allow",
      "Action": [
        "iam:CreateRole",
        "iam:AttachRolePolicy",
        "iam:DetachRolePolicy",
        "iam:PutRolePolicy",
        "iam:DeleteRolePolicy",
        "iam:PutRolePermissionsBoundary"
      ],
      "Resource": "arn:aws:iam::111122223333:role/app/*",
      "Condition": {
        "StringEquals": {
          "iam:PermissionsBoundary": "arn:aws:iam::111122223333:policy/DevBoundary"
        }
      }
    },
    {
      "Sid": "PassAndReadAppRoles",
      "Effect": "Allow",
      "Action": ["iam:PassRole", "iam:GetRole", "iam:DeleteRole", "iam:TagRole"],
      "Resource": "arn:aws:iam::111122223333:role/app/*"
    },
    {
      "Sid": "NeverRemoveTheBoundary",
      "Effect": "Deny",
      "Action": "iam:DeleteRolePermissionsBoundary",
      "Resource": "*"
    },
    {
      "Sid": "NeverEditTheBoundaryPolicy",
      "Effect": "Deny",
      "Action": [
        "iam:CreatePolicyVersion",
        "iam:DeletePolicy",
        "iam:DeletePolicyVersion",
        "iam:SetDefaultPolicyVersion"
      ],
      "Resource": "arn:aws:iam::111122223333:policy/DevBoundary"
    }
  ]
}
```

*developer-delegation.json, attached to the developers' group or SSO permission set.*

- **Statement 1:** developers can create and change roles under `/app/`, but the call fails unless DevBoundary is the boundary on that role.
- **Statement 2:** they can pass those roles to Lambda and read or delete them. PassRole is limited to `/app/`, so they cannot hand an admin role to a function.
- **Statements 3 and 4:** close the escape hatches. Without them, a developer could remove the boundary or rewrite DevBoundary itself to allow everything.

> **Note**
> 
> Notice what is missing: `iam:CreateUser` and `iam:CreateAccessKey`. Developers create roles, never long lived users with keys. That alone would have stopped the temp-ci incident.

---

## 5. Boundaries in Terraform

Most teams create roles through Terraform rather than the CLI. The `aws_iam_role` resource takes a `permissions_boundary` argument. This file passes `terraform validate` with the AWS provider 6.x.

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

resource "aws_iam_policy" "dev_boundary" {
  name   = "DevBoundary"
  policy = file("${path.module}/dev-boundary.json")
}

data "aws_iam_policy_document" "lambda_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "report_lambda" {
  name                 = "report-lambda"
  path                 = "/app/"
  assume_role_policy   = data.aws_iam_policy_document.lambda_trust.json
  permissions_boundary = aws_iam_policy.dev_boundary.arn
}

resource "aws_iam_role_policy_attachment" "report_lambda_logs" {
  role       = aws_iam_role.report_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
```

*main.tf. If the developers' CI role has the delegation policy, a plan that forgets permissions_boundary fails at apply time with AccessDenied.*

That failure is a feature. The guardrail lives in IAM, not in a code review checklist, so it holds even when someone skips the review.

---

## 6. Boundaries Compared With Other Guardrails

|  | Identity policy | Permission boundary | Service control policy |
|---|---|---|---|
| Attached to | User, group or role | One user or role | Organization root, OU or account |
| Grants access? | Yes | No, only limits | No, only limits |
| Typical owner | Team that owns the workload | Platform or security team | Cloud governance team |
| Affects the root user? | No | No | Yes, in member accounts |
| Best for | Day to day permissions | Delegating role creation safely | Account wide rules like allowed regions |

Samar used both in the end. An SCP on the developer account blocks every region except `ap-south-1`, which would have stopped the GPU instances in `us-east-1` for every principal. The boundary handles the finer job of capping what developer made roles can do inside that account.

---

## 7. Samar's Rollout, Step by Step

1. **List the real needs:** CloudTrail showed developer roles used only S3, DynamoDB, Lambda, SQS, CloudWatch Logs and X-Ray in the last 90 days.
2. **Write DevBoundary** with those services, the Mumbai region condition and the hard Deny on IAM and billing.
3. **Replace IAMFullAccess** on the developer permission set with the delegation policy.
4. **Backfill old roles:** run `aws iam put-role-permissions-boundary` on the 41 roles developers had already created, after testing each app in staging.
5. **Delete temp-ci** and every other developer made IAM user, then rotate anything that used their keys.
6. **Add the region SCP** and a billing alarm at ₹20,000 a day on the developer account.

> 💡 **What changed**
> 
> Developers still create roles in two minutes without a ticket. The difference is that every role they create carries a ceiling Samar controls, so a careless AdministratorAccess attachment now means "admin of six services in Mumbai" instead of "admin of the whole account".

A month later the ticket count had dropped from 70 to four, and those four were real platform requests. When a security test reused a deliberately leaked key from a developer role, the attempt to launch instances failed with *no permissions boundary allows the ec2:RunInstances action*.

---

## 8. Common Myths

**✅ Pros**

- Reality: a boundary only limits. The role still needs identity policies that grant access.
- Reality: boundaries work on users and roles only, never on groups.
- Reality: without Deny statements on removing or editing the boundary, a developer can simply escape it.
- Reality: boundaries and SCPs solve different problems and are often used together.

**❌ Cons**

- Myth: attaching a boundary with s3:* gives the role S3 access.
- Myth: you can set a boundary once on the developers group and be done.
- Myth: once a boundary is set, the role is safe forever.
- Myth: if you have SCPs, you never need permission boundaries.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Expecting the boundary to grant access | The app gets AccessDenied and people blame IAM | Attach an identity policy too; the boundary is only the ceiling |
| Allowing iam:CreateRole without the condition | Developers create roles with no boundary at all | Require iam:PermissionsBoundary in the Allow statement |
| Forgetting to deny edits to the boundary policy | Someone adds a new version that allows everything | Deny CreatePolicyVersion and SetDefaultPolicyVersion on it |
| Leaving iam:PassRole on all roles | A developer passes an admin role to Lambda | Scope PassRole to the /app/ path |
| Backfilling boundaries without testing | A working app suddenly loses access in production | Check CloudTrail usage, test in staging, then apply |

---

## 10. Interview Questions on This Topic

Boundaries come up in AWS security and platform engineering interviews, usually right after IAM policies.

| Question | What a strong answer includes |
|---|---|
| What is a permission boundary? | Managed policy on a user or role that sets maximum permissions, never grants |
| How are effective permissions calculated? | Explicit Deny first, then intersection of identity policy and boundary |
| Boundary vs SCP? | Boundary per user or role, SCP per account or OU; both only limit |
| How do you let developers create roles safely? | iam:PermissionsBoundary condition, scoped PassRole, deny boundary removal and edits |
| A role with AdministratorAccess gets AccessDenied. Why? | A boundary, SCP or session policy is capping it; read the error message wording |

#### A weak answer and a strong one

> A permission boundary is a policy that gives a user permissions within a limit.

> A permission boundary is a managed policy set on an IAM user or role that caps what its identity policies can grant. It never grants access by itself, and the effective permissions are the overlap of the two, after any explicit Deny. I used one to let 45 developers create Lambda roles on their own: the delegation policy required the iam:PermissionsBoundary condition, PassRole was limited to an /app/ path, and we denied removing or editing the boundary.

The strong answer fixes the most common misunderstanding in the first two sentences, then shows a real delegation design with the escape hatches closed.

---

## 11. Try This Today

This costs nothing, because IAM is free. Use a personal or sandbox AWS account, not production, and allow about 30 minutes.

- **Create the ceiling:** make a customer managed policy that allows only `s3:ListAllMyBuckets` and `s3:GetObject`.
- **Create a role:** trusted by your own account, with the boundary set, then attach `AdministratorAccess` to it.
- **Test it:** assume the role in CloudShell, run `aws s3 ls` (works) and `aws ec2 describe-instances` (fails), and read the error wording.
- **Clean up:** detach the policies and delete the role and the boundary policy.

---

## 12. Key Takeaways

- A permission boundary is a managed policy on an IAM user or role that sets the maximum permissions; it never grants anything.
- Effective permissions are the overlap of identity policies and the boundary, and an explicit Deny anywhere wins.
- The main use case is delegation: require iam:PermissionsBoundary on role creation and changes.
- Always deny removing the boundary and editing the boundary policy, and scope iam:PassRole.
- Boundaries cap single principals; SCPs cap whole accounts. Mature setups use both.
- Next up is **Resource-Based Policies**, which shows how S3 buckets, SQS queues and Lambda functions carry their own policies that say who can reach them.
