# What is a secrets manager and why shouldn't secrets live in source control

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-secrets-manager-and-why-shouldnt-secrets-live-in-source-control

#### **Interviewer:**

What is a secrets manager and why shouldn't secrets live in source control?

#### **Himanshu:**

A secrets manager stores and controls access to sensitive values like credentials separately from application code.

Secrets in source control persist in history forever even after being removed from the latest commit.

#### **Interviewer:**

Why does that persistence in history matter so much compared to just deleting the secret from the latest file?

#### **Himanshu:**

- Anyone with repository access can still find the secret by looking through past commits
- A public repository exposes that history to literally anyone on the internet
- Deleting the current file does nothing to remove the value from every prior commit

#### **Interviewer:**

What would you do if a secret had already been committed to a repository's history?

#### **Himanshu:**

Rotating the actual secret immediately since the value must be treated as compromised the moment it is committed.

Rewriting history to remove it is worth doing but never substitutes for rotating the value itself.

#### **Interviewer:**

Would you trust a private repository to hold secrets safely given it is not publicly visible?

#### **Himanshu:**

No a private repository still has multiple people with access and secrets there remain an unnecessary risk.

A dedicated secrets manager with proper access controls is safer regardless of the repository's visibility.

#### **Interviewer:**

Have you dealt with a real secret accidentally committed to a repository and how did you handle it?

#### **Himanshu:**

Yes a database credential was committed by mistake in an early commit years before anyone noticed.

We rotated the credential immediately and moved every secret for that project into a proper secrets manager.

That incident became the reason secret scanning got added as a mandatory pre commit check going forward.
