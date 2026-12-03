# What is the difference between a customer managed key and an AWS managed key in KMS

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-customer-managed-key-and-an-aws-managed-key-in-kms

#### **Interviewer:**

What is the difference between a customer managed key and an AWS managed key in KMS?

#### **Himanshu:**

An AWS managed key is fully controlled by AWS with rotation and policy set automatically on your behalf.

A customer managed key gives you direct control over rotation policy and access permissions for that specific key.

#### **Interviewer:**

Why would a team accept the added responsibility of a customer managed key over the simpler AWS managed option?

#### **Himanshu:**

- Customer managed keys allow custom rotation schedules that some compliance requirements specifically mandate
- They give fine grained control over exactly who can use the key beyond the default AWS managed policy
- That control matters when a specific regulatory or organizational requirement demands it explicitly

#### **Interviewer:**

What operational responsibility comes with choosing customer managed keys that AWS managed keys handle automatically?

#### **Himanshu:**

You become responsible for key rotation policy management and recovery in case a key is accidentally disabled.

That responsibility is meaningful and should only be taken on when the added control truly justifies it for the use case.

#### **Interviewer:**

Would you default to AWS managed keys for most workloads or start with customer managed keys as a general best practice?

#### **Himanshu:**

Default to AWS managed keys unless a specific requirement demands the extra control customer managed keys provide.

Starting with the simpler option and upgrading only when truly needed avoids unnecessary operational overhead.

#### **Interviewer:**

Have you had to switch from AWS managed keys to customer managed keys for a specific compliance or control requirement?

#### **Himanshu:**

Yes an audit required demonstrable control over key rotation timing that the default AWS managed keys could not provide.

Switching to a customer managed key with an explicit rotation policy satisfied that audit requirement cleanly.

It was a case where the added responsibility was a necessary tradeoff rather than an optional preference.
