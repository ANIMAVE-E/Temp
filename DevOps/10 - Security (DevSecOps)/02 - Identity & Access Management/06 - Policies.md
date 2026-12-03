# Policies

*Security (DevSecOps) › Identity & Access Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-policies

Om worked as a cloud engineer at a lending startup in Mumbai that issued about 9,000 small business loans a month. Every signed loan agreement was stored as a PDF in an S3 bucket called `loan-agreements-prod`. A nightly Lambda function built reports from those files and cleaned up its own old report files in another bucket.

The Lambda's policy had been written in a hurry two years earlier: `"Action": "s3:*"` on `"Resource": "*"`. One Tuesday a developer changed an environment variable and pointed the cleanup step at the wrong bucket. At 1:30 AM the function started deleting agreements, and by the time the alarms fired it had deleted 2.3 lakh PDFs. Versioning was on, so nothing was lost forever, but restoring the files took nine hours and the compliance team spent a week explaining it to auditors. The bug was in the code. The damage came from the **policy**, which allowed a reporting job to delete legal documents.

![Map of this topic. A black header node labelled Policies points to six parts. Policy anatomy, Effect, Action and Resource. Conditions, MFA, region, HTTPS and tags. Policy types, identity, resource and SCP. Testing policies, Access Analyzer in CI. How AWS decides, deny, guardrails and allow. And interview questions, what they really ask.](../images/security-devsecops-policies/1796024404504-319593616.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Policy Actually Is

> 💡 **In one line**
> 
> A policy is a JSON document that lists which actions are allowed or denied on which resources, under which conditions, and AWS checks it on every single API request.

Groups and roles from the last two topics are only containers. They hold nothing until a policy is attached. The policy is where the real decision lives: can this identity call `s3:DeleteObject` on this bucket, from this network, without MFA?

Because policies are plain JSON, they can live in Git, be reviewed in pull requests, be tested in CI and be compared over time. Treating them as code is the single biggest step towards access you can trust.

> A policy is a promise about the worst thing an identity can do. Write it like you expect that day to come.

---

## 2. Anatomy of a Policy Document

Here is the policy Om wrote to replace the old one. It does exactly three jobs and nothing else.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadAgreements",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::loan-agreements-prod/*"
    },
    {
      "Sid": "ListCurrentYear",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::loan-agreements-prod",
      "Condition": {
        "StringLike": { "s3:prefix": ["2026/*"] }
      }
    },
    {
      "Sid": "WriteDailyReports",
      "Effect": "Allow",
      "Action": ["s3:PutObject", "s3:DeleteObject"],
      "Resource": "arn:aws:s3:::lending-reports-prod/daily/*"
    }
  ]
}
```

*reporting-lambda.json: read agreements, list only this year's prefix, and write or delete only its own report files.*

| Element | What it does | Example from the policy |
|---|---|---|
| Version | Policy language version; always use 2012-10-17 so policy variables work | "2012-10-17" |
| Statement | A list of rules, each judged on its own | Three statements above |
| Sid | Optional label that makes reviews and logs easier | ReadAgreements |
| Effect | Allow or Deny | Allow |
| Action | API operations, written service:Operation | s3:GetObject |
| Resource | ARNs the actions apply to | arn:aws:s3:::loan-agreements-prod/* |
| Condition | Extra checks that must be true | s3:prefix must start with 2026/ |
| Principal | Who the rule applies to, only in resource based policies | Not used in identity policies |

Notice that `s3:ListBucket` uses the bucket ARN, while object actions use `bucket/*`. Getting this wrong is one of the most common reasons a correct looking S3 policy still returns AccessDenied.

---

## 3. The Types of Policies

AWS has several kinds of policy, and a request can be affected by more than one at a time.

| Policy type | Attached to | What it does |
|---|---|---|
| Identity based, AWS managed | Users, groups, roles | Ready made by AWS, such as ReadOnlyAccess; broad by design |
| Identity based, customer managed | Users, groups, roles | Your own reusable policy with up to 5 saved versions |
| Inline | One user, group or role | Lives inside that identity and is deleted with it |
| Resource based | S3 buckets, KMS keys, SQS queues and more | Grants or denies access to a resource, names a Principal |
| Permissions boundary | A user or role | Sets the maximum an identity policy can ever grant |
| Service control policy (SCP) | AWS Organizations accounts or OUs | Caps what principals in member accounts can do |
| Resource control policy (RCP) | AWS Organizations accounts or OUs | Caps access to resources in member accounts, for supported services |
| Session policy | A single role session | Narrows a session further when the role is assumed |

Boundaries, SCPs, RCPs and session policies never grant anything on their own. They only set limits. Size limits matter too: a managed policy can hold 6,144 characters, and inline policies on a role can total 10,240.

> **Note**
> 
> Other clouds use the word differently. An Azure role definition is a JSON list of Actions and NotActions, while Azure Policy checks how resources are configured, such as allowed regions. In Google Cloud, an IAM allow policy is a list of bindings from roles to members.

---

## 4. How AWS Decides: Allow or Deny

Every request starts as denied. AWS then walks through a fixed order of checks.

![Policy evaluation flow from top to bottom. A request arrives with a principal, action and resource. The first yellow check asks whether there is an explicit deny in any applicable policy; if yes the request goes to the grey Denied box. If no, the next check asks whether the guardrails allow it, meaning SCPs, RCPs, permissions boundaries and session policies; if no it is denied. If yes, the second yellow check asks whether any identity or resource policy has a matching allow; if no it is an implicit deny, and if yes the request reaches the black Allowed box.](../images/security-devsecops-policies/1796024405170-372743107.png)

*An explicit deny always wins, and with no matching allow the answer is still no.*

- **Default deny:** if nothing allows an action, it is denied. This is called an implicit deny.
- **Explicit deny wins:** a Deny statement anywhere beats every Allow, whatever the policy type.
- **Guardrails must also allow:** an SCP that does not allow an action blocks it, even for an administrator in that account.
- **Cross account access:** needs an allow on both sides: the caller's identity policy and the resource policy in the other account.

---

## 5. Conditions That Do Real Work

Conditions turn a broad rule into a safe one. These are the condition keys working engineers reach for most often.

| Condition key | Typical use |
|---|---|
| aws:MultiFactorAuthPresent | Require MFA for sensitive actions by people |
| aws:RequestedRegion | Block every region the company does not use |
| aws:SecureTransport | Deny plain HTTP requests to a bucket |
| aws:PrincipalArn | Allow or deny one exact role, even across accounts |
| aws:PrincipalOrgID | Allow only principals from your own AWS Organization |
| aws:PrincipalTag/team | Match access to a tag on the user or role |
| s3:prefix | Limit listing to certain folders in a bucket |

Om added a bucket policy on the agreements bucket. Even if some future identity policy is too broad, only the retention role can delete agreements, and nobody can use plain HTTP.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyDeleteExceptRetention",
      "Effect": "Deny",
      "Principal": "*",
      "Action": ["s3:DeleteObject", "s3:DeleteObjectVersion"],
      "Resource": "arn:aws:s3:::loan-agreements-prod/*",
      "Condition": {
        "ArnNotEquals": { "aws:PrincipalArn": "arn:aws:iam::123456789012:role/retention-manager" }
      }
    },
    {
      "Sid": "DenyPlainHttp",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": ["arn:aws:s3:::loan-agreements-prod", "arn:aws:s3:::loan-agreements-prod/*"],
      "Condition": {
        "Bool": { "aws:SecureTransport": "false" }
      }
    }
  ]
}
```

*A resource based policy with two explicit denies. Because explicit deny always wins, no identity policy can override them.*

---

## 6. Policies as Code With Terraform

Om moved every customer managed policy into Terraform. The `aws_iam_policy_document` data source builds the JSON, which avoids hand written quoting mistakes.

```hcl
data "aws_iam_policy_document" "reporting" {
  statement {
    sid       = "ReadAgreements"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::loan-agreements-prod/*"]
  }

  statement {
    sid       = "WriteDailyReports"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::lending-reports-prod/daily/*"]
  }
}

resource "aws_iam_policy" "reporting" {
  name   = "reporting-lambda"
  policy = data.aws_iam_policy_document.reporting.json
}

resource "aws_iam_role_policy_attachment" "reporting" {
  role       = "reporting-lambda"
  policy_arn = aws_iam_policy.reporting.arn
}
```

*Statements default to Allow, so the effect line is only needed for Deny statements.*

Once policies are code, a changed line in a pull request is the moment to catch a mistake, long before it can delete anything.

---

## 7. Testing Policies Before They Go Live

IAM Access Analyzer can check a policy without applying it. The outputs below are from a test account; your results depend on your policies.

#### Lint a policy

```bash
aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY \
  --policy-document file://old-reporting.json \
  --query 'findings[].[findingType,issueCode]' --output text
```

*Om ran it on the old policy, which also had iam:PassRole on every resource.*

```plaintext
SECURITY_WARNING	PASS_ROLE_WITH_STAR_IN_RESOURCE
```

#### Ask whether an action is allowed

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/reporting-lambda \
  --action-names s3:GetObject s3:DeleteObject \
  --resource-arns arn:aws:s3:::loan-agreements-prod/2026/11/LN-48213.pdf \
  --query 'EvaluationResults[].[EvalActionName,EvalDecision]' --output text
```

*The policy simulator evaluates the role's identity policies against a sample request.*

```plaintext
s3:GetObject	allowed
s3:DeleteObject	implicitDeny
```

#### Block risky changes in CI

```bash
#!/usr/bin/env bash
set -euo pipefail

status=0
for f in policies/*.json; do
  count=$(aws accessanalyzer validate-policy --policy-type IDENTITY_POLICY \
    --policy-document "file://$f" \
    --query "length(findings[?findingType=='ERROR' || findingType=='SECURITY_WARNING'])" \
    --output text)
  echo "$f: $count blocking findings"
  if [ "$count" -gt 0 ]; then
    status=1
  fi
done
exit "$status"
```

*check-policies.sh fails the pipeline if any policy has an error or a security warning.*

Access Analyzer also has `check-no-new-access`, which compares a changed policy with the current one, and `check-access-not-granted`, which fails if a policy grants actions you list, such as `s3:DeleteObject`.

![Policy pipeline in two rows. Top row from left to right: a pull request with policy changes, then validate-policy checks for errors and warnings, highlighted in yellow, then custom checks confirm no new access, also yellow. Bottom row: a human review where a second engineer approves, then terraform apply, shown in black, makes the policy live.](../images/security-devsecops-policies/1796024405983-964868304.png)

*Machines catch the obvious mistakes, people review intent, and only then does the policy go live.*

> 💡 **What changed**
> 
> Two months later another config mistake pointed the same Lambda at the agreements bucket again. This time the logs showed a few AccessDenied errors for s3:DeleteObject, an alarm fired, and the developer fixed the variable the next morning. Not one agreement was touched.

---

## 8. Common Myths

**✅ Pros**

- Reality: AWS managed policies are broad on purpose; use them to start, then replace them with your own.
- Reality: an explicit deny beats any allow, including AdministratorAccess.
- Reality: SCPs and boundaries only limit access; something else must still allow the action.
- Reality: a wildcard on actions or resources is where most real damage starts.

**❌ Cons**

- Myth: AWS managed policies are least privilege because AWS wrote them.
- Myth: an admin can always do everything in their account.
- Myth: attaching an SCP that lists s3:* gives everyone S3 access.
- Myth: s3:* on * is fine for internal jobs that nobody outside can reach.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using "Action": "*" or service:* to fix AccessDenied | The identity gets far more power than the job needs | Read the denied action in CloudTrail and allow only that |
| Bucket ARN and object ARN mixed up | ListBucket or GetObject keeps failing | Bucket actions on the bucket ARN, object actions on bucket/* |
| Inline policies everywhere | Audits miss them and nothing is reused | Prefer customer managed policies in code |
| iam:PassRole on every resource | A user can hand an admin role to a new service | List the exact role ARNs that may be passed |
| Testing policies only in production | Mistakes are found by an incident | Validate and simulate in CI before applying |

---

## 10. Interview Questions on This Topic

Policy questions test whether you understand evaluation, not just JSON syntax.

| Question | What a strong answer includes |
|---|---|
| What are the parts of a policy? | Version, Statement, Effect, Action, Resource, Condition, and Principal for resource policies |
| Identity vs resource based policy? | Attached to who acts versus to what is accessed; resource policies name a Principal |
| How does AWS evaluate a request? | Default deny, explicit deny wins, guardrails must allow, then a matching allow is needed |
| SCP vs permissions boundary? | SCP limits accounts in an organization; a boundary limits one user or role; neither grants |
| How do you get to least privilege? | Start narrow, use CloudTrail and last accessed data, validate and simulate in CI |

#### A weak answer and a strong one

> A policy is JSON that gives permissions. If something is denied, I add the permission it needs.

> A policy is a JSON document of statements with Effect, Action, Resource and optional Conditions. AWS starts from deny, an explicit deny anywhere wins, SCPs and boundaries must allow, and then some identity or resource policy must allow. I write narrow customer managed policies in Terraform and run Access Analyzer in CI. After a reporting job with s3:* deleted files once, we added a bucket deny so only the retention role can delete agreements.

The strong answer explains evaluation order, shows how policies are managed as code and ties it to a real lesson learned.

---

## 11. Try This Today

This exercise uses only IAM and a small S3 bucket, both within the AWS free tier.

1. Create a bucket and upload two small files, one under `2026/` and one under `2025/`.
2. Write a customer managed policy that allows `s3:GetObject` on the bucket's objects and `s3:ListBucket` only for the `2026/` prefix.
3. Attach it to a test role and use `aws iam simulate-principal-policy` to check GetObject and DeleteObject.
4. Run `aws accessanalyzer validate-policy` on your policy, then add `"Action": "*"` and run it again to see what changes.
5. Delete the role, the policy and the bucket when you are done.

---

## 12. Key Takeaways

- A policy is JSON with Effect, Action, Resource and optional Condition, checked on every request.
- Requests start denied, an explicit deny always wins, and guardrails like SCPs never grant access.
- Prefer narrow customer managed policies over broad AWS managed and scattered inline ones.
- Conditions such as MFA, region, HTTPS and principal ARN turn broad rules into safe ones.
- Keep policies in code and test them with Access Analyzer and the policy simulator before they go live.
- Next up is **RBAC**, which brings groups, roles and policies together into one access model you can explain and audit.
