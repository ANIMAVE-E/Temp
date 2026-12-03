# What is the relationship between Terraform and a secrets manager like Vault

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-relationship-between-terraform-and-a-secrets-manager-like-vault

#### **Interviewer:**

What is the actual relationship between Terraform and a secrets manager like Vault?

#### **Himanshu:**

Terraform can both provision Vault's own infrastructure and consume secrets from it through a dedicated provider.

These are two separate integration points that often get combined in a real setup but serve different purposes.

#### **Interviewer:**

What does it mean for Terraform to provision Vault's own infrastructure specifically?

#### **Himanshu:**

- Creating the Vault server instances and their networking
- Configuring Vault's own policies and authentication backends
- This is just treating Vault as infrastructure like any other resource Terraform manages

#### **Interviewer:**

How does Terraform consume secrets stored in Vault once it exists and is running?

#### **Himanshu:**

Through Vault's dedicated Terraform provider and a data source that reads a specific secret at plan and apply time.

That secret value can then be used to configure other resources without ever needing to be hardcoded anywhere in your actual configuration files.

#### **Interviewer:**

Does using Vault this way solve the problem of secrets ending up in Terraform's state file?

#### **Himanshu:**

Not entirely. Once Terraform reads a secret from Vault and uses it somewhere that resolved value still ends up stored in state.

This is exactly why proper state protection remains necessary even when secrets originate from Vault rather than being hardcoded directly in configuration.

#### **Interviewer:**

Have you set up this Vault integration for a real project and what benefit did it deliver over hardcoding secrets directly?

#### **Himanshu:**

Yes we integrated Vault specifically to eliminate hardcoded database credentials that had previously been sitting directly in our tfvars files.

Pulling them dynamically through the Vault provider meant rotating a credential in Vault automatically flowed through on the next apply. Rather than needing someone to manually update every place that credential had been hardcoded.

It reduced our credential exposure surface even though we still had to keep our state backend properly protected since the resolved values still ended up recorded there regardless.
