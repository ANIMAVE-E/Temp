# How does Terraform use S3 and DynamoDB together for remote state

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-does-terraform-use-s3-and-dynamodb-together-for-remote-state

#### **Interviewer:**

How does Terraform use S3 and DynamoDB together for remote state?

#### **Himanshu:**

S3 stores the actual state file itself as an object.

DynamoDB provides the locking mechanism through a table tracking whether a given state is currently being modified.

#### **Interviewer:**

Why does this setup need two separate services rather than S3 handling everything on its own?

#### **Himanshu:**

Because S3 alone does not natively provide the kind of strongly consistent locking Terraform needs to safely coordinate concurrent access.

DynamoDB's conditional writes give Terraform exactly that reliable locking guarantee that S3 by itself was never designed to provide.

#### **Interviewer:**

What does the actual DynamoDB table used for this locking typically contain?

#### **Himanshu:**

- A lock ID identifying the specific state file being locked
- Information about who is currently holding the lock
- A timestamp indicating when the lock was acquired

#### **Interviewer:**

Is this S3 and DynamoDB pattern the only way to achieve remote state with locking or are there alternatives?

#### **Himanshu:**

It is one common pattern but far from the only one. Terraform Cloud provides its own remote backend with built in locking.

Other cloud providers offer their own equivalent combinations like Azure Storage with blob leasing or GCS with its own native locking support.

#### **Interviewer:**

Have you set up this exact S3 and DynamoDB backend for a real project and what was involved?

#### **Himanshu:**

Yes we configured an S3 bucket with versioning and encryption enabled alongside a DynamoDB table dedicated purely to locking.

Getting the IAM permissions correctly scoped so our CI pipeline could read and write state without over granting broader S3 access took a bit of careful tuning.

Once set up properly it ran reliably for years without a single locking related incident across a growing number of engineers using it.
