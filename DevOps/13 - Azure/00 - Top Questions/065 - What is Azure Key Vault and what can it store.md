# What is Azure Key Vault and what can it store

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-key-vault-and-what-can-it-store

#### **Interviewer:**

What is Azure Key Vault and what can it store?

#### **Himanshu:**

Key Vault is Azure's managed secrets management service protecting sensitive data with hardware backed security.

It can store secrets like connection strings encryption keys used for cryptographic operations and TLS certificates for secure communication.

#### **Interviewer:**

Why does centralizing these different kinds of sensitive data through one service matter compared to scattering them across application configuration?

#### **Himanshu:**

- Scattered secrets in configuration files or environment variables are easy to accidentally expose or leak
- Key Vault provides consistent access control and auditing across every type of secret it manages
- That centralization significantly reduces the risk of a sensitive value being mishandled somewhere unexpected

#### **Interviewer:**

How does Key Vault typically integrate with an application that needs to retrieve a stored secret at runtime?

#### **Himanshu:**

The application authenticates through Managed Identity and retrieves the secret directly from Key Vault rather than storing it locally.

That pattern avoids ever having the secret sit in plain configuration where it could accidentally leak or be checked into source control.

#### **Interviewer:**

Would you store every configuration value in Key Vault or only truly sensitive ones?

#### **Himanshu:**

Reserve it for truly sensitive values since Key Vault adds latency and cost that non sensitive configuration does not need to pay.

General non sensitive configuration is better suited to a simpler configuration service without that added overhead.

#### **Interviewer:**

Have you migrated hardcoded secrets from application configuration into Key Vault and closed a real security gap?

#### **Himanshu:**

Yes an application had its database connection string hardcoded directly in configuration checked into source control for years.

Migrating that secret into Key Vault and retrieving it through Managed Identity closed that exposure entirely with no functional impact.

That change reflected exactly the kind of quiet but meaningful security improvement worth making across many applications.
