# What is Secret Manager and how does it differ from environment variables for storing secrets

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-secret-manager-and-how-does-it-differ-from-environment-variables-for-storing-secrets

#### **Interviewer:**

What is Secret Manager and how does it differ from environment variables for storing secrets?

#### **Himanshu:**

Secret Manager is GCP's dedicated service for storing and versioning sensitive values like API keys and database credentials.

It differs from environment variables by providing access control audit logging and versioning rather than plain unencrypted process level storage.

#### **Interviewer:**

Why does audit logging on secret access matter compared to a plain environment variable with no built in tracking?

#### **Himanshu:**

- An environment variable gives no record of who or what accessed a secret value at any point
- Secret Manager logs every access attempt creating a traceable record for security investigation
- That traceability matters significantly during an incident investigating whether a secret was accessed inappropriately

#### **Interviewer:**

What risk does storing a secret directly in an environment variable create that Secret Manager specifically avoids?

#### **Himanshu:**

An environment variable can leak through process listings crash dumps or accidental logging without any access control.

Secret Manager centralizes that sensitive value with proper access control rather than scattering it across process environments.

#### **Interviewer:**

Would you still use environment variables for non sensitive configuration or replace them entirely with Secret Manager?

#### **Himanshu:**

Environment variables remain fine for non sensitive configuration while Secret Manager should specifically handle sensitive credential values.

Reserving Secret Manager for truly sensitive data keeps its access control and audit trail focused where it matters most.

#### **Interviewer:**

Have you migrated a service's secrets from environment variables to Secret Manager and seen a real security benefit?

#### **Himanshu:**

Yes an application previously stored database credentials directly as environment variables with no access tracking at all.

Migrating those credentials to Secret Manager added proper access control and gave a clear audit trail of every access.

That migration closed a real visibility gap around who could access sensitive credentials and when they did.
