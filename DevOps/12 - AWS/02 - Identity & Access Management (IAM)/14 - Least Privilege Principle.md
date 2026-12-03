# Least Privilege Principle

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-least-privilege-principle

Yuvan was an SRE at a home goods brand in Bengaluru that sold online across India. Every night a small job cleaned up temporary CSV exports in a staging S3 bucket. The job's IAM role had been created in a hurry two years earlier with `s3:*` on every resource, because writing a precise policy "would take too long".

One Tuesday a teammate copied a config file and the cleanup job's `EXPORT_BUCKET` variable ended up pointing at the production bucket. At 1:30 AM the job deleted 1.3 million objects, about 840 GB of customer invoices and order exports, in 26 minutes. Versioning saved the data, but the restore took 9 hours, customers could not download invoices all morning, and support handled 2,300 tickets. The bug was one wrong variable. The damage came from a role that was allowed to delete anything in any bucket. This lesson is how Yuvan rebuilt that role, and then every other role, around least privilege.

![Map of this topic. A black header node, Least Privilege Principle, points to six parts. The idea, only what the job needs. Tight permissions, built from action, resource and condition. How AWS decides, with explicit deny, allow and default deny. Testing with the policy simulator. Tightening over time with last accessed data and Access Analyzer. And interview questions, what they really ask.](../images/aws-least-privilege-principle/1796032933553-455138970.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Least Privilege Means

> 💡 **In one line**
> 
> Least privilege means every identity, human or machine, gets only the specific actions on the specific resources it needs for its job, for only as long as it needs them, and nothing more.

Least privilege is not about distrusting people. Yuvan's teammate made an honest mistake, and honest mistakes will keep happening. The goal is to make the **blast radius**, the damage any one mistake or stolen credential can cause, as small as possible. A cleanup role that can only delete files under `tmp/` in one staging bucket cannot touch invoices, whatever its config says.

> You cannot stop every mistake. You can decide in advance how far a mistake is allowed to travel.

---

## 2. What Makes a Permission Tight

An IAM policy statement narrows access in four ways. Broad policies leave most of them open; tight policies close all four.

| Part | Broad version | Tight version |
|---|---|---|
| Action | s3:* | s3:DeleteObject only |
| Resource | * | arn:aws:s3:::homenest-staging-exports/tmp/* |
| Condition | none | s3:prefix must start with tmp/ for listing |
| Time | permanent, attached for years | role session of 1 hour, or access removed after the task |

Time matters as much as scope. Rare, risky tasks such as restoring a production database do not need permanent permissions. Give them a separate role that needs MFA to assume and has a short session, so broad access exists only for the hour it is used.

> **Note**
> 
> AWS managed policies like AmazonS3FullAccess are a fine way to get a prototype working on day one. They are a starting point, not a finish line. Plan to replace them with a narrow policy once you know what the workload really calls.

---

## 3. Writing a Least Privilege Policy

Here is the policy Yuvan wrote for the cleanup role. It allows listing only the `tmp/` prefix of one bucket and deleting only objects under that prefix.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ListOnlyTmpPrefix",
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::homenest-staging-exports",
      "Condition": {
        "StringLike": { "s3:prefix": "tmp/*" }
      }
    },
    {
      "Sid": "DeleteOnlyTmpObjects",
      "Effect": "Allow",
      "Action": "s3:DeleteObject",
      "Resource": "arn:aws:s3:::homenest-staging-exports/tmp/*"
    }
  ]
}
```

*cleanup-policy.json for the export-cleanup role.*

- **Two resource shapes:** `s3:ListBucket` acts on the bucket ARN, while `s3:DeleteObject` acts on object ARNs ending in `/key`. Mixing them up is the most common reason a tight S3 policy fails.
- **The condition:** `s3:prefix` limits which keys the role can even list, so the job cannot discover other folders.
- **No Deny needed:** anything not allowed is denied by default. Least privilege is mostly about what you leave out.

The team managed IAM in Terraform, so the same policy went into code where every change is reviewed in a pull request.

```hcl
data "aws_iam_policy_document" "cleanup" {
  statement {
    sid       = "ListOnlyTmpPrefix"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::homenest-staging-exports"]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["tmp/*"]
    }
  }

  statement {
    sid       = "DeleteOnlyTmpObjects"
    actions   = ["s3:DeleteObject"]
    resources = ["arn:aws:s3:::homenest-staging-exports/tmp/*"]
  }
}

resource "aws_iam_role_policy" "cleanup" {
  name   = "staging-tmp-cleanup"
  role   = "export-cleanup"
  policy = data.aws_iam_policy_document.cleanup.json
}
```

*iam.tf: the aws_iam_policy_document data source renders the same JSON, and terraform validate catches typos before review.*

---

## 4. How AWS Decides Allow or Deny

To write tight policies you need to know how IAM evaluates a request inside one account. The logic is short.

![Policy evaluation from top to bottom. A request arrives with an action, resource and context. A decision asks whether any explicit Deny matches. If yes, the request is denied in a grey box, because an explicit deny always wins. If no, a yellow decision asks whether any Allow matches the action, resource and condition. If yes, a black box says allowed, only what was granted. If no, a grey box says denied, implicit deny by default.](../images/aws-least-privilege-principle/1796032934878-829012269.png)

*Everything starts denied. Only a matching Allow opens a door, and any matching Deny closes it again.*

- **Default deny:** a brand new role can do nothing. You add permissions; you never need to remove a default.
- **Explicit deny wins:** a Deny in any applicable policy, including an SCP or permissions boundary, beats every Allow.
- **Allow must match fully:** action, resource and every condition must match the request, or the statement does not apply.

---

## 5. Test Before You Ship: The Policy Simulator

A tight policy that is wrong breaks the job, so test it first. The IAM policy simulator evaluates the role's real policies against actions and resources you choose, without touching any data.

```bash
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::444455556666:role/export-cleanup \
  --action-names s3:DeleteObject \
  --resource-arns \
    arn:aws:s3:::homenest-staging-exports/tmp/run-1130.csv \
    arn:aws:s3:::homenest-prod-exports/invoices/INV-88213.pdf \
  --query 'EvaluationResults[].[EvalActionName,EvalResourceName,EvalDecision]' \
  --output text
```

*Ask: can this role delete a staging temp file, and can it delete a production invoice?*

```plaintext
s3:DeleteObject	arn:aws:s3:::homenest-staging-exports/tmp/run-1130.csv	allowed
s3:DeleteObject	arn:aws:s3:::homenest-prod-exports/invoices/INV-88213.pdf	implicitDeny
```

*Output after attaching the new policy. With the old s3:* policy, both lines said allowed.*

The three possible decisions are `allowed`, `explicitDeny` and `implicitDeny`. Yuvan added this exact check to the pipeline, so any future change that lets the cleanup role delete production objects fails the build.

---

## 6. Tightening Over Time: Find What Is Unused

Most roles in a real account were not written carefully. The practical path is to measure what each role actually uses and remove the rest.

![The least privilege loop in two rows. Top row: start empty with no permissions at all, then grant one task with exact actions and ARNs, highlighted in yellow, then test first with the policy simulator. Bottom row: run and observe with last accessed data and CloudTrail, then remove the unused, shown in black, and repeat every quarter.](../images/aws-least-privilege-principle/1796032936318-686765677.png)

*Least privilege is a loop you repeat, not a one time setup.*

#### Last accessed data

IAM records when each service allowed by a role's policies was last used. Yuvan checked the order worker role, which had four full access managed policies attached.

```bash
JOB=$(aws iam generate-service-last-accessed-details \
  --arn arn:aws:iam::444455556666:role/order-worker \
  --query JobId --output text)
aws iam get-service-last-accessed-details --job-id "$JOB" \
  --query 'ServicesLastAccessed[].[ServiceNamespace,LastAuthenticated]' \
  --output text
```

*The report is a job. If the second call shows nothing useful, wait a few seconds until JobStatus is COMPLETED and run it again.*

```plaintext
dynamodb	2026-11-30T05:41:12+00:00
kinesis	None
s3	2026-11-30T05:40:58+00:00
sns	None
sqs	2026-11-30T05:41:03+00:00
...
```

*Shortened output. None means the role has never used that service in the tracking period.*

Kinesis and SNS were never used, so those permissions were pure risk. For actions inside a service, IAM Access Analyzer can **generate a policy** from up to 90 days of CloudTrail activity for a role, which gives a much tighter starting draft than guessing. Access Analyzer also has a paid **unused access** analyzer that keeps flagging unused roles, keys and permissions across accounts.

---

## 7. Yuvan's Fix, Step by Step

1. **Recover:** restore the deleted invoices from previous object versions and confirm counts match.
2. **Shrink the culprit:** replace `s3:*` on `*` with the two statement cleanup policy.
3. **Prove it:** add the simulator check to CI so production deletes must stay `implicitDeny`.
4. **Measure every role:** run last accessed reports for all 38 workload roles and list services never used.
5. **Tighten in batches:** use Access Analyzer generated policies as drafts, test them in staging for a week, then roll out.
6. **Keep it tight:** review last accessed data every quarter and reject pull requests that add `*` actions without a written reason.

Four months later the same kind of mistake happened again: a new engineer pointed a reporting job at the wrong bucket. This time the job failed in seconds with *AccessDenied*, an alert fired, and the fix was a one line config change. No data was touched and no customer noticed. Across the 38 roles, the team removed permissions for 61 unused services.

> 💡 **What changed**
> 
> The engineers made the same kind of mistake as before. What changed was how far the mistake could travel. A role that can only touch what its job needs turns a 9 hour outage into a failed job and a log line.

---

## 8. Common Myths

**✅ Pros**

- Reality: generated policies and last accessed data make tight policies fast to write.
- Reality: the riskiest identities are often machines, such as CI roles and cron jobs.
- Reality: start with what you know works, then tighten using real usage data.
- Reality: needs change, so least privilege is reviewed on a schedule.

**❌ Cons**

- Myth: least privilege slows teams down too much to be worth it.
- Myth: it only matters for human users who might be careless.
- Myth: you must write the perfect policy on the first attempt.
- Myth: once a role is tight, it stays tight forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using "*" for actions to save time | One bug or leak can reach every service | List the exact actions the code calls |
| Bucket ARN for object actions | DeleteObject or GetObject is denied | Use bucket/* for objects, bucket ARN for ListBucket |
| Keeping full access managed policies forever | Permissions far exceed real use | Replace them using last accessed data |
| Permanent admin for rare tasks | Broad access sits idle for months | Use an MFA protected role with a short session |
| Tightening without testing | Production jobs break at night | Simulate first and roll out through staging |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is least privilege? | Only needed actions on needed resources for needed time; blast radius |
| How does IAM evaluate a request? | Default deny, explicit deny wins, allow must match action, resource, condition |
| How do you tighten an over permissive role? | Last accessed data, Access Analyzer policy generation, test, roll out |
| How do you test a policy safely? | simulate-principal-policy, allowed vs implicitDeny vs explicitDeny |
| How do you handle rare admin tasks? | Separate role, MFA to assume, short session, logged in CloudTrail |

#### A weak answer and a strong one

> Least privilege means giving users fewer permissions so they cannot do too much.

> Every identity gets only the actions and resources its job needs, and only for as long as needed. IAM denies by default, so I write narrow allows with exact ARNs and conditions, test them with the policy simulator and then use last accessed data and Access Analyzer to remove what is unused every quarter. Once a cleanup role with s3:* deleted 840 GB of production invoices because of one wrong variable. After we scoped it to one prefix, the same mistake just failed with AccessDenied.

---

## 11. Try This Today

IAM, the policy simulator and last accessed data are free. Use a personal or free tier account.

- **Create:** make two S3 buckets, `lab-staging-yourname` and `lab-prod-yourname`, and a role with the cleanup policy pointing at the staging one.
- **Simulate:** run `simulate-principal-policy` for `s3:DeleteObject` on a `tmp/` key in staging and any key in prod. Confirm allowed and implicitDeny.
- **Break it on purpose:** change the delete resource to the bucket ARN without `/tmp/*` and simulate again to see why object actions need object ARNs.
- **Measure:** run the last accessed commands on any existing role in your account and list services it has never used.

---

## 12. Key Takeaways

- Least privilege limits the blast radius of mistakes and stolen credentials; it is not about distrust.
- Tight permissions narrow the action, the resource, the conditions and the time.
- IAM denies by default, an explicit deny always wins, and an allow must match fully.
- Test policies with the policy simulator before they reach production.
- Last accessed data and Access Analyzer turn tightening into a regular, measurable loop.
- Next up is **EC2**, which starts the compute module with virtual servers on AWS, where instance profiles put these least privilege roles to work.
