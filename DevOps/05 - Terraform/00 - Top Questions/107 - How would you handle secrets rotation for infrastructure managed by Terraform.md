# How would you handle secrets rotation for infrastructure managed by Terraform

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-handle-secrets-rotation-for-infrastructure-managed-by-terraform

#### **Interviewer:**

How would you handle secrets rotation for infrastructure managed by Terraform?

#### **Himanshu:**

Letting the actual secret live and rotate in a dedicated secrets manager rather than directly inside Terraform's own state.

Terraform then reads the current value through a data source at apply time rather than owning the rotation process itself.

#### **Interviewer:**

Why would you want the secrets manager to own rotation rather than having Terraform handle it directly?

#### **Himanshu:**

- Secrets managers are purpose built for rotation with proper scheduling and audit logging
- Terraform apply only happens on demand rather than on a reliable recurring schedule
- Coupling rotation to Terraform runs would make rotation timing unpredictable and inconsistent

#### **Interviewer:**

Does a rotated secret automatically flow through to infrastructure that Terraform manages or does something still need to trigger an apply?

#### **Himanshu:**

It depends on the resource. Some services pick up a rotated secret dynamically at runtime without needing any Terraform involvement at all.

Others might need a fresh apply to pick up the new value if that secret is baked into a resource's configuration at creation time rather than read dynamically.

#### **Interviewer:**

What would go wrong if a secret rotated but the resource depending on it was never updated to reflect that new value?

#### **Himanshu:**

The resource would keep using the old now invalid secret and could start failing authentication once the old value is revoked by the rotation process.

This is exactly why understanding which resources need an explicit apply after rotation versus which pick up changes dynamically matters for planning a safe rotation strategy.

#### **Interviewer:**

Have you designed a real secrets rotation strategy that accounted for this Terraform apply timing gap?

#### **Himanshu:**

Yes for a database credential that a specific service read directly from configuration at startup we had to trigger a redeploy alongside the rotation rather than assuming it would pick up the new value automatically.

Understanding exactly which of our services read secrets dynamically versus which needed an explicit restart or apply let us build a rotation runbook that avoided any accidental authentication failures during the actual rotation event.

That careful mapping between rotation and apply timing was necessary groundwork before we could trust automating that rotation process safely.
