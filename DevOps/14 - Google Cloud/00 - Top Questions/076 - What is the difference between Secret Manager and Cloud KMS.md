# What is the difference between Secret Manager and Cloud KMS

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-secret-manager-and-cloud-kms

#### **Interviewer:**

What is the difference between Secret Manager and Cloud KMS?

#### **Himanshu:**

Secret Manager stores and manages the secret values themselves like passwords tokens and credentials directly.

Cloud KMS manages encryption keys used to encrypt and decrypt data rather than storing the sensitive values directly itself.

#### **Interviewer:**

Why would a service need both Secret Manager and Cloud KMS rather than relying on just one of them alone?

#### **Himanshu:**

- Secret Manager already encrypts stored secrets internally using Cloud KMS under the hood
- A service might separately use Cloud KMS directly to encrypt its own application data outside of Secret Manager's scope
- Together they cover both credential storage and general purpose data encryption needs across a broader set of use cases

#### **Interviewer:**

What kind of data would you encrypt directly with Cloud KMS rather than storing it in Secret Manager?

#### **Himanshu:**

Application data like files or database columns that need encryption but are not themselves a credential or API key.

Secret Manager fits credential style secrets while Cloud KMS fits broader general purpose data encryption needs.

#### **Interviewer:**

Would you use Cloud KMS to directly store an API key the way you would use Secret Manager?

#### **Himanshu:**

No Cloud KMS manages encryption keys rather than storing arbitrary secret values the way Secret Manager is specifically designed for.

Using each service for its intended purpose keeps the overall security architecture clear rather than blurring their distinct roles.

#### **Interviewer:**

Have you used Cloud KMS and Secret Manager together in a real architecture and seen how their roles stayed distinct?

#### **Himanshu:**

Yes an application stored its credentials in Secret Manager while separately using Cloud KMS to encrypt sensitive files in Cloud Storage.

Keeping those two responsibilities distinct made the overall security design easier to reason about and audit.

That separation reflected each service doing the one job it was truly designed for rather than overlapping unnecessarily.
