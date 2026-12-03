# Resource-Based Policies

*AWS › Identity & Access Management (IAM)*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-resource-based-policies

Vanya worked as a cloud engineer at a logistics company in Hyderabad that moved about 80,000 parcels a day. Every night a job wrote a delivery report of roughly 2 GB as a CSV file into an S3 bucket called `shipfast-exports`, and a partner analytics firm downloaded it from its own AWS account. The partner got in through an IAM user named `partner-export`, whose access key had been emailed to them 14 months earlier.

In March a security audit flagged that key as the oldest live credential in the company. Someone rotated it without telling the partner, and the partner's pipeline failed silently for three nights. The contract had a penalty of ₹50,000 for each late report, so the mistake cost ₹1.5 lakh. On top of that, a new Lambda function meant to validate each CSV never ran, because S3 was not allowed to call it. Vanya was told to fix both, with no shared keys anywhere. Both fixes used the same tool: **resource-based policies**.

![Map of this topic. A black header node reads Resource-Based Policies and points to six parts. Policy on the resource, such as a bucket, queue or function. The Principal element, who may come in. How AWS evaluates, same account versus another account. Cross account sharing, with no shared access keys. Service principals, such as S3 invoking Lambda. And interview questions, what they really ask.](../images/aws-resource-based-policies/1796032831509-921917853.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Resource-Based Policy Is

> 💡 **In one line**
> 
> A resource-based policy is a JSON policy attached directly to an AWS resource, such as an S3 bucket, SQS queue or Lambda function, that says which principals can perform which actions on that resource.

The policies you have seen so far in this module are **identity based**. They attach to a user, group or role and answer "what can this identity do?". A resource-based policy flips the question around and answers "who can do what to me?". Because the resource is talking, the policy must name the caller in a `Principal` element.

Only some services support them, and each calls them by its own name.

| Service | What it is called | Typical use |
|---|---|---|
| Amazon S3 | Bucket policy | Share a bucket with another account, force HTTPS |
| AWS Lambda | Function policy (resource policy) | Let S3, SNS or API Gateway invoke a function |
| Amazon SQS | Queue policy | Let an SNS topic or EventBridge send messages |
| Amazon SNS | Topic policy | Let CloudWatch alarms or other accounts publish |
| AWS KMS | Key policy | Decide who can use or manage a key; every key has one |
| Amazon ECR | Repository policy | Let another account pull images |
| AWS Secrets Manager | Resource policy | Share a secret with a role in another account |
| IAM roles | Trust policy | Decide who can assume the role |

Resource-based policies are always inline. There is no managed version you can reuse across buckets, and each resource has at most one. S3 caps a bucket policy at 20 KB, so very long principal lists are a hint that you need a different design.

---

## 2. Anatomy of a Bucket Policy

This is the bucket policy Vanya wrote for `shipfast-exports`. The company account is 111122223333 and the partner account is 444455556666; both are example IDs.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PartnerReadsDailyExports",
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::444455556666:role/analytics-reader" },
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::shipfast-exports/daily/*"
    },
    {
      "Sid": "PartnerListsDailyPrefix",
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::444455556666:role/analytics-reader" },
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::shipfast-exports",
      "Condition": { "StringLike": { "s3:prefix": "daily/*" } }
    },
    {
      "Sid": "DenyPlainHttp",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::shipfast-exports",
        "arn:aws:s3:::shipfast-exports/*"
      ],
      "Condition": { "Bool": { "aws:SecureTransport": "false" } }
    }
  ]
}
```

*bucket-policy.json for shipfast-exports.*

- **Principal:** who the statement is about. Here it is one role in the partner account. It could also be a whole account (`arn:aws:iam::444455556666:root`), a service such as `s3.amazonaws.com`, or `*` for everyone.
- **Action and Resource:** `GetObject` works on objects, so the resource ends in `/daily/*`. `ListBucket` works on the bucket itself, so the resource is the bucket ARN without a slash. Mixing these up is the most common bucket policy bug.
- **Condition:** `s3:prefix` limits listing to the `daily/` folder, so the partner cannot browse other exports.
- **The Deny:** with `Principal: "*"` and `aws:SecureTransport` false, any request over plain HTTP is refused, whoever sends it.

> **Note**
> 
> The role in a Principal must exist when you save the policy, or S3 rejects it with *Invalid principal in policy*. If that role is later deleted and recreated, the policy will show an internal ID starting with AROA instead of the ARN, and access stops. Save the policy again to fix it.

---

## 3. How AWS Evaluates Them

The rule changes depending on whether the caller and the resource live in the same AWS account.

![Evaluation flow. A request arrives, after the explicit Deny check. A yellow decision node asks whether the caller and the resource are in the same account. If yes, either the identity policy or the resource policy allowing it is enough. If no, shown in yellow, both the identity policy and the resource policy must allow it. Both paths lead to a black node: access granted if no SCP or Deny blocks it.](../images/aws-resource-based-policies/1796032832408-781460583.png)

*Inside one account it is OR. Across accounts it is AND.*

|  | Identity-based policy | Resource-based policy |
|---|---|---|
| Attached to | User, group or role | Bucket, queue, function, key, role and so on |
| Principal element | Not used, the identity is implied | Required |
| Managed versions | Yes, AWS and customer managed | No, always inline |
| Same account access | Enough on its own | Enough on its own |
| Cross account access | Needed on the caller's side | Needed on the resource's side |

Two exceptions matter in real work. A **KMS key policy** must allow access, even in the same account; an IAM policy alone does nothing unless the key policy hands control to IAM. An **IAM role trust policy** must also allow the caller, which is the next topic. And as promised in the last topic, boundaries interact too: within one account, a resource policy that names an IAM user ARN directly is not blocked by an implicit deny in that user's boundary, while one that names a role ARN is still capped by the role's boundary. An explicit Deny in a boundary or an SCP always wins.

---

## 4. Hands On: Sharing the Bucket Across Accounts

Vanya applied the policy with the AWS CLI v2 and read it back to check.

```bash
aws s3api put-bucket-policy \
  --bucket shipfast-exports \
  --policy file://bucket-policy.json

aws s3api get-bucket-policy \
  --bucket shipfast-exports \
  --query Policy --output text | python3 -m json.tool | head -8
```

*put-bucket-policy prints nothing on success. get-bucket-policy returns the policy as a string, so it is piped through json.tool to make it readable.*

```plaintext
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PartnerReadsDailyExports",
            "Effect": "Allow",
            "Principal": {
                "AWS": "arn:aws:iam::444455556666:role/analytics-reader"
```

Because this is cross account, the partner's admin also had to allow the same actions on their side, in the identity policy of `analytics-reader`.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::shipfast-exports/daily/*"
    },
    {
      "Effect": "Allow",
      "Action": "s3:ListBucket",
      "Resource": "arn:aws:s3:::shipfast-exports"
    }
  ]
}
```

*Identity policy in the partner account. Without it, the bucket policy alone is not enough.*

From a session of that role in the partner account, the listing worked. Sizes below are from Vanya's test; yours will differ.

```plaintext
$ aws s3 ls s3://shipfast-exports/daily/
2026-11-28 01:05:14 2093481920 deliveries-2026-11-27.csv
2026-11-29 01:04:51 2141205377 deliveries-2026-11-28.csv

$ aws s3 ls s3://shipfast-exports/finance/
An error occurred (AccessDenied) when calling the ListObjectsV2 operation: Access Denied
```

The second command proves the prefix condition works. One more check is worth knowing: if the bucket used SSE-KMS with a customer managed key, the key policy would also need to allow `kms:Decrypt` for the partner role. Vanya's bucket used the default SSE-S3 encryption, so no key policy change was needed.

---

## 5. Service Principals: Letting S3 Call Lambda

The second problem was the CSV validator. When S3 sends an event to Lambda, S3 itself is the caller, and the Lambda function's own resource policy must allow it. The console adds this for you; the CLI and Terraform do not. Without it, saving the notification fails.

```plaintext
An error occurred (InvalidArgument) when calling the PutBucketNotificationConfiguration operation: Unable to validate the following destination configurations
```

```bash
aws lambda add-permission \
  --function-name csv-validator \
  --statement-id s3-invoke-exports \
  --action lambda:InvokeFunction \
  --principal s3.amazonaws.com \
  --source-arn arn:aws:s3:::shipfast-exports \
  --source-account 111122223333
```

*Adds one statement to the function's resource policy.*

```plaintext
{
    "Statement": "{\"Sid\":\"s3-invoke-exports\",\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"s3.amazonaws.com\"},\"Action\":\"lambda:InvokeFunction\",\"Resource\":\"arn:aws:lambda:ap-south-1:111122223333:function:csv-validator\",\"Condition\":{\"StringEquals\":{\"AWS:SourceAccount\":\"111122223333\"},\"ArnLike\":{\"AWS:SourceArn\":\"arn:aws:s3:::shipfast-exports\"}}}"
}
```

![Invocation flow in two rows. Top row: a CSV is uploaded under daily slash, S3 raises an ObjectCreated event, and the function policy, highlighted in yellow, allows the S3 service principal. Bottom row: the conditions match on source ARN and source account, highlighted in yellow, and then csv-validator runs, shown in black, and the file is checked.](../images/aws-resource-based-policies/1796032833257-193022857.png)

*The function's own policy decides whether S3 may call it.*

The two conditions guard against the **confused deputy** problem. Bucket names are global, so without `source-arn` and `source-account`, a bucket in someone else's account could be set up to trigger your function. With them, only `shipfast-exports` in Vanya's account can. Then the notification itself saves cleanly.

```bash
aws s3api put-bucket-notification-configuration \
  --bucket shipfast-exports \
  --notification-configuration file://notify.json

aws lambda get-policy --function-name csv-validator --query Policy --output text
```

*notify.json sends s3:ObjectCreated:* events for keys with prefix daily/ and suffix .csv to the function ARN.*

---

## 6. The Same Setup in Terraform

Vanya moved both policies into the team's Terraform repo so they would not drift. This file passes `terraform validate` with AWS provider 6.x.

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

data "aws_iam_policy_document" "exports" {
  statement {
    sid       = "PartnerReadsDailyExports"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::shipfast-exports/daily/*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::444455556666:role/analytics-reader"]
    }
  }

  statement {
    sid       = "PartnerListsDailyPrefix"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::shipfast-exports"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::444455556666:role/analytics-reader"]
    }
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["daily/*"]
    }
  }
}

resource "aws_s3_bucket_policy" "exports" {
  bucket = "shipfast-exports"
  policy = data.aws_iam_policy_document.exports.json
}

resource "aws_lambda_permission" "s3_invoke" {
  statement_id   = "s3-invoke-exports"
  action         = "lambda:InvokeFunction"
  function_name  = "csv-validator"
  principal      = "s3.amazonaws.com"
  source_arn     = "arn:aws:s3:::shipfast-exports"
  source_account = "111122223333"
}
```

*main.tf. The HTTPS Deny statement is left out here to keep it short; in the real file it is a third statement block.*

One warning: `aws_s3_bucket_policy` owns the whole policy. If another team adds a statement by hand in the console, the next `terraform apply` removes it. Keep every statement for a bucket in one place.

---

## 7. Vanya's Fix, Step by Step

1. **Ask for the partner's role ARN** instead of sending them any credentials.
2. **Write the bucket policy** with a GetObject statement, a prefix limited ListBucket statement and the HTTPS Deny.
3. **Have the partner add the identity policy** on their side, then test a listing and a download together on a call.
4. **Add the Lambda permission** with source ARN and source account, then save the S3 notification.
5. **Delete the partner-export user** and its access key once two nightly runs succeed.
6. **Review IAM Access Analyzer** external access findings, which now show exactly one: the partner account on this bucket, marked as intended.

> 💡 **What changed**
> 
> Nobody holds a key any more. The partner reads with short lived credentials from their own role, the access lives in one readable policy on the bucket, and revoking it is a single statement delete. The validator now checks every CSV within about 40 seconds of upload.

In the next audit the bucket had zero findings against it, and the partner had not missed a single report in three months.

---

## 8. Common Myths

**✅ Pros**

- Reality: cross account access needs both the resource policy and the caller's identity policy.
- Reality: a resource policy can name a role, an account, a service or everyone with *.
- Reality: KMS keys always need their key policy to allow access, even in the same account.
- Reality: an SCP or explicit Deny still blocks access that a resource policy allows.

**❌ Cons**

- Myth: a bucket policy that names another account is enough on its own.
- Myth: the Principal in a resource policy can only be an AWS account ID.
- Myth: inside one account, an IAM policy alone always opens a KMS key.
- Myth: a resource policy overrides every other control in AWS.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using bucket/* as the resource for ListBucket | Listing fails with AccessDenied | ListBucket takes the bucket ARN, GetObject takes bucket/* |
| Principal "*" with an Allow and no condition | The bucket becomes public, if Block Public Access is off | Name exact principals; keep Block Public Access on |
| Granting a service principal without SourceArn | Another account's resource can trigger your function | Always add source ARN and source account |
| Sharing keys instead of a role ARN | Long lived secrets leak or get rotated without notice | Grant the partner's role in the resource policy |
| Editing a Terraform managed policy in the console | The next apply wipes the change | Keep all statements in code |

---

## 10. Interview Questions on This Topic

These appear in almost every AWS security round, often as a cross account S3 scenario.

| Question | What a strong answer includes |
|---|---|
| Identity vs resource-based policy? | Where it attaches, Principal element, inline only, which services support it |
| How is cross account access evaluated? | Both sides must allow; same account needs either one |
| How do you let S3 invoke a Lambda? | lambda add-permission with s3.amazonaws.com, SourceArn and SourceAccount |
| What is the confused deputy problem? | A service acting for the wrong account; fixed with source conditions |
| Why does access fail on an SSE-KMS bucket? | The KMS key policy must also allow decrypt for the caller |

#### A weak answer and a strong one

> A resource-based policy is a policy on a resource like S3 that gives access to users.

> A resource-based policy is an inline JSON policy on the resource itself, like a bucket policy, a Lambda function policy or a KMS key policy, and it must name a Principal. In one account either the identity or the resource policy can grant access; across accounts both must. I replaced a shared IAM user key with a bucket policy naming a partner's role, limited listing with s3:prefix, denied plain HTTP, and checked Access Analyzer showed only that intended external access.

The strong answer covers the Principal element, the same account versus cross account rule and a real design, and it shows the candidate verified the result.

---

## 11. Try This Today

This fits in the AWS free tier, takes about 30 minutes and needs only one account.

- **Create a bucket:** in `ap-south-1` with default settings, so Block Public Access stays on.
- **Add a policy:** with the `DenyPlainHttp` statement from this lesson, then try `aws s3 ls s3://your-bucket --endpoint-url http://s3.ap-south-1.amazonaws.com` and see it fail.
- **Wire up Lambda:** create a small function, run `aws lambda add-permission` for S3, save an ObjectCreated notification and upload a file. Check the function's CloudWatch logs.
- **Read the policy:** run `aws lambda get-policy` and find your conditions, then delete the bucket and function.

---

## 12. Key Takeaways

- A resource-based policy lives on the resource and must name a Principal: a role, an account, a service or *.
- Bucket policies, Lambda function policies, SQS and SNS policies, KMS key policies and role trust policies are all resource-based.
- Same account access needs either policy to allow; cross account access needs both.
- For service principals, always add SourceArn and SourceAccount to stop the confused deputy problem.
- Replace shared access keys with a resource policy that names the other side's role.
- Next up is **Trust Policies**, which looks closely at the special resource policy on every IAM role that decides who can assume it.
