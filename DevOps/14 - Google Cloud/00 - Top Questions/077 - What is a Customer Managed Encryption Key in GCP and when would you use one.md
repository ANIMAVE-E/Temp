# What is a Customer Managed Encryption Key in GCP and when would you use one

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-customer-managed-encryption-key-in-gcp-and-when-would-you-use-one

#### **Interviewer:**

What is a Customer Managed Encryption Key in GCP and when would you use one?

#### **Himanshu:**

A Customer Managed Encryption Key lets you control the encryption key used to protect data rather than relying on Google's default managed key.

You would use one when compliance or organizational policy requires direct control over key rotation and revocation for sensitive data.

#### **Interviewer:**

Why would an organization need direct control over key rotation rather than trusting Google's fully managed default encryption?

#### **Himanshu:**

- Certain compliance frameworks specifically require demonstrable control over encryption key lifecycle management
- A customer managed key lets the organization revoke access immediately by disabling the key itself
- That direct control satisfies audit requirements that a fully default managed key cannot demonstrate

#### **Interviewer:**

What would happen to encrypted data if a customer managed key were disabled or destroyed?

#### **Himanshu:**

The data becomes permanently inaccessible since the key needed to decrypt it no longer exists or is no longer usable.

That capability is exactly why the control matters for compliance since it gives a real mechanism to revoke access instantly.

#### **Interviewer:**

Would every workload need a customer managed key or is Google's default encryption sufficient for most cases?

#### **Himanshu:**

Google's default encryption is well designed and sufficient for most workloads without any specific compliance requirement.

Reserve customer managed keys for workloads where a real compliance or policy requirement specifically demands that direct control.

#### **Interviewer:**

Have you implemented customer managed encryption keys to satisfy a real compliance requirement on a project?

#### **Himanshu:**

Yes a regulated workload needed demonstrable control over encryption key lifecycle to satisfy an external compliance audit.

Implementing customer managed keys for that specific data gave the audit trail and revocation control the requirement demanded.

That implementation was scoped narrowly to the regulated data rather than applied broadly across every unrelated workload.
