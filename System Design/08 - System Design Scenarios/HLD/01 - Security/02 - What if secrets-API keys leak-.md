# What if secrets/API keys leak?

*HLD › Security*

Difficulty: **Hard** · Read: 9 min · Tags: secrets, rotation, vault

> Secret rotation, short-lived tokens, secrets managers (Vault/AWS Secrets Manager), and scanning repos for leaked keys.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-api-keys-leak

#### **Interviewer:**

What if secrets or API keys leak?

#### **Himanshu:**

If secrets or API keys leak, then attackers may gain unauthorized access to systems, databases, third-party services, or cloud infrastructure.

This is considered a serious security issue because API keys often act like passwords for machines and services.

If leaked publicly, attackers may:

- access sensitive data
- misuse paid APIs
- perform unauthorized actions
- increase cloud costs
- compromise the entire system

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a developer accidentally pushes AWS credentials or payment gateway API keys to a public GitHub repository.

Now anyone on the internet may access those keys.

An attacker could:

- create cloud resources
- access production databases
- send fake payment requests
- misuse external APIs

And because the requests appear authenticated, systems may initially trust them.

This can create major security and financial damage.

#### **Interviewer:**

Why do secrets leak so commonly?

#### **Himanshu:**

Usually because of human mistakes.

For example:

- committing secrets into Git repositories
- storing keys directly in source code
- sharing credentials in chat or email
- weak access control
- misconfigured logs exposing tokens

Sometimes developers accidentally expose secrets while debugging or deploying applications.

#### **Interviewer:**

So how do companies protect secrets properly?

#### **Himanshu:**

The most important thing is never hardcoding secrets inside application code.

Instead, secrets should be stored securely using:

- secret managers
- environment variables
- encrypted vault systems

For example:

- AWS Secrets Manager
- HashiCorp Vault
- Kubernetes Secrets

These systems help manage and rotate credentials securely.

#### **Interviewer:**

What should be done immediately if a secret leaks?

#### **Himanshu:**

The first step is rotating or revoking the leaked credential immediately.

Because once a secret becomes public, we should assume it is already compromised.

After that:

- investigate logs
- monitor suspicious activity
- identify possible misuse
- generate new credentials safely

Fast response is extremely important in security incidents.

#### **Interviewer:**

Can least privilege help here?

#### **Himanshu:**

Yes, very importantly.

Secrets should only have minimum required permissions.

For example, an API key used only for reading data should not have admin or delete access.

This limits the damage even if the credential leaks.

#### **Interviewer:**

Can monitoring help detect secret misuse?

#### **Himanshu:**

Absolutely.

Companies usually monitor:

- unusual API activity
- suspicious login attempts
- unexpected traffic spikes
- abnormal cloud usage

Security alerts and audit logs help teams detect misuse early before larger damage happens.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once saw a situation where sensitive configuration values were accidentally exposed in logs during debugging.

Fortunately, the issue was detected quickly.

We fixed it by masking sensitive data, improving logging rules, and strengthening secret management practices.

That incident showed how easily secrets can leak if proper controls are missing.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Secrets and API keys should always be treated like highly sensitive passwords.

Even a small leak can create major security risks.

So systems should always use secure secret management, least privilege access, monitoring, and fast credential rotation mechanisms to reduce damage if leaks happen.
