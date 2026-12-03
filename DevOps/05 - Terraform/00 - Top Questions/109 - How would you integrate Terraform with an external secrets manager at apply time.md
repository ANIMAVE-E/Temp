# How would you integrate Terraform with an external secrets manager at apply time

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-integrate-terraform-with-an-external-secrets-manager-at-apply-time

#### **Interviewer:**

How would you integrate Terraform with an external secrets manager at apply time?

#### **Himanshu:**

Through a dedicated data source provided by that secrets manager's own Terraform provider.

At plan and apply time Terraform queries the secrets manager directly and uses the returned value wherever your configuration references it.

#### **Interviewer:**

What credentials does Terraform itself need to make that query against the secrets manager successfully?

#### **Himanshu:**

- A properly scoped identity with read access to only the specific secrets it needs
- That identity should follow least privilege rather than having broad access to every secret
- This credential itself needs to be managed just as carefully as any other sensitive access

#### **Interviewer:**

Does this integration happen once during init or does it query the secrets manager fresh on every single plan and apply?

#### **Himanshu:**

It queries fresh on every plan and apply since a data source is meant to reflect current live values rather than a cached one time snapshot.

This is what lets a rotated secret automatically flow through on the next run without requiring any manual update to your configuration.

#### **Interviewer:**

What would happen if the secrets manager was temporarily unavailable during a scheduled apply?

#### **Himanshu:**

The apply would fail since Terraform could not successfully resolve that data source's value.

This is a dependency worth being aware of. Your Terraform pipeline's reliability now partly depends on the secrets manager's own availability as well.

#### **Interviewer:**

Have you built this kind of live secrets manager integration and experienced that availability dependency firsthand?

#### **Himanshu:**

Yes our pipeline reads database credentials from Vault at apply time and a brief Vault outage once caused an unrelated infrastructure apply to fail simply because it could not resolve that secret data source.

It was a good reminder that adding this kind of live dependency does tie your infrastructure pipeline's reliability to that secrets manager's own uptime.

We factored that dependency into our own incident response planning afterward rather than treating it as a purely theoretical risk we did not need to prepare for.
