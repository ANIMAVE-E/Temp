# What is the difference between S3 bucket policy and IAM policy for controlling access to a bucket

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-s3-bucket-policy-and-iam-policy-for-controlling-access-to-a-bucket

#### **Interviewer:**

What is the difference between an S3 bucket policy and an IAM policy for controlling access to a bucket?

#### **Himanshu:**

A bucket policy attaches directly to the bucket controlling who can access it while an IAM policy attaches to a user or role.

Both can grant or restrict access but a bucket policy is especially useful for cross account access scenarios.

#### **Interviewer:**

Why would a bucket policy be the more natural choice specifically for cross account access needs?

#### **Himanshu:**

- A bucket policy lets the bucket owner grant access without needing to create an identity in another account
- It centralizes access control at the resource itself rather than spreading it across many separate identity policies
- That centralization makes auditing exactly who can access a shared bucket much simpler

#### **Interviewer:**

How would access get evaluated when both a bucket policy and an IAM policy apply to the same request?

#### **Himanshu:**

Both are evaluated together and access requires no explicit deny in either while at least one policy grants the allow.

An explicit deny anywhere in either policy always overrides any allow granted by the other.

#### **Interviewer:**

Would you rely purely on bucket policies or combine them with IAM policies for most real world access control?

#### **Himanshu:**

Most setups combine both giving broad account level control through IAM and specific resource level control through the bucket policy.

That combination provides layered defense rather than depending entirely on a single policy type.

#### **Interviewer:**

Have you used a bucket policy specifically to solve a cross account access requirement IAM alone could not handle cleanly?

#### **Himanshu:**

Yes a partner needed read access to a specific bucket without us creating and managing an IAM user in their separate account.

A bucket policy granting access to their account's role ARN solved that cleanly without any cross account identity management.

It was a far simpler solution than trying to replicate identity management across two separate AWS accounts.
