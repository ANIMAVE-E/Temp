# What is the difference between static and dynamic secrets in Vault

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-static-and-dynamic-secrets-in-vault

#### **Interviewer:**

What is the difference between static and dynamic secrets in Vault?

#### **Himanshu:**

Static secrets are fixed values stored and retrieved as is like an existing API key.

Dynamic secrets are generated on demand with a short lifespan tied to whoever requested them.

#### **Interviewer:**

Why would dynamic secrets be considered more secure than static ones?

#### **Himanshu:**

- A dynamic secret automatically expires limiting how long it stays valid if leaked
- Each request gets its own unique credential rather than sharing one long lived value
- Revoking access becomes as simple as letting the short lived credential expire

#### **Interviewer:**

What kind of system would be a good candidate for dynamic secrets rather than static ones?

#### **Himanshu:**

A database supporting on demand credential creation is a classic example.

Vault can generate a unique database user for each request and automatically revoke it after a set time.

#### **Interviewer:**

Would you migrate every static secret to a dynamic one given the security benefit?

#### **Himanshu:**

Where the underlying system supports it yes. Some systems simply do not support generating credentials on demand.

For those static secrets remain the only option and rotation becomes the main safeguard instead.

#### **Interviewer:**

Have you used dynamic secrets in a real system and did it meaningfully reduce risk?

#### **Himanshu:**

Yes switching a database credential from static to dynamic meant every application instance got its own short lived credential.

A leaked credential from one instance would have expired within minutes rather than remaining valid indefinitely.

That change removed an entire category of risk we had previously accepted as unavoidable.
