# Managed vs Inline Policies

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-managed-vs-inline-policies

Harsh was a platform engineer at a digital lending company in Gurugram. Over three years the team had built 46 IAM roles, and almost every one had its own inline policy, pasted straight into the role in the console. Nobody planned it that way. Each new service copied the JSON from the last one and changed a few lines.

Two things went wrong in the same month. First, the KYC documents bucket was renamed during a migration, and the new name had to go into 19 separate inline policies. Harsh missed one. The loan disbursal job failed with AccessDenied for 40 minutes on a Monday morning and held up about ₹2.3 crore of disbursals. Then the ISO 27001 auditor asked a simple question: *Which identities can read the KYC bucket?* Answering it took three days of scripts. This lesson is how Harsh fixed both problems by choosing the right kind of policy.

![Map of this topic. A black header node reads Managed vs Inline Policies and points to six parts. Three kinds, AWS managed, customer managed and inline. AWS managed, ready made policies that AWS updates. Customer managed, your own reusable policies. Inline policies, which belong to one identity only. Versions and rollback, up to five versions per policy. And interview questions, what they really ask.](../images/aws-managed-vs-inline-policies/1796033476350-811636204.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Three Kinds of Identity Policies

> 💡 **In one line**
> 
> A managed policy is a standalone policy with its own ARN that you attach to many users, groups and roles, while an inline policy is written inside one identity and lives and dies with it.

The JSON language is exactly the same in all three. What differs is where the policy lives, who can change it and how many identities share it.

|  | AWS managed | Customer managed | Inline |
|---|---|---|---|
| Who writes it | AWS | You | You |
| ARN | arn:aws:iam::aws:policy/... | arn:aws:iam::ACCOUNT:policy/... | None, it has only a name |
| Reusable | Yes, in every account | Yes, across your account | No, one identity only |
| Versions | AWS publishes new versions | Up to 5, you pick the default | No history |
| Can you edit it | No | Yes | Yes |
| When the identity is deleted | Policy stays | Policy stays | Policy is deleted too |
| Size limit | 6,144 characters | 6,144 characters | Role 10,240, group 5,120, user 2,048 in total |

By default you can attach 10 managed policies to one user, group or role, and you can request a higher quota. Inline policies do not count against that number, but they share the total size limit shown above.

---

## 2. AWS Managed Policies

AWS writes these for common jobs and services, such as `AdministratorAccess`, `ReadOnlyAccess`, `AmazonS3ReadOnlyAccess` and job function policies like `arn:aws:iam::aws:policy/job-function/ViewOnlyAccess`. They are quick to attach and AWS keeps them current when services add new actions.

That last point cuts both ways. When AWS adds a new service action to `ReadOnlyAccess`, every identity holding it gets that permission automatically, without a change on your side. AWS managed policies are also broad by design, because they must work for every customer. Use them to get started and for clear job functions, then replace them with tighter customer managed policies as you learn what each identity really uses.

```bash
aws iam attach-role-policy --role-name auditor \
  --policy-arn arn:aws:iam::aws:policy/job-function/ViewOnlyAccess
aws iam list-attached-role-policies --role-name auditor
```

```plaintext
{
    "AttachedPolicies": [
        {
            "PolicyName": "ViewOnlyAccess",
            "PolicyArn": "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
        }
    ]
}
```

To see how often AWS has changed a managed policy, check its default version and the date of the last update:

```bash
aws iam get-policy --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess \
  --query 'Policy.[DefaultVersionId,UpdateDate]' --output text
```

```plaintext
v128	2026-11-12T09:41:27+00:00
```

The exact version and date on your account will differ, because AWS keeps updating this policy. A high version number is a reminder that what the policy grants today is not what it granted when you first attached it.

---

## 3. Customer Managed Policies

This is the kind Harsh moved to. You write the policy once, give it a clear name, and attach it wherever it is needed. One change updates every identity that holds it.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadKycDocuments",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::lendco-kyc-docs-prod/*"
    },
    {
      "Sid": "ListKycDocuments",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::lendco-kyc-docs-prod"
    }
  ]
}
```

*`kyc-docs-read.json`: the single source of truth for reading KYC documents.*

```bash
aws iam create-policy --policy-name KycDocsRead \
  --description "Read KYC documents in production" \
  --policy-document file://kyc-docs-read.json
aws iam attach-role-policy --role-name loan-disbursal \
  --policy-arn arn:aws:iam::123456789012:policy/KycDocsRead
aws iam list-entities-for-policy \
  --policy-arn arn:aws:iam::123456789012:policy/KycDocsRead
```

*`list-entities-for-policy` answers the auditor's question in one call.*

After all roles were moved, the last command printed this; the output is shortened.

```plaintext
{
    "PolicyGroups": [
        {
            "GroupName": "kyc-reviewers",
            "GroupId": "AGPATESTEXAMPLE2KD8R"
        }
    ],
    "PolicyUsers": [],
    "PolicyRoles": [
        {
            "RoleName": "loan-disbursal",
            "RoleId": "AROATESTEXAMPLE5JW1N"
        },
        {
            "RoleName": "kyc-verification",
            "RoleId": "AROATESTEXAMPLE8QP3M"
        }
    ]
}
```

---

## 4. Inline Policies

An inline policy is embedded in one user, group or role. It has a name but no ARN, so nothing else can reference it. First Harsh needed to see how many existed. This script lists every inline policy on every role:

```bash
#!/usr/bin/env bash
set -euo pipefail
for role in $(aws iam list-roles --query 'Roles[].RoleName' --output text); do
  for policy in $(aws iam list-role-policies --role-name "$role" --query 'PolicyNames[]' --output text); do
    printf '%s\t%s\n' "$role" "$policy"
  done
done
```

*`list-role-policies` returns inline policy names only; attached managed policies need `list-attached-role-policies`.*

On Harsh's account the first lines looked like this; 31 inline policies in total.

```plaintext
kyc-verification	kyc-access
loan-disbursal	s3-kyc-and-sqs
loan-disbursal	temp-fix-june
statement-generator	policy1
```

Names like `temp-fix-june` and `policy1` tell you nothing, which is typical of inline sprawl. To read or remove one:

```bash
aws iam get-role-policy --role-name loan-disbursal --policy-name temp-fix-june
aws iam delete-role-policy --role-name loan-disbursal --policy-name temp-fix-june
```

Inline sprawl also hides from reviews. The IAM console shows inline policies only inside each identity, and many tools and people check only attached managed policies. That is exactly how a forgotten `temp-fix-june` with broad S3 access survived for months on the disbursal role.

#### When inline is the right choice

Inline is not wrong. It fits when a permission must belong to exactly one identity and must vanish with it. A common case is a role that exists for one Lambda function or one CloudFormation stack, where you never want anyone to attach that policy somewhere else by mistake.

![Decision tree for choosing a policy type. First question, in yellow: is it a broad job function such as admin, read only or view only? If yes, use an AWS managed policy, attach it and review it. If no, second question: is it a strict one to one relationship that must die with one identity? If yes, use an inline policy embedded in that identity, shown in grey. If no, use a customer managed policy, which you can reuse, version and audit, shown in black as the usual answer.](../images/aws-managed-vs-inline-policies/1796033477612-173287219.png)

*Customer managed is the default answer; the other two are for specific cases.*

---

## 5. Versions and Rollback

Every customer managed policy keeps up to five versions, and exactly one is the default that AWS enforces. This is the feature that would have saved Harsh's Monday morning.

```bash
aws iam create-policy-version \
  --policy-arn arn:aws:iam::123456789012:policy/KycDocsRead \
  --policy-document file://kyc-docs-read.json --set-as-default
aws iam list-policy-versions \
  --policy-arn arn:aws:iam::123456789012:policy/KycDocsRead \
  --query 'Versions[].[VersionId,IsDefaultVersion]' --output text
```

```plaintext
v2	True
v1	False
```

If v2 breaks something, one command switches every attached identity back:

```bash
aws iam set-default-policy-version \
  --policy-arn arn:aws:iam::123456789012:policy/KycDocsRead \
  --version-id v1
```

![Rollback flow in two rows. Top row: version v1 is the default and is attached to 14 identities. Harsh publishes v2 with create-policy-version. A job fails with AccessDenied at 11 PM, shown in grey. Bottom row: roll back with set-default-policy-version v1, in yellow, and all 14 identities are fixed with one call in seconds, shown in black.](../images/aws-managed-vs-inline-policies/1796033478528-555773309.png)

*One rollback fixes every identity that holds the policy.*

> **Note**
> 
> When a policy already has five versions, create-policy-version fails until you delete one with `delete-policy-version`. You cannot delete the default version.

---

## 6. Managing Both in Terraform

Harsh moved the policies into Terraform so changes went through pull requests. The managed policy and its attachment are separate resources; the inline policy is its own resource tied to one role.

```hcl
resource "aws_iam_policy" "kyc_docs_read" {
  name        = "KycDocsRead"
  description = "Read KYC documents in production"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadKycDocuments"
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::lendco-kyc-docs-prod/*"
      },
      {
        Sid      = "ListKycDocuments"
        Effect   = "Allow"
        Action   = "s3:ListBucket"
        Resource = "arn:aws:s3:::lendco-kyc-docs-prod"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "disbursal_kyc" {
  role       = "loan-disbursal"
  policy_arn = aws_iam_policy.kyc_docs_read.arn
}

resource "aws_iam_role_policy" "statement_lambda_logs" {
  name = "write-own-logs"
  role = "statement-generator"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:ap-south-1:123456789012:log-group:/aws/lambda/statement-generator:*"
      }
    ]
  })
}
```

*Every edit to `aws_iam_policy` creates a new policy version in AWS when applied.*

---

## 7. Harsh's Cleanup, Step by Step

1. **Inventory:** run the inline listing script and export each policy with `get-role-policy`.
2. **Group by purpose:** the 31 inline policies collapsed into 6 real needs, such as KYC read, SQS disbursal queue and statement uploads.
3. **Create customer managed policies:** one per need, with clear names, written in Terraform.
4. **Attach before you remove:** attach the new policy, test the service, then run `delete-role-policy` for the old inline one.
5. **Keep inline only where it fits:** three Lambda roles kept small inline policies for their own log groups.
6. **Answer the auditor:** `list-entities-for-policy` on KycDocsRead listed every reader in seconds.

> 💡 **What changed**
> 
> The next bucket rename was a one line change in one policy, reviewed in a pull request and applied in under a minute. When a later version blocked a queue, Harsh rolled back with set-default-policy-version before anyone noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: inline policies are fine for strict one to one cases, such as a single Lambda role.
- Reality: AWS managed policies change when AWS updates them, so review what they grant.
- Reality: the JSON is identical; only where it lives and how it is shared differ.
- Reality: customer managed policies keep five versions, so rollback is one command.

**❌ Cons**

- Myth: inline policies are always bad practice and must be removed.
- Myth: AWS managed policies never change once attached.
- Myth: managed and inline policies use different policy languages.
- Myth: once you update a managed policy, there is no way back.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copy pasting the same inline policy into many roles | One change means editing every copy, and one gets missed | Create one customer managed policy and attach it |
| Giving AdministratorAccess to a service role | The service can do anything if compromised | Write a customer managed policy with exact actions |
| Deleting an inline policy before attaching the replacement | The service fails with AccessDenied in between | Attach the new policy first, test, then delete |
| Checking only list-attached-role-policies | Inline policies are missed in reviews | Also run list-role-policies |
| Hitting five versions in a hurry | create-policy-version fails during a fix | Delete old non default versions regularly |
| Naming policies policy1 or temp-fix | Nobody knows what they are for | Name by purpose, such as KycDocsRead |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you think about access at scale.

| Question | What a strong answer includes |
|---|---|
| Managed vs inline policy? | Standalone ARN and reuse versus embedded in one identity and deleted with it |
| AWS managed vs customer managed? | Who writes and updates it, broad versus tailored, editing rights |
| When would you choose inline? | Strict one to one, must vanish with the identity, cannot be attached elsewhere |
| How do you roll back a bad policy change? | Policy versions, set-default-policy-version, five version limit |
| How do you find who has a policy? | list-entities-for-policy for managed, list-role-policies for inline |

#### A weak answer and a strong one

> Managed policies are made by AWS and inline policies are made by us.

> There are three kinds. AWS managed policies are written and updated by AWS and are broad. Customer managed policies are mine, have an ARN, can be attached to many identities and keep up to five versions, so I can roll back with set-default-policy-version. Inline policies live inside one identity and are deleted with it, which suits strict one to one cases. In my last team I turned 31 copy pasted inline policies into 6 customer managed ones in Terraform.

The strong answer names all three kinds, gives the practical difference of versions and deletion, and ends with a real cleanup the candidate can talk about in detail.

---

## 11. Try This Today

IAM and CloudShell are free, so this exercise costs nothing.

- **Create:** a customer managed policy that allows `s3:ListAllMyBuckets` on `*`, and attach it to a test role.
- **Version it:** create a second version that also allows `s3:GetBucketLocation`, then run `list-policy-versions`.
- **Roll back:** use `set-default-policy-version` to make v1 the default again and check the console.
- **Compare:** add a small inline policy to the same role, delete the role, and notice that the inline policy is gone while the managed one remains.

---

## 12. Key Takeaways

- AWS managed policies are written and updated by AWS; they are quick but broad.
- Customer managed policies have an ARN, attach to many identities and keep up to five versions.
- Inline policies live inside one identity, have no ARN and are deleted with that identity.
- Use customer managed by default, AWS managed for clear job functions and inline only for strict one to one cases.
- list-entities-for-policy and set-default-policy-version make audits and rollbacks fast.
- Next up is **Permission Boundaries**, which shows how to cap the maximum permissions an identity can ever get, even when someone attaches a broad policy.
