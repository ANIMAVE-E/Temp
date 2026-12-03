# What is the difference between AWS Secrets Manager and Parameter Store

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-aws-secrets-manager-and-parameter-store

#### **Interviewer:**

What is the difference between AWS Secrets Manager and Parameter Store?

#### **Himanshu:**

Secrets Manager adds built in rotation and is purpose built for sensitive credentials.

Parameter Store is a more general key value store that can hold secrets but without native rotation support.

#### **Interviewer:**

Why would the lack of native rotation in Parameter Store matter so much for a real credential?

#### **Himanshu:**

- Rotation would need to be built and maintained separately outside the tool itself
- That extra engineering effort is exactly what Secrets Manager already handles natively
- Skipping rotation entirely because it is inconvenient defeats an important security practice

#### **Interviewer:**

Given that difference why would anyone still choose Parameter Store for a sensitive value?

#### **Himanshu:**

Cost. Secrets Manager charges per secret while Parameter Store's standard tier is free for many common use cases.

For a low risk value where manual rotation is acceptable that cost difference can matter at scale.

#### **Interviewer:**

Would you use Parameter Store for a truly high value credential just to save cost?

#### **Himanshu:**

No the savings are not worth the tradeoff for anything truly sensitive needing reliable automatic rotation.

Cost should not be the deciding factor when a credential's compromise would cause real damage.

#### **Interviewer:**

Have you chosen between these two services for a real credential and what drove that decision?

#### **Himanshu:**

Yes a highly sensitive database credential went into Secrets Manager specifically for its native rotation support.

Lower risk configuration values that were not true secrets stayed in Parameter Store to avoid unnecessary cost.

That split let us apply the stronger tool exactly where its added protection mattered most.
