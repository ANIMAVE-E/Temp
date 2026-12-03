# IAM Policies

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-policies

Esha was the only cloud engineer at a diagnostics lab chain in Ahmedabad with 60 collection centres and about 2.1 lakh test reports a month. The PDFs lived in an S3 bucket called `labreports-prod`. When developers kept hitting AccessDenied errors, the quick fix had been a policy with `"Action": "s3:*"` and `"Resource": "*"` on the developers group.

One Tuesday evening, a developer cleaning up a test bucket pasted the wrong bucket name into `aws s3 rm --recursive`. About 180 GB of patient reports disappeared from the live listing. Versioning saved the data, but restoring the objects took six hours, and around 2,300 patients could not download their reports. The next morning Esha tried to write a tight policy and spent two days fighting new AccessDenied errors caused by one wrong ARN. This lesson is what Esha learnt about writing IAM policies that are tight and still work.

![Map of this topic. A black header node reads IAM Policies and points to six parts. What a policy is, JSON rules for AWS. Statement anatomy, effect, action and resource. Policy types, identity based and resource based. Evaluation logic, where an explicit deny wins. Conditions such as MFA, Region and tags. And interview questions, what they really ask.](../images/aws-iam-policies/1796033144563-77519414.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an IAM Policy Is

> 💡 **In one line**
> 
> An IAM policy is a JSON document that lists which actions are allowed or denied on which AWS resources, under which conditions, and AWS checks the relevant policies on every single API request.

Users, groups and roles are only identities. They can do nothing until a policy is attached. Every click in the console and every `aws` command becomes an API request like `s3:GetObject` or `ec2:StopInstances`, and IAM decides allow or deny by reading the policies that apply to that request.

This is why policies matter more than any other part of IAM. A wrong user or role is easy to spot. A wrong policy quietly grants far more than you meant, as Esha found out, or blocks a deployment at the worst moment.

---

## 2. Anatomy of a Policy Statement

Here is the policy Esha wrote for the developers group. It lets them read reports and list 2026 folders, and it blocks deletes on the production bucket even if some other policy allows them.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadLabReports",
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::labreports-prod/*"
    },
    {
      "Sid": "ListOnly2026Folders",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::labreports-prod",
      "Condition": {
        "StringLike": { "s3:prefix": ["2026/*"] }
      }
    },
    {
      "Sid": "NeverDeleteProdReports",
      "Effect": "Deny",
      "Action": ["s3:DeleteObject", "s3:DeleteObjectVersion", "s3:DeleteBucket"],
      "Resource": [
        "arn:aws:s3:::labreports-prod",
        "arn:aws:s3:::labreports-prod/*"
      ]
    }
  ]
}
```

*`labreports-dev-access.json`: two allows and one guardrail deny.*

| Element | What it means | Example from the policy |
|---|---|---|
| Version | Policy language version; always use 2012-10-17 | 2012-10-17 |
| Statement | A list of rules, each checked on its own | Three statements |
| Sid | Optional label to find a statement quickly | ReadLabReports |
| Effect | Allow or Deny | Deny on deletes |
| Action | API calls, written as service:Operation | s3:GetObject |
| Resource | ARNs the statement covers, wildcards allowed | arn:aws:s3:::labreports-prod/* |
| Condition | Extra checks on the request context | s3:prefix must match 2026/* |
| Principal | Who the rule is for; only in resource based policies | A role ARN in a bucket policy |

Notice the two ARNs. `s3:ListBucket` acts on the bucket, so it needs `arn:aws:s3:::labreports-prod`. `s3:GetObject` acts on objects, so it needs `labreports-prod/*`. Mixing these up was the single mistake behind Esha's two days of AccessDenied errors.

---

## 3. The Kinds of Policies

JSON looks the same everywhere, but where a policy is attached changes what it does.

| Policy type | Attached to | What it does |
|---|---|---|
| Identity based | Users, groups, roles | Grants permissions to that identity; can be AWS managed, customer managed or inline |
| Resource based | S3 buckets, SQS queues, KMS keys, Lambda functions | Says which principals may use this resource; has a Principal element |
| Permissions boundary | A user or role | Sets the maximum an identity policy can grant; never grants by itself |
| Service control policy | AWS Organizations accounts or OUs | Caps what principals in member accounts can do |
| Resource control policy | AWS Organizations accounts or OUs | Caps what can be done to resources in member accounts |
| Session policy | Passed when assuming a role | Narrows that one session further |

A bucket policy is the most common resource based policy. This one lets the report job's role read reports and refuses any request that is not over HTTPS:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowReportRunnerRead",
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::123456789012:role/report-runner-role" },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::labreports-prod/*"
    },
    {
      "Sid": "DenyPlainHttp",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::labreports-prod",
        "arn:aws:s3:::labreports-prod/*"
      ],
      "Condition": { "Bool": { "aws:SecureTransport": "false" } }
    }
  ]
}
```

*A bucket policy names a `Principal`, which identity policies never do.*

---

## 4. How AWS Evaluates a Request

Every request starts as denied. AWS then collects every policy that applies and follows a fixed order.

![Policy evaluation as a decision flow from top to bottom. A request arrives with a principal, an action and a resource. First check, explicit deny anywhere in any policy that applies. If yes, the request is denied because an explicit deny always wins. If no, second check, does an identity or resource policy allow it. If no, it is denied by the implicit default deny, shown in grey. If yes, it is allowed, as long as every guardrail such as an SCP, a permissions boundary or a session policy allows it too.](../images/aws-iam-policies/1796033145361-973165778.png)

*Deny beats allow, and silence means deny.*

- **Default deny:** if nothing allows an action, it is denied. You never need to write a deny for things you simply did not grant.
- **Explicit deny wins:** one Deny statement anywhere overrides any number of Allows. That is why Esha's delete guardrail works even if someone later attaches `AmazonS3FullAccess`.
- **Guardrails must also allow:** SCPs, RCPs, permissions boundaries and session policies do not grant anything, but if they do not allow an action, the request fails.
- **Cross account needs both sides:** a request from another account needs an allow in the caller's identity policy and in the resource policy.

AWS now names the policy type in many AccessDenied messages, which makes debugging far quicker. After the change, the same mistaken command fails like this:

```bash
aws s3 rm s3://labreports-prod/2026/11/report-88213.pdf
```

```plaintext
delete failed: s3://labreports-prod/2026/11/report-88213.pdf An error occurred (AccessDenied) when calling the DeleteObject operation: User: arn:aws:sts::123456789012:assumed-role/developer/esha is not authorized to perform: s3:DeleteObject on resource: "arn:aws:s3:::labreports-prod/2026/11/report-88213.pdf" with an explicit deny in an identity-based policy
```

---

## 5. Actions, Resources and Conditions Done Right

Find exact action names, resource ARN formats and condition keys in the AWS *Service Authorization Reference*, which lists them for every service. Wildcards are allowed, such as `s3:Get*`, but each wildcard is a door you cannot see through, so use them on purpose.

#### Conditions

Conditions compare keys from the request context with values you set. A few you will use often:

| Condition key | Checks | Typical use |
|---|---|---|
| aws:MultiFactorAuthPresent | Was MFA used to sign in | Deny sensitive actions without MFA |
| aws:RequestedRegion | Region of the API call | Keep work in ap-south-1 and ap-south-2 |
| aws:SourceIp | Caller's public IP | Office only access for people |
| aws:PrincipalTag/team | Tag on the calling user or role | Attribute based access control |
| aws:SecureTransport | Was HTTPS used | Refuse plain HTTP to S3 |
| s3:prefix | Folder being listed | Limit ListBucket to some folders |

This statement lets engineers start and stop only the instances tagged with their own team, using a policy variable. It needs `2012-10-17`, because older versions treat `${...}` as plain text.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "StartStopOwnTeamInstances",
      "Effect": "Allow",
      "Action": ["ec2:StartInstances", "ec2:StopInstances"],
      "Resource": "arn:aws:ec2:*:*:instance/*",
      "Condition": {
        "StringEquals": { "aws:ResourceTag/team": "${aws:PrincipalTag/team}" }
      }
    }
  ]
}
```

*One statement covers every team, because the tag value comes from whoever is calling.*

> **Note**
> 
> When a condition has several keys, all of them must match. When one key lists several values, any one of them can match. AND across keys, OR within a key.

---

## 6. Testing Policies Before They Bite

IAM accepts a policy with a misspelt action like `s3:GetObjects` without complaint, and the policy then simply grants nothing. IAM Access Analyzer catches this. It runs in CloudShell at no cost:

```bash
aws accessanalyzer validate-policy \
  --policy-type IDENTITY_POLICY \
  --policy-document file://labreports-dev-access.json \
  --query 'findings[].[findingType,issueCode]' --output text
```

With the typo still in the file, the output looks like this; a clean policy prints nothing.

```plaintext
ERROR	INVALID_ACTION
```

Next, ask IAM what would happen for a real identity and real ARNs, without touching any data:

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/developer \
  --action-names s3:GetObject s3:DeleteObject \
  --resource-arns arn:aws:s3:::labreports-prod/2026/11/report-88213.pdf \
  --query 'EvaluationResults[].[EvalActionName,EvalDecision]' --output text
```

```plaintext
s3:GetObject	allowed
s3:DeleteObject	explicitDeny
```

Then create the managed policy and attach it:

```bash
aws iam create-policy --policy-name LabReportsDevAccess \
  --policy-document file://labreports-dev-access.json
aws iam attach-role-policy --role-name developer \
  --policy-arn arn:aws:iam::123456789012:policy/LabReportsDevAccess
```

---

## 7. Esha's Fix, Step by Step

![Safe policy workflow in two rows. Top row: write the JSON with exact actions and ARNs, validate it with IAM Access Analyzer checks, then simulate it to see allowed or denied, both checks in yellow. Bottom row: attach it to a group or role, watch CloudTrail for AccessDenied errors, and trim unused actions, the final step in black.](../images/aws-iam-policies/1796033146179-637096677.png)

*Validate and simulate before attaching; trim after real use.*

1. **Remove the wildcard:** detach the `s3:*` on `*` policy from the developers group and give developers a role with only the actions above.
2. **Fix the ARNs:** bucket ARN for `s3:ListBucket`, `bucket/*` for object actions.
3. **Add the guardrail:** an explicit deny on delete actions for `labreports-prod`.
4. **Validate and simulate:** `validate-policy` for typos and `simulate-principal-policy` for real ARNs.
5. **Watch for a week:** filter CloudTrail for `errorCode` AccessDenied to find anything the team still needs.
6. **Trim:** after 90 days, check last accessed information in the IAM console and remove actions nobody used.

> 💡 **What changed**
> 
> Developers lost nothing they actually used. A month later, a script with the wrong bucket name failed with an explicit deny instead of deleting 180 GB of reports, and the only cost was one confused Slack message.

---

## 8. Common Myths

**✅ Pros**

- Reality: one explicit Deny overrides every Allow, from any policy.
- Reality: IAM saves misspelt actions silently; validate every policy.
- Reality: SCPs and boundaries only limit; something else must still allow.
- Reality: a few exact statements are easier to read than one huge wildcard.

**❌ Cons**

- Myth: the most specific Allow wins over a Deny.
- Myth: if a policy saves without errors, it must be correct.
- Myth: an SCP that allows s3:* gives everyone S3 access.
- Myth: tight policies need hundreds of lines and slow everyone down.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the bucket ARN for GetObject | AccessDenied on every object read | Bucket ARN for ListBucket, bucket/* for objects |
| s3:* on * to unblock someone | One wrong command deletes production data | Grant exact actions on exact ARNs |
| Typos in action names | The policy saves but grants nothing | Run validate-policy before attaching |
| Version 2008-10-17 | Policy variables are read as plain text | Always use 2012-10-17 |
| Expecting an Allow to fix an explicit deny | The request stays denied | Find the Deny in identity, resource, SCP or boundary |
| Allowing only one side cross account | Requests from the other account fail | Allow in the caller's policy and the resource policy |

---

## 10. Interview Questions on This Topic

Policy questions test whether you can reason about access, not just click through the console.

| Question | What a strong answer includes |
|---|---|
| What are the parts of a policy statement? | Effect, Action, Resource, optional Condition and Sid, Principal only in resource policies |
| How does AWS evaluate allow and deny? | Default deny, explicit deny wins, an allow is needed, guardrails must allow |
| Identity based vs resource based policy? | Attached to who versus attached to what, Principal element, cross account rules |
| Why does GetObject fail with a bucket ARN? | Object actions need bucket/*, bucket actions need the bucket ARN |
| How do you test a policy safely? | Access Analyzer validate-policy, policy simulator, CloudTrail AccessDenied |

#### A weak answer and a strong one

> A policy says what a user can do. If you get access denied, you add more permissions to the policy.

> A policy is JSON with statements of Effect, Action, Resource and optional Condition. Every request starts denied, an explicit deny anywhere wins, and otherwise an allow from an identity or resource policy is needed, inside any SCP or boundary. For AccessDenied I read the message, which often names the policy type, then simulate with simulate-principal-policy. At my last job I replaced s3:* with exact actions plus a delete deny on the production bucket.

---

## 11. Try This Today

Everything here is free: IAM, CloudShell, the policy simulator and Access Analyzer policy validation.

- **Write:** create a policy in the IAM console JSON editor that allows `s3:ListBucket` on one of your buckets and `s3:GetObject` on `bucket/*`.
- **Break it:** change the object ARN to the bucket ARN and save it. Then run `validate-policy` on a copy with a misspelt action.
- **Simulate:** open the IAM policy simulator, pick a test role with the policy, and check GetObject on a real object ARN.
- **Add a guardrail:** add a Deny on `s3:DeleteObject` and confirm the simulator shows explicitDeny even with `AmazonS3FullAccess` attached.

---

## 12. Key Takeaways

- An IAM policy is JSON made of statements with Effect, Action, Resource and optional Condition.
- Every request starts denied; an explicit deny always wins; otherwise something must allow it.
- Identity policies attach to users, groups and roles; resource policies attach to resources and name a Principal.
- Bucket actions use the bucket ARN, object actions use bucket/*.
- Validate with Access Analyzer and test with the simulator before attaching.
- Next up is **Managed vs Inline Policies**, which explains where to keep these policies so they stay reusable, versioned and easy to audit.
