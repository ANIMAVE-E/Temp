# What is the difference between Key Vault access policies and RBAC for Key Vault

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-key-vault-access-policies-and-rbac-for-key-vault

#### **Interviewer:**

What is the difference between Key Vault access policies and RBAC for Key Vault?

#### **Himanshu:**

Access policies are Key Vault's original permission model defined directly on the vault resource itself.

RBAC integrates Key Vault permissions into Azure's standard role based access control model used consistently across other Azure resources.

#### **Interviewer:**

Why did Azure introduce RBAC support for Key Vault when access policies already existed as a working permission model?

#### **Himanshu:**

- Access policies apply at the whole vault level without the finer granularity RBAC roles can provide
- RBAC integrates with the same consistent permission model used across every other Azure resource type
- That consistency simplifies auditing and managing permissions across an entire Azure environment holistically

#### **Interviewer:**

What specific granularity does RBAC offer for Key Vault that the older access policy model does not provide?

#### **Himanshu:**

RBAC can scope permissions down to individual secrets keys or certificates rather than granting access to the whole vault at once.

That finer granularity matters for vaults holding a mix of secrets with distinctly different sensitivity levels within the same vault.

#### **Interviewer:**

Would you recommend migrating an existing vault using access policies over to RBAC given RBAC's advantages?

#### **Himanshu:**

Yes RBAC is the current recommended approach and migrating brings the vault's permission model in line with the rest of the environment.

That migration also unlocks the finer granularity and consistent auditing RBAC provides over the older access policy model.

#### **Interviewer:**

Have you migrated a Key Vault from access policies to RBAC and gained real benefit from the finer permission granularity?

#### **Himanshu:**

Yes a vault holding secrets for several different teams had every team granted access to the entire vault under the old access policy model.

Migrating to RBAC let each team's permissions scope down to only their own specific secrets rather than the whole shared vault.

That migration closed a real unnecessary access exposure that had existed simply because of the older model's coarser granularity.
