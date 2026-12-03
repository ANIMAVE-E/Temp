# What is KMS and how does it manage encryption keys

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-kms-and-how-does-it-manage-encryption-keys

#### **Interviewer:**

What is KMS and how does it manage encryption keys?

#### **Himanshu:**

KMS is AWS's managed key management service creating and controlling access to encryption keys used across AWS services.

It manages keys by centralizing their storage rotation and access policy while keeping the underlying key material securely protected.

#### **Interviewer:**

Why does centralizing key management through KMS matter compared to each service handling its own encryption independently?

#### **Himanshu:**

- Centralized key management provides consistent access control and auditing across every service using encryption
- It removes the need for each service to implement its own separate secure key storage
- That consistency significantly reduces the risk of a service accidentally mishandling sensitive key material

#### **Interviewer:**

How does KMS integrate with IAM to control who can use a specific encryption key?

#### **Himanshu:**

Key policies work alongside IAM policies to define exactly who can encrypt decrypt or manage a given key.

That layered access control mirrors the same allow and explicit deny evaluation used elsewhere across AWS permissions.

#### **Interviewer:**

Would you say every piece of sensitive data in an AWS account should be encrypted through KMS by default?

#### **Himanshu:**

Generally yes since the overhead of enabling KMS encryption is low relative to the meaningful security benefit it provides.

There is little reason to leave sensitive data unencrypted given how accessible and reasonably priced KMS has become.

#### **Interviewer:**

Have you used KMS to solve a real requirement around controlling and auditing access to encrypted data?

#### **Himanshu:**

Yes a compliance requirement needed a clear audit trail of exactly who accessed a specific encryption key and when.

KMS's integration with CloudTrail gave that exact audit trail without requiring any custom logging to be built separately.

It was a clean example of how KMS's centralized approach directly satisfies real world compliance needs.
