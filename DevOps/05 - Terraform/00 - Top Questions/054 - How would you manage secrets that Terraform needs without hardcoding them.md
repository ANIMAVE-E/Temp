# How would you manage secrets that Terraform needs without hardcoding them

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-manage-secrets-that-terraform-needs-without-hardcoding-them

#### **Interviewer:**

How would you manage secrets that Terraform needs without hardcoding them directly in configuration?

#### **Himanshu:**

Pulling them from a dedicated secrets manager at plan and apply time rather than writing them directly into any file.

Something like AWS Secrets Manager Vault or a similar system accessed through a data source rather than a literal value in your code.

#### **Interviewer:**

What are the actual practical benefits of pulling secrets this way rather than hardcoding them?

#### **Himanshu:**

- Secrets never appear in your version controlled configuration files at all
- Rotating a secret in the secrets manager automatically flows through on the next apply
- Access to the actual secret value can be controlled independently through the secrets manager's own permissions

#### **Interviewer:**

Does pulling a secret through a data source avoid it ending up in state the same way a hardcoded value would?

#### **Himanshu:**

Not entirely. The resolved value still ends up stored in state once Terraform reads it and uses it somewhere.

This is exactly why proper state protection matters regardless of how carefully you avoid hardcoding secrets in your configuration files themselves.

#### **Interviewer:**

Are there any secrets that should never even be passed through Terraform at all regardless of how carefully you handle them?

#### **Himanshu:**

Yes for the most sensitive credentials some teams deliberately keep them entirely outside of Terraform's control. Injected directly by the application at runtime instead.

This avoids the secret ever touching state at all. Trading some convenience for a stronger security posture on the most critical credentials.

#### **Interviewer:**

Have you adopted this kind of secrets manager integration for a real project and what changed?

#### **Himanshu:**

Yes we moved from hardcoded database passwords sitting directly in tfvars files to pulling them dynamically from Vault at apply time.

Rotating a compromised credential became a matter of updating it in Vault rather than needing to hunt down and update every place it had been hardcoded across our configuration.

That single change reduced our credential rotation time from potentially hours of searching down to minutes since Vault was now the single source of truth.
