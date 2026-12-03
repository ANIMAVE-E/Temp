# What is S3 server side encryption and what are the different key management options

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-s3-server-side-encryption-and-what-are-the-different-key-management-options

#### **Interviewer:**

What is S3 server side encryption and what are the different key management options?

#### **Himanshu:**

Server side encryption automatically encrypts objects at rest with AWS managing the encryption process transparently.

Key management options range from AWS managed keys to customer managed keys in KMS to keys you fully supply yourself.

#### **Interviewer:**

Why would a team choose customer managed KMS keys over the simpler default AWS managed option?

#### **Himanshu:**

- Customer managed keys give control over key rotation policy and access permissions
- Compliance requirements sometimes mandate specific key management practices AWS managed keys cannot satisfy
- That extra control comes with additional operational responsibility the team needs to own

#### **Interviewer:**

What operational burden comes with choosing customer managed keys rather than letting AWS manage them by default?

#### **Himanshu:**

The team becomes responsible for key rotation access policy and recovery in case a key is accidentally disabled or deleted.

That responsibility is meaningful and should only be taken on when the added control truly justifies it.

#### **Interviewer:**

Would you recommend encryption at rest for every S3 bucket regardless of the data it holds?

#### **Himanshu:**

Yes enabling default encryption broadly costs almost nothing and provides a meaningful baseline security posture.

There is little reason to leave any bucket unencrypted given how low the overhead of enabling it is.

#### **Interviewer:**

Have you had to choose customer managed keys over the default option for a specific compliance requirement?

#### **Himanshu:**

Yes a regulated workload required demonstrable control over encryption key rotation that the default managed keys could not provide.

Switching to customer managed KMS keys satisfied that specific compliance requirement with a clear audit trail.

It was a case where the added operational responsibility was a necessary tradeoff rather than an optional preference.
